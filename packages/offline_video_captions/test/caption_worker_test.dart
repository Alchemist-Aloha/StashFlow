import 'dart:isolate';
import 'dart:typed_data';

import 'package:offline_video_captions/offline_video_captions.dart';
import 'package:test/test.dart';

const _end = Duration(seconds: 4);
final _speech = LocalCaptionModel.find('whisper-ja')!;
final _english = LocalCaptionModel.find('marian-en-zh')!;

class _Recognizer implements CaptionRecognizer {
  _Recognizer(this.windows, this.speechProvider, this.events);
  final Iterator<List<CaptionCue>> windows;
  final SendPort events;
  @override
  final String speechProvider;

  @override
  List<CaptionCue> recognize(
    Float32List samples,
    Duration audioStart,
    Duration windowStart,
    Duration windowEnd, {
    required bool flush,
  }) {
    if (!windows.moveNext()) throw StateError('private media URL');
    return windows.current;
  }

  @override
  void close() => events.send('speech closed');
}

class _Translator implements CaptionTranslator {
  _Translator(this.directory, this.events) {
    events.send('open $directory');
  }
  final String directory;
  final SendPort events;

  @override
  List<String> translateAll(
    List<String> texts, {
    required String languageToken,
  }) {
    events.send((directory, texts, languageToken));
    return [for (final text in texts) '$directory: $text'];
  }

  @override
  void close() => events.send('close $directory');
}

// Capture only sendable data. Creating an engine outside the isolate would make
// the native equivalent of these factories unsafe.
class _Backends {
  _Backends(this.windows, this.events);
  final List<List<CaptionCue>> windows;
  final SendPort events;

  CaptionRecognizer recognize(
    LocalCaptionModel model,
    String path,
    CaptionOptions options,
  ) => _Recognizer(windows.iterator, 'cpu', events);

  CaptionTranslator translate(
    LocalCaptionModel model,
    String path,
    CaptionOptions options,
  ) => _Translator(path, events);
}

Future<List<CaptionCue>> _process(CaptionWorker worker) =>
    worker.process(Float32List(0), Duration.zero, Duration.zero, _end);

void main() {
  late ReceivePort events;
  late Future<List<dynamic>> log;
  setUp(() {
    events = ReceivePort();
    log = events.toList();
  });
  tearDown(() => events.close());

  test('transcription alone drains accepted windows before closing', () async {
    const cue = CaptionCue(Duration.zero, _end, 'Hello');
    final backends = _Backends(const [
      [cue],
    ], events.sendPort);
    final worker = await CaptionWorker.start(
      _speech,
      'speech',
      recognizer: backends.recognize,
    );
    final pending = _process(worker);
    final closing = worker.close();
    await expectLater(_process(worker), throwsStateError);
    expect((await pending).single.text, 'Hello');
    await closing;
    await worker.close();
    events.close();
    expect(await log, ['speech closed']);
  });

  test('translation-only workers translate external cues', () async {
    final backends = _Backends(const [], events.sendPort);
    final worker = await CaptionWorker.startTranslator(
      translator: backends.translate,
      translations: [(_english, 'en-zh')],
      options: const CaptionOptions(sourceLanguage: 'en', outputLanguage: 'zh'),
    );
    expect(worker.speechProvider, isEmpty);
    expect(await worker.translate(const []), isEmpty);
    final cues = await worker.translate(const [
      CaptionCue(Duration.zero, _end, 'Hello'),
    ]);
    expect((cues.single.text, cues.single.language), ('en-zh: Hello', 'en'));
    // Without a recognizer, audio is rejected without leaking details.
    await expectLater(_process(worker), throwsStateError);
    await worker.close();
    events.close();
    expect((await log).whereType<String>(), ['open en-zh', 'close en-zh']);
  });

  test(
    'translation batches by pair without reordering or retiming bilingual cues',
    () async {
      const second = Duration(seconds: 1);
      const third = Duration(seconds: 2);
      final backends = _Backends(const [
        [
          CaptionCue(Duration.zero, second, 'HELLO', language: 'en'),
          CaptionCue(second, third, '你好', language: 'zh'),
          CaptionCue(third, _end, 'GOOD DAY', language: 'en'),
        ],
        [CaptionCue(Duration.zero, second, 'ah', language: 'fr')],
      ], events.sendPort);
      final worker = await CaptionWorker.start(
        _speech,
        'speech',
        recognizer: backends.recognize,
        translator: backends.translate,
        translations: [(_english, 'preferred'), (_english, 'alternate')],
        options: const CaptionOptions(outputLanguage: 'zh', bilingual: true),
      );
      addTearDown(worker.close);
      final cues = await _process(worker);
      expect(cues.map((cue) => cue.text), [
        'HELLO\npreferred: Hello',
        '你好',
        'GOOD DAY\npreferred: Good day',
      ]);
      expect(
        (cues.last.start, cues.last.end, cues.last.language),
        (third, _end, 'en'),
      );
      expect((await _process(worker)).single.text, 'ah');
      await worker.close();
      events.close();
      final history = await log;
      expect(history.whereType<String>(), [
        'open preferred',
        'speech closed',
        'close preferred',
      ]);
      final batch = history[1] as (String, List<String>, String);
      expect(batch.$2, ['Hello', 'Good day']);
      expect(batch.$3, '>>cmn_Hans<<');
    },
  );

  test(
    'an unavailable language rejects the whole window before loading any pair',
    () async {
      final backends = _Backends(const [
        [
          CaptionCue(Duration.zero, _end, 'Hello', language: 'en'),
          CaptionCue(Duration.zero, _end, 'Bonjour', language: 'fr'),
        ],
      ], events.sendPort);
      final worker = await CaptionWorker.start(
        _speech,
        'speech',
        recognizer: backends.recognize,
        translator: backends.translate,
        translations: [(_english, 'en-zh')],
        options: const CaptionOptions(outputLanguage: 'zh'),
      );
      addTearDown(worker.close);
      await expectLater(
        _process(worker),
        throwsA(
          isA<CaptionTranslationUnavailable>()
              .having((error) => error.source, 'source', 'fr')
              .having((error) => error.target, 'target', 'zh'),
        ),
      );
      await worker.close();
      events.close();
      expect(await log, ['speech closed']);
    },
  );

  test('fixed language overrides recognizer metadata and inference failures omit private details', () async {
    final backends = _Backends(const [
      [CaptionCue(Duration.zero, _end, 'Hello', language: 'fr')],
    ], events.sendPort);
    final worker = await CaptionWorker.start(
      _speech,
      'speech',
      recognizer: backends.recognize,
      translator: backends.translate,
      translations: [(_english, 'en-zh')],
      options: const CaptionOptions(sourceLanguage: 'en', outputLanguage: 'zh'),
    );
    addTearDown(worker.close);
    final cue = (await _process(worker)).single;
    expect((cue.text, cue.language), ('en-zh: Hello', 'en'));
    await expectLater(
      _process(worker),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          isNot(contains('private')),
        ),
      ),
    );
  });
}
