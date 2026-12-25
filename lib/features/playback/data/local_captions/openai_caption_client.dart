import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:offline_video_captions/offline_video_captions.dart';

/// Saved OpenAI-compatible endpoint settings. The API key is kept in secure
/// storage and is never part of this (backed-up) preference.
class OpenAiCaptionConfig {
  const OpenAiCaptionConfig({
    this.enabled = false,
    this.translationEnabled = false,
    this.baseUrl = 'https://api.openai.com/v1',
    this.speechModel = 'whisper-1',
    this.translationModel = 'gpt-4o-mini',
    this.translationBaseUrl = '',
  });

  /// Transcribe through the API instead of a downloaded speech model.
  final bool enabled;

  /// Translate through the API instead of downloaded translation models.
  /// Independent of [enabled], so either side can stay on the device.
  final bool translationEnabled;

  bool get anyEnabled => enabled || translationEnabled;
  final String baseUrl, speechModel, translationModel;

  /// Chat server for translation while speech also uses the API; empty, or
  /// with on-device speech, translation uses [baseUrl] and its key.
  final String translationBaseUrl;

  /// Whether translation goes to [translationBaseUrl] with its own key.
  bool get separateTranslationServer =>
      enabled && translationBaseUrl.trim().isNotEmpty;

  /// The server `/chat/completions` requests go to.
  String get chatBaseUrl =>
      separateTranslationServer ? translationBaseUrl : baseUrl;

  static bool validUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        url.length <= 512;
  }

  bool get isValid =>
      validUrl(baseUrl) &&
      (translationBaseUrl.trim().isEmpty || validUrl(translationBaseUrl)) &&
      speechModel.trim().isNotEmpty &&
      translationModel.trim().isNotEmpty &&
      speechModel.length <= 128 &&
      translationModel.length <= 128;

  Map<String, Object> toJson() => {
    'enabled': enabled,
    'translation_enabled': translationEnabled,
    'url': baseUrl,
    'speech': speechModel,
    'translation': translationModel,
    if (translationBaseUrl.trim().isNotEmpty)
      'translation_url': translationBaseUrl,
  };

  static OpenAiCaptionConfig? parse(String? text) {
    if (text == null || text.length > 2048) return null;
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      final enabled = json['enabled'] as bool;
      final config = OpenAiCaptionConfig(
        enabled: enabled,
        // Before the split, one switch moved both stages to the API.
        translationEnabled: json['translation_enabled'] as bool? ?? enabled,
        baseUrl: json['url'] as String,
        speechModel: json['speech'] as String,
        translationModel: json['translation'] as String,
        translationBaseUrl: json['translation_url'] as String? ?? '',
      );
      return config.isValid ? config : null;
    } on Object {
      return null;
    }
  }

  OpenAiCaptionConfig copyWith({
    bool? enabled,
    bool? translationEnabled,
    String? baseUrl,
    String? speechModel,
    String? translationModel,
    String? translationBaseUrl,
  }) => OpenAiCaptionConfig(
    enabled: enabled ?? this.enabled,
    translationEnabled: translationEnabled ?? this.translationEnabled,
    baseUrl: baseUrl ?? this.baseUrl,
    speechModel: speechModel ?? this.speechModel,
    translationModel: translationModel ?? this.translationModel,
    translationBaseUrl: translationBaseUrl ?? this.translationBaseUrl,
  );
}

/// Transcribes PCM windows with `/audio/transcriptions` and translates cues
/// with `/chat/completions` on OpenAI-compatible servers. Each key is sent
/// only to its own server: [translationApiKey] is used only when the config
/// names a separate translation server.
class OpenAiCaptionClient {
  OpenAiCaptionClient(
    this.config,
    String apiKey, {
    String translationApiKey = '',
    Dio? dio,
  }) : _dio = _configure(dio ?? _newDio(), config.baseUrl, apiKey) {
    _chat = !config.separateTranslationServer
        ? _dio
        : _configure(
            // Tests inject one adapter for both servers.
            _newDio()..httpClientAdapter = _dio.httpClientAdapter,
            config.translationBaseUrl,
            translationApiKey,
          );
  }

