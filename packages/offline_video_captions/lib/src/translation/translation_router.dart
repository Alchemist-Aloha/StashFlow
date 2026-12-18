import '../caption_options.dart';
import '../models/local_caption_model.dart';
import '../session/caption_cue.dart';
import 'caption_translator.dart';

/// Per-worker routing, batch ownership and least-recently-used model cache.
final class TranslationRouter {
  TranslationRouter(
    this._open,
    this._options,
    List<(LocalCaptionModel, String)> pairs,
  ) {
    for (final pair in pairs) {
      final model = pair.$1;
      if (model.supportsOutput(_options.outputLanguage)) {
        // Caller order determines the preferred snapshot for each source.
        _pairs.putIfAbsent(model.source, () => pair);
      }
    }
  }

  final CaptionTranslatorFactory _open;
  final CaptionOptions _options;
  final _pairs = <String, (LocalCaptionModel, String)>{};
  final _loaded = <String, CaptionTranslator>{};
  bool _matchedLanguage = false;

  CaptionTranslator _translator(LocalCaptionModel model, String directory) {
    final cached = _loaded.remove(model.id);
    if (cached != null) return _loaded[model.id] = cached;
    if (_loaded.length == 2) _loaded.remove(_loaded.keys.first)!.close();
    return _loaded[model.id] = _open(model, directory, _options);
  }

  List<CaptionCue> translate(List<CaptionCue> cues) {
    if (cues.isEmpty) return cues;
    final source = _options.sourceLanguage;
    final target = _options.outputLanguage;
    final batches = <String, List<int>>{};
    final unmatched = <int>[];
    for (var i = 0; i < cues.length; i++) {
      final language = source == 'auto' ? cues[i].language ?? source : source;
      if (language != target) {
        if (!_pairs.containsKey(language)) {
          unmatched.add(i);
          continue;
        }
        (batches[language] ??= []).add(i);
      }
      _matchedLanguage = true;
    }
    // Route the whole window before loading any models. Brief auto-detection
    // noise is tolerated only after a known language has actually matched.
    for (final i in unmatched) {
      final cue = cues[i];
      if (source == 'auto' &&
          _matchedLanguage &&
          cue.end - cue.start < const Duration(milliseconds: 1200)) {
        continue;
      }
      throw CaptionTranslationUnavailable(
        source == 'auto' ? cue.language ?? source : source,
        target,
      );
    }
    if (batches.isEmpty) return cues;
    final output = List<CaptionCue>.of(cues, growable: false);
    for (final MapEntry(key: language, value: indices) in batches.entries) {
      final (pair, directory) = _pairs[language]!;
      final texts = _translator(pair, directory).translateAll([
        for (final i in indices) captionNormalizeForTranslation(cues[i].text),
      ], languageToken: pair.languageToken(target));
      if (texts.length != indices.length) {
        throw StateError('Translation batch size mismatch');
      }
      for (var j = 0; j < indices.length; j++) {
        final cue = cues[indices[j]];
        output[indices[j]] = CaptionCue(
          cue.start,
          cue.end,
          _options.bilingual ? '${cue.text}\n${texts[j]}' : texts[j],
          language: language,
        );
      }
    }
    return output;
  }

  void close() {
    for (final translator in _loaded.values) {
      translator.close();
    }
    _loaded.clear();
  }
}
