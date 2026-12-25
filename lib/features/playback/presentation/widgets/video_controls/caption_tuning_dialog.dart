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
import '../../../domain/playback_item.dart';
import '../../providers/local_caption_settings.dart';
import '../../providers/local_captions_provider.dart';
import '../caption_engine_field.dart';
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
       subtitle = null,
       manageModels = false;

  /// A draft where the API transcribes, translates, or both: [speechId] is
  /// null when it transcribes, and [translationId] picks a downloaded pair.
  /// With a [subtitle], nothing transcribes and that track is translated.
  const CaptionConfiguration.remote(
    this.mode,
    this.options,
    this.remote,
    this.apiKey, {
    this.translationApiKey = '',
    this.speechId,
    this.translationId,
    this.subtitle,
  }) : manageModels = false;
  const CaptionConfiguration.settings()
    : mode = LocalCaptionMode.off,
      speechId = null,
      options = const CaptionOptions(),
      translationId = null,
      remote = null,
      apiKey = '',
      translationApiKey = '',
      subtitle = null,
      manageModels = true;
  final LocalCaptionMode mode;
  final String? speechId, translationId;
  final CaptionOptions options;
  final OpenAiCaptionConfig? remote;
  final String apiKey;

  /// Used only when [remote] names a separate translation server.
  final String translationApiKey;

  /// The existing subtitle to translate instead of transcribing audio.
  final PlaybackSubtitle? subtitle;
  final bool manageModels;
}

/// [subtitles] are the scene's own tracks; translation can read one instead
/// of transcribing, with [selectedSubtitle] preferred.
Future<CaptionConfiguration?> showCaptionTuningDialog(
  BuildContext context, {
  List<PlaybackSubtitle> subtitles = const [],
  PlaybackSubtitle? selectedSubtitle,
}) => showDialog<CaptionConfiguration>(
  context: context,
  builder: (_) => _CaptionTuningDialog(subtitles, selectedSubtitle),
);

class _CaptionTuningDialog extends ConsumerStatefulWidget {
  const _CaptionTuningDialog(this.subtitles, this.selectedSubtitle);
  final List<PlaybackSubtitle> subtitles;
  final PlaybackSubtitle? selectedSubtitle;
  @override
  ConsumerState<_CaptionTuningDialog> createState() =>
      _CaptionTuningDialogState();
}