  static Dio _newDio() => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
    ),
  );

  static Dio _configure(Dio dio, String baseUrl, String apiKey) {
    final base = baseUrl.trim();
    final key = apiKey.trim();
    dio.options
      ..baseUrl = base.endsWith('/') ? base : '$base/'
      // Never forward the API key to a redirect target.
      ..followRedirects = false
      ..headers = {if (key.isNotEmpty) 'Authorization': 'Bearer $key'};
    return dio;
  }

  final OpenAiCaptionConfig config;
  final Dio _dio;
  late final Dio _chat;
  CancelToken _cancel = CancelToken();

  /// Request downgrades learned from HTTP 400s so later windows skip them:
  /// auto-detecting models (OpenASR Qwen3-ASR) reject `language`, and
  /// gpt-4o-transcribe style models accept only `json`/`text`.
  bool _noLanguage = false, _plainJson = false;

  /// Cleared after a 400: OpenAI rejects `chat_template_kwargs`, and
  /// `reasoning_effort` on non-reasoning models.
  bool _thinkingControls = true;

  /// Model ids from `GET /models`, sorted; doubles as the server check.
  Future<List<String>> models() => _models(_dio);

  Future<List<String>> _models(Dio dio) async {
    final response = await dio.get<Map<String, dynamic>>(
      'models',
      cancelToken: _cancel,
    );
    final data = response.data?['data'];
    if (data is! List) throw const FormatException('No model list');
    return [
      for (final model in data)
        if (model is Map && model['id'] is String) model['id'] as String,
    ]..sort();
  }

  /// Abort in-flight requests; later requests still run.
  void cancel() {
    _cancel.cancel();
    _cancel = CancelToken();
  }

  void close() {
    _cancel.cancel();
    _dio.close(force: true);
    if (!identical(_chat, _dio)) _chat.close(force: true);
  }

  /// Model ids of the translation server, which may be the speech server.
  Future<List<String>> chatModels() => _models(_chat);

  /// Returns cues for 16 kHz mono [samples] starting at [start], clipped to [end].
  Future<List<CaptionCue>> process(
    Float32List samples,
    Duration start,
    Duration end,
    CaptionOptions options, {
    required bool translate,
  }) async {
    // Silent windows cost money and make Whisper hallucinate filler text.
    if (samples.every((s) => s.abs() < 0.003)) return [];
    final cues = await transcribe(samples, start, end, options.sourceLanguage);
    return translate ? translateCues(cues, options) : cues;
  }

  /// Translates cues recognized here or on the device into the output
  /// language, keeping timing; failures report translation unavailable.
  Future<List<CaptionCue>> translateCues(
    List<CaptionCue> cues,
    CaptionOptions options,
  ) async {
    if (cues.isEmpty) return cues;
    List<String> texts;
    try {
      texts = await translateAll([
        for (final cue in cues) cue.text,
      ], options.outputLanguage);
    } on Object catch (error) {
      if (error is DioException && error.type == DioExceptionType.cancel) {
        rethrow;
      }
      // Speech-only servers such as OpenASR have no /chat/completions.
      throw CaptionTranslationUnavailable(
        cues.first.language ?? options.sourceLanguage,
        options.outputLanguage,
      );
    }
    return [
      for (var i = 0; i < cues.length; i++)
        CaptionCue(
          cues[i].start,
          cues[i].end,
          options.bilingual ? '${cues[i].text}\n${texts[i]}' : texts[i],
          language: cues[i].language,
        ),
    ];
  }

  Future<List<CaptionCue>> transcribe(
    Float32List samples,
    Duration start,
    Duration end,
    String language,
  ) async {
    final wav = encodeWav16(samples);
    final hint = language != 'auto' && language != 'und';
    Future<Response<Map<String, dynamic>>> post() => _dio.post(
      'audio/transcriptions',
      cancelToken: _cancel,
      data: FormData.fromMap({
        'model': config.speechModel.trim(),
        'response_format': _plainJson ? 'json' : 'verbose_json',
        if (hint && !_noLanguage) 'language': language,
        'file': MultipartFile.fromBytes(
          wav,
          filename: 'audio.wav',
          contentType: DioMediaType('audio', 'wav'),
        ),
      }),
    );
    while (true) {
      try {
        final response = await post();
        return transcriptionCues(response.data!, start, end, language);
      } on DioException catch (error) {
        if (error.response?.statusCode != 400) rethrow;
        if (hint && !_noLanguage) {
          _noLanguage = true;
        } else if (!_plainJson) {
          _plainJson = true;
        } else {
          rethrow;
        }
      }
    }
  }

  Future<List<String>> translateAll(List<String> texts, String target) async {
    Future<Response<Map<String, dynamic>>> post() => _chat.post(
      'chat/completions',
      cancelToken: _cancel,
      data: {
        // No temperature: reasoning models reject anything but the default.
        'model': config.translationModel.trim(),
        // Thinking models (Qwen3 on llama.cpp, Ollama, vLLM) otherwise spend
        // tens of seconds per window and fall behind playback.
        if (_thinkingControls) ...{
          'reasoning_effort': 'none',
          'chat_template_kwargs': {'enable_thinking': false},
        },
        'messages': [
          {
            'role': 'system',
            'content':
                'You translate video subtitles. Translate every string of the '
                'JSON array into the language with BCP 47 tag "$target". '
                'Reply with only a JSON array of strings with exactly the same '
                'length and order.',
          },
          {'role': 'user', 'content': jsonEncode(texts)},
        ],
      },
    );
    Response<Map<String, dynamic>> response;
    try {
      response = await post();
    } on DioException catch (error) {
      if (!_thinkingControls || error.response?.statusCode != 400) rethrow;
      _thinkingControls = false;
      response = await post();
    }
    final result = parseTranslations(response.data!);
    if (result.length != texts.length) {
      throw StateError('Translation batch size mismatch');
    }
    return result;
  }
}

