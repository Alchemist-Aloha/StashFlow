import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart' as mk;
import 'package:mockito/mockito.dart';
import 'package:stash_app_flutter/features/playback/domain/playback_item.dart';
import 'package:stash_app_flutter/features/playback/domain/playback_source.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_preloader.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_session_controller.dart';

import 'playend_behavior_test.mocks.dart';

class _Item implements PlaybackItem {
  const _Item(this.id);
  @override
  final String id;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Source implements PlaybackSource {
  const _Source(this.url);
  @override
  final String url;
  @override
  String get mimeType => 'video/mp4';
  @override
  String? get label => null;
}

class _Sources implements PlaybackSources<_Item> {
  Future<PlaybackSource?> Function(_Item item) onResolve = (item) async =>
      _Source('https://e.test/scene/${item.id}/stream');
  @override
  Future<PlaybackSource?> resolve(_Item item) => onResolve(item);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Streams extends Mock implements mk.PlayerStream {
  final durations = StreamController<Duration>.broadcast(sync: true);
  final errors = StreamController<String>.broadcast(sync: true);
  Future<void> close() => Future.wait([durations.close(), errors.close()]);
  @override
  Stream<Duration> get duration => durations.stream;
  @override
  Stream<String> get error => errors.stream;
}

void main() {
  late _Sources sources;
  late List<MockPlayer> players;
  late List<_Streams> streams;
  late PlaybackPreloader<_Item> preloader;
  late String settings;
  Duration? start;

  const url = 'https://e.test/scene/1/stream';

  setUp(() {
    sources = _Sources();
    players = [];
    streams = [];
    settings = 'a';
    start = const Duration(seconds: 60);
    preloader = PlaybackPreloader(
      sources,
      createSession: () {
        final player = MockPlayer();
        final stream = _Streams();
        addTearDown(stream.close);
        when(player.stream).thenReturn(stream);
        when(player.dispose()).thenAnswer((_) async {});
        players.add(player);
        streams.add(stream);
        return PlaybackSession(
          player: player,
          controller: MockVideoController(),
        );
      },
      open: (_, _, _, _) async {},
      startOf: (_) => start,
      settings: () => settings,
    );
  });

  test('hands over a matching player once and leaves it alone', () async {
    await preloader.start(const _Item('1'));
    streams.single.durations.add(const Duration(minutes: 1));
    final taken = preloader.take('1', url: url, start: start);
    expect(taken?.session.player, players.single);
    expect(taken?.loadMs, isNotNull);
    await taken!.opened;

    streams.single.errors.add('later error');
    preloader.cancel();
    expect(preloader.take('1', url: url, start: start), isNull);
    verifyNever(players.single.dispose());
  });

  for (final (name, mismatch) in [
    ('scene', () => preloader.take('2', url: url, start: start)),
    ('stream', () => preloader.take('1', url: '$url?x', start: start)),
    ('position', () => preloader.take('1', url: url, start: null)),
    (
      'settings',
      () {
        settings = 'b';
        return preloader.take('1', url: url, start: start);
      },
    ),
  ]) {
    test('disposes the player when the $name differs', () async {
      await preloader.start(const _Item('1'));
      expect(mismatch(), isNull);
      expect(preloader.itemId, isNull);
      verify(players.single.dispose()).called(1);
    });
  }

  test('a failed or abandoned item is not attempted again', () async {
    await preloader.start(const _Item('1'));
    streams.single.errors.add('refused');
    expect(preloader.itemId, '1');
    verify(players.single.dispose()).called(1);
    expect(preloader.take('1', url: url, start: start), isNull);

    await preloader.start(const _Item('2'));
    preloader.giveUp();
    expect(preloader.itemId, '2');
    verify(players.last.dispose()).called(1);
  });

  test('a cancelled lookup and a transcode open no player', () async {
    final lookup = Completer<PlaybackSource?>();
    sources.onResolve = (_) => lookup.future;
    final pending = preloader.start(const _Item('1'));
    preloader.cancel();
    lookup.complete(const _Source(url));
    await pending;

    for (final kind in ['mp4', 'webm', 'm3u8', 'mpd']) {
      sources.onResolve = (_) async => _Source('$url.$kind');
      await preloader.start(const _Item('1'));
    }
    expect(players, isEmpty);
  });

  group('a kept player', () {
    late MockPlayer player;
    late _Streams stream;
    late PlaybackSession session;

    setUp(() {
      player = MockPlayer();
      stream = _Streams();
      addTearDown(stream.close);
      when(player.stream).thenReturn(stream);
      when(player.dispose()).thenAnswer((_) async {});
      session = PlaybackSession(
        player: player,
        controller: MockVideoController(),
      );
    });

    Future<void> keep({Future<void> Function()? park}) => preloader.keep(
      '1',
      session,
      url: url,
      settings: 'a',
      start: start,
      park: (_, _) => park?.call() ?? Future.value(),
    );

    test('replaces what was opened ahead and is handed back', () async {
      await preloader.start(const _Item('2'));
      await keep();
      verify(players.single.dispose()).called(1);
      expect(preloader.isLoading, isFalse);
      expect(preloader.take('1', url: url, start: start)?.session, session);
      verifyNever(player.dispose());
    });

    test('is disposed when it fails, is dropped or cannot pause', () async {
      await keep();
      stream.errors.add('connection lost');
      verify(player.dispose()).called(1);
      expect(preloader.take('1', url: url, start: start), isNull);

      await keep();
      preloader.cancel();
      verify(player.dispose()).called(1);

      await keep(park: () async => throw StateError('gone'));
      verify(player.dispose()).called(1);
    });
  });

  test('is loading until the stream has a duration or fails', () async {
    expect(preloader.isLoading, isFalse);
    await preloader.start(const _Item('1'));
    expect(preloader.isLoading, isTrue);
    streams.single.durations.add(const Duration(minutes: 1));
    expect(preloader.isLoading, isFalse);
    await preloader.start(const _Item('2'));
    streams.last.errors.add('refused');
    expect(preloader.isLoading, isFalse);
  });
}
