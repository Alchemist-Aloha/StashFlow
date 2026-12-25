import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/vtt_service.dart';
import 'package:stash_app_flutter/core/utils/app_log_store.dart';

void main() {
  final server = Uri.parse('https://stash.test/graphql');
  const track = 'https://stash.test/track.vtt';
  const cue =
      'WEBVTT\n\n00:00:00.000 --> 00:00:01.000\n'
      'sheet.jpg#xywh=0,0,160,90\n';
  const auth = {'ApiKey': 'key'};

  for (final location in [
    '//foreign.test/sprites.vtt',
    'https://stash.test:444/sprites.vtt',
    'http://stash.test/sprites.vtt',
    'https://user:password@stash.test/sprites.vtt',
  ]) {
    test('stops before an unsafe second VTT redirect to $location', () async {
      final visited = <Uri>[];
      final service = VttService(
        server: server,
        apiKey: 'key',
        client: MockClient((request) async {
          expect(request.followRedirects, isFalse);
          visited.add(request.url);
          return http.Response(
            '',
            307,
            headers: {'location': visited.length == 1 ? '/first' : location},
          );
        }),
      );
      expect(await service.fetchSpriteInfo(track, auth), isNull);
      expect(visited, [
        Uri.parse('$track?apikey=key'),
        server.resolve('/first'),
      ]);
    });
  }

  test(
    'trusted redirects keep headers and resolve cues from the final track',
    () async {
      final service = VttService(
        server: server,
        apiKey: 'key',
        client: MockClient((request) async {
          expect(request.followRedirects, isFalse);
          expect(request.headers['ApiKey'], 'key');
          return switch (request.url.path) {
            '/track.vtt' => http.Response(
              '',
              302,
              headers: {'location': 'https://STASH.test:443/assets/vtt/index'},
            ),
            '/assets/vtt/index' => http.Response(
              '',
              308,
              headers: {'location': '../new.vtt'},
            ),
            '/assets/new.vtt' => http.Response(cue, 200),
            _ => fail('Unexpected redirect to ${request.url.path}'),
          };
        }),
      );
      final sprites = await service.fetchSpriteInfo(track, auth);
      expect(
        sprites!.single.url,
        'https://stash.test/assets/sheet.jpg?apikey=key',
      );
    },
  );

  test('VTT redirect loops stop and do not poison later loads', () async {
    var calls = 0;
    var looping = true;
    final service = VttService(
      server: server,
      client: MockClient((request) async {
        calls++;
        if (calls > 10) fail('Unbounded redirects');
        return looping
            ? http.Response('', 301, headers: {'location': track})
            : http.Response(cue, 200);
      }),
    );
    expect(await service.fetchSpriteInfo(track, auth), isNull);
    looping = false;
    expect(await service.fetchSpriteInfo(track, auth), hasLength(1));
  });

  test(
    'a hit promotes a track ahead of another track and misses share the bound',
    () async {
      final visited = <String>[];
      final service = VttService(
        server: server,
        maxCacheEntries: 2,
        client: MockClient((request) async {
          visited.add(request.url.path);
          return request.url.path == '/missing'
              ? http.Response('', 404)
              : http.Response(cue, 200);
        }),
      );
      for (final name in ['a', 'b', 'a', 'missing', 'a', 'b', 'missing']) {
        await service.fetchSpriteInfo('https://stash.test/$name', auth);
      }
      expect(visited, ['/a', '/b', '/missing', '/b', '/missing']);
    },
  );

  test(
    '404 hits do not extend expiry and concurrent retries share the new track',
    () async {
      var now = DateTime.utc(2026);
      var calls = 0;
      final service = VttService(
        server: server,
        now: () => now,
        client: MockClient(
          (request) async =>
              ++calls == 1 ? http.Response('', 404) : http.Response(cue, 200),
        ),
      );
      expect(await service.fetchSpriteInfo(track, auth), isEmpty);
      now = now.add(const Duration(seconds: 59));
      expect(await service.fetchSpriteInfo(track, auth), isEmpty);
      now = now.add(const Duration(seconds: 1));
      final results = await Future.wait([
        service.fetchSpriteInfo(track, auth),
        service.fetchSpriteInfo(track, auth),
      ]);
      expect(results, everyElement(hasLength(1)));
      now = now.add(const Duration(hours: 1));
      expect(await service.fetchSpriteInfo(track, auth), hasLength(1));
      expect(calls, 2);
    },
  );

  test('cache eviction cannot evict an in-flight track', () async {
    final pending = Completer<http.Response>();
    var calls = 0;
    final service = VttService(
      server: server,
      maxCacheEntries: 1,
      client: MockClient((request) {
        if (request.url.path == '/track.vtt') {
          calls++;
          return pending.future;
        }
        return Future.value(http.Response(cue, 200));
      }),
    );
    final first = service.fetchSpriteInfo(track, auth);
    await service.fetchSpriteInfo('https://stash.test/a', auth);
    await service.fetchSpriteInfo('https://stash.test/b', auth);
    final second = service.fetchSpriteInfo(track, auth);
    pending.complete(http.Response(cue, 200));
    expect(await Future.wait([first, second]), everyElement(hasLength(1)));
    expect(calls, 1);
  });

  test(
    'rejects foreign VTT and sprite origins before sending credentials',
    () async {
      final service = VttService(
        server: server,
        apiKey: 'key',
        client: MockClient((request) async {
          expect(request.url.host, server.host);
          return http.Response(
            [
              for (final file in [
                '//foreign.test/a',
                'http://stash.test/b',
                'https://stash.test:444/c',
                'relative.jpg',
              ])
                '00:00 --> 00:01\n$file#xywh=0,0,10,10\n',
            ].join('\n'),
            200,
          );
        }),
      );
      expect(
        await service.fetchSpriteInfo('https://foreign.test/t.vtt', {}),
        isNull,
      );
      final sprites = await service.fetchSpriteInfo(
        'https://stash.test/t.vtt',
        {},
      );
      expect(sprites!.single.url, 'https://stash.test/relative.jpg?apikey=key');
    },
  );
  test('VTT logs omit authenticated URLs and exception payloads', () async {
    final logger = AppLogStore.instance
      ..clear()
      ..isEnabled = true;
    addTearDown(() {
      logger
        ..isEnabled = false
        ..clear();
    });
    final service = VttService(
      server: Uri.parse('https://stash.test'),
      apiKey: 'secret-test-key',
      client: MockClient((request) async {
        expect(request.url.queryParameters['apikey'], 'secret-test-key');
        throw http.ClientException('failed to fetch ${request.url}');
      }),
    );
    expect(
      await service.fetchSpriteInfo('https://stash.test/thumbs.vtt', {}),
      isNull,
    );
    expect(logger.entries, isNotEmpty);
    final messages = logger.entries.map((entry) => entry.message).join('\n');
    expect(messages, isNot(contains('secret-test-key')));
    expect(messages, isNot(contains('https://stash.test')));
  });

  test('concurrent VTT loads share one HTTP request', () async {
    final responseCompleter = Completer<http.Response>();
    var requestCount = 0;
    final client = MockClient((request) {
      requestCount++;
      return responseCompleter.future;
    });
    final service = VttService(
      server: Uri.parse('https://example.com'),
      client: client,
    );

    final first = service.fetchSpriteInfo(
      'https://example.com/scene_thumbs.vtt',
      const {},
    );
    final second = service.fetchSpriteInfo(
      'https://example.com/scene_thumbs.vtt',
      const {},
    );

    await Future<void>.delayed(Duration.zero);
    expect(requestCount, 1);

    responseCompleter.complete(
      http.Response(
        'WEBVTT\n\n'
        '00:00:00.000 --> 00:00:10.000\n'
        'scene_sprite.jpg#xywh=0,0,160,90\n',
        200,
      ),
    );

    final results = await Future.wait([first, second]);
    expect(results[0], hasLength(1));
    expect(results[1], hasLength(1));
    expect(requestCount, 1);
  });

  test('non-404 VTT failures remain retryable', () async {
    var requestCount = 0;
    final client = MockClient((request) async {
      requestCount++;
      return http.Response('temporary failure', 500);
    });
    final service = VttService(
      server: Uri.parse('https://example.com'),
      client: client,
    );

    final first = await service.fetchSpriteInfo(
      'https://example.com/scene_thumbs.vtt',
      const {},
    );
    final second = await service.fetchSpriteInfo(
      'https://example.com/scene_thumbs.vtt',
      const {},
    );

    expect(first, isNull);
    expect(second, isNull);
    expect(requestCount, 2);
  });
}
