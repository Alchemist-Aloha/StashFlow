import 'dart:typed_data';

import '../caption_options.dart';
import '../models/local_caption_model.dart';
import '../session/caption_cue.dart';

/// Opens one speech model on the worker isolate. For models without automatic
/// language detection, the worker resolves `auto` to the model's first language.
typedef CaptionRecognizerFactory = CaptionRecognizer Function(
  LocalCaptionModel model,
  String directory,
  CaptionOptions options,
);

/// Synchronous speech backend, created, used and closed on one worker isolate.
abstract interface class CaptionRecognizer {
  /// Execution provider actually used after any accelerator fallback.
  String get speechProvider;

  /// Decode mono 16 kHz PCM, returning cues in the original media timeline.
  ///
  /// [audioStart] timestamps the first sample. Use the half-open window
  /// [windowStart] to [windowEnd] for overlapping reads. Preserve any streaming
  /// state only across contiguous inputs; [flush] ends the current segment.
  List<CaptionCue> recognize(
    Float32List samples,
    Duration audioStart,
    Duration windowStart,
    Duration windowEnd, {
    required bool flush,
  });

  /// Release streams and model resources after the last request.
  void close();
}
