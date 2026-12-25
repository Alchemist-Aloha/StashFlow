import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_video_captions/offline_video_captions.dart';
import 'package:stash_app_flutter/features/playback/data/local_captions/openai_caption_client.dart';

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = options.path.endsWith('audio/transcriptions')
        ? {
            'text': 'hello there',
            'segments': [
              {'start': 0.5, 'end': 2.0, 'text': ' hello', 'no_speech_prob': 0},
              {'start': 2.0, 'end': 9.0, 'text': ' there'},
              {
                'start': 3.0,
                'end': 4.0,
                'text': ' noise',
                'no_speech_prob': 0.9,
              },
            ],
          }
        : {
            'choices': [
              {
                'message': {'content': '```json\n["hola", "allí"]\n```'},
              },
            ],
          };
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('transcribes, offsets, clips and translates a window', () async {
    final adapter = _Adapter();
    final client = OpenAiCaptionClient(
      const OpenAiCaptionConfig(enabled: true, baseUrl: 'https://x.test/v1'),
      'secret',
      dio: Dio()..httpClientAdapter = adapter,
    );
    final samples = Float32List(16000)..[10] = 0.5;
    final cues = await client.process(
      samples,
      const Duration(seconds: 8),
      const Duration(seconds: 16),
      const CaptionOptions(outputLanguage: 'es', bilingual: true),
      translate: true,
    );
    expect(cues.map((c) => c.text), ['hello\nhola', 'there\nallí']);
    expect(cues.first.start, const Duration(milliseconds: 8500));
    expect(cues.last.end, const Duration(seconds: 16));
    expect(
      adapter.requests.first.uri.toString(),
      'https://x.test/v1/audio/transcriptions',
    );
    expect(adapter.requests.first.headers['Authorization'], 'Bearer secret');
    expect(adapter.requests.first.followRedirects, isFalse);
  });

  test('skips silent windows without a request', () async {
    final adapter = _Adapter();
    final client = OpenAiCaptionClient(
      const OpenAiCaptionConfig(enabled: true),
      '',
      dio: Dio()..httpClientAdapter = adapter,
    );
    expect(
      await client.process(
        Float32List(1600),
        Duration.zero,
        const Duration(seconds: 8),
        const CaptionOptions(),
        translate: false,
      ),
      isEmpty,
    );
    expect(adapter.requests, isEmpty);
  });

  test('encodes a 16 kHz mono WAV header', () {
    final wav = encodeWav16(Float32List.fromList([1, -1]));
    expect(ascii.decode(wav.sublist(0, 4)), 'RIFF');
    final data = ByteData.sublistView(wav);
    expect(data.getUint32(24, Endian.little), 16000);
    expect(data.getInt16(44, Endian.little), 32767);
    expect(data.getInt16(46, Endian.little), -32767);
  });

  test('config rejects credentials in URL and round-trips', () {
    expect(
      const OpenAiCaptionConfig(baseUrl: 'https://u:p@x.test').isValid,
      isFalse,
    );
    const config = OpenAiCaptionConfig(
      enabled: true,
      baseUrl: 'http://lan:8000/v1',
    );
    expect(
      OpenAiCaptionConfig.parse(jsonEncode(config.toJson()))!.baseUrl,
      config.baseUrl,
    );
  });

  test('separate translation server gets only its own key', () async {
    final adapter = _Adapter();
    final client = OpenAiCaptionClient(
      const OpenAiCaptionConfig(
        enabled: true,
        baseUrl: 'http://asr.test/v1',
        translationBaseUrl: 'http://llm.test:8081/v1',
      ),
      'speech-key',
      translationApiKey: 'chat-key',
      dio: Dio()..httpClientAdapter = adapter,
    );
    await client.process(
      Float32List(16000)..[10] = 0.5,
      Duration.zero,
      const Duration(seconds: 8),
      const CaptionOptions(outputLanguage: 'es'),
      translate: true,
    );
    final [speech, chat] = adapter.requests;
    expect(speech.uri.toString(), 'http://asr.test/v1/audio/transcriptions');
    expect(speech.headers['Authorization'], 'Bearer speech-key');
    expect(chat.uri.toString(), 'http://llm.test:8081/v1/chat/completions');
    expect(chat.headers['Authorization'], 'Bearer chat-key');
    expect(chat.followRedirects, isFalse);
    client.close();
  });

  test('translation URL round-trips and is validated', () {
    const config = OpenAiCaptionConfig(
      enabled: true,
      translationBaseUrl: 'http://lan:8081/v1',
    );
    final parsed = OpenAiCaptionConfig.parse(jsonEncode(config.toJson()))!;
    expect(parsed.translationBaseUrl, 'http://lan:8081/v1');
    expect(parsed.chatBaseUrl, 'http://lan:8081/v1');
    expect(
      const OpenAiCaptionConfig().toJson(),
      isNot(contains('translation_url')),
    );
    expect(
      const OpenAiCaptionConfig().chatBaseUrl,
      'https://api.openai.com/v1',
    );
    expect(
      const OpenAiCaptionConfig(translationBaseUrl: 'ftp://x').isValid,
      isFalse,
    );
  });

  test('lists models, drops language then verbose_json on HTTP 400', () async {
    final adapter = _FormatAdapter();
    final client = OpenAiCaptionClient(
      const OpenAiCaptionConfig(enabled: true, baseUrl: 'https://x.test/v1'),
      'k',
      dio: Dio()..httpClientAdapter = adapter,
    );
    expect(await client.models(), ['gpt-4o-transcribe', 'whisper-1']);
    final samples = Float32List(16000)..[0] = 0.5;
    for (var i = 0; i < 2; i++) {
      final cues = await client.transcribe(
        samples,
        Duration.zero,
        const Duration(seconds: 8),
        'en',
      );
      expect(cues.single.text, 'hi');
    }
    // Two rejected requests teach the client; later windows go straight through.
    expect(adapter.formats, [
      'verbose_json+en',
      'verbose_json',
      'json',
      'json',
    ]);
  });

  test('disables thinking, and drops the controls after HTTP 400', () async {
    final bodies = <Map<String, dynamic>>[];
    final adapter = _ChatAdapter(bodies);
    final client = OpenAiCaptionClient(
      const OpenAiCaptionConfig(enabled: true, baseUrl: 'https://x.test/v1'),
      '',
      dio: Dio()..httpClientAdapter = adapter,
    );
    expect(await client.translateAll(['hi'], 'de'), ['hallo']);
    expect(await client.translateAll(['hi'], 'de'), ['hallo']);
    expect(bodies.first['reasoning_effort'], 'none');
    expect(bodies.first['chat_template_kwargs'], {'enable_thinking': false});
    // One rejection teaches the client; later windows skip the controls.
    expect(bodies.skip(1).map((b) => b.containsKey('reasoning_effort')), [
      false,
      false,
    ]);
  });

  test('inline think blocks do not hide the translation array', () {
    expect(
      parseTranslations({
        'choices': [
          {
            'message': {'content': '<think>maybe ["x"]?</think>\n["hallo"]'},
          },
        ],
      }),
      ['hallo'],
    );
  });

  test('missing chat endpoint reports translation unavailable', () async {
    final client = OpenAiCaptionClient(
      const OpenAiCaptionConfig(enabled: true, baseUrl: 'https://x.test/v1'),
      '',
      dio: Dio()..httpClientAdapter = _FormatAdapter(),
    );
    await expectLater(
      client.process(
        Float32List(16000)..[0] = 0.5,
        Duration.zero,
        const Duration(seconds: 8),
        const CaptionOptions(outputLanguage: 'de'),
        translate: true,
      ),
      throwsA(isA<CaptionTranslationUnavailable>()),
    );
  });
}

