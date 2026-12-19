import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../core/presentation/theme/app_theme.dart';
import '../../../../../core/utils/l10n_extensions.dart';

import 'package:offline_video_captions/offline_video_captions.dart';

import '../../../../../core/data/preferences/secure_storage_provider.dart';
import '../../../data/local_captions/openai_caption_client.dart';
import '../../providers/local_caption_settings.dart';
import '../../providers/local_captions_provider.dart';
import '../local_caption_labels.dart';
import '../openai_caption_fields.dart';
import '../../../../setup/presentation/widgets/caption_model_picker.dart';

/// A modal draft; cancelling keeps installed downloads but discards configuration.
class CaptionConfiguration {
  const CaptionConfiguration(
    this.mode,
    this.speechId,
    this.options, [
    this.translationId,
  ]) : remote = null,
       apiKey = '',
       translationApiKey = '',
       manageModels = false;

  /// A draft where the API transcribes, translates, or both: [speechId] is
  /// null when it transcribes, and [translationId] picks a downloaded pair.
  const CaptionConfiguration.remote(
    this.mode,
    this.options,
    OpenAiCaptionConfig this.remote,
    this.apiKey, {
    this.translationApiKey = '',
    this.speechId,
    this.translationId,
  }) : manageModels = false;
  const CaptionConfiguration.settings()
    : mode = LocalCaptionMode.off,
      speechId = null,
      options = const CaptionOptions(),
      translationId = null,
      remote = null,
      apiKey = '',
      translationApiKey = '',
      manageModels = true;
  final LocalCaptionMode mode;
  final String? speechId, translationId;
  final CaptionOptions options;
  final OpenAiCaptionConfig? remote;
  final String apiKey;

  /// Used only when [remote] names a separate translation server.
  final String translationApiKey;
  final bool manageModels;
}

Future<CaptionConfiguration?> showCaptionTuningDialog(BuildContext context) =>
    showDialog<CaptionConfiguration>(
      context: context,
      builder: (_) => const _CaptionTuningDialog(),
    );

class _CaptionTuningDialog extends ConsumerStatefulWidget {
  const _CaptionTuningDialog();
  @override
  ConsumerState<_CaptionTuningDialog> createState() =>
      _CaptionTuningDialogState();
}

