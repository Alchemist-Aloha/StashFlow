import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:marian_native/marian_native.dart';
import 'package:path/path.dart' as p;
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'caption_cue.dart';
import 'caption_options.dart';
import 'local_caption_model.dart';

/// Marian models kept loaded at once, so auto-detected speech alternating
/// between two languages does not reload a model for every window.
const _maxTranslators = 2;

/// Isolate-confined ASR plus up to [_maxTranslators] lazily loaded Marian
/// models. Requests are serialized by CaptionSession; close queues behind
/// inference.
class CaptionWorker {
  CaptionWorker._(this._isolate, this._commands, this.speechProvider);
  final Isolate _isolate;
  final SendPort _commands;

  /// The sherpa-onnx provider the speech recognizer actually initialized with:
  /// `cpu` when acceleration is off, unsupported, or failed to initialize.
  final String speechProvider;

  static Future<CaptionWorker> start(
    LocalCaptionModel model,
    String directory, {
    LocalCaptionModel? translation,
    String? translationDirectory,
    List<(LocalCaptionModel, String)> translations = const [],
    CaptionOptions options = const CaptionOptions(),
    bool translate = false,
  }) async {
    if (!options.isValid) throw ArgumentError('Invalid caption options');
    final ready = ReceivePort();
    final isolate = await Isolate.spawn(_worker, (
      ready.sendPort,
      model,
      directory,
      [
        ...translations,
        if (translation != null) (translation, translationDirectory!),
      ],
      options,
      translate || translation != null,
    ));
    try {
      final result = await ready.first.timeout(const Duration(seconds: 90));
      if (result is! (SendPort, String)) {
        throw StateError('Caption engine initialization failed');
      }
      return CaptionWorker._(isolate, result.$1, result.$2);
    } on Object {
      isolate.kill();
      rethrow;
    } finally {
      ready.close();
    }
  }

  Future<List<CaptionCue>> process(
    Float32List samples,
    Duration audioStart,
    Duration windowStart,
    Duration windowEnd, {
    bool flush = true,
  }) async {
    final response = await _request((
      samples,
      audioStart,
      windowStart,
      windowEnd,
      flush,
    ));
    if (response is CaptionTranslationUnavailable) throw response;
    if (response is! List<CaptionCue>) {
      throw StateError('Caption inference failed');
    }
    return response;
  }

  Future<Object?> _request(Object? input) async {
    final reply = ReceivePort();
    try {
      _commands.send((input, reply.sendPort));
      return await reply.first.timeout(const Duration(seconds: 90));
    } finally {
      reply.close();
    }
  }

  Future<void> close() async {
    try {
      await _request(null);
    } finally {
      _isolate.kill();
    }
  }
}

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

