import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/l10n_extensions.dart';
import '../providers/local_caption_settings.dart';

/// Picks where transcription or [translation] runs. Skipped transcription
/// reads an existing subtitle; [allowOff] hides skipping when the other stage
/// is skipped or no subtitle exists.
class CaptionEngineField extends StatelessWidget {
  const CaptionEngineField({
    required this.translation,
    required this.value,
    required this.onChanged,
    this.allowOff = true,
    super.key,
  });
  final bool translation;
  final CaptionEngine value;
  final bool allowOff;
  final ValueChanged<CaptionEngine> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String label(CaptionEngine engine) => switch (engine) {
      CaptionEngine.local => l10n.local_captions_engine_local,
      CaptionEngine.api => l10n.local_captions_engine_api,
      CaptionEngine.off =>
        translation
            ? l10n.local_captions_engine_off
            : l10n.local_captions_engine_subtitles,
    };
    return DropdownButtonFormField<CaptionEngine>(
      // initialValue applies once; a new key follows outside changes.
      key: ValueKey('${translation ? 'translation' : 'speech'}-$value'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: translation
            ? l10n.local_captions_translate_with
            : l10n.local_captions_transcribe_with,
        helperText: switch (value) {
          CaptionEngine.api =>
            translation
                ? l10n.local_captions_remote_translate_help
                : l10n.local_captions_remote_speech_help,
          CaptionEngine.off when !translation =>
            l10n.local_captions_subtitles_help,
          _ => null,
        },
        helperMaxLines: 3,
      ),
      items: [
        for (final engine in CaptionEngine.values)
          if (engine != CaptionEngine.off || allowOff || value == engine)
            DropdownMenuItem(
              value: engine,
              child: Text(
                label(engine),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
      ],
      onChanged: (engine) {
        if (engine != null) onChanged(engine);
      },
    );
  }
}

/// A group heading inside caption settings.
class CaptionGroupHeader extends StatelessWidget {
  const CaptionGroupHeader(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}
