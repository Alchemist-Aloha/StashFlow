# offline_video_captions

Generate timed subtitles for an existing player without uploading audio or text.
The package schedules work against the media clock, groups speech tokens into
cues, routes translations and manages local model snapshots. You supply the
player, PCM decoder, inference backends and subtitle rendering. No model weights
or native inference libraries are bundled.

## Start with timed cues

Requires Dart 3.14 or later. From the package directory:

```sh
dart pub get
dart run example/main.dart
dart test
```

The [example](example/main.dart) replays timestamped tokens against a clock. It
does not require a network connection, Flutter, a microphone or model downloads.
Use the public library only:

```dart
import 'package:offline_video_captions/offline_video_captions.dart';
```

## Connect a player

`CaptionSession` calls `process(start, end)` for the current window and up to two
windows ahead, one at a time. Pass media positions, not elapsed wall time. The
session retains up to 32 windows in memory, cancels outstanding decoding when
seeking and discards stale results. `onFrame` receives text or a status such as
`preparing` or `translationUnavailable`. A blank ready frame clears subtitles.

This example uses a single installed speech model. The host supplies `decode`
and a top-level `CaptionRecognizerFactory`; `untilStopped` completes when the
player closes, changes source or switches audio tracks.

```dart
import 'dart:typed_data';
import 'package:offline_video_captions/offline_video_captions.dart';

Future<void> transcribe({
  required LocalCaptionModel model,
  required String directory,
  required CaptionRecognizerFactory recognizer,
  required Duration Function() position,
  required Duration Function() duration,
  required Future<Float32List> Function(Duration, Duration) decode,
  required void Function() cancelDecode,
  required void Function(CaptionFrame) render,
  required Future<void> untilStopped,
}) async {
  final worker = await CaptionWorker.start(model, directory, recognizer: recognizer);
  final session = CaptionSession(
    position: position,
    duration: duration,
    cancelDecode: cancelDecode,
    onFrame: render,
    process: (start, end) async {
      final samples = await decode(start, end);
      final total = duration();
      return worker.process(samples, start, start, end,
          flush: total > Duration.zero && end >= total);
    },
  );
  try {
    session.start();
    await untilStopped;
  } finally {
    await session.close();
    await worker.close();
  }
}
```

To translate cues recognized elsewhere, such as by a speech API, start a
translation-only worker with `CaptionWorker.startTranslator(translator: …,
translations: …, options: …)` and call `worker.translate(cues)`. Give a fixed
`sourceLanguage` unless every cue carries its language.

Supply 16 kHz mono `Float32List` PCM. The first duration passed to `process`
is the timestamp of sample zero; the next two define the half-open display
window. Keep stream state across contiguous windows and flush at end of media.
`cancelDecode` must interrupt the pending read so `session.close()` can drain it.

## Recognition and translation

Implement `CaptionRecognizer` for speech and, independently, `CaptionTranslator`
for translation. The worker opens, calls and closes both on one isolate. Pass
sendable factories, not open FFI handles, a player or a widget context. Each
recognizer returns cues in media time, with a source language for auto-detection.
`captionCuesFromTokens` accepts timestamped subwords in seconds.

Omitting `translator` keeps the worker transcription-only. To translate, pass
`translator`, `translations: [(model, directory)]` in preference order, and
`CaptionOptions(outputLanguage: 'zh', bilingual: true)` for bilingual Chinese
output. `CaptionOptions.translate` stores the host's saved preference; providing
the factory activates translation. Same-language phrases pass through. Other
phrases are grouped by pair and translated in input order using the model's
language token. At most two translators remain loaded. A missing pair raises
`CaptionTranslationUnavailable`, except for brief auto-detected filler after a
language match. Close the worker before removing models.

## Models and network access

Use a dedicated, unauthenticated [Dio](https://pub.dev/packages/dio) client for
`CaptionModelCatalog` and `CaptionModelStore`. Never share playback headers or
cookies. `list(false)` discovers supported speech exports on the public Hugging
Face Hub; `list(true)` discovers Marian translation pairs. `resolve` pins a
revision and inspects model metadata. This is not a general model loader.
Supported layouts include sherpa-onnx Whisper, SenseVoice, Paraformer and
transducers, and CTranslate2 OPUS-MT models with SentencePiece tokenizers.

`install` accepts a Dio `CancelToken` and progress callback. It verifies each
file's size and SHA-256 before installing the snapshot. Some speech models also
download Silero VAD from the sherpa-onnx GitHub releases. `readInstalled` works
offline. Use `LocalCaptionModel.fromJson` for imported manifests and store models
in an application-owned directory. Only use models from trusted publishers;
checksums verify the download, not the publisher. Check each model's license
and retain its notices. The host owns client shutdown and storage cleanup.

## Platform and native dependencies

The Dart VM worker and filesystem store target Android, iOS, Linux, macOS and
Windows. Web does not support the worker or filesystem model installation.
Actual inference support depends on the selected backend and device. The core
package has no Flutter SDK dependency. **StashFlow's native integration does**:

- [sherpa_onnx](https://pub.dev/packages/sherpa_onnx) requires Flutter and its
  platform libraries. The host initializes bindings on the worker isolate. The
  app uses CPU on desktop, and tries Core ML on iOS or NNAPI on Android for
  non-int8 graphs before falling back to CPU. Silero VAD runs on CPU.
- [marian_native](https://pub.dev/packages/marian_native) is optional. Its Dart
  code-asset hook builds CTranslate2 and SentencePiece with CMake 3.22+, Git and
  a C++17 toolchain (NDK for Android). The first build needs network access to
  fetch pinned sources. Transcription-only hosts do not need these binaries.

See the [native adapters](https://github.com/Alchemist-Aloha/StashFlow/tree/dev/lib/features/playback/data/local_captions)
for a Flutter integration. Package tests exercise scheduling, verification and
injected engines without downloading weights; they do not validate hardware,
native packaging or real-time performance.

## License

[GNU GPL v3](LICENSE), matching StashFlow. Native dependencies and model weights
retain their own licenses and distribution requirements.
