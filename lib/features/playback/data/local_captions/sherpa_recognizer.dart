import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:offline_video_captions/offline_video_captions.dart';
import 'package:path/path.dart' as p;
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

const _offlineEngines = [
  'whisper',
  'sensevoice',
  'paraformer',
  'offline-transducer',
];

/// Builds the recognizer for [model] on [provider]. Throws when sherpa-onnx
/// cannot create it, so the caller can retry on the CPU.
(sherpa.OnlineRecognizer?, sherpa.OfflineRecognizer?) _recognizer(
  LocalCaptionModel model,
  String directory,
  String source,
  CaptionOptions options,
  String provider,
) {
  if (_offlineEngines.contains(model.engine)) {
    return (
      null,
      sherpa.OfflineRecognizer(
        sherpa.OfflineRecognizerConfig(
          model: sherpa.OfflineModelConfig(
            whisper: model.engine == 'whisper'
                ? sherpa.OfflineWhisperModelConfig(
                    encoder: p.join(directory, model.files[0].name),
                    decoder: p.join(directory, model.files[1].name),
                    language: source == 'auto' ? '' : source,
                    task: 'transcribe',
                  )
                : const sherpa.OfflineWhisperModelConfig(),
            senseVoice: model.engine == 'sensevoice'
                ? sherpa.OfflineSenseVoiceModelConfig(
                    model: p.join(directory, model.files[0].name),
                    language: source == 'auto' ? 'auto' : source,
                    useInverseTextNormalization: true,
                  )
                : const sherpa.OfflineSenseVoiceModelConfig(),
            paraformer: model.engine == 'paraformer'
                ? sherpa.OfflineParaformerModelConfig(
                    model: p.join(directory, model.files[0].name),
                  )
                : const sherpa.OfflineParaformerModelConfig(),
            transducer: model.engine == 'offline-transducer'
                ? sherpa.OfflineTransducerModelConfig(
                    encoder: p.join(directory, model.files[0].name),
                    decoder: p.join(directory, model.files[1].name),
                    joiner: p.join(directory, model.files[2].name),
                  )
                : const sherpa.OfflineTransducerModelConfig(),
            tokens: p.join(directory, model.tokensFile),
            numThreads: options.threads,
            provider: provider,
            debug: false,
          ),
        ),
      ),
    );
  }
  return (
    sherpa.OnlineRecognizer(
      sherpa.OnlineRecognizerConfig(
        model: sherpa.OnlineModelConfig(
          transducer: sherpa.OnlineTransducerModelConfig(
            encoder: p.join(directory, model.files[0].name),
            decoder: p.join(directory, model.files[1].name),
            joiner: p.join(directory, model.files[2].name),
          ),
          tokens: p.join(directory, model.tokensFile),
          modelType: model.engine == 'transducer' ? '' : model.engine,
          numThreads: options.threads,
          provider: provider,
          debug: false,
        ),
        enableEndpoint: false,
      ),
    ),
    null,
  );
}

/// Runs on the caption worker isolate. The worker owns the returned recognizer.
CaptionRecognizer createSherpaRecognizer(
  LocalCaptionModel model,
  String directory,
  CaptionOptions options,
) => _SherpaRecognizer(model, directory, options);

final class _SherpaRecognizer implements CaptionRecognizer {
  final LocalCaptionModel model;
  final String source;
  @override
  late final String speechProvider;
  sherpa.OnlineRecognizer? online;
  sherpa.OnlineStream? onlineStream;
  Duration? onlineOrigin;
  Duration? onlineLastEmitted;
  int onlineSamplesFed = 0;
  sherpa.OfflineRecognizer? offline;
  sherpa.VoiceActivityDetector? vad;
  Duration? vadOrigin;
  int vadSamplesFed = 0;
  var vadCarry = Float32List(0);

  void resetOnlineStream() {
    onlineStream?.free();
    onlineStream = null;
    onlineOrigin = null;
    onlineLastEmitted = null;
    onlineSamplesFed = 0;
  }

  void resetVad(Duration? origin) {
    vad?.reset();
    vadOrigin = origin;
    vadSamplesFed = 0;
    vadCarry = Float32List(0);
  }

  @override
  void close() {
    resetOnlineStream();
    online?.free();
    online = null;
    offline?.free();
    offline = null;
    vad?.free();
    vad = null;
  }

