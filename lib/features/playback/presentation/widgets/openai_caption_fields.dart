import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../data/local_captions/openai_caption_client.dart';

/// Translation model and an optional separate server; an empty [url] sends
/// translation to the main server with its key.
class OpenAiTranslationControllers {
  const OpenAiTranslationControllers({
    required this.url,
    required this.apiKey,
    required this.model,
  });
  final TextEditingController url, apiKey, model;
}

/// OpenAI-compatible endpoint fields. Each "Check server" lists `GET /models`,
/// and the model field below it then offers those ids while still accepting
/// free text. The caller owns the controllers and listens to them for changes.
class OpenAiCaptionFields extends StatefulWidget {
  const OpenAiCaptionFields({
    required this.url,
    required this.apiKey,
    this.speechModel,
    this.translation,
    this.speechServerAbove = false,
    super.key,
  }) : assert(speechModel != null || translation != null);
  final TextEditingController url, apiKey;

  /// Null when a downloaded model transcribes.
  final TextEditingController? speechModel;

  /// Null when translation stays on the device. A separate translation server
  /// is offered only alongside API transcription, matching
  /// [OpenAiCaptionConfig.separateTranslationServer].
  final OpenAiTranslationControllers? translation;

  /// Whether another instance already shows [url] and [apiKey] for API
  /// transcription, so this one offers only the optional separate server.
  final bool speechServerAbove;

  bool get _speechServer => speechModel != null || speechServerAbove;

  @override
  State<OpenAiCaptionFields> createState() => _OpenAiCaptionFieldsState();
}

class _Check {
  List<String> models = const [];
  bool checking = false;
  String? status, error;
}

class _OpenAiCaptionFieldsState extends State<OpenAiCaptionFields> {
  final _speech = _Check(), _chat = _Check();

  Future<void> _check(_Check check) async {
    final translation = check == _chat ? widget.translation : null;
    final separate =
        widget._speechServer &&
        translation != null &&
        translation.url.text.trim() != '';
    final url = separate ? translation.url.text : widget.url.text;
    final key = separate ? translation.apiKey.text : widget.apiKey.text;
    if (!OpenAiCaptionConfig.validUrl(url)) {
      setState(() {
        check.status = null;
        check.error = context.l10n.local_captions_remote_invalid;
      });
      return;
    }
    setState(() => check.checking = true);
    final client = OpenAiCaptionClient(OpenAiCaptionConfig(baseUrl: url), key);
    String? status, error;
    var models = const <String>[];
    try {
      models = await client.models();
      if (mounted) {
        status = context.l10n.local_captions_remote_check_ok(models.length);
      }
    } on Object catch (e) {
      final reason = e is DioException
          ? e.response?.statusCode != null
                ? 'HTTP ${e.response!.statusCode}'
                : e.type.name
          : e.runtimeType.toString();
      if (mounted) {
        error = context.l10n.local_captions_remote_check_failed(reason);
      }
    } finally {
      client.close();
    }
    if (!mounted) return;
    setState(() {
      check
        ..checking = false
        ..models = models
        ..status = status
        ..error = error;
    });
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    bool secret = false,
    TextInputType? keyboard,
    String? helper,
  }) => Padding(
    padding: EdgeInsets.only(top: context.dimensions.spacingMedium),
    child: TextField(
      controller: controller,
      obscureText: secret,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 3,
      ),
    ),
  );

  Widget _checkRow(_Check check, Key key) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(top: context.dimensions.spacingSmall),
      child: Wrap(
        spacing: context.dimensions.spacingSmall,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          OutlinedButton.icon(
            key: key,
            onPressed: check.checking ? null : () => _check(check),
            icon: check.checking
                ? SizedBox.square(
                    dimension: IconTheme.of(context).size ?? 24,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.network_check_rounded),
            label: Text(context.l10n.local_captions_remote_check),
          ),
          if (check.status != null || check.error != null)
            Text(
              check.error ?? check.status!,
              style: TextStyle(
                color: check.error != null ? colors.error : colors.primary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _model(
    TextEditingController controller,
    String label,
    List<String> models,
  ) => Padding(
    padding: EdgeInsets.only(top: context.dimensions.spacingMedium),
    child: DropdownMenu<String>(
      controller: controller,
      expandedInsets: EdgeInsets.zero,
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      enableFilter: true,
      requestFocusOnTap: true,
      showTrailingIcon: models.isNotEmpty,
      // An exact saved id shows the whole list; partial text filters it.
      filterCallback: (entries, query) {
        final q = query.trim().toLowerCase();
        if (entries.any((e) => e.value.toLowerCase() == q)) return entries;
        return entries.where((e) => e.value.toLowerCase().contains(q)).toList();
      },
      menuHeight: MediaQuery.sizeOf(context).height * 0.4,
      dropdownMenuEntries: [
        for (final id in models) DropdownMenuEntry(value: id, label: id),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final translation = widget.translation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.speechServerAbove) ...[
          _text(
            widget.url,
            l10n.local_captions_remote_url,
            keyboard: TextInputType.url,
          ),
          _text(widget.apiKey, l10n.local_captions_remote_key, secret: true),
        ],
        if (widget.speechModel case final speechModel?) ...[
          _checkRow(_speech, const ValueKey('caption-remote-check')),
          _model(
            speechModel,
            l10n.local_captions_remote_speech_model,
            _speech.models,
          ),
        ],
        if (translation != null) ...[
          if (widget._speechServer) ...[
            _text(
              translation.url,
              l10n.local_captions_remote_translation_url,
              keyboard: TextInputType.url,
              helper: l10n.local_captions_remote_translation_url_help,
            ),
            if (translation.url.text.trim().isNotEmpty)
              _text(
                translation.apiKey,
                l10n.local_captions_remote_translation_key,
                secret: true,
              ),
          ],
          _checkRow(_chat, const ValueKey('caption-remote-translation-check')),
          _model(
            translation.model,
            l10n.local_captions_remote_translation_model,
            _chat.models,
          ),
        ],
      ],
    );
  }
}
