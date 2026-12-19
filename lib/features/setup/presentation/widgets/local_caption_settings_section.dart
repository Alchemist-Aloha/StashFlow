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
import '../../../playback/presentation/widgets/local_caption_labels.dart';
import '../../../playback/presentation/widgets/openai_caption_fields.dart';
import 'caption_model_picker.dart';
import 'settings_page_shell.dart';

/// Searchable live catalogs plus offline management of installed snapshots.
class LocalCaptionSettingsSection extends ConsumerWidget {
  const LocalCaptionSettingsSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(localCaptionSettingsProvider);
    final notifier = ref.read(localCaptionSettingsProvider.notifier);
    return SettingsSectionCard(
      title: context.l10n.local_captions_title,
      subtitle: localCaptionsSupported
          ? context.l10n.local_captions_help
          : context.l10n.local_captions_unsupported,
      child: !localCaptionsSupported
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.l10n.local_captions_catalog_help),
                SizedBox(height: context.dimensions.spacingLarge),
                if (state.loading) const LinearProgressIndicator(),
                const CaptionModelPicker(translation: false),
                SizedBox(height: context.dimensions.spacingLarge),
                const CaptionModelPicker(translation: true),
                if (state.downloaded.isNotEmpty)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    initiallyExpanded: true,
                    title: Text(context.l10n.local_captions_downloaded),
                    children: [
                      for (final model in state.downloaded)
                        _tile(context, ref, model, state),
                    ],
                  ),
                if (state.model != null &&
                    state.translationModel != null &&
                    !state.canTranslate)
                  Text(context.l10n.local_captions_mismatch),
                if (state.error) ...[
                  Text(
                    context.l10n.local_captions_model_error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: notifier.refresh,
                      child: Text(context.l10n.common_retry),
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _tile(
    BuildContext context,
    WidgetRef ref,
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

/// Edits the saved OpenAI-compatible endpoint used by generated captions.
class OpenAiCaptionSettingsSection extends ConsumerStatefulWidget {
  const OpenAiCaptionSettingsSection({super.key});
  @override
  ConsumerState<OpenAiCaptionSettingsSection> createState() =>
      _OpenAiCaptionSettingsSectionState();
}

class _OpenAiCaptionSettingsSectionState
    extends ConsumerState<OpenAiCaptionSettingsSection> {
  late bool _enabled, _translationEnabled;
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
    _enabled = remote.enabled;
    _translationEnabled = remote.translationEnabled;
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

  OpenAiCaptionConfig get _draft => OpenAiCaptionConfig(
    enabled: _enabled,
    translationEnabled: _translationEnabled,
    baseUrl: _url.text.trim(),
    speechModel: _speechModel.text.trim(),
    translationModel: _chatModel.text.trim(),
    translationBaseUrl: _chatUrl.text.trim(),
  );

  /// What [saveRemote] stores for the translation key.
  String get _chatKeyDraft =>
      _chatUrl.text.trim().isEmpty ? '' : _chatKey.text.trim();

  Future<void> _save() async {
    final draft = _draft;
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
    final saved = ref.watch(localCaptionSettingsProvider).remote;
    final draft = _draft;
    final dirty =
        draft.toJson().toString() != saved.toJson().toString() ||
        _apiKey.text.trim() != _savedKey ||
        _chatKeyDraft != _savedChatKey;
    return SettingsSectionCard(
      title: context.l10n.local_captions_remote,
      subtitle: context.l10n.local_captions_remote_help,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile.adaptive(
            key: const ValueKey('settings-caption-remote'),
            contentPadding: EdgeInsets.zero,
            value: _enabled,
            title: Text(context.l10n.local_captions_remote_speech),
            subtitle: Text(context.l10n.local_captions_remote_speech_help),
            onChanged: (value) => setState(() => _enabled = value),
          ),
          SwitchListTile.adaptive(
            key: const ValueKey('settings-caption-remote-translation'),
            contentPadding: EdgeInsets.zero,
            value: _translationEnabled,
            title: Text(context.l10n.local_captions_remote_translate),
            subtitle: Text(context.l10n.local_captions_remote_translate_help),
            onChanged: (value) => setState(() => _translationEnabled = value),
          ),
          OpenAiCaptionFields(
            url: _url,
            apiKey: _apiKey,
            speechModel: _speechModel,
            translation: OpenAiTranslationControllers(
              url: _chatUrl,
              apiKey: _chatKey,
              model: _chatModel,
            ),
          ),
          if (!draft.isValid)
            Padding(
              padding: EdgeInsets.only(top: context.dimensions.spacingSmall),
              child: Text(
                context.l10n.local_captions_remote_invalid,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          SizedBox(height: context.dimensions.spacingMedium),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              onPressed: draft.isValid && dirty && !_saving ? _save : null,
              child: Text(context.l10n.common_save),
            ),
          ),
        ],
      ),
    );
  }
}