  _SherpaRecognizer(this.model, String directory, CaptionOptions options)
    : source = options.sourceLanguage {
    sherpa.initBindings();
    var provider = captionSpeechProvider(
      accelerate: options.accelerate,
      os: Platform.operatingSystem,
      graphFiles: model.files.map((file) => file.name),
    );
    void initialize() {
      final pair = _recognizer(model, directory, source, options, provider);
      online = pair.$1;
      offline = pair.$2;
    }

    try {
      initialize();
    } on Object {
      if (provider == 'cpu') rethrow;
      // Accelerator delegates can reject a model or a driver at session
      // creation. Fall back once and report the provider actually in use.
      provider = 'cpu';
      initialize();
    }
    speechProvider = provider;
    if (offline == null) return;
    try {
      // Silero VAD is tiny and runs per 32 ms chunk; accelerator dispatch
      // overhead would exceed its compute, so it always stays on the CPU.
      vad = sherpa.VoiceActivityDetector(
        config: sherpa.VadModelConfig(
          sileroVad: sherpa.SileroVadModelConfig(
            model: p.join(directory, 'silero_vad.onnx'),
            threshold: options.speechThreshold,
            minSilenceDuration: 0.5,
            maxSpeechDuration: (options.windowSeconds - 1)
                .clamp(4, 8)
                .toDouble(),
          ),
          debug: false,
        ),
        bufferSizeInSeconds: options.windowSeconds + 8,
      );
    } on Object {
      close();
      rethrow;
    }
  }