/// Maps `verbose_json` segments (or a plain `text` reply) onto the media timeline.
List<CaptionCue> transcriptionCues(
  Map<String, dynamic> json,
  Duration start,
  Duration end,
  String language,
) {
  final cueLanguage = language == 'auto' ? null : language;
  final segments = json['segments'];
  if (segments is! List) {
    final text = (json['text'] as String? ?? '').trim();
    return text.isEmpty
        ? []
        : [CaptionCue(start, end, text, language: cueLanguage)];
  }
  Duration at(Object? seconds) =>
      start + Duration(milliseconds: ((seconds as num) * 1000).round());
  return [
    for (final segment in segments.cast<Map<String, dynamic>>())
      if ((segment['text'] as String).trim().isNotEmpty &&
          (segment['no_speech_prob'] as num? ?? 0) < 0.6 &&
          at(segment['start']) < end)
        CaptionCue(
          at(segment['start']),
          at(segment['end']) < end ? at(segment['end']) : end,
          (segment['text'] as String).trim(),
          language: cueLanguage,
        ),
  ];
}

/// Reads a JSON string array from a chat completion, tolerating code fences.
List<String> parseTranslations(Map<String, dynamic> json) {
  final choice = (json['choices'] as List).first as Map<String, dynamic>;
  // Servers without a reasoning parser leave thinking inline in the content.
  final content =
      ((choice['message'] as Map<String, dynamic>)['content'] as String)
          .replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '');
  final first = content.indexOf('[');
  final last = content.lastIndexOf(']');
  if (first < 0 || last < first) throw const FormatException('No JSON array');
  return (jsonDecode(content.substring(first, last + 1)) as List)
      .map((e) => '$e'.trim())
      .toList();
}

/// 16-bit little-endian mono WAV at 16 kHz.
Uint8List encodeWav16(Float32List samples) {
  final bytes = ByteData(44 + samples.length * 2);
  void ascii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      bytes.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  bytes.setUint32(4, 36 + samples.length * 2, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  bytes
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, 16000, Endian.little)
    ..setUint32(28, 32000, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  bytes.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    bytes.setInt16(
      44 + i * 2,
      (math.max(-1.0, math.min(1.0, samples[i])) * 32767).round(),
      Endian.little,
    );
  }
  return bytes.buffer.asUint8List();
}
