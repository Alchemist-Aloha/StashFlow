import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/features/playback/data/repositories/stream_relay_io.dart';

void main() {
  const size = 6 * 1024 * 1024;
  final file = List.generate(size, (i) => (i * 31 + (i >> 8)) & 0xff);
  late HttpServer server;
  late List<String?> ranges;
  late List<String?> keys;
  late Future<void> Function(HttpRequest request, int from) respond;
  late HttpClient player;

  /// Holds back the rest of the start, as a distant server would.
  Completer<void>? rest;
  RelayedStream? relay;

  Future<void> partial(HttpRequest request, int from) async {
    final response = request.response
      ..statusCode = 206
      ..headers.set('Content-Range', 'bytes $from-${size - 1}/$size')
      ..headers.set('Content-Type', 'video/mp4')
      ..contentLength = size - from;
    for (var at = from; at < size; at += 65536) {
      if (from == 0 && at >= 1024 * 1024) await rest?.future;
      response.add(file.sublist(at, (at + 65536).clamp(0, size)));
      await response.flush();
    }
    await response.close();
  }

  setUp(() async {
    ranges = [];
    rest = null;
    keys = [];
    respond = partial;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final range = request.headers.value('range');
      ranges.add(range);
      keys.add(request.headers.value('ApiKey'));
      final [first, _] = range!.substring(6).split('-');
      final from = first.isEmpty
          ? size - int.parse(range.substring(7))
          : int.parse(first);
      try {
        await respond(request, from);
      } on Object {
        // The relay stopped reading.
      }
    });
    player = HttpClient();
  });

  tearDown(() async {
    relay?.close();
    player.close(force: true);
    await server.close(force: true);
  });

  String origin() => 'http://127.0.0.1:${server.port}/scene/1/stream';
  Future<RelayedStream> open({
    Duration startup = const Duration(seconds: 15),
  }) async => relay = (await relayStream(origin(), {
    'ApiKey': 'secret',
  }, startup: startup))!;

  Future<HttpClientResponse> ask(String url, int from) async {
    final request = await player.getUrl(Uri.parse(url));
    request
      ..followRedirects = false
      ..headers.set('Range', 'bytes=$from-');
    return request.close();
  }

  Future<List<int>> read(HttpClientResponse response) async => [
    await for (final chunk in response) ...chunk,
  ];

  test('serves a player that jumps to the end, back and to a resume', () async {
    rest = Completer();
    final url = (await open()).url;
    final head = await ask(url, 0);
    expect(head.statusCode, 206);
    expect(head.headers.value('Content-Range'), 'bytes 0-${size - 1}/$size');
    // The player leaves once it knows where the index is.
    final begun = <int>[];
    await for (final chunk in head) {
      begun.addAll(chunk);
      if (begun.length > 200000) break;
    }
    expect(begun, file.sublist(0, begun.length));

    expect(await read(await ask(url, size - 1000)), file.sublist(size - 1000));
    expect(ranges, hasLength(2), reason: 'both parts were already fetched');
    expect(await read(await ask(url, 5000000)), file.sublist(5000000));
    expect(ranges.last, 'bytes=5000000-');
    final again = await ask(url, 48);
    rest!.complete();
    expect(await read(again), file.sublist(48));
    expect(ranges, hasLength(3), reason: 'the start is still available');
    expect(keys.toSet(), {'secret'});
  });

  test('sends later seeks to the server itself', () async {
    final url = (await open(startup: Duration.zero)).url;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final response = await ask(url, 5000000);
    expect(response.statusCode, 302);
    expect(response.headers.value('Location'), origin());
  });

  test('waits for a server that answers after the start-up window', () async {
    respond = (request, from) async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await partial(request, from);
    };
    final opened = await open(startup: const Duration(milliseconds: 100));
    final response = await ask(opened.url, 0);
    expect(response.statusCode, 206);
    expect(await read(response), file);
  });

  for (final (name, answer) in [
    ('refuses', (HttpResponse r) => r.statusCode = 401),
    ('ignores ranges', (HttpResponse r) => r.statusCode = 200),
    (
      'redirects',
      (HttpResponse r) {
        r.statusCode = 302;
        r.headers.set('Location', 'http://elsewhere.test/login');
      },
    ),
  ]) {
    test('sends the player to a server that $name', () async {
      respond = (request, _) async {
        answer(request.response);
        await request.response.close();
      };
      final response = await ask((await open()).url, 0);
      expect(response.statusCode, 302);
      expect(response.headers.value('Location'), origin());
    });
  }

  test('a broken server stream does not look like the end', () async {
    respond = (request, from) async {
      final response = request.response
        ..statusCode = 206
        ..headers.set('Content-Range', 'bytes $from-${size - 1}/$size')
        ..contentLength = size - from
        ..add(file.sublist(from, from + 100000));
      // Too short, so this drops the connection.
      await response.close();
    };
    final response = await ask((await open()).url, 0);
    await expectLater(read(response), throwsA(isA<HttpException>()));
  });

  test('answers nobody without the address, or after closing', () async {
    final opened = await open();
    final guess = Uri.parse(opened.url).replace(path: '/guess').toString();
    await expectLater(ask(guess, 0), throwsA(isA<IOException>()));
    opened.close();
    await expectLater(ask(opened.url, 0), throwsA(isA<IOException>()));
  });
}