  @override
  List<CaptionCue> recognize(
    Float32List samples,
    Duration audioStart,
    Duration windowStart,
    Duration windowEnd, {
    required bool flush,
  }) {
    final cues = <CaptionCue>[];
    final streaming = online;
    if (streaming != null) {
      final expectedOnlineStart = onlineOrigin == null
          ? null
          : onlineOrigin! +
                Duration(
                  microseconds: (onlineSamplesFed * 1000000 / 16000).round(),
                );
      final contiguousOnline =
          onlineStream != null &&
          expectedOnlineStart != null &&
          (audioStart - expectedOnlineStart).abs() <=
              const Duration(milliseconds: 50);
      final hasEnergy = _hasAudioEnergy(samples);
      if (!contiguousOnline) {
        resetOnlineStream();
      }
      if (hasEnergy || onlineStream != null) {
        var stream = onlineStream;
        if (stream == null) {
          stream = onlineStream = streaming.createStream();
          onlineOrigin = audioStart;
          onlineLastEmitted = windowStart;
          onlineSamplesFed = 0;
        }
        for (var offset = 0; offset < samples.length; offset += 3200) {
          stream.acceptWaveform(
            samples: Float32List.sublistView(
              samples,
              offset,
              (offset + 3200).clamp(0, samples.length),
            ),
            sampleRate: 16000,
          );
          while (streaming.isReady(stream)) {
            streaming.decode(stream);
          }
        }
        onlineSamplesFed += samples.length;
        if (flush) {
          stream.acceptWaveform(samples: Float32List(8000), sampleRate: 16000);
          stream.inputFinished();
          while (streaming.isReady(stream)) {
            streaming.decode(stream);
          }
        }
        final result = streaming.getResult(stream);
        final emitStart = contiguousOnline
            ? (onlineLastEmitted ?? windowStart)
            : windowStart;
        cues.addAll(
          captionCuesFromTokens(
            tokens: result.tokens,
            timestamps: result.timestamps,
            audioStart: onlineOrigin!,
            windowStart: emitStart,
            windowEnd: windowEnd,
            language: source,
          ),
        );
        Duration? latestTokenTime;
        for (
          var i = 0;
          i < result.tokens.length && i < result.timestamps.length;
          i++
        ) {
          final ts = result.timestamps[i];
          if (!ts.isFinite || ts < 0 || result.tokens[i].startsWith('<')) {
            continue;
          }
          final time =
              onlineOrigin! + Duration(microseconds: (ts * 1000000).round());
          if (time >= emitStart &&
              time < windowEnd &&
              (latestTokenTime == null || time > latestTokenTime)) {
            latestTokenTime = time;
          }
        }
        if (latestTokenTime != null) {
          onlineLastEmitted = latestTokenTime + const Duration(microseconds: 1);
        }
        // Bound stream token memory on long continuous playback.
        if (flush || onlineSamplesFed >= 48 * 16000) {
          resetOnlineStream();
        }
      }
    } else {
      final detector = vad!;
      final recognizer = offline!;
      final expectedVadStart = vadOrigin == null
          ? null
          : vadOrigin! +
                Duration(
                  microseconds: (vadSamplesFed * 1000000 / 16000).round(),
                );
      final contiguousVad =
          expectedVadStart != null &&
          (audioStart - expectedVadStart).abs() <=
              const Duration(milliseconds: 50);
      if (!contiguousVad) {
        resetVad(audioStart);
      }
      final chunk = Float32List(512);
      final combinedLength = vadCarry.length + samples.length;
      var pos = 0;
      while (pos + 512 <= combinedLength) {
        if (pos < vadCarry.length) {
          final fromCarry = math.min(512, vadCarry.length - pos);
          chunk.setRange(0, fromCarry, vadCarry, pos);
          final fromSamples = 512 - fromCarry;
          if (fromSamples > 0) {
            chunk.setRange(fromCarry, 512, samples, 0);
          }
        } else {
          final sampleOffset = pos - vadCarry.length;
          chunk.setRange(0, 512, samples, sampleOffset);
        }
        detector.acceptWaveform(chunk);
        pos += 512;
      }
      final rem = combinedLength - pos;
      if (rem > 0) {
        final nextCarry = Float32List(rem);
        if (pos < vadCarry.length) {
          final fromCarry = vadCarry.length - pos;
          nextCarry.setRange(0, fromCarry, vadCarry, pos);
          nextCarry.setRange(fromCarry, rem, samples, 0);
        } else {
          nextCarry.setRange(0, rem, samples, pos - vadCarry.length);
        }
        vadCarry = nextCarry;
      } else {
        vadCarry = Float32List(0);
      }
      vadSamplesFed += samples.length;
      if (flush) {
        if (vadCarry.isNotEmpty) {
          chunk
            ..setRange(0, vadCarry.length, vadCarry, 0)
            ..fillRange(vadCarry.length, 512, 0);
          detector.acceptWaveform(chunk);
          vadCarry = Float32List(0);
        }
        detector.flush();
      }
      final clipToWindow = flush && audioStart != windowStart;
      while (!detector.isEmpty()) {
        final speech = detector.front();
        detector.pop();
        final start =
            vadOrigin! +
            Duration(microseconds: (speech.start * 1000000 / 16000).round());
        // shortcut: plain Whisper exports lack attention outputs; VAD phrase
        // timing works until attention-enabled exports are adopted.
        final end =
            start +
            Duration(
              microseconds: (speech.samples.length * 1000000 / 16000).round(),
            );
        final cueStart = clipToWindow && start < windowStart
            ? windowStart
            : start;
        final cueEnd = clipToWindow && end > windowEnd ? windowEnd : end;
        // Skip out-of-window segments BEFORE running ASR inference.
        if (cueStart >= cueEnd) continue;
        final stream = recognizer.createStream();
        try {
          if (model.engine == 'whisper') {
            stream.setOption(key: 'max_tokens_per_second', value: '20');
          }
          stream.acceptWaveform(samples: speech.samples, sampleRate: 16000);
          recognizer.decode(stream);
          final result = recognizer.getResult(stream);
          final language = captionResultLanguage(result.lang, source);
          final text = result.text.trim();
          if (text.isNotEmpty) {
            cues.add(CaptionCue(cueStart, cueEnd, text, language: language));
          }
        } finally {
          stream.free();
        }
      }
      if (flush) {
        resetVad(null);
      }
    }
    return cues;
  }
}

/// Fast RMS/peak gate to skip decoding digital silence on streaming models.
bool _hasAudioEnergy(Float32List samples) {
  if (samples.isEmpty) return false;
  var sumSq = 0.0;
  var peak = 0.0;
  for (var i = 0; i < samples.length; i++) {
    final v = samples[i].abs();
    if (v > peak) peak = v;
    sumSq += v * v;
  }
  final rms = math.sqrt(sumSq / samples.length);
  return rms >= 0.0025 || peak >= 0.015;
}
