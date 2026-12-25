import 'package:marian_native/marian_native.dart';
import 'package:offline_video_captions/offline_video_captions.dart';

export 'sherpa_recognizer.dart' show createSherpaRecognizer;

/// Load only the language pair requested by the caption worker, on its isolate.
CaptionTranslator createMarianTranslator(
  LocalCaptionModel model,
  String directory,
  CaptionOptions options,
) => _MarianTranslator(MarianTranslator(directory, threads: options.threads));

final class _MarianTranslator implements CaptionTranslator {
  _MarianTranslator(this._translator);

  final MarianTranslator _translator;

  @override
  List<String> translateAll(
    List<String> texts, {
    required String languageToken,
  }) => _translator.translateAll(texts, languageToken: languageToken);

  @override
  void close() => _translator.close();
}