class _CaptionTuningDialogState extends ConsumerState<_CaptionTuningDialog> {
  late CaptionOptions _options;
  LocalCaptionModel? _speech;
  String? _translationId;
  late CaptionEngine _speechEngine, _translationEngine;
  PlaybackSubtitle? _subtitle;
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
    _speech =
        settings.speechEngine == CaptionEngine.local && settings.canTranscribe
        ? settings.model
        : settings.downloaded.where((m) => !m.isTranslation).firstOrNull;
    _translationId = settings.translation;
    // Without a subtitle to read, skipped transcription falls back on device.
    _speechEngine =
        settings.speechEngine == CaptionEngine.off && widget.subtitles.isEmpty
        ? CaptionEngine.local
        : settings.speechEngine;
    _translationEngine = settings.translationEngine;
    if (_speechEngine == CaptionEngine.off) {
      _setTranslation(
        _translationEngine == CaptionEngine.off
            ? CaptionEngine.local
            : _translationEngine,
      );
      _useSubtitle(_preferredSubtitle);
    } else if (_speechEngine == CaptionEngine.local) {
      _normalizeSource();
    }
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
    enabled: _speechEngine == CaptionEngine.api,
    translationEnabled: _translationEngine == CaptionEngine.api,
    baseUrl: _url.text.trim(),
    speechModel: _speechModel.text.trim(),
    translationModel: _chatModel.text.trim(),
    translationBaseUrl: _chatUrl.text.trim(),
  );

  void _setTranslation(CaptionEngine engine) {
    _translationEngine = engine;
    _options = _options.copyWith(translate: engine != CaptionEngine.off);
  }

  void _setSpeech(CaptionEngine engine) {
    _speechEngine = engine;
    switch (engine) {
      case CaptionEngine.local:
        _normalizeSource();
      case CaptionEngine.off:
        if (_translationEngine == CaptionEngine.off) {
          _setTranslation(CaptionEngine.local);
        }
        _useSubtitle(_subtitle ?? _preferredSubtitle);
      case CaptionEngine.api:
    }
  }

  PlaybackSubtitle get _preferredSubtitle =>
      widget.subtitles.contains(widget.selectedSubtitle)
      ? widget.selectedSubtitle!
      : widget.subtitles.first;

  /// A subtitle's language code becomes the source when the app knows it.
  void _useSubtitle(PlaybackSubtitle? subtitle) {
    _subtitle = subtitle;
    final code = subtitle?.languageCode.toLowerCase();
    if (code != null && captionLanguageCodes.contains(code)) {
      _options = _options.copyWith(sourceLanguage: code);
    } else if (!captionLanguageCodes.contains(_options.sourceLanguage)) {
      _options = _options.copyWith(sourceLanguage: 'auto');
    }
  }

  String _subtitleLabel(BuildContext context, PlaybackSubtitle subtitle) {
    final code = subtitle.languageCode;
    final language = code.isEmpty || code == '00'
        ? context.l10n.common_unknown
        : captionLanguageCodes.contains(code.toLowerCase())
        ? localCaptionLanguageLabel(context, code.toLowerCase())
        : code.toUpperCase();
    return '$language (${subtitle.captionType})';
  }

  OpenAiTranslationControllers get _translationControllers =>
      OpenAiTranslationControllers(
        url: _chatUrl,
        apiKey: _chatKey,
        model: _chatModel,
      );

  Widget _error(BuildContext context, String text) => Padding(
    padding: EdgeInsets.only(top: context.dimensions.spacingSmall),
    child: Text(
      text,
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
    final localSpeech = _speechEngine == CaptionEngine.local;
    final apiSpeech = _speechEngine == CaptionEngine.api;
    final fromSubtitles = _speechEngine == CaptionEngine.off;
    final localTranslation = _translationEngine == CaptionEngine.local;
    final apiTranslation = _translationEngine == CaptionEngine.api;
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
    // source language for API transcription and subtitles (null speech).
    final pairSpeech = localSpeech ? _speech : null;
    final speechReady = switch (_speechEngine) {
      CaptionEngine.local => validSpeech,
      CaptionEngine.api => true,
      CaptionEngine.off => _subtitle != null,
    };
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
    final usesLocalModels = localSpeech || localTranslation;
    final canStart =
        (remote == null || remote.isValid) &&
        speechReady &&
        (!localTranslation || validPair) &&
        (!usesLocalModels || !settings.loading && settings.downloading == null);
    final downloading = settings.find(settings.downloading);
    final detected = ref.watch(localCaptionsProvider).frame.language;
    final space = context.dimensions.spacingMedium;
    final errorStyle = TextStyle(color: Theme.of(context).colorScheme.error);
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
        if (usesLocalModels) ...[
          if (settings.loading) const LinearProgressIndicator(),
          if (settings.downloading != null) ...[
            SizedBox(height: space),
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
          ],
        ],
        SizedBox(height: space),
        CaptionGroupHeader(context.l10n.local_captions_transcription),
        SizedBox(height: space),
        CaptionEngineField(
          key: const ValueKey('caption-speech-engine'),
          translation: false,
          value: _speechEngine,
          allowOff: widget.subtitles.isNotEmpty,
          onChanged: (engine) => setState(() => _setSpeech(engine)),
        ),
        SizedBox(height: space),
        if (apiSpeech) ...[
          OpenAiCaptionFields(
            url: _url,
            apiKey: _apiKey,
            speechModel: _speechModel,
          ),
          if (!remoteDraft.isValid)
            _error(context, context.l10n.local_captions_remote_invalid),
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
        if (fromSubtitles) ...[
          DropdownButtonFormField<int>(
            key: const ValueKey('caption-subtitle-input'),
            initialValue: _subtitle == null
                ? null
                : widget.subtitles.indexOf(_subtitle!),
            isExpanded: true,
            decoration: InputDecoration(
              labelText: context.l10n.local_captions_subtitle_input,
            ),
            items: [
              for (var i = 0; i < widget.subtitles.length; i++)
                DropdownMenuItem(
                  value: i,
                  child: Text(
                    _subtitleLabel(context, widget.subtitles[i]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (i) {
              if (i != null) setState(() => _useSubtitle(widget.subtitles[i]));
            },
          ),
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
        if (localSpeech) ...[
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
                  style: errorStyle,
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
        if (!fromSubtitles &&
            _options.sourceLanguage == 'auto' &&
            detected != null &&
            detected != 'und')
          Text(
            context.l10n.local_captions_detected(
              localCaptionLanguageLabel(context, detected),
            ),
          ),
        Divider(height: context.dimensions.spacingLarge),
        CaptionGroupHeader(context.l10n.local_captions_translation),
        SizedBox(height: space),
        CaptionEngineField(
          key: const ValueKey('caption-translation-engine'),
          translation: true,
          value: _translationEngine,
          allowOff: !fromSubtitles,
          onChanged: (engine) => setState(() => _setTranslation(engine)),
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
          if (apiTranslation) ...[
            OpenAiCaptionFields(
              url: _url,
              apiKey: _apiKey,
              translation: _translationControllers,
              speechServerAbove: apiSpeech,
            ),
            if (!remoteDraft.isValid)
              _error(context, context.l10n.local_captions_remote_invalid),
          ],
          if (localTranslation &&
              pairSpeech == null &&
              _options.sourceLanguage == 'auto')
            _error(context, context.l10n.local_captions_remote_source_required),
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
                    style: errorStyle,
                  ),
              ],
            ),
            if (!validPair)
              _error(context, context.l10n.local_captions_mismatch),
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
            if (!fromSubtitles)
              _slider(
                context.l10n.local_captions_window,
                _options.windowSeconds.toDouble(),
                4,
                12,
                8,
                '${_options.windowSeconds} ${context.l10n.common_s}',
                (v) => _options = _options.copyWith(windowSeconds: v.round()),
              ),
            if (usesLocalModels) ...[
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
              if (localSpeech) _accelerationTile(context),
            ],
            if (localSpeech &&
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
    final mode = _options.translate
        ? LocalCaptionMode.translate
        : LocalCaptionMode.transcribe;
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
                  remote != null || fromSubtitles
                      ? CaptionConfiguration.remote(
                          mode,
                          _options,
                          remote,
                          _apiKey.text,
                          translationApiKey: _chatKey.text,
                          speechId: localSpeech ? _speech!.id : null,
                          translationId: localTranslation ? preferred : null,
                          subtitle: fromSubtitles ? _subtitle : null,
                        )
                      : CaptionConfiguration(
                          mode,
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
