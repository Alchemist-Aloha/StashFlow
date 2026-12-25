import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/l10n_extensions.dart';
import '../../../../core/presentation/theme/app_theme.dart';

import 'package:offline_video_captions/offline_video_captions.dart';

import '../../../../core/data/preferences/secure_storage_provider.dart';
import '../../../playback/data/local_captions/openai_caption_client.dart';
import '../../../playback/presentation/providers/local_caption_settings.dart';
import '../../../playback/presentation/providers/local_captions_provider.dart';
import '../../../playback/presentation/widgets/caption_engine_field.dart';
import '../../../playback/presentation/widgets/local_caption_labels.dart';
import '../../../playback/presentation/widgets/openai_caption_fields.dart';
import 'caption_model_picker.dart';
import 'settings_page_shell.dart';

/// Generated captions, grouped by stage: where transcription and translation
/// run, then that engine's models or server. Engine choices and model
/// selections save at once; server fields save with their button.
class LocalCaptionSettingsSection extends ConsumerStatefulWidget {
  const LocalCaptionSettingsSection({super.key});
  @override
  ConsumerState<LocalCaptionSettingsSection> createState() =>
      _LocalCaptionSettingsSectionState();
}

class _LocalCaptionSettingsSectionState
    extends ConsumerState<LocalCaptionSettingsSection> {
  late final TextEditingController _url,
      _apiKey,
      _speechModel,
      _chatModel,
      _chatUrl,
      _chatKey;
  String _savedKey = '', _savedChatKey = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final remote = ref.read(localCaptionSettingsProvider).remote;
    _url = TextEditingController(text: remote.baseUrl);
    _apiKey = TextEditingController();
    _speechModel = TextEditingController(text: remote.speechModel);
    _chatModel = TextEditingController(text: remote.translationModel);
    _chatUrl = TextEditingController(text: remote.translationBaseUrl);
    _chatKey = TextEditingController();
    for (final c in [
      _url,
      _apiKey,
      _speechModel,
      _chatModel,
      _chatUrl,
      _chatKey,
    ]) {
      c.addListener(() => setState(() {}));
    }
    final storage = ref.read(secureStorageProvider);
    unawaited(
      storage.read(key: captionRemoteApiKey).then((key) {
        if (mounted && key != null && _apiKey.text.isEmpty) {
          _savedKey = key;
          _apiKey.text = key;
        }
      }, onError: (Object _) {}),
    );
    unawaited(
      storage.read(key: captionRemoteTranslationApiKey).then((key) {
        if (mounted && key != null && _chatKey.text.isEmpty) {
          _savedChatKey = key;
          _chatKey.text = key;
        }
      }, onError: (Object _) {}),
    );
  }

  @override
  void dispose() {
    _url.dispose();
    _apiKey.dispose();
    _speechModel.dispose();
    _chatModel.dispose();
    _chatUrl.dispose();
    _chatKey.dispose();
    super.dispose();
  }

  /// Server fields over the saved engine choices.
  OpenAiCaptionConfig _draft(OpenAiCaptionConfig saved) => saved.copyWith(
    baseUrl: _url.text.trim(),
    speechModel: _speechModel.text.trim(),
    translationModel: _chatModel.text.trim(),
    translationBaseUrl: _chatUrl.text.trim(),
  );

  /// What [LocalCaptionSettingsNotifier.saveRemote] stores for the
  /// translation key.
  String get _chatKeyDraft =>
      _chatUrl.text.trim().isEmpty ? '' : _chatKey.text.trim();

  Future<void> _save(OpenAiCaptionConfig draft) async {
    final key = _apiKey.text.trim();
    final chatKey = _chatKeyDraft;
    setState(() => _saving = true);
    try {
      await ref
          .read(localCaptionSettingsProvider.notifier)
          .saveRemote(draft, key, translationApiKey: chatKey);
      _savedKey = key;
      _savedChatKey = chatKey;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(localCaptionSettingsProvider);
    final notifier = ref.read(localCaptionSettingsProvider.notifier);
    final l10n = context.l10n;
    final space = context.dimensions.spacingMedium;
    if (!localCaptionsSupported) {
      return SettingsSectionCard(
        title: l10n.local_captions_title,
        subtitle: l10n.local_captions_unsupported,
        child: const SizedBox.shrink(),
      );
    }
    final speech = state.speechEngine, translation = state.translationEngine;
    final draft = _draft(state.remote);
    final usesApi = draft.anyEnabled;
    final dirty =
        draft.toJson().toString() != state.remote.toJson().toString() ||
        _apiKey.text.trim() != _savedKey ||
        _chatKeyDraft != _savedChatKey;
    List<Widget> downloaded(bool translations) => [
      for (final model in state.downloaded)
        if (model.isTranslation == translations) _tile(context, model, state),
    ];
    final speechModels = downloaded(false),
        translationModels = downloaded(true);
    return SettingsSectionCard(
      title: l10n.local_captions_title,
      subtitle: l10n.local_captions_help,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.loading) const LinearProgressIndicator(),
          CaptionGroupHeader(l10n.local_captions_transcription),
          SizedBox(height: space),
          CaptionEngineField(
            key: const ValueKey('settings-caption-speech-engine'),
            translation: false,
            value: speech,
            onChanged: (engine) => notifier.setEngines(
              engine,
              engine == CaptionEngine.off && translation == CaptionEngine.off
                  ? CaptionEngine.local
                  : translation,
            ),
          ),
          if (speech == CaptionEngine.local) ...[
            SizedBox(height: space),
            Text(l10n.local_captions_catalog_help),
            SizedBox(height: space),
            const CaptionModelPicker(translation: false),
            if (speechModels.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: true,
                title: Text(l10n.local_captions_speech_models),
                children: speechModels,
              ),
          ],
          if (speech == CaptionEngine.api)
            OpenAiCaptionFields(
              url: _url,
              apiKey: _apiKey,
              speechModel: _speechModel,
            ),
          Divider(height: context.dimensions.spacingLarge * 2),
          CaptionGroupHeader(l10n.local_captions_translation),
          SizedBox(height: space),
          CaptionEngineField(
            key: const ValueKey('settings-caption-translation-engine'),
            translation: true,
            value: translation,
            allowOff: speech != CaptionEngine.off,
            onChanged: (engine) => notifier.setEngines(speech, engine),
          ),
          if (translation == CaptionEngine.local) ...[
            SizedBox(height: space),
            const CaptionModelPicker(translation: true),
            if (translationModels.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: true,
                title: Text(l10n.local_captions_translation_models),
                children: translationModels,
              ),
            if (state.canTranscribe &&
                state.translationModel != null &&
                !state.canTranslate)
              Text(l10n.local_captions_mismatch),
          ],
          if (translation == CaptionEngine.api)
            OpenAiCaptionFields(
              url: _url,
              apiKey: _apiKey,
              translation: OpenAiTranslationControllers(
                url: _chatUrl,
                apiKey: _chatKey,
                model: _chatModel,
              ),
              speechServerAbove: speech == CaptionEngine.api,
            ),
          if (usesApi) ...[
            if (!draft.isValid)
              Padding(
                padding: EdgeInsets.only(top: context.dimensions.spacingSmall),
                child: Text(
                  l10n.local_captions_remote_invalid,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            SizedBox(height: space),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: draft.isValid && dirty && !_saving
                    ? () => _save(draft)
                    : null,
                child: Text(l10n.common_save),
              ),
            ),
          ],
          if (state.error) ...[
            Text(
              l10n.local_captions_model_error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: notifier.refresh,
                child: Text(l10n.common_retry),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    LocalCaptionModel model,
    LocalCaptionSettings state,
  ) {
    final selected =
        (model.isTranslation ? state.translation : state.selected) == model.id;
    final busy = state.downloading != null || state.loading;
    final notifier = ref.read(localCaptionSettingsProvider.notifier);
    return ListTile(
      key: ValueKey('caption-model-${model.id}'),
      contentPadding: EdgeInsets.zero,
      selected: selected,
      leading: Icon(selected ? Icons.check_circle : Icons.circle_outlined),
      title: Text(localCaptionModelLabel(context, model)),
      subtitle: Text(model.repository),
      onTap: busy || selected ? null : () => notifier.select(model.id),
      trailing: PopupMenuButton<String>(
        tooltip: context.l10n.common_settings,
        onSelected: (value) async {
          if (value == 'select') {
            await notifier.select(model.id);
          } else {
            await ref.read(localCaptionsProvider.notifier).stop();
            await notifier.delete(model);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            value: 'select',
            enabled: !busy && !selected,
            child: Text(context.l10n.local_captions_select),
          ),
          PopupMenuItem(
            value: 'delete',
            enabled: !busy,
            child: Text(context.l10n.common_delete),
          ),
        ],
      ),
    );
  }
}
