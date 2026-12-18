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
}