class _CaptionTuningDialogState extends ConsumerState<_CaptionTuningDialog> {
  late CaptionOptions _options;
  LocalCaptionModel? _speech;
  String? _translationId;
  late bool _useRemote, _remoteTranslate;
  late final TextEditingController _url,
      _apiKey,
      _speechModel,
      _chatModel,
      _chatUrl,
      _chatKey;
  @override
  void initState() {
    super.initState();
    final settings = ref.read(localCaptionSettingsProvider);
    _useRemote = settings.remote.enabled;
    _remoteTranslate = settings.remote.translationEnabled;
    _url = TextEditingController(text: settings.remote.baseUrl);
    _apiKey = TextEditingController();
    _speechModel = TextEditingController(text: settings.remote.speechModel);
    _chatModel = TextEditingController(text: settings.remote.translationModel);
    _chatUrl = TextEditingController(text: settings.remote.translationBaseUrl);
    _chatKey = TextEditingController();
    for (final c in [_url, _speechModel, _chatModel, _chatUrl]) {
      c.addListener(() => setState(() {}));
    }
    final storage = ref.read(secureStorageProvider);
    for (final (key, controller) in [
      (captionRemoteApiKey, _apiKey),
      (captionRemoteTranslationApiKey, _chatKey),
    ]) {
      unawaited(
        storage.read(key: key).then((value) {
          if (mounted && controller.text.isEmpty && value != null) {
            controller.text = value;
          }
        }, onError: (Object _) {}),
      );
    }
    _options = settings.options;
    _speech = settings.canTranscribe
        ? settings.model
        : settings.downloaded.where((m) => !m.isTranslation).firstOrNull;
    _translationId = settings.translation;
    _normalizeSource();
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

  OpenAiCaptionConfig get _remote => OpenAiCaptionConfig(
    enabled: _useRemote,
    translationEnabled: _options.translate && _remoteTranslate,
    baseUrl: _url.text.trim(),
    speechModel: _speechModel.text.trim(),
    translationModel: _chatModel.text.trim(),
    translationBaseUrl: _chatUrl.text.trim(),
  );

  OpenAiTranslationControllers get _translationControllers =>
      OpenAiTranslationControllers(
        url: _chatUrl,
        apiKey: _chatKey,
        model: _chatModel,
      );

  Widget _invalidRemote(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: context.dimensions.spacingSmall),
    child: Text(
      context.l10n.local_captions_remote_invalid,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );

  void _normalizeSource() {
    final model = _speech;
    if (model == null) return;
    final source = _options.sourceLanguage == 'auto' && !model.canDetectLanguage
        ? model.sourceLanguages.first
        : _options.sourceLanguage;
    _options = _options.copyWith(
      sourceLanguage: model.supportsSource(source)
          ? source
          : model.canDetectLanguage
          ? 'auto'
          : model.sourceLanguages.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(localCaptionSettingsProvider);
    final speechModels = settings.downloaded
        .where((m) => !m.isTranslation)
        .toList();
    final sourceChoices = _speech == null
        ? <String>[]
        : [
            if (_speech!.canDetectLanguage) 'auto',
            if (_speech!.sourceLanguages.contains('und')) 'und',
            ...(_speech!.sourceLanguages.contains('und')
                ? captionLanguageCodes
                : _speech!.sourceLanguages),
          ];
    final validSpeech =
        _speech != null && settings.installed.contains(_speech!.id);
    // Local translation pairs start from the local model, or from the fixed
    // source language when the API transcribes (null speech).
    final pairSpeech = _useRemote ? null : _speech;
    final speechReady = _useRemote || validSpeech;
    final localTranslation = _options.translate && !_remoteTranslate;
    final translations = speechReady
        ? settings.translationsFor(pairSpeech, _options)
        : <LocalCaptionModel>[];
    final validPair =
        speechReady &&
        (settings.sourceFor(pairSpeech, _options) == _options.outputLanguage ||
            translations.isNotEmpty);
    final preferred = translations.any((m) => m.id == _translationId)
        ? _translationId
        : null;
    final remoteDraft = _remote;
    final remote = remoteDraft.anyEnabled ? remoteDraft : null;
    final usesLocalModels = !_useRemote || localTranslation;
    final canStart =
        (remote == null || remote.isValid) &&
        speechReady &&
        (!localTranslation || validPair) &&
        (!usesLocalModels || !settings.loading && settings.downloading == null);
    final downloading = settings.find(settings.downloading);
    final detected = ref.watch(localCaptionsProvider).frame.language;
    final space = context.dimensions.spacingMedium;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          namesRoute: true,
          header: true,
          child: Text(
            context.l10n.local_captions_configure,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        SwitchListTile.adaptive(
          key: const ValueKey('caption-remote'),
          contentPadding: EdgeInsets.zero,
          value: _useRemote,
          title: Text(context.l10n.local_captions_remote_speech),
          subtitle: Text(context.l10n.local_captions_remote_speech_help),
          onChanged: (value) => setState(() {
            _useRemote = value;
            if (!value) _normalizeSource();
          }),
        ),
        if (_useRemote) ...[
          OpenAiCaptionFields(
            url: _url,
            apiKey: _apiKey,
            speechModel: _speechModel,
            translation: _options.translate && _remoteTranslate
                ? _translationControllers
                : null,
          ),
          if (!remoteDraft.isValid) _invalidRemote(context),
          SizedBox(height: space),
          _language(
            context.l10n.local_captions_source,
            _options.sourceLanguage,
            ['auto', ...captionLanguageCodes],
            (value) => setState(
              () => _options = _options.copyWith(sourceLanguage: value),
            ),
          ),
        ],
        SizedBox(height: space),
        if (!_useRemote) ...[
          if (settings.loading) const LinearProgressIndicator(),
          if (settings.downloading != null) ...[
            Text(
              downloading == null
                  ? context.l10n.common_download
                  : localCaptionModelLabel(context, downloading),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SizedBox(height: context.dimensions.spacingSmall),
            LinearProgressIndicator(
              value: settings.progress,
              semanticsLabel: context.l10n.common_download,
              semanticsValue: NumberFormat.percentPattern(
                context.l10n.localeName,
              ).format(settings.progress),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: ref
                    .read(localCaptionSettingsProvider.notifier)
                    .cancelDownload,
                icon: const Icon(Icons.close),
                label: Text(context.l10n.local_captions_cancel_download),
              ),
            ),
            SizedBox(height: space),
          ],
          if (speechModels.isEmpty)
            Text(context.l10n.local_captions_model_missing)
          else
            DropdownButtonFormField<String>(
              key: ValueKey(validSpeech ? _speech!.id : null),
              initialValue: validSpeech ? _speech!.id : null,
              isExpanded: true,
              decoration: InputDecoration(
                label: Text(
                  context.l10n.local_captions_speech_models,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              items: speechModels
                  .map(
                    (m) => DropdownMenuItem(
                      value: m.id,
                      child: Text(
                        localCaptionModelLabel(context, m),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (id) => setState(() {
                _speech = settings.find(id);
                _normalizeSource();
              }),
            ),
          ExpansionTile(
            key: const ValueKey('speech-downloads'),
            tilePadding: EdgeInsets.zero,
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            childrenPadding: EdgeInsets.symmetric(vertical: space),
            initiallyExpanded: speechModels.isEmpty,
            title: Text(context.l10n.local_captions_download_speech),
            children: [
              CaptionModelPicker(
                translation: false,
                selectedId: _speech?.id,
                onSelected: (model) => setState(() {
                  _speech = model;
                  _normalizeSource();
                }),
              ),
              if (settings.error)
                Text(
                  context.l10n.local_captions_model_error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
          SizedBox(height: space),
          if (validSpeech)
            _language(
              context.l10n.local_captions_source,
              _options.sourceLanguage,
              sourceChoices,
              (value) => setState(
                () => _options = _options.copyWith(sourceLanguage: value),
              ),
            ),
          if (validSpeech &&
              _speech!.canDetectLanguage &&
              _options.sourceLanguage == 'auto') ...[
            SizedBox(height: space),
            Text(context.l10n.local_captions_auto_help),
          ],
        ],
        if (_options.sourceLanguage == 'auto' &&
            detected != null &&
            detected != 'und')
          Text(
            context.l10n.local_captions_detected(
              localCaptionLanguageLabel(context, detected),
            ),
          ),
        Divider(height: context.dimensions.spacingLarge),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: _options.translate,
          title: Text(context.l10n.local_captions_translate),
          onChanged: (value) =>
              setState(() => _options = _options.copyWith(translate: value)),
        ),
        if (_options.translate) ...[
          SizedBox(height: space),
          _language(
            context.l10n.local_captions_output,
            _options.outputLanguage,
            captionOutputLanguages,
            (value) => setState(
              () => _options = _options.copyWith(outputLanguage: value),
            ),
          ),
          SwitchListTile.adaptive(
            key: const ValueKey('caption-remote-translation'),
            contentPadding: EdgeInsets.zero,
            value: _remoteTranslate,
            title: Text(context.l10n.local_captions_remote_translate),
            subtitle: Text(context.l10n.local_captions_remote_translate_help),
            onChanged: (value) => setState(() => _remoteTranslate = value),
          ),
          // With API transcription, the endpoint fields above cover this.
          if (_remoteTranslate && !_useRemote) ...[
            OpenAiCaptionFields(
              url: _url,
              apiKey: _apiKey,
              translation: _translationControllers,
            ),
            if (!remoteDraft.isValid) _invalidRemote(context),
          ],
          if (localTranslation &&
              _useRemote &&
              _options.sourceLanguage == 'auto') ...[
            SizedBox(height: space),
            Text(
              context.l10n.local_captions_remote_source_required,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (localTranslation && translations.isNotEmpty) ...[
            SizedBox(height: space),
            DropdownButtonFormField<String>(
              key: ValueKey(
                'translation-$preferred-${_options.outputLanguage}-${_options.sourceLanguage}',
              ),
              initialValue: preferred ?? 'auto',
              isExpanded: true,
              decoration: InputDecoration(
                label: Text(
                  context.l10n.local_captions_translation_models,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              items: [
                DropdownMenuItem(
                  value: 'auto',
                  child: Text(
                    context.l10n.local_captions_auto_model,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ...translations.map(
                  (m) => DropdownMenuItem(
                    value: m.id,
                    child: Text(
                      localCaptionModelLabel(context, m),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (id) =>
                  setState(() => _translationId = id == 'auto' ? null : id),
            ),
          ],
          if (localTranslation) ...[
            ExpansionTile(
              key: const ValueKey('translation-downloads'),
              tilePadding: EdgeInsets.zero,
              expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
              childrenPadding: EdgeInsets.symmetric(vertical: space),
              initiallyExpanded: !validPair,
              title: Text(context.l10n.local_captions_download_translation),
              children: [
                CaptionModelPicker(
                  translation: true,
                  selectedId: _translationId,
                  onSelected: (model) => setState(() {
                    _translationId = model.id;
                    if (!model.supportsOutput(_options.outputLanguage)) {
                      _options = _options.copyWith(
                        outputLanguage: model.target,
                      );
                    }
                  }),
                ),
                if (settings.error)
                  Text(
                    context.l10n.local_captions_model_error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
            if (!validPair)
              Padding(
                padding: EdgeInsets.only(top: space),
                child: Text(
                  context.l10n.local_captions_mismatch,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: _options.bilingual,
            title: Text(context.l10n.local_captions_bilingual),
            onChanged: (value) =>
                setState(() => _options = _options.copyWith(bilingual: value)),
          ),
        ],
        Divider(height: context.dimensions.spacingLarge),
        ExpansionTile(
          key: const ValueKey('caption-advanced'),
          tilePadding: EdgeInsets.zero,
          title: Text(context.l10n.local_captions_advanced),
          children: [
            _slider(
              context.l10n.local_captions_window,
              _options.windowSeconds.toDouble(),
              4,
              12,
              8,
              '${_options.windowSeconds} ${context.l10n.common_s}',
              (v) => _options = _options.copyWith(windowSeconds: v.round()),
            ),
            if (!_useRemote) ...[
              _slider(
                context.l10n.local_captions_threads,
                _options.threads.toDouble(),
                1,
                8,
                7,
                NumberFormat.decimalPattern(context.l10n.localeName)
                    .format(_options.threads),
                (v) => _options = _options.copyWith(threads: v.round()),
              ),
              _accelerationTile(context),
            ],
            if (!_useRemote &&
                [
                  'whisper',
                  'sensevoice',
                  'paraformer',
                  'offline-transducer',
                ].contains(_speech?.engine)) ...[
              _slider(
                context.l10n.local_captions_threshold,
                _options.speechThreshold,
                0.2,
                0.8,
                12,
                NumberFormat(
                  '0.00',
                  context.l10n.localeName,
                ).format(_options.speechThreshold),
                (v) => _options = _options.copyWith(speechThreshold: v),
              ),
              Text(context.l10n.local_captions_threshold_help),
            ],
            _slider(
              context.l10n.local_captions_delay,
              _options.delayMilliseconds.toDouble(),
              -5000,
              5000,
              100,
              '${NumberFormat('0.0', context.l10n.localeName).format(_options.delayMilliseconds / 1000)} ${context.l10n.common_s}',
              (v) => _options = _options.copyWith(delayMilliseconds: v.round()),
            ),
          ],
        ),
        SizedBox(height: space),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () =>
                Navigator.pop(context, const CaptionConfiguration.settings()),
            icon: const Icon(Icons.storage_rounded),
            label: Text(context.l10n.local_captions_manage),
          ),
        ),
      ],
    );
    final actions = OverflowBar(
      spacing: context.dimensions.spacingSmall,
      overflowSpacing: context.dimensions.spacingSmall,
      alignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.common_cancel),
        ),
        FilledButton(
          onPressed: canStart
              ? () => Navigator.pop(
                  context,
                  remote != null
                      ? CaptionConfiguration.remote(
                          _options.translate
                              ? LocalCaptionMode.translate
                              : LocalCaptionMode.transcribe,
                          _options,
                          remote,
                          _apiKey.text,
                          translationApiKey: _chatKey.text,
                          speechId: _useRemote ? null : _speech!.id,
                          translationId: localTranslation ? preferred : null,
                        )
                      : CaptionConfiguration(
                          _options.translate
                              ? LocalCaptionMode.translate
                              : LocalCaptionMode.transcribe,
                          _speech!.id,
                          _options,
                          preferred,
                        ),
                )
              : null,
          child: Text(context.l10n.common_apply),
        ),
      ],
    );
    return Dialog(
      insetPadding: EdgeInsets.all(context.dimensions.spacingSmall),
      constraints: const BoxConstraints(maxWidth: 800),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // A keyboard or landscape window must not squeeze out the form.
          final scrollActions =
              constraints.maxHeight < context.dimensions.buttonHeight * 4;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.all(space),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      content,
                      if (scrollActions) ...[SizedBox(height: space), actions],
                    ],
                  ),
                ),
              ),
              if (!scrollActions)
                Padding(
                  padding: EdgeInsets.fromLTRB(space, 0, space, space),
                  child: actions,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _language(
    String title,
    String value,
    List<String> languages,
    ValueChanged<String> select,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final menuHeight =
          (MediaQuery.sizeOf(context).height -
              MediaQuery.viewInsetsOf(context).bottom) *
          0.4;
      return DropdownMenu<String>(
        key: ValueKey('$title-$value'),
        initialSelection: value,
        expandedInsets: EdgeInsets.zero,
        menuHeight: menuHeight,
        menuStyle: MenuStyle(
          maximumSize: WidgetStatePropertyAll(
            Size(constraints.maxWidth, menuHeight),
          ),
        ),
        label: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        hintText: context.l10n.common_search,
        enableFilter: true,
        requestFocusOnTap: true,
        filterCallback: (entries, query) => entries
            .where(
              (entry) => '${entry.value} ${entry.label}'.toLowerCase().contains(
                query.trim().toLowerCase(),
              ),
            )
            .toList(),
        dropdownMenuEntries: [
          for (final code in languages)
            DropdownMenuEntry(
              value: code,
              label: localCaptionLanguageLabel(context, code),
              labelWidget: Text(
                localCaptionLanguageLabel(context, code),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onSelected: (code) {
          if (code != null) select(code);
        },
      );
    },
  );

  /// Shows the provider this platform's bundled speech runtime can use; the
  /// worker still falls back to the CPU for quantized models or failures.
  Widget _accelerationTile(BuildContext context) {
    final accelerator = kIsWeb
        ? null
        : captionAccelerator(defaultTargetPlatform.name.toLowerCase());
    return SwitchListTile.adaptive(
      key: const ValueKey('caption-acceleration'),
      contentPadding: EdgeInsets.zero,
      value: accelerator != null && _options.accelerate,
      title: Text(context.l10n.local_captions_acceleration),
      subtitle: Text(
        accelerator == null
            ? context.l10n.local_captions_acceleration_unavailable
            : context.l10n.local_captions_acceleration_help(
                captionAcceleratorName(accelerator),
              ),
      ),
      onChanged: accelerator == null
          ? null
          : (value) =>
                setState(() => _options = _options.copyWith(accelerate: value)),
    );
  }

  Widget _slider(
    String title,
    double value,
    double min,
    double max,
    int divisions,
    String label,
    ValueChanged<double> change,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(height: context.dimensions.spacingSmall),
      Text('$title: $label'),
      Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        label: label,
        semanticFormatterCallback: (_) => label,
        onChanged: (v) => setState(() => change(v)),
      ),
    ],
  );
}