class _FormatAdapter implements HttpClientAdapter {
  final formats = <String>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    ResponseBody json(Object body, int status) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
    if (options.path.endsWith('models')) {
      return json({
        'data': [
          {'id': 'whisper-1'},
          {'id': 'gpt-4o-transcribe'},
        ],
      }, 200);
    }
    if (options.path.endsWith('chat/completions')) return json({}, 404);
    final fields = {
      for (final f in (options.data as FormData).fields) f.key: f.value,
    };
    final format = fields['response_format']!;
    final language = fields['language'];
    formats.add(language == null ? format : '$format+$language');
    return language != null || format == 'verbose_json'
        ? json({
            'error': {'message': 'unsupported option'},
          }, 400)
        : json({'text': 'hi'}, 200);
  }

  @override
  void close({bool force = false}) {}
}

/// Rejects thinking controls like OpenAI does for non-reasoning models.
class _ChatAdapter implements HttpClientAdapter {
  _ChatAdapter(this.bodies);
  final List<Map<String, dynamic>> bodies;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = options.data as Map<String, dynamic>;
    bodies.add(body);
    final rejected = body.containsKey('chat_template_kwargs');
    return ResponseBody.fromString(
      jsonEncode(
        rejected
            ? {
                'error': {'message': 'Unrecognized request argument'},
              }
            : {
                'choices': [
                  {
                    'message': {'content': '["hallo"]'},
                  },
                ],
              },
      ),
      rejected ? 400 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
