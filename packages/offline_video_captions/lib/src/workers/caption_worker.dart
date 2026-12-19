import 'dart:isolate';
import 'dart:typed_data';

import '../caption_options.dart';
import '../models/local_caption_model.dart';
import '../recognition/caption_recognizer.dart';
import '../session/caption_cue.dart';
import '../translation/caption_translator.dart';
import '../translation/translation_router.dart';

/// Serializes speech recognition and optional translation on a dedicated isolate.
final class CaptionWorker {
  CaptionWorker._(this._isolate, this._commands, this.speechProvider);

  final Isolate _isolate;
  final SendPort _commands;
  Future<void>? _closing;

  /// Execution provider reported by the initialized recognizer.
  final String speechProvider;

  /// Start a worker for one speech model and its local [directory].
  ///
  /// Pass isolate-sendable factories (prefer top-level functions). They must
  /// open their own resources, never capture native handles or a player. Omit
  /// [translator] for transcription only. Otherwise, pairs in [translations]
  /// are tried in order of preference and opened lazily, at most two at once.
  static Future<CaptionWorker> start(
    LocalCaptionModel model,
    String directory, {
    required CaptionRecognizerFactory recognizer,
    CaptionTranslatorFactory? translator,
    List<(LocalCaptionModel, String)> translations = const [],
    CaptionOptions options = const CaptionOptions(),
  }) =>
      _spawn((model, directory, recognizer), translator, translations, options);

  /// Start a worker that only translates cues recognized elsewhere, for
  /// example by a remote speech service. Use [translate]; [process] throws.
  /// With an `auto` source, each cue's language selects its pair.
  static Future<CaptionWorker> startTranslator({
    required CaptionTranslatorFactory translator,
    required List<(LocalCaptionModel, String)> translations,
    CaptionOptions options = const CaptionOptions(),
  }) => _spawn(null, translator, translations, options);

  static Future<CaptionWorker> _spawn(
    (LocalCaptionModel, String, CaptionRecognizerFactory)? speech,
    CaptionTranslatorFactory? translator,
    List<(LocalCaptionModel, String)> translations,
    CaptionOptions options,
  ) async {
    if (!options.isValid) throw ArgumentError('Invalid caption options');
    if (translator == null && translations.isNotEmpty) {
      throw ArgumentError('Translation models require a translator factory');
    }
    final ready = ReceivePort();
    Isolate? isolate;
    try {
      isolate = await Isolate.spawn(_worker, (
        ready.sendPort,
        speech,
        translator,
        translations,
        options,
      ));
      final result = await ready.first.timeout(_timeout);
      if (result is! (SendPort, String)) {
        throw StateError('Caption engine initialization failed');
      }
      return CaptionWorker._(isolate, result.$1, result.$2);
    } on Object {
      isolate?.kill();
      rethrow;
    } finally {
      ready.close();
    }
  }

  /// Process 16 kHz mono PCM. Set [flush] to false for contiguous windows
  /// except the last. Throws [CaptionTranslationUnavailable] for missing pairs.
  Future<List<CaptionCue>> process(
    Float32List samples,
    Duration audioStart,
    Duration windowStart,
    Duration windowEnd, {
    bool flush = true,
  }) async {
    if (_closing != null) throw StateError('Caption worker closed');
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

  /// Translate [cues] with this worker's pairs; cues already in the output
  /// language pass through. Throws [CaptionTranslationUnavailable] for
  /// missing pairs and returns [cues] unchanged without a translator.
  Future<List<CaptionCue>> translate(List<CaptionCue> cues) async {
    if (_closing != null) throw StateError('Caption worker closed');
    if (cues.isEmpty) return cues;
    final response = await _request(cues);
    if (response is CaptionTranslationUnavailable) throw response;
    if (response is! List<CaptionCue>) {
      throw StateError('Caption translation failed');
    }
    return response;
  }

  Future<Object?> _request(Object? input) async {
    final reply = ReceivePort();
    try {
      _commands.send((input, reply.sendPort));
      return await reply.first.timeout(_timeout);
    } finally {
      reply.close();
    }
  }

  /// Stop accepting work, drain queued windows, then release both backends.
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    try {
      if (await _request(null) != true) {
        throw StateError('Caption cleanup failed');
      }
    } finally {
      _isolate.kill();
    }
  }
}

const _timeout = Duration(seconds: 90);

Future<void> _worker(
  (
    SendPort,
    (LocalCaptionModel, String, CaptionRecognizerFactory)?,
    CaptionTranslatorFactory?,
    List<(LocalCaptionModel, String)>,
    CaptionOptions,
  )
  args,
) async {
  final (ready, speech, translate, translations, options) = args;
  final commands = ReceivePort();
  CaptionRecognizer? recognizer;
  TranslationRouter? router;
  SendPort? closed;
  try {
    var effective = options;
    if (speech != null) {
      final (model, directory, recognize) = speech;
      if (options.sourceLanguage == 'auto' && !model.canDetectLanguage) {
        effective = options.copyWith(
          sourceLanguage: model.sourceLanguages.first,
        );
      }
      recognizer = recognize(model, directory, effective);
    }
    if (translate != null) {
      router = TranslationRouter(translate, effective, translations);
    }
    ready.send((commands.sendPort, recognizer?.speechProvider ?? ''));
    await for (final message in commands) {
      final (input, reply) = message as (Object?, SendPort);
      if (input == null) {
        closed = reply;
        break;
      }
      try {
        if (input is List<CaptionCue>) {
          reply.send(router?.translate(input) ?? input);
          continue;
        }
        final (samples, audioStart, windowStart, windowEnd, flush) =
            input as (Float32List, Duration, Duration, Duration, bool);
        final cues = recognizer!.recognize(
          samples,
          audioStart,
          windowStart,
          windowEnd,
          flush: flush,
        );
        reply.send(router?.translate(cues) ?? cues);
      } on CaptionTranslationUnavailable catch (error) {
        reply.send(error);
      } on Object {
        // Backends may include local paths, transcript text or URLs in errors.
        reply.send(null);
      }
    }
  } on Object {
    ready.send(null);
  } finally {
    commands.close();
    try {
      try {
        recognizer?.close();
      } finally {
        router?.close();
      }
      closed?.send(true);
    } on Object {
      closed?.send(false);
    }
  }
}
