import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:stash_app_flutter/features/playback/data/repositories/playback_media.dart';
import 'package:stash_app_flutter/features/playback/data/repositories/stash_player.dart';

/// Requires libmpv: `flutter test --dart-define=RUN_NATIVE_PLAYER=true`.
const _native = bool.fromEnvironment('RUN_NATIVE_PLAYER');

void main() {
  test('classifies only MP4/WebM transcodes as live', () {
    const base = 'http://h/scene/7';
    expect(isLiveTranscode('$base/stream.mp4?resolution=LOW'), isTrue);
    expect(isLiveTranscode('$base/stream.webm'), isTrue);
    expect(isLiveTranscode('$base/stream'), isFalse);
    expect(isLiveTranscode('$base/stream.m3u8'), isFalse);
    expect(isLiveTranscode('$base/stream.mpd'), isFalse);
  });

  group('live transcodes', () {
    late HttpServer server;
    late List<Uri> requests;
    late StashPlayer player;

    /// mpv may probe or retry, so match on content rather than order.
    Future<Uri> waitFor(bool Function(Uri) matches) async {
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (DateTime.now().isBefore(deadline)) {
        final hit = requests.where(matches).firstOrNull;
        if (hit != null) return hit;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      throw TimeoutException('no matching request in $requests');
    }

    setUp(() async {
      MediaKit.ensureInitialized();
      requests = [];
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        requests.add(request.uri);
        request.response.statusCode = 404;
        await request.response.close();
      });
      player = StashPlayer();
    });

    tearDown(() async {
      await player.dispose();
      await server.close(force: true);
    });

    String url(String path) => 'http://127.0.0.1:${server.port}/scene/7/$path';

    test('opens at start= and reports scene time and duration', () async {
      await player.open(
        createPlaybackMedia(
          url('stream.mp4?resolution=LOW'),
          start: const Duration(seconds: 30),
          duration: const Duration(minutes: 10),
        ),
        play: false,
      );

      final uri = await waitFor((u) => u.path.endsWith('stream.mp4'));
      expect(uri.queryParameters['start'], '30.000');
      expect(uri.queryParameters['resolution'], 'LOW');
      expect(player.state.position, const Duration(seconds: 30));
      expect(player.state.duration, const Duration(minutes: 10));
    });

    test('seeking reopens the transcode at the target', () async {
      await player.open(
        createPlaybackMedia(url('stream.webm'), duration: Duration.zero),
        play: false,
      );
      await waitFor((u) => u.queryParameters['start'] == '0.000');

      await player.seek(const Duration(seconds: 90, milliseconds: 500));

      await waitFor((u) => u.queryParameters['start'] == '90.500');
      expect(player.liveOffset, const Duration(seconds: 90, milliseconds: 500));
      expect(
        player.state.position,
        const Duration(seconds: 90, milliseconds: 500),
      );
    });

    test('reports the original address of a relayed stream', () async {
      final shown = <Playlist>[];
      final events = player.stream.playlist.listen(shown.add);
      await player.open(createPlaybackMedia(url('stream')), play: false);
      final now = player.state.playlist;
      await waitFor((u) => u.path.endsWith('/stream'));
      await events.cancel();
      // mpv empties the list once this server's 404 reaches it.
      expect(
        [now, ...shown].expand((list) => list.medias).map((m) => m.uri).toSet(),
        {url('stream')},
      );
    });

    test('seekable sources pass through without an offset', () async {
      await player.open(
        createPlaybackMedia(
          url('stream.mp4'),
          start: const Duration(seconds: 30),
        ),
        play: false,
      );
      await player.open(createPlaybackMedia(url('stream')), play: false);

      final uri = await waitFor((u) => u.path.endsWith('/stream'));
      expect(uri.queryParameters.containsKey('start'), isFalse);
      expect(player.liveOffset, Duration.zero);
      expect(player.state.position, lessThan(const Duration(seconds: 1)));
    });
  }, skip: !_native);

  test(
    'a subtitle elsewhere does not receive the headers of its video',
    () async {
      MediaKit.ensureInitialized();
      final keys = <String?>[];
      final other = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => other.close(force: true));
      other.listen((request) async {
        keys.add(request.headers.value('apikey'));
        request.response.write('WEBVTT\n\n00:00.000 --> 00:09.000\nhello\n');
        await request.response.close();
      });
      List<int> u32(int value) => (ByteData(
        4,
      )..setUint32(0, value, Endian.little)).buffer.asUint8List();
      // One second of silent 8 kHz mono 16-bit PCM.
      final wav = [
        ...'RIFF'.codeUnits, ...u32(36 + 16000), //
        ...'WAVEfmt '.codeUnits, ...u32(16), 1, 0, 1, 0, //
        ...u32(8000), ...u32(16000), 2, 0, 16, 0, //
        ...'data'.codeUnits, ...u32(16000), ...Uint8List(16000),
      ];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response.add(wav);
        await request.response.close();
      });
      final base = 'http://127.0.0.1:${server.port}';
      Completer<void>? slow;
      final player = StashPlayer(
        configuration: const PlayerConfiguration(vo: 'null'),
        prepareRequest:
            (url, {headers, previousCookie, recovers = false}) async {
              if (url.startsWith(base)) await slow?.future;
              return (
                url: url,
                headers: url.startsWith(base)
                    ? headers!
                    : const <String, String>{},
                renewed: false,
              );
            },
      );
      addTearDown(player.dispose);
      await (player.platform! as NativePlayer).setProperty('ao', 'null');
      await player.open(
        createPlaybackMedia('$base/a.wav', httpHeaders: const {'ApiKey': 'k'}),
        play: false,
      );
      final track = SubtitleTrack.uri('http://127.0.0.1:${other.port}/en.vtt');
      await player.setSubtitleTrack(track).timeout(const Duration(seconds: 10));
      expect(keys, [null]);
      expect(player.state.track.subtitle, track);

      // Also when chosen before a later video knows its headers.
      await player.open(createPlaybackMedia('${track.id}?none'), play: false);
      keys.clear();
      slow = Completer<void>();
      final opening = player.open(
        createPlaybackMedia('$base/a.wav', httpHeaders: const {'ApiKey': 'k'}),
        play: false,
      );
      final selecting = player.setSubtitleTrack(track);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      slow.complete();
      await opening;
      await selecting.timeout(const Duration(seconds: 10));
      expect(keys, isNotEmpty);
      expect(keys.nonNulls, isEmpty);
    },
    skip: !_native,
  );
}
