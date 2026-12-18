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
    this.baseUrl = 'https://api.openai.com/v1',
    this.speechModel = 'whisper-1',
    this.translationModel = 'gpt-4o-mini',
  });
  final bool enabled;
  final String baseUrl, speechModel, translationModel;

  bool get isValid {
    final uri = Uri.tryParse(baseUrl.trim());
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        speechModel.trim().isNotEmpty &&
        translationModel.trim().isNotEmpty &&
        baseUrl.length <= 512 &&
        speechModel.length <= 128 &&
        translationModel.length <= 128;
  }

  Map<String, Object> toJson() => {
    'enabled': enabled,
    'url': baseUrl,
    'speech': speechModel,
    'translation': translationModel,
  };

  static OpenAiCaptionConfig? parse(String? text) {
    if (text == null || text.length > 2048) return null;
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      final config = OpenAiCaptionConfig(
        enabled: json['enabled'] as bool,
        baseUrl: json['url'] as String,
        speechModel: json['speech'] as String,
        translationModel: json['translation'] as String,
      );
      return config.isValid ? config : null;
    } on Object {
      return null;
    }
  }

  OpenAiCaptionConfig copyWith({
    bool? enabled,
    String? baseUrl,
    String? speechModel,
    String? translationModel,
  }) => OpenAiCaptionConfig(
    enabled: enabled ?? this.enabled,
    baseUrl: baseUrl ?? this.baseUrl,
    speechModel: speechModel ?? this.speechModel,
    translationModel: translationModel ?? this.translationModel,
  );
}

/// Transcribes PCM windows with `/audio/transcriptions` and translates cues
/// with `/chat/completions` on an OpenAI-compatible server.
class OpenAiCaptionClient {
  OpenAiCaptionClient(this.config, String apiKey, {Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 60),
            ),
          ) {
    final base = config.baseUrl.trim();
    _dio.options
      ..baseUrl = base.endsWith('/') ? base : '$base/'
      // Never forward the API key to a redirect target.
      ..followRedirects = false
      ..headers = {if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey'};
  }

  final OpenAiCaptionConfig config;
  final Dio _dio;
  CancelToken _cancel = CancelToken();

  /// Abort in-flight requests; later requests still run.
  void cancel() {
    _cancel.cancel();
    _cancel = CancelToken();
  }

  void close() {
    _cancel.cancel();
    _dio.close(force: true);
  }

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
    if (!translate || cues.isEmpty) return cues;
    final texts = await translateAll([
      for (final cue in cues) cue.text,
    ], options.outputLanguage);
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
    final response = await _dio.post<Map<String, dynamic>>(
      'audio/transcriptions',
      cancelToken: _cancel,
      data: FormData.fromMap({
        'model': config.speechModel.trim(),
        'response_format': 'verbose_json',
        if (language != 'auto' && language != 'und') 'language': language,
        'file': MultipartFile.fromBytes(
          encodeWav16(samples),
          filename: 'audio.wav',
          contentType: DioMediaType('audio', 'wav'),
        ),
      }),
    );
    return transcriptionCues(response.data!, start, end, language);
  }

  Future<List<String>> translateAll(List<String> texts, String target) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'chat/completions',
      cancelToken: _cancel,
      data: {
        'model': config.translationModel.trim(),
        'temperature': 0,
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
  final content =
      (choice['message'] as Map<String, dynamic>)['content'] as String;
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