Future<void> _worker(
  (
    SendPort,
    LocalCaptionModel,
    String,
    List<(LocalCaptionModel, String)>,
    CaptionOptions,
    bool,
  )
  args,
) async {
  final (ready, model, directory, translations, options, translate) = args;
  final source = options.sourceLanguage == 'auto' && !model.canDetectLanguage
      ? model.sourceLanguages.first
      : options.sourceLanguage;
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
  var hasMatchedLanguage = false;
  // Map literals keep insertion order, which is recency order here: the first
  // entry is evicted first.
  final translators = <String, MarianTranslator>{};
  final commands = ReceivePort();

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

  MarianTranslator translatorFor(LocalCaptionModel pair, String path) {
    final cached = translators.remove(pair.id);
    if (cached != null) return translators[pair.id] = cached;
    while (translators.length >= _maxTranslators) {
      final oldest = translators.keys.first;
      translators.remove(oldest)!.close();
    }
    return translators[pair.id] = MarianTranslator(
      path,
      threads: options.threads,
    );
  }

  void release() {
    resetOnlineStream();
    online?.free();
    online = null;
    offline?.free();
    offline = null;
    vad?.free();
    vad = null;
    for (final translator in translators.values) {
      translator.close();
    }
    translators.clear();
  }

  try {
    sherpa.initBindings();
    var provider = captionSpeechProvider(
      accelerate: options.accelerate,
      os: Platform.operatingSystem,
      graphFiles: model.files.map((file) => file.name),
    );
    try {
      (online, offline) = _recognizer(
        model,
        directory,
        source,
        options,
        provider,
      );
    } on Object {
      if (provider == 'cpu') rethrow;
      // Accelerator delegates can reject a model or a driver at session
      // creation. Fall back once and report the provider actually in use.
      provider = 'cpu';
      (online, offline) = _recognizer(
        model,
        directory,
        source,
        options,
        provider,
      );
    }
    if (offline != null) {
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
    }
    ready.send((commands.sendPort, provider));
    await for (final message in commands) {
      final (input, reply) = message as (Object?, SendPort);
      if (input == null) {
        release();
        reply.send(true);
        break;
      }
      try {
        final (samples, audioStart, windowStart, windowEnd, flush) =
            input as (Float32List, Duration, Duration, Duration, bool);
        final cues = <CaptionCue>[];
        final streaming = online;
        if (streaming != null) {
          final expectedOnlineStart = onlineOrigin == null
              ? null
              : onlineOrigin! +
                    Duration(
                      microseconds: (onlineSamplesFed * 1000000 / 16000)
                          .round(),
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
              stream.acceptWaveform(
                samples: Float32List(8000),
                sampleRate: 16000,
              );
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
                  onlineOrigin! +
                  Duration(microseconds: (ts * 1000000).round());
              if (time >= emitStart &&
                  time < windowEnd &&
                  (latestTokenTime == null || time > latestTokenTime)) {
                latestTokenTime = time;
              }
            }
            if (latestTokenTime != null) {
              onlineLastEmitted =
                  latestTokenTime + const Duration(microseconds: 1);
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
                Duration(
                  microseconds: (speech.start * 1000000 / 16000).round(),
                );
            // shortcut: plain Whisper exports lack attention outputs; VAD phrase
            // timing works until attention-enabled exports are adopted.
            final end =
                start +
                Duration(
                  microseconds: (speech.samples.length * 1000000 / 16000)
                      .round(),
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
                cues.add(
                  CaptionCue(cueStart, cueEnd, text, language: language),
                );
              }
            } finally {
              stream.free();
            }
          }
          if (flush) {
            resetVad(null);
          }
        }
        if (!translate) {
          reply.send(cues);
          continue;
        }
        // Route every phrase first so a missing pair fails before any model
        // loads, then translate each pair's phrases in one native batch.
        final output = List<CaptionCue?>.filled(cues.length, null);
        final batches = <String, (LocalCaptionModel, String, List<int>)>{};
        final unmatched = <(int, String)>[];
        var windowMatched = false;
        for (var i = 0; i < cues.length; i++) {
          final language = cues[i].language ?? source;
          if (language == options.outputLanguage) {
            output[i] = cues[i];
            windowMatched = true;
            continue;
          }
          final pair = translations
              .where(
                (p) =>
                    p.$1.source == language &&
                    p.$1.supportsOutput(options.outputLanguage),
              )
              .firstOrNull;
          if (pair == null) {
            unmatched.add((i, language));
            continue;
          }
          windowMatched = true;
          batches
              .putIfAbsent(pair.$1.id, () => (pair.$1, pair.$2, []))
              .$3
              .add(i);
        }
        if (windowMatched) hasMatchedLanguage = true;
        for (final (index, language) in unmatched) {
          final cue = cues[index];
          final shortAutoCue =
              source == 'auto' &&
              hasMatchedLanguage &&
              (cue.end - cue.start) < const Duration(milliseconds: 1200);
          if (shortAutoCue) {
            // Do not abort an active auto-detected translation session on a
            // brief misdetected filler/noise phrase; pass it through as-is.
            output[index] = cue;
            continue;
          }
          throw CaptionTranslationUnavailable(language, options.outputLanguage);
        }
        for (final (pair, path, indices) in batches.values) {
          final texts = translatorFor(pair, path).translateAll([
            for (final i in indices)
              captionNormalizeForTranslation(cues[i].text),
          ], languageToken: pair.languageToken(options.outputLanguage));
          for (var j = 0; j < indices.length; j++) {
            final cue = cues[indices[j]];
            output[indices[j]] = CaptionCue(
              cue.start,
              cue.end,
              options.bilingual ? '${cue.text}\n${texts[j]}' : texts[j],
              language: cue.language ?? source,
            );
          }
        }
        reply.send([for (final cue in output) cue!]);
      } on CaptionTranslationUnavailable catch (error) {
        reply.send(error);
      } on Object {
        reply.send('Caption inference failed');
      }
    }
  } on Object {
    ready.send('Caption engine initialization failed');
  } finally {
    release();
    commands.close();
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
