import '../caption_options.dart';
import '../models/local_caption_model.dart';

/// Opens a language pair on the worker isolate when first needed.
typedef CaptionTranslatorFactory = CaptionTranslator Function(
  LocalCaptionModel model,
  String directory,
  CaptionOptions options,
);

/// Synchronous backend for one source/target pair, owned by the worker.
abstract interface class CaptionTranslator {
  /// Return exactly one translated string per input, in order. [languageToken]
  /// is the target prefix from the model manifest or an empty string.
  List<String> translateAll(
    List<String> texts, {
    required String languageToken,
  });

  /// Release this pair's resources on eviction or worker shutdown.
  void close();
}
