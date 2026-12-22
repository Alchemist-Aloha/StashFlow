import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_audio_focus.dart';
import 'package:dart_cast/dart_cast.dart' as dc;
import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:stash_app_flutter/core/utils/pip_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../support/preferences_fixture.dart';

import 'package:media_kit/media_kit.dart' as mk;
import 'package:media_kit_video/media_kit_video.dart';

import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_queue_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_playlist_paging.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_view_mode.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_playback_position_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/data/services/cast_service.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/stream_resolver.dart';
import 'package:stash_app_flutter/core/utils/media_handler.dart';

import 'playend_behavior_test.mocks.dart';

@GenerateMocks([GraphQLSceneRepository, mk.Player, VideoController])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late MockGraphQLSceneRepository mockRepo;
  late MockPlayer mockPlayer;
  late MockVideoController mockVideoController;
  late StreamController<bool> playingStream;
  late StreamController<Duration> positionStream;
  late StreamController<Duration> durationStream;
  late StreamController<bool> completedStream;
  StreamChoice? resolvedChoice;
  Completer<StreamChoice?>? pendingResolution;
  late Future<bool> Function() loadPlaylistPage;
  late _FakeAudioFocus audioFocus;

  setUp(() async {
    seedPreferences({});
    final sharedPrefs = await openPreferences();

    mockRepo = MockGraphQLSceneRepository();
    mockPlayer = MockPlayer();
    mockVideoController = MockVideoController();

    playingStream = StreamController<bool>.broadcast();
    positionStream = StreamController<Duration>.broadcast();
    durationStream = StreamController<Duration>.broadcast();
    completedStream = StreamController<bool>.broadcast();
    resolvedChoice = null;
    pendingResolution = null;
    loadPlaylistPage = () async => false;
    mediaHandler = StashMediaHandler();
    audioFocus = _FakeAudioFocus();

    final playerStream = CustomPlayerStream(
      playingStream.stream,
      completedStream.stream,
      positionStream.stream,
      durationStream.stream,
    );

    when(mockPlayer.stream).thenReturn(playerStream);
    when(mockPlayer.state).thenReturn(PlayerStateData());
    when(mockVideoController.player).thenReturn(mockPlayer);

    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
        playbackAudioFocusProvider.overrideWithValue(audioFocus),
        sceneRepositoryProvider.overrideWithValue(mockRepo),
        streamResolverProvider.overrideWithValue(
          (scene) => pendingResolution?.future ?? Future.value(resolvedChoice),
        ),
        castServiceProvider.overrideWith(_FakeAppCastService.new),
        playerStateProvider.overrideWith(_RecordingPlayerState.new),
        playlistPageLoaderProvider.overrideWithValue((_) => loadPlaylistPage()),
      ],
    );
  });

  tearDown(() async {
    final closing = [
      playingStream.close(),
      positionStream.close(),
      durationStream.close(),
      completedStream.close(),
    ];
    container.dispose();
    mediaHandler = null;
    await Future.wait(closing);
  });

  // Helper to create a Scene
  Scene createTestScene(String id) {
    return Scene(
      id: id,
      title: 'Scene $id',
      date: DateTime.now(),
      rating100: 0,
      oCounter: 0,
      organized: false,
      interactive: false,
      resumeTime: 0,
      playCount: 0,
      playDuration: 0,
      files: [],
      paths: const ScenePaths(screenshot: '', preview: '', stream: ''),
      urls: [],
      studioId: 's1',
      studioName: 'Studio 1',
      studioImagePath: '',
      performerIds: [],
      performerNames: [],
      performerImagePaths: [],
      tagIds: [],
      tagNames: [],
    );
  }

  test(
    'subtitle choice follows the scenes and reverts when loading fails',
    () async {
      const captions = [
        VideoCaption(languageCode: 'en', captionType: 'srt'),
        VideoCaption(languageCode: 'de', captionType: 'vtt'),
      ];
      Scene captioned(String id, List<VideoCaption> captions) =>
          createTestScene(id).copyWith(
            captions: captions,
            paths: ScenePaths(
              screenshot: '',
              preview: '',
              stream: '',
              caption: 'https://stash.test/scene/$id/caption',
            ),
          );
      final notifier = container.read(playerStateProvider.notifier);
      (String?, String?) selection() {
        final state = container.read(playerStateProvider);
        return (state.selectedSubtitleLanguage, state.selectedSubtitleType);
      }

      Future<void> attach(Scene scene) =>
          notifier.attachController(scene, mockPlayer, mockVideoController);

      // The default language applies until the viewer picks a track.
      await attach(captioned('1', captions));
      expect(selection(), ('none', null));
      notifier.setDefaultSubtitleLanguage('en');
      await attach(captioned('2', captions));
      expect(selection(), ('en', 'srt'));
      verify(
        mockPlayer.setSubtitleTrack(
          mk.SubtitleTrack.uri(
            'https://stash.test/scene/2/caption?lang=en&type=srt',
          ),
        ),
      ).called(1);

      when(mockPlayer.setSubtitleTrack(any))
          .thenAnswer((_) async => throw Exception('unavailable'));
      await notifier.setSubtitle('de', captionType: 'vtt');
      expect(selection(), ('en', 'srt'));

      when(mockPlayer.setSubtitleTrack(any)).thenAnswer((_) async {});
      await notifier.setSubtitle('de', captionType: 'vtt');
      clearInteractions(mockPlayer);
      await attach(captioned('3', const []));
      expect(selection(), ('de', 'vtt'));
      verifyNever(mockPlayer.setSubtitleTrack(any));
      await attach(
        captioned('4', const [
          VideoCaption(languageCode: 'de', captionType: 'srt'),
        ]),
      );
      expect(selection(), ('de', 'srt'));
    },
  );

  test(
    'publishes playback ticks and retains positions across stop and next scene',
    () async {
      final scene = createTestScene('live');
      final notifier = container.read(playerStateProvider.notifier);
      when(mockPlayer.state).thenReturn(
        PlayerStateData(
          position: const Duration(seconds: 10),
          duration: const Duration(seconds: 100),
        ),
      );
      await notifier.attachController(scene, mockPlayer, mockVideoController);
      final progress = scenePlaybackPositionProvider(scene.id);
      expect(container.read(progress), 10);

      for (final seconds in [40, 15, 0, 100]) {
        when(mockPlayer.state).thenReturn(
          PlayerStateData(
            position: Duration(seconds: seconds),
            duration: const Duration(seconds: 100),
          ),
        );
        positionStream.add(Duration(seconds: seconds));
        await Future<void>.delayed(Duration.zero);
        expect(container.read(progress), seconds.toDouble());
      }

      notifier.stop();
      await Future<void>.delayed(Duration.zero);
      expect(container.read(progress), 100);
      expect(container.read(playerStateProvider).activeScene, isNull);

      when(mockPlayer.state).thenReturn(
        PlayerStateData(
          position: const Duration(seconds: 25),
          duration: const Duration(seconds: 100),
        ),
      );
      await notifier.attachController(
        createTestScene('next'),
        mockPlayer,
        mockVideoController,
      );
      expect(container.read(scenePlaybackPositionProvider('next')), 25);
      expect(container.read(progress), 100);
    },
  );

  test(
    'cast progress wins over paused local ticks and survives stopping',
    () async {
      final notifier = container.read(playerStateProvider.notifier);
      when(mockPlayer.state).thenReturn(
        PlayerStateData(
          position: const Duration(seconds: 10),
          duration: const Duration(seconds: 100),
        ),
      );
      await notifier.attachController(
        createTestScene('cast'),
        mockPlayer,
        mockVideoController,
      );
      final cast =
          container.read(castServiceProvider.notifier) as _FakeAppCastService;
      cast.activate();
      cast.setRemotePosition(const Duration(seconds: 70));
      await Future<void>.delayed(Duration.zero);
      final progress = scenePlaybackPositionProvider('cast');
      expect(container.read(progress), 70);

      positionStream.add(const Duration(seconds: 10));
      await Future<void>.delayed(Duration.zero);
      expect(container.read(progress), 70);

      notifier.stop();
      await Future<void>.delayed(Duration.zero);
      expect(container.read(progress), 70);
    },
  );

  for (final enterThroughApp in [false, true]) {
    test(
      'Android PiP follows metadata and replacement without repeated updates (app entry: $enterThroughApp)',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        const channel = MethodChannel('stash_app_flutter/pip');
        final calls = <MethodCall>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              // Auto-PiP arming is covered separately.
              if (call.method != 'setAutoPip') calls.add(call);
              return true;
            });
        addTearDown(() {
          PipMode.isInPipMode.value = false;
          debugDefaultTargetPlatformOverride = null;
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null);
        });
        final notifier = container.read(playerStateProvider.notifier);
        when(mockPlayer.state).thenReturn(
          PlayerStateData(
            videoParams: const mk.VideoParams(dw: 1080, dh: 1920),
          ),
        );
        await notifier.attachController(
          createTestScene('portrait'),
          mockPlayer,
          mockVideoController,
        );
        if (enterThroughApp) {
          notifier.didChangeAppLifecycleState(AppLifecycleState.paused);
          expect(await notifier.requestEnterPip(), isTrue);
        } else {
          PipMode.isInPipMode.value = true;
        }
        await Future<void>.delayed(Duration.zero);
        expect(
          calls.single.method,
          enterThroughApp
              ? 'enterPictureInPicture'
              : 'updatePictureInPictureAspectRatio',
        );
        expect(calls.single.arguments, {'numerator': 563, 'denominator': 1000});

        positionStream.add(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        expect(calls, hasLength(1));

        final nextPlayer = MockPlayer();
        final nextController = MockVideoController();
        when(nextPlayer.stream).thenReturn(mockPlayer.stream);
        when(nextController.player).thenReturn(nextPlayer);
        when(nextPlayer.state).thenReturn(PlayerStateData());
        await notifier.attachController(
          createTestScene('next'),
          nextPlayer,
          nextController,
        );
        positionStream.add(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        expect(
          calls,
          hasLength(1),
          reason: 'unknown dimensions retain the previous ratio',
        );

        when(nextPlayer.state).thenReturn(
          PlayerStateData(
            videoParams: const mk.VideoParams(dw: 1920, dh: 1080),
          ),
        );
        positionStream.add(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        expect(calls, hasLength(2));
        expect(calls.last.arguments, {'numerator': 1778, 'denominator': 1000});
        expect(container.read(playerStateProvider).isInPipMode, isTrue);
      },
    );
  }

  test('same-controller TikTok handoff transfers completion without restarting playback', () async {
    final scenes = [createTestScene('1'), createTestScene('2')];
    container.read(playbackQueueProvider.notifier).setSequence(scenes, 0);
    resolvedChoice = const StreamChoice(
      url: 'https://example.test/2.mp4',
      mimeType: 'video/mp4',
    );
    final notifier = container.read(playerStateProvider.notifier);
    await notifier.attachController(
      scenes.first,
      mockPlayer,
      mockVideoController,
      streamSource: 'tiktok-promotion',
    );
    await notifier.attachController(
      scenes.first,
      mockPlayer,
      mockVideoController,
      streamSource: 'tiktok-handoff',
    );
    expect(container.read(playerStateProvider).streamSource, 'tiktok-handoff');
    expect(container.read(playerStateProvider).viewMode, PlayerViewMode.inline);
    verifyNever(mockPlayer.pause());
    verifyNever(mockPlayer.dispose());
    final navigation = <String>[];
    container.listen(
      playerStateProvider.select((s) => s.navigationReplacementPath),
      (_, path) {
        if (path != null) navigation.add(path);
      },
    );
    notifier.setPlayEndBehavior(VideoEndBehavior.next);
    completedStream.add(true);
    completedStream.add(true);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(container.read(playbackQueueProvider).currentIndex, 1);
    expect(container.read(playerStateProvider).activeScene?.id, '2');
    expect(navigation, ['/scenes/scene/2']);
  });

  for (final presentation in ['feed', 'inline', 'fullscreen', 'pip']) {
    test(
      'promoted TikTok completion belongs to the visible $presentation presentation',
      () async {
        final scenes = [createTestScene('1'), createTestScene('2')];
        container.read(playbackQueueProvider.notifier).setSequence(scenes, 0);
        resolvedChoice = const StreamChoice(
          url: 'https://example.test/2.mp4',
          mimeType: 'video/mp4',
        );
        final notifier = container.read(playerStateProvider.notifier);
        await notifier.attachController(
          scenes.first,
          mockPlayer,
          mockVideoController,
          streamSource: 'tiktok-promotion',
        );
        if (presentation == 'pip') {
          PipMode.isInPipMode.value = true;
          addTearDown(() => PipMode.isInPipMode.value = false);
        } else if (presentation != 'feed') {
          notifier.setViewMode(
            presentation == 'fullscreen'
                ? PlayerViewMode.fullscreen
                : PlayerViewMode.inline,
          );
          if (presentation == 'fullscreen') notifier.setFullScreen(true);
        }
        notifier.setPlayEndBehavior(VideoEndBehavior.next);
        completedStream.add(true);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(
          container.read(playerStateProvider).activeScene?.id,
          presentation == 'feed' ? '1' : '2',
        );
        expect(
          container.read(playbackQueueProvider).currentIndex,
          presentation == 'feed' ? 0 : 1,
        );
        if (presentation == 'fullscreen') {
          expect(container.read(playerStateProvider).isFullScreen, isTrue);
        }
        if (presentation == 'pip') {
          expect(container.read(playerStateProvider).isInPipMode, isTrue);
        }
      },
    );
  }

  for (final next in [true, false]) {
    test(
      'in-flight ${next ? 'next' : 'previous'} commits to its original queue without corrupting a newly selected queue',
      () async {
        final scenes = [for (var i = 1; i <= 3; i++) createTestScene('$i')];
        final queue = container.read(playbackQueueProvider.notifier);
        queue.setSequence(scenes, next ? 0 : 2);
        pendingResolution = Completer<StreamChoice?>();
        final notifier = container.read(playerStateProvider.notifier);
        await notifier.attachController(
          scenes[next ? 0 : 2],
          mockPlayer,
          mockVideoController,
        );
        final navigation = next ? notifier.playNext() : notifier.playPrevious();
        // The same target can be selected from another contextual queue while
        // native startup is pending. Its position need not match the old queue.
        queue.setSequence([scenes[1], scenes.first], 0, queueId: 'other');
        pendingResolution!.complete(
          const StreamChoice(
            url: 'https://example.test/2.mp4',
            mimeType: 'video/mp4',
          ),
        );
        await navigation;
        expect(container.read(playerStateProvider).activeScene?.id, '2');
        expect(queue.state.activeQueueId, 'other');
        expect(queue.state.currentIndex, 0);
        expect(queue.state.queues[PlaybackQueueIds.main]!.currentIndex, 1);
      },
    );
  }

  test('stepping resumes where each scene was last left', () async {
    final scenes = [
      for (final (id, resume) in [('1', 0.0), ('2', 60.0), ('3', 95.0)])
        createTestScene(id).copyWith(
          resumeTime: resume,
          files: [
            const SceneFile(
              format: null,
              width: null,
              height: null,
              videoCodec: null,
              audioCodec: null,
              bitRate: null,
              duration: 100,
              frameRate: null,
            ),
          ],
        ),
    ];
    resolvedChoice = const StreamChoice(
      url: 'https://example.test/stream.mp4',
      mimeType: 'video/mp4',
    );
    container.read(playbackQueueProvider.notifier).setSequence(scenes, 0);
    final notifier =
        container.read(playerStateProvider.notifier) as _RecordingPlayerState;
    Future<void> tick(int seconds) async {
      when(mockPlayer.state).thenReturn(
        PlayerStateData(
          position: Duration(seconds: seconds),
          duration: const Duration(seconds: 100),
        ),
      );
      positionStream.add(Duration(seconds: seconds));
      await Future<void>.delayed(Duration.zero);
    }

    await tick(0);
    await notifier.attachController(scenes[0], mockPlayer, mockVideoController);
    await tick(0);
    // Loading at zero must not count as a position.
    expect(container.read(scenePlaybackPositionProvider('1')), isNull);
    await tick(40);

    await notifier.playNext();
    await notifier.playNext();
    // Too close to the end: starts over instead of finishing at once.
    expect(notifier.starts, [('2', const Duration(seconds: 60)), ('3', null)]);

    // The queue's copies are stale by now; this session's position wins.
    notifier.starts.clear();
    await notifier.playPrevious();
    await notifier.playPrevious();
    expect(notifier.starts, [
      ('2', const Duration(seconds: 60)),
      ('1', const Duration(seconds: 40)),
    ]);

    notifier.starts.clear();
    notifier.setResumePlayPosition(false);
    await notifier.playNext();
    expect(notifier.starts, [('2', null)]);
  });

  test('a slow progress save does not hold up Next', () async {
    final save = Completer<void>();
    when(
      mockRepo.saveSceneActivity(
        any,
        resumeTime: anyNamed('resumeTime'),
        playDuration: anyNamed('playDuration'),
      ),
    ).thenAnswer((_) => save.future);
    when(mockPlayer.state).thenReturn(
      PlayerStateData(playing: true, position: const Duration(seconds: 30)),
    );
    resolvedChoice = const StreamChoice(
      url: 'https://example.test/stream',
      mimeType: 'video/mp4',
    );
    final scenes = [createTestScene('1'), createTestScene('2')];
    container.read(playbackQueueProvider.notifier).setSequence(scenes, 0);
    final notifier = container.read(playerStateProvider.notifier);
    await notifier.attachController(scenes[0], mockPlayer, mockVideoController);

    expect(await notifier.playNext(), isTrue);
    expect(container.read(playerStateProvider).activeScene?.id, '2');
    expect(save.isCompleted, isFalse);
    verify(
      mockRepo.saveSceneActivity(
        '1',
        resumeTime: 30,
        playDuration: anyNamed('playDuration'),
      ),
    ).called(1);
  });

  group('preloading', () {
    late List<Scene> scenes;
    late PlayerState notifier;

    Future<void> tick({int buffer = 0, bool video = true}) async {
      final data = PlayerStateData(
        playing: true,
        position: const Duration(seconds: 5),
        duration: const Duration(seconds: 100),
        buffer: Duration(seconds: buffer),
        width: video ? 1280 : null,
      );
      when(mockPlayer.state).thenReturn(data);
      positionStream.add(data.position);
      await Future<void>.delayed(Duration.zero);
    }

    Future<void> open(String url) async {
      resolvedChoice = StreamChoice(url: url, mimeType: 'video/mp4');
      scenes = [for (var i = 1; i <= 3; i++) createTestScene('$i')];
      container.read(playbackQueueProvider.notifier).setSequence(scenes, 0);
      notifier = container.read(playerStateProvider.notifier);
      await notifier.attachController(
        scenes[0],
        mockPlayer,
        mockVideoController,
      );
    }

    test('waits for a buffer, then Next takes the opened player', () async {
      await open('https://example.test/scene/stream');
      await tick(buffer: 60, video: false);
      expect(notifier.nextPreloader.itemId, isNull, reason: 'no frame yet');
      await tick(buffer: 8);
      expect(notifier.nextPreloader.itemId, isNull, reason: 'thin buffer');
      await tick(buffer: 20);
      expect(notifier.nextPreloader.itemId, '2');

      expect(await notifier.playNext(), isTrue);
      final state = container.read(playerStateProvider);
      expect(state.activeScene?.id, '2');
      expect(state.prewarmSucceeded, isTrue);
      expect(notifier.nextPreloader.itemId, isNull);
    });

    test('drops the player when its scene is no longer next', () async {
      await open('https://example.test/scene/stream');
      await tick(buffer: 20);
      expect(notifier.nextPreloader.itemId, '2');
      container.read(playbackQueueProvider.notifier).setSequence([
        scenes[0],
        scenes[2],
      ], 0);
      await tick(buffer: 20);
      expect(notifier.nextPreloader.itemId, '3');
      notifier.stop();
      expect(notifier.nextPreloader.itemId, isNull);
    });

    test('a transcode is not opened ahead', () async {
      await open('https://example.test/scene/stream.mp4');
      await tick(buffer: 20);
      expect(notifier.nextPreloader.itemId, '2');
      expect(await notifier.playNext(), isTrue);
      final state = container.read(playerStateProvider);
      expect(state.activeScene?.id, '2');
      expect(state.prewarmAttempted, isNull);
    });
  });

  group('past the last loaded scene', () {
    late List<Completer<bool>> pages;
    late PlaybackQueue queue;
    late PlayerState player;

    void extendTo(int count) => queue.setSequence([
      for (var i = 1; i <= count; i++) createTestScene('$i'),
    ], -1);

    Future<void> playLast() async {
      pages = [];
      loadPlaylistPage = () {
        pages.add(Completer<bool>());
        return pages.last.future;
      };
      resolvedChoice = const StreamChoice(
        url: 'https://example.com/next.mp4',
        mimeType: 'video/mp4',
        label: 'Direct',
      );
      queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence([createTestScene('1')], 0);
      player = container.read(playerStateProvider.notifier);
      await player.attachController(
        createTestScene('1'),
        mockPlayer,
        mockVideoController,
      );
      await Future<void>.delayed(Duration.zero);
      expect(pages, hasLength(1));
    }

    test('the next page loads ahead, so Next needs no request', () async {
      await playLast();
      // One reload of a longer retained queue may add nothing yet.
      pages.last.complete(true);
      await Future<void>.delayed(Duration.zero);
      expect(pages, hasLength(2));
      extendTo(3);
      pages.last.complete(true);
      await Future<void>.delayed(Duration.zero);

      expect(await player.playNext(), isTrue);
      expect(container.read(playerStateProvider).activeScene?.id, '2');
      expect(pages, hasLength(2));
    });

    test('stepping retries a failed page, then stops at the end', () async {
      await playLast();
      pages.last.completeError(Exception('offline'));
      await Future<void>.delayed(Duration.zero);

      final next = player.playNext();
      await Future<void>.delayed(Duration.zero);
      expect(pages, hasLength(2));
      pages.last.complete(false);
      expect(await next, isFalse);
      expect(container.read(playerStateProvider).activeScene?.id, '1');
    });

    test('steps share one request and a newer pick wins', () async {
      await playLast();
      final steps = [player.playNext(), player.playNext()];
      await Future<void>.delayed(Duration.zero);
      expect(pages, hasLength(1));
      await player.attachController(
        createTestScene('picked'),
        mockPlayer,
        mockVideoController,
      );
      extendTo(3);
      pages.last.complete(true);
      expect(await Future.wait(steps), [false, false]);
      expect(container.read(playerStateProvider).activeScene?.id, 'picked');
    });
  });

  test('only the newest startScene request plays', () async {
    final scenes = [createTestScene('1'), createTestScene('2')];
    const choice = StreamChoice(
      url: 'https://example.test/stream.mp4',
      mimeType: 'video/mp4',
    );
    final notifier = container.read(playerStateProvider.notifier);
    final slow = pendingResolution = Completer<StreamChoice?>();
    final first = notifier.startScene(
      scenes[0],
      source: 'test',
      isWanted: () => true,
    );
    pendingResolution = null;
    resolvedChoice = choice;
    expect(
      await notifier.startScene(
        scenes[1],
        source: 'test',
        isWanted: () => true,
      ),
      isTrue,
    );
    slow.complete(choice);
    expect(await first, isFalse);
    expect(container.read(playerStateProvider).activeScene?.id, '2');
    expect(
      await notifier.startScene(
        scenes[0],
        source: 'test',
        isWanted: () => false,
      ),
      isFalse,
    );
    expect(container.read(playerStateProvider).activeScene?.id, '2');
  });

  test(
    'a page showing another scene steps from that scene and follows',
    () async {
      final scenes = [for (var i = 1; i <= 4; i++) createTestScene('$i')];
      container.read(playbackQueueProvider.notifier).setSequence(scenes, 3);
      resolvedChoice = const StreamChoice(
        url: 'https://example.test/stream.mp4',
        mimeType: 'video/mp4',
      );
      final notifier = container.read(playerStateProvider.notifier);
      await notifier.attachController(
        scenes[3],
        mockPlayer,
        mockVideoController,
      );
      notifier.setMiniPlayerVisible(true);
      final navigation = <String>[];
      container.listen(
        playerStateProvider.select((s) => s.navigationReplacementPath),
        (_, path) {
          if (path != null) navigation.add(path);
        },
      );
      expect(await notifier.playAdjacentTo('1', 1), isTrue);
      expect(container.read(playerStateProvider).activeScene?.id, '2');
      expect(container.read(playbackQueueProvider).currentIndex, 1);
      expect(navigation, ['/scenes/scene/2']);
    },
  );

  test(
    'rapid mixed transport commands start only one queue transition',
    () async {
      final scenes = [for (var i = 1; i <= 3; i++) createTestScene('$i')];
      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence(scenes, 1);
      pendingResolution = Completer<StreamChoice?>();
      final notifier = container.read(playerStateProvider.notifier);
      await notifier.attachController(
        scenes[1],
        mockPlayer,
        mockVideoController,
      );
      final next = notifier.playNext();
      expect(await notifier.playNext(), isFalse);
      await notifier.playPrevious();
      expect(queue.state.currentIndex, 1);
      expect(container.read(playerStateProvider).activeScene?.id, '2');
      pendingResolution!.complete(
        const StreamChoice(
          url: 'https://example.test/3.mp4',
          mimeType: 'video/mp4',
        ),
      );
      expect(await next, isTrue);
      expect(queue.state.currentIndex, 2);
      expect(container.read(playerStateProvider).activeScene?.id, '3');
    },
  );

  test(
    'PiP takes over an already completed feed frame without losing auto-next',
    () async {
      final scenes = [createTestScene('1'), createTestScene('2')];
      container.read(playbackQueueProvider.notifier).setSequence(scenes, 0);
      resolvedChoice = const StreamChoice(
        url: 'https://example.test/2.mp4',
        mimeType: 'video/mp4',
      );
      when(mockPlayer.state).thenReturn(mk.PlayerState(completed: true));
      final notifier = container.read(playerStateProvider.notifier);
      await notifier.attachController(
        scenes.first,
        mockPlayer,
        mockVideoController,
        streamSource: 'tiktok-promotion',
      );
      notifier.setPlayEndBehavior(VideoEndBehavior.next);
      PipMode.isInPipMode.value = true;
      addTearDown(() => PipMode.isInPipMode.value = false);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(container.read(playerStateProvider).activeScene?.id, '2');
      expect(container.read(playerStateProvider).isInPipMode, isTrue);
      expect(container.read(playbackQueueProvider).currentIndex, 1);
    },
  );

  for (final lifecycle in [
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    test('notification pause is honored immediately in $lifecycle', () async {
      final notifier = container.read(playerStateProvider.notifier);
      var playback = PlayerStateData(playing: true);
      when(mockPlayer.state).thenAnswer((_) => playback);
      when(mockPlayer.pause()).thenAnswer((_) async {
        playback = PlayerStateData(playing: false);
        playingStream.add(false);
      });
      await notifier.attachController(
        createTestScene('notification-pause'),
        mockPlayer,
        mockVideoController,
      );
      notifier.setEnableBackgroundPlayback(true);
      notifier.didChangeAppLifecycleState(lifecycle);

      await mediaHandler!.pause();
      positionStream.add(const Duration(seconds: 1));
      await Future<void>.delayed(Duration.zero);

      verify(mockPlayer.pause()).called(1);
      verifyNever(mockPlayer.play());
      expect(container.read(playerStateProvider).isPlaying, isFalse);
    });
  }

  test(
    'notification pause suppresses recovery of an already paused player',
    () async {
      final notifier = container.read(playerStateProvider.notifier);
      when(mockPlayer.state).thenReturn(PlayerStateData(playing: false));
      await notifier.attachController(
        createTestScene('notification-already-paused'),
        mockPlayer,
        mockVideoController,
      );
      notifier.setEnableBackgroundPlayback(true);
      notifier.didChangeAppLifecycleState(AppLifecycleState.paused);

      await mediaHandler!.pause();
      positionStream.add(const Duration(seconds: 1));
      await Future<void>.delayed(Duration.zero);

      verifyNever(mockPlayer.play());
    },
  );

  for (final lifecycle in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    test('PiP toggle honors pause and resume in $lifecycle', () async {
      final notifier = container.read(playerStateProvider.notifier);
      var playback = PlayerStateData(playing: true);
      when(mockPlayer.state).thenAnswer((_) => playback);
      when(mockPlayer.pause()).thenAnswer((_) async {
        playback = PlayerStateData(playing: false);
        playingStream.add(false);
      });
      when(mockPlayer.play()).thenAnswer((_) async {
        playback = PlayerStateData(playing: true);
        playingStream.add(true);
      });
      await notifier.attachController(
        createTestScene('pip-toggle'),
        mockPlayer,
        mockVideoController,
      );
      notifier.setEnableBackgroundPlayback(true);
      notifier.didChangeAppLifecycleState(lifecycle);

      notifier.togglePlayPause();
      positionStream.add(const Duration(seconds: 1));
      await Future<void>.delayed(Duration.zero);
      verify(mockPlayer.pause()).called(1);
      verifyNever(mockPlayer.play());
      expect(container.read(playerStateProvider).isPlaying, isFalse);

      notifier.togglePlayPause();
      await Future<void>.delayed(Duration.zero);
      verify(mockPlayer.play()).called(1);
      expect(container.read(playerStateProvider).isPlaying, isTrue);

      // Explicit resume must re-enable recovery of unintentional pauses.
      playback = PlayerStateData(playing: false);
      playingStream.add(false);
      await Future<void>.delayed(Duration.zero);
      verify(mockPlayer.play()).called(1);
    });
  }

  group('Android audio focus', () {
    Future<PlayerState> prepare() async {
      audioFocus.enabled = true;
      var playback = PlayerStateData();
      when(mockPlayer.state).thenAnswer((_) => playback);
      when(mockPlayer.pause()).thenAnswer((_) async {
        playback = PlayerStateData();
        playingStream.add(false);
      });
      when(mockPlayer.play()).thenAnswer((_) async {
        playback = PlayerStateData(playing: true);
        playingStream.add(true);
      });
      final notifier = container.read(playerStateProvider.notifier);
      await notifier.attachController(
        createTestScene('focus'),
        mockPlayer,
        mockVideoController,
      );
      audioFocus.operations.clear();
      return notifier;
    }

    Future<void> tick() => Future<void>.delayed(Duration.zero);

    test('focus opt-out only applies with background playback', () async {
      final notifier = await prepare();
      notifier.setRespectAudioFocus(false);
      audioFocus.operations.clear();
      notifier.play();
      await tick();
      expect(audioFocus.operations, isEmpty);
      notifier.pause();
      await tick();
      notifier.setEnableBackgroundPlayback(false);
      audioFocus.operations.clear();
      notifier.play();
      await tick();
      expect(audioFocus.operations, [true]);
    });

    test(
      'auto-PiP arms while playing and system entry restores inline',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        const channel = MethodChannel('stash_app_flutter/pip');
        final armed = <bool>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              if (call.method == 'setAutoPip') {
                armed.add((call.arguments as Map)['enabled'] as bool);
              }
              return true;
            });
        addTearDown(() {
          PipMode.isInPipMode.value = false;
          debugDefaultTargetPlatformOverride = null;
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null);
        });
        final notifier = await prepare();
        expect(notifier.autoPip, isFalse);
        notifier.play();
        await tick();
        expect(armed.last, isFalse);
        notifier.setAutoPip(true);
        await tick();
        expect(armed.last, isTrue);
        notifier.pause();
        await tick();
        expect(armed.last, isFalse);
        notifier.play();
        await tick();
        notifier.setAutoPip(false);
        await tick();
        expect(armed.last, isFalse);
        notifier.setAutoPip(true);
        await tick();
        expect(armed.last, isTrue);

        expect(container.read(playerStateProvider).isFullScreen, isFalse);
        PipMode.isInPipMode.value = true;
        expect(container.read(playerStateProvider).isInPipMode, isTrue);
        expect(container.read(playerStateProvider).isFullScreen, isTrue);
        PipMode.isInPipMode.value = false;
        expect(container.read(playerStateProvider).isInPipMode, isFalse);
        expect(container.read(playerStateProvider).isFullScreen, isFalse);
      },
    );

    void interrupt(AudioInterruptionType type, {bool begin = true}) {
      audioFocus.onInterruption?.call(AudioInterruptionEvent(begin, type));
    }

    test(
      'waits for focus before play and cancels a late grant on pause',
      () async {
        final notifier = await prepare();
        audioFocus.pending = Completer<bool>();
        notifier.play();
        verifyNever(mockPlayer.play());
        expect(container.read(playerStateProvider).isPlaying, isFalse);
        notifier.pause();
        audioFocus.pending!.complete(true);
        await tick();
        verifyNever(mockPlayer.play());
        expect(audioFocus.operations, [true, false]);
        expect(container.read(playerStateProvider).isPlaying, isFalse);
      },
    );

    for (final fails in [false, true]) {
      test('denied or failed focus blocks retries (error: $fails)', () async {
        final notifier = await prepare();
        audioFocus.granted = false;
        audioFocus.fail = fails;
        notifier.setEnableBackgroundPlayback(true);
        notifier.didChangeAppLifecycleState(AppLifecycleState.paused);
        notifier.play();
        await tick();
        positionStream.add(const Duration(seconds: 1));
        await tick();
        await notifier.resumePlayer(mockPlayer);
        verifyNever(mockPlayer.play());
        expect(audioFocus.operations.where((active) => active), [true]);
        expect(container.read(playerStateProvider).isPlaying, isFalse);
        audioFocus.granted = true;
        audioFocus.fail = false;
        notifier.play();
        await tick();
        verify(mockPlayer.play()).called(1);
      });
    }

    test(
      'permanent loss survives keepalive, handoff, and foreground resume',
      () async {
        final notifier = await prepare();
        notifier.setEnableBackgroundPlayback(true);
        notifier.play();
        await tick();
        notifier.didChangeAppLifecycleState(AppLifecycleState.paused);
        interrupt(AudioInterruptionType.unknown);
        positionStream.add(const Duration(seconds: 1));
        await tick();
        await Future<void>.delayed(const Duration(milliseconds: 300));
        notifier.didChangeAppLifecycleState(AppLifecycleState.resumed);
        await notifier.attachController(
          createTestScene('focus'),
          mockPlayer,
          mockVideoController,
          streamSource: 'tiktok-handoff',
        );
        await notifier.resumePlayer(mockPlayer);
        interrupt(AudioInterruptionType.pause, begin: false);
        await tick();
        verify(mockPlayer.play()).called(1);
        expect(container.read(playerStateProvider).isPlaying, isFalse);
        notifier.play();
        await tick();
        verify(mockPlayer.play()).called(1);
        expect(container.read(playerStateProvider).isPlaying, isTrue);
      },
    );

    for (final type in [
      AudioInterruptionType.pause,
      AudioInterruptionType.duck,
    ]) {
      test('temporary $type resumes the previously playing session', () async {
        final notifier = await prepare();
        notifier.play();
        await tick();
        interrupt(type);
        await tick();
        expect(container.read(playerStateProvider).isPlaying, isFalse);
        interrupt(type, begin: false);
        await tick();
        verify(mockPlayer.play()).called(2);
        expect(audioFocus.operations.where((active) => active), [true]);
        expect(container.read(playerStateProvider).isPlaying, isTrue);
      });
    }

    for (final action in ['pause', 'stop', 'disable', 'replace']) {
      test('$action cancels temporary interruption auto-resume', () async {
        final notifier = await prepare();
        notifier.play();
        await tick();
        interrupt(AudioInterruptionType.pause);
        await tick();
        switch (action) {
          case 'pause':
            notifier.pause();
          case 'stop':
            notifier.stop();
          case 'disable':
            notifier.setRespectAudioFocus(false);
          case 'replace':
            final next = MockPlayer();
            final controller = MockVideoController();
            when(next.state).thenReturn(PlayerStateData());
            when(next.stream).thenReturn(mockPlayer.stream);
            when(controller.player).thenReturn(next);
            await notifier.attachController(
              createTestScene('replacement'),
              next,
              controller,
            );
        }
        interrupt(AudioInterruptionType.pause, begin: false);
        await tick();
        verify(mockPlayer.play()).called(1);
        expect(container.read(playerStateProvider).isPlaying, isFalse);
      });
    }

    Future<void> queueNextScene() async {
      container.read(playbackQueueProvider.notifier).setSequence([
        createTestScene('focus'),
        createTestScene('next'),
      ], 0);
      resolvedChoice = const StreamChoice(
        url: 'https://example.test/stream.mp4',
        mimeType: 'video/mp4',
      );
    }

    test('a new scene plays after a permanent focus loss', () async {
      final notifier = await prepare();
      notifier.setEnableBackgroundPlayback(true);
      notifier.play();
      await tick();
      notifier.didChangeAppLifecycleState(AppLifecycleState.paused);
      interrupt(AudioInterruptionType.unknown);
      await tick();
      expect(container.read(playerStateProvider).isPlaying, isFalse);

      await queueNextScene();
      expect(await notifier.playNext(), isTrue);
      await tick();

      final state = container.read(playerStateProvider);
      expect(state.activeScene?.id, 'next');
      expect(state.isPlaying, isTrue);
      expect(audioFocus.operations.last, isTrue);
    });

    test('auto-advance keeps audio focus for the next scene', () async {
      final notifier = await prepare();
      notifier.setEnableBackgroundPlayback(true);
      notifier.play();
      await tick();
      notifier.didChangeAppLifecycleState(AppLifecycleState.paused);
      // A locked screen can refuse a fresh request; the handoff needs none.
      audioFocus.granted = false;

      await queueNextScene();
      expect(await notifier.playNext(), isTrue);
      await tick();

      final state = container.read(playerStateProvider);
      expect(state.activeScene?.id, 'next');
      expect(state.isPlaying, isTrue);
      expect(audioFocus.operations, [true]);
    });

    test('focus gain respects background-disabled policy', () async {
      final notifier = await prepare();
      notifier.setEnableBackgroundPlayback(false);
      notifier.play();
      await tick();
      interrupt(AudioInterruptionType.pause);
      notifier.didChangeAppLifecycleState(AppLifecycleState.paused);
      interrupt(AudioInterruptionType.pause, begin: false);
      notifier.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await notifier.resumePlayer(mockPlayer);
      await tick();
      verify(mockPlayer.play()).called(1);
    });

    test(
      'opt-out does not restart paused video and bypasses focus on Play',
      () async {
        final notifier = await prepare();
        notifier.play();
        await tick();
        interrupt(AudioInterruptionType.unknown);
        notifier.setRespectAudioFocus(false);
        await tick();
        verify(mockPlayer.play()).called(1);
        expect(container.read(playerStateProvider).isPlaying, isFalse);
        notifier.play();
        await tick();
        verify(mockPlayer.play()).called(1);
        interrupt(AudioInterruptionType.pause);
        expect(container.read(playerStateProvider).isPlaying, isTrue);
        audioFocus.granted = false;
        notifier.setRespectAudioFocus(true);
        await tick();
        expect(container.read(playerStateProvider).isPlaying, isFalse);
        expect(audioFocus.operations.where((active) => active), [true, true]);
      },
    );

    test('focus loss during seek or loop cannot restore playback', () async {
      final notifier = await prepare();
      notifier.play();
      await tick();
      final seek = Completer<void>();
      when(mockPlayer.seek(any)).thenAnswer((_) => seek.future);
      final seeking = mediaHandler!.seek(const Duration(seconds: 5));
      interrupt(AudioInterruptionType.unknown);
      seek.complete();
      await seeking;
      await tick();
      verify(mockPlayer.play()).called(1);

      notifier.play();
      await tick();
      final loopSeek = Completer<void>();
      when(mockPlayer.seek(any)).thenAnswer((_) => loopSeek.future);
      notifier.setPlayEndBehavior(VideoEndBehavior.loop);
      completedStream.add(true);
      await tick();
      interrupt(AudioInterruptionType.unknown);
      loopSeek.complete();
      await tick();
      verify(mockPlayer.play()).called(1);
      expect(container.read(playerStateProvider).isPlaying, isFalse);
    });

    test(
      'a pending focus grant cannot start local audio after casting begins',
      () async {
        final notifier = await prepare();
        audioFocus.pending = Completer<bool>();
        notifier.play();
        final cast =
            container.read(castServiceProvider.notifier) as _FakeAppCastService;
        cast.activate();
        audioFocus.pending!.complete(true);
        await tick();

        verifyNever(mockPlayer.play());
        expect(audioFocus.operations, [true, false]);
        expect(container.read(playerStateProvider).isPlaying, isFalse);
      },
    );

    test('remote casting neither requests nor reacts to phone focus', () async {
      final notifier = await prepare();
      final cast =
          container.read(castServiceProvider.notifier) as _FakeAppCastService;
      cast.activate();
      audioFocus.operations.clear();
      notifier.play();
      interrupt(AudioInterruptionType.unknown);
      await tick();
      expect(audioFocus.operations.where((active) => active), isEmpty);
      verifyNever(mockPlayer.play());
      verifyNever(mockPlayer.pause());
    });
  });

  test('background playback off pauses an active player', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final scene = createTestScene('background-off');

    when(mockPlayer.state).thenReturn(PlayerStateData(playing: true));
    await notifier.attachController(scene, mockPlayer, mockVideoController);
    notifier.setEnableBackgroundPlayback(false);

    notifier.didChangeAppLifecycleState(AppLifecycleState.hidden);

    verify(mockPlayer.pause()).called(1);
    expect(container.read(playerStateProvider).isPlaying, isFalse);
  });

  test('playEndBehavior.stop SHOULD exit full screen', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final scene1 = createTestScene('1');

    await notifier.attachController(scene1, mockPlayer, mockVideoController);
    notifier.setFullScreen(true);

    notifier.setPlayEndBehavior(VideoEndBehavior.stop);
    completedStream.add(true);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(playerStateProvider).isFullScreen, isFalse);
    expect(container.read(playerStateProvider).activeScene, isNull);
    expect(
      mediaHandler!.playbackState.value.processingState,
      AudioProcessingState.idle,
    );
    expect(mediaHandler!.mediaItem.value, isNull);
  });

  test('loop seeks to zero and resumes without stopping', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final scene = createTestScene('1');
    await notifier.attachController(scene, mockPlayer, mockVideoController);
    notifier.setPlayEndBehavior(VideoEndBehavior.loop);

    completedStream.add(true);
    await Future<void>.delayed(Duration.zero);

    verify(mockPlayer.seek(Duration.zero)).called(1);
    verify(mockPlayer.play()).called(1);
    expect(container.read(playerStateProvider).activeScene?.id, '1');
  });

  test(
    'deleting the first playing scene starts its immediate successor',
    () async {
      final scenes = [
        createTestScene('1'),
        createTestScene('2'),
        createTestScene('3'),
      ];
      final queue = container.read(playbackQueueProvider.notifier);
      final player = container.read(playerStateProvider.notifier);
      queue.setSequence(scenes, 0);
      await player.attachController(
        scenes.first,
        mockPlayer,
        mockVideoController,
      );
      player.setPlayEndBehavior(VideoEndBehavior.stop);
      resolvedChoice = const StreamChoice(
        url: 'https://example.test/2.mp4',
        mimeType: 'video/mp4',
      );

      expect(await player.reconcileDeletedScenes({'1'}), isTrue);
      expect(container.read(playerStateProvider).activeScene?.id, '2');
      expect(queue.state.sequence.map((scene) => scene.id), ['2', '3']);
      expect(queue.state.currentIndex, 0);
    },
  );

  test(
    'deleting active and adjacent scenes advances past all deletions',
    () async {
      final scenes = [for (var i = 1; i <= 4; i++) createTestScene('$i')];
      final queue = container.read(playbackQueueProvider.notifier);
      final player = container.read(playerStateProvider.notifier);
      queue.setSequence(scenes, 1);
      await player.attachController(scenes[1], mockPlayer, mockVideoController);
      resolvedChoice = const StreamChoice(
        url: 'https://example.test/4.mp4',
        mimeType: 'video/mp4',
      );

      expect(await player.reconcileDeletedScenes({'2', '3'}), isTrue);
      expect(container.read(playerStateProvider).activeScene?.id, '4');
      expect(queue.state.sequence.map((scene) => scene.id), ['1', '4']);
      expect(queue.state.currentIndex, 1);
    },
  );

  for (final hasSuccessor in [true, false]) {
    test(
      'deleting playback stops with ${hasSuccessor ? 'an unresolvable' : 'no'} successor',
      () async {
        final scenes = [createTestScene('1'), createTestScene('2')];
        final queue = container.read(playbackQueueProvider.notifier);
        final player = container.read(playerStateProvider.notifier);
        queue.setSequence(scenes, hasSuccessor ? 0 : 1);
        final current = queue.state.sequence[queue.state.currentIndex];
        await player.attachController(current, mockPlayer, mockVideoController);
        player.setPlayEndBehavior(VideoEndBehavior.loop);

        expect(await player.reconcileDeletedScenes({current.id}), isFalse);
        expect(container.read(playerStateProvider).activeScene, isNull);
        expect(queue.state.sequence.single.id, isNot(current.id));
      },
    );
  }

  test(
    'deleting another scene blocks an in-flight skip to that scene',
    () async {
      final scenes = [createTestScene('1'), createTestScene('2')];
      final queue = container.read(playbackQueueProvider.notifier);
      final player = container.read(playerStateProvider.notifier);
      queue.setSequence(scenes, 0);
      await player.attachController(
        scenes.first,
        mockPlayer,
        mockVideoController,
      );
      pendingResolution = Completer<StreamChoice?>();
      final skip = player.playNext();
      expect(await player.reconcileDeletedScenes({'2'}), isFalse);
      pendingResolution!.complete(
        const StreamChoice(
          url: 'https://example.test/2.mp4',
          mimeType: 'video/mp4',
        ),
      );

      expect(await skip, isFalse);
      expect(container.read(playerStateProvider).player, same(mockPlayer));
      expect(container.read(playerStateProvider).activeScene?.id, '1');
      expect(queue.state.sequence.single.id, '1');
    },
  );

  test('next advances transactionally and preserves full screen', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final queue = container.read(playbackQueueProvider.notifier);
    final scene1 = createTestScene('1');
    final scene2 = createTestScene('2');
    resolvedChoice = const StreamChoice(
      url: 'https://example.test/2.mp4',
      mimeType: 'video/mp4',
    );

    queue.setSequence([scene1, scene2], 0);
    await notifier.attachController(scene1, mockPlayer, mockVideoController);
    notifier.setFullScreen(true);
    notifier.setFeedStartRandom(true);
    notifier.setRespectAudioFocus(false);
    notifier.setResumePlayPosition(false);
    notifier.setPlayEndBehavior(VideoEndBehavior.next);

    completedStream.add(true);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(container.read(playbackQueueProvider).currentIndex, 1);
    expect(container.read(playerStateProvider).activeScene?.id, '2');
    expect(container.read(playerStateProvider).isFullScreen, isTrue);
    expect(container.read(playerStateProvider).feedStartRandom, isTrue);
    expect(container.read(playerStateProvider).resumePlayPosition, isFalse);
    expect(container.read(playerStateProvider).respectAudioFocus, isFalse);
    notifier.stop();
    expect(container.read(playerStateProvider).respectAudioFocus, isFalse);
  });

  test('next advances without leaving the mini player', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final queue = container.read(playbackQueueProvider.notifier);
    final scene1 = createTestScene('mini-1');
    final scene2 = createTestScene('mini-2');
    resolvedChoice = const StreamChoice(
      url: 'https://example.test/mini-2.mp4',
      mimeType: 'video/mp4',
    );

    queue.setSequence([scene1, scene2], 0);
    await notifier.attachController(scene1, mockPlayer, mockVideoController);
    notifier.setMiniPlayerVisible(true);
    notifier.setPlayEndBehavior(VideoEndBehavior.next);

    final navigationPaths = <String?>[];
    container.listen<String?>(
      playerStateProvider.select((s) => s.navigationReplacementPath),
      (_, next) => navigationPaths.add(next),
    );

    completedStream.add(true);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(container.read(playerStateProvider).activeScene?.id, 'mini-2');
    expect(
      navigationPaths.whereType<String>(),
      isEmpty,
      reason: 'mini player playback must not open the scene details page',
    );
  });

  test('next opens the details page when not in the mini player', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final queue = container.read(playbackQueueProvider.notifier);
    final scene1 = createTestScene('details-1');
    final scene2 = createTestScene('details-2');
    resolvedChoice = const StreamChoice(
      url: 'https://example.test/details-2.mp4',
      mimeType: 'video/mp4',
    );

    queue.setSequence([scene1, scene2], 0);
    await notifier.attachController(scene1, mockPlayer, mockVideoController);
    notifier.setMiniPlayerVisible(false);
    notifier.setPlayEndBehavior(VideoEndBehavior.next);

    final navigationPaths = <String?>[];
    container.listen<String?>(
      playerStateProvider.select((s) => s.navigationReplacementPath),
      (_, next) => navigationPaths.add(next),
    );

    completedStream.add(true);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(container.read(playerStateProvider).activeScene?.id, 'details-2');
    expect(
      navigationPaths.whereType<String>(),
      contains('/scenes/scene/details-2'),
    );
  });

  test('details page still navigates when the mini player mounts mid-transition', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final queue = container.read(playbackQueueProvider.notifier);
    final scene1 = createTestScene('race-1');
    final scene2 = createTestScene('race-2');
    resolvedChoice = const StreamChoice(
      url: 'https://example.test/race-2.mp4',
      mimeType: 'video/mp4',
    );

    queue.setSequence([scene1, scene2], 0);
    await notifier.attachController(scene1, mockPlayer, mockVideoController);
    // Details page: the mini player is not mounted when playback ends.
    notifier.setMiniPlayerVisible(false);
    notifier.setPlayEndBehavior(VideoEndBehavior.next);

    final navigationPaths = <String?>[];
    container.listen<String?>(
      playerStateProvider.select((s) => s.navigationReplacementPath),
      (_, next) => navigationPaths.add(next),
    );
    // Mimic the shell briefly mounting the mini player once the new scene goes
    // active, before playNext decides whether to replace the route.
    final transientMount = container.listen<String?>(
      playerStateProvider.select((s) => s.activeScene?.id),
      (_, next) {
        if (next == 'race-2') notifier.setMiniPlayerVisible(true);
      },
    );

    completedStream.add(true);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    transientMount.close();

    expect(container.read(playerStateProvider).activeScene?.id, 'race-2');
    expect(
      navigationPaths.whereType<String>(),
      contains('/scenes/scene/race-2'),
    );
  });

  test(
    'remote completion advances and switches the active cast media',
    () async {
      final notifier = container.read(playerStateProvider.notifier);
      final queue = container.read(playbackQueueProvider.notifier);
      final cast =
          container.read(castServiceProvider.notifier) as _FakeAppCastService;
      final scene1 = createTestScene('1');
      final scene2 = createTestScene('2');
      resolvedChoice = const StreamChoice(
        url: 'https://example.test/2.mp4',
        mimeType: 'video/mp4',
      );

      queue.setSequence([scene1, scene2], 0);
      await notifier.attachController(scene1, mockPlayer, mockVideoController);
      notifier.setPlayEndBehavior(VideoEndBehavior.next);
      cast.activate(localWasPlaying: true);

      cast.completeRemoteMedia();
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(container.read(playbackQueueProvider).currentIndex, 1);
      expect(container.read(playerStateProvider).activeScene?.id, '2');
      expect(cast.restartCalls, 1);
      expect(cast.lastMedia?.url, 'https://example.test/2.mp4');
      expect(container.read(castServiceProvider).isCasting, isTrue);
    },
  );

  test('cast previous follows the active More From Studio queue', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final queue = container.read(playbackQueueProvider.notifier);
    final cast =
        container.read(castServiceProvider.notifier) as _FakeAppCastService;
    final scene1 = createTestScene('1');
    final scene2 = createTestScene('2');
    resolvedChoice = const StreamChoice(
      url: 'https://example.test/1.mp4',
      mimeType: 'video/mp4',
    );

    queue.setSequence(
      [scene1, scene2],
      1,
      queueId: PlaybackQueueIds.sceneMoreFromStudio(
        sceneId: 'source',
        studioId: 's1',
      ),
    );
    await notifier.attachController(scene2, mockPlayer, mockVideoController);
    cast.activate(localWasPlaying: true);

    await notifier.playPrevious();

    expect(container.read(playbackQueueProvider).currentIndex, 0);
    expect(container.read(playerStateProvider).activeScene?.id, '1');
    expect(cast.restartCalls, 1);
    expect(cast.lastMedia?.url, 'https://example.test/1.mp4');
  });

  test('next stops when the next stream cannot be resolved', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final queue = container.read(playbackQueueProvider.notifier);
    final scene1 = createTestScene('1');
    final scene2 = createTestScene('2');

    queue.setSequence([scene1, scene2], 0);
    await notifier.attachController(scene1, mockPlayer, mockVideoController);
    notifier.setPlayEndBehavior(VideoEndBehavior.next);

    completedStream.add(true);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(container.read(playbackQueueProvider).currentIndex, 0);
    expect(container.read(playerStateProvider).activeScene, isNull);
    expect(mediaHandler!.mediaItem.value, isNull);
  });

  test('completion does not stop an in-flight queue transition', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final queue = container.read(playbackQueueProvider.notifier);
    final scene1 = createTestScene('1');
    final scene2 = createTestScene('2');
    pendingResolution = Completer<StreamChoice?>();

    queue.setSequence([scene1, scene2], 0);
    await notifier.attachController(scene1, mockPlayer, mockVideoController);
    notifier.setPlayEndBehavior(VideoEndBehavior.next);

    final transition = notifier.playNext();
    completedStream.add(true);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(playerStateProvider).activeScene?.id, '1');

    pendingResolution!.complete(null);
    await transition;
    expect(container.read(playerStateProvider).activeScene?.id, '1');
  });

  test('notification previous command routes to queue playback', () async {
    final notifier = container.read(playerStateProvider.notifier);
    final queue = container.read(playbackQueueProvider.notifier);
    final scene1 = createTestScene('1');
    final scene2 = createTestScene('2');
    resolvedChoice = const StreamChoice(
      url: 'https://example.test/1.mp4',
      mimeType: 'video/mp4',
    );

    queue.setSequence([scene1, scene2], 1);
    await notifier.attachController(scene2, mockPlayer, mockVideoController);

    await mediaHandler!.skipToPrevious();

    expect(container.read(playbackQueueProvider).currentIndex, 0);
    expect(container.read(playerStateProvider).activeScene?.id, '1');
  });

  for (final titleCase in [
    (
      title: '',
      path: '/library/File_Name.mp4',
      stream: '',
      expected: 'File Name',
    ),
    (
      title: '   ',
      path: '/library/File_Name.mp4',
      stream: '',
      expected: 'File Name',
    ),
    (
      title: '  Scene Title  ',
      path: '/library/File_Name.mp4',
      stream: '',
      expected: 'Scene Title',
    ),
    (
      title: '',
      path: null,
      stream: 'https://example.test/Stream_Name.mp4',
      expected: 'Stream Name',
    ),
    (title: '', path: null, stream: '', expected: 'Untitled Scene'),
  ]) {
    test(
      'notification keeps display title ${titleCase.expected} after duration refresh (${titleCase.title})',
      () async {
        final notifier = container.read(playerStateProvider.notifier);
        final scene = createTestScene('notification-title').copyWith(
          title: titleCase.title,
          path: titleCase.path,
          paths: ScenePaths(
            screenshot: '',
            preview: '',
            stream: titleCase.stream,
          ),
        );

        await notifier.attachController(scene, mockPlayer, mockVideoController);
        expect(mediaHandler!.mediaItem.value?.title, titleCase.expected);

        const duration = Duration(minutes: 2);
        when(mockPlayer.state).thenReturn(PlayerStateData(duration: duration));
        durationStream.add(duration);
        await Future<void>.delayed(Duration.zero);

        expect(mediaHandler!.mediaItem.value?.title, titleCase.expected);
        expect(mediaHandler!.mediaItem.value?.duration, duration);
      },
    );
  }

  test(
    'notification duration refreshes when the player discovers it',
    () async {
      final notifier = container.read(playerStateProvider.notifier);
      final scene = createTestScene('duration');

      when(mockPlayer.state)
          .thenReturn(PlayerStateData(duration: Duration.zero));
      await notifier.attachController(scene, mockPlayer, mockVideoController);
      expect(mediaHandler!.mediaItem.value?.duration, Duration.zero);

      const duration = Duration(minutes: 2);
      when(mockPlayer.state).thenReturn(PlayerStateData(duration: duration));
      durationStream.add(duration);
      await Future<void>.delayed(Duration.zero);

      expect(mediaHandler!.mediaItem.value?.duration, duration);
    },
  );

  test(
    'notification seek clamps to duration and publishes the target',
    () async {
      final notifier = container.read(playerStateProvider.notifier);
      final scene = createTestScene('seek');
      const duration = Duration(seconds: 60);

      when(mockPlayer.state).thenReturn(
        PlayerStateData(
          position: const Duration(seconds: 10),
          duration: duration,
        ),
      );
      await notifier.attachController(scene, mockPlayer, mockVideoController);

      await mediaHandler!.seek(const Duration(seconds: 120));

      verify(mockPlayer.seek(duration)).called(1);
      verifyNever(mockPlayer.play());
      verifyNever(mockPlayer.pause());
      expect(mediaHandler!.playbackState.value.updatePosition, duration);
    },
  );

  test(
    'notification seek restores playback when a playing player pauses',
    () async {
      final notifier = container.read(playerStateProvider.notifier);
      final scene = createTestScene('playing-seek');
      var isPlaying = false;
      const duration = Duration(seconds: 60);

      when(mockPlayer.state).thenAnswer(
        (_) => PlayerStateData(
          playing: isPlaying,
          position: const Duration(seconds: 10),
          duration: duration,
        ),
      );
      when(mockPlayer.seek(any)).thenAnswer((_) async => isPlaying = false);
      when(mockPlayer.play()).thenAnswer((_) async => isPlaying = true);
      await notifier.attachController(scene, mockPlayer, mockVideoController);
      isPlaying = true;

      await mediaHandler!.seek(const Duration(seconds: 30));

      verify(mockPlayer.seek(const Duration(seconds: 30))).called(1);
      verify(mockPlayer.play()).called(1);
      verifyNever(mockPlayer.pause());
    },
  );

  test(
    'playNext keeps queue index unchanged when stream resolution fails',
    () async {
      final notifier = container.read(playerStateProvider.notifier);
      final queue = container.read(playbackQueueProvider.notifier);
      final scene1 = createTestScene('1');
      final scene2 = createTestScene('2');

      queue.setSequence([scene1, scene2], 0);
      await notifier.attachController(scene1, mockPlayer, mockVideoController);

      await notifier.playNext();

      expect(container.read(playbackQueueProvider).currentIndex, 0);
      expect(container.read(playerStateProvider).activeScene?.id, '1');
    },
  );

  test(
    'playPrevious keeps queue index unchanged when stream resolution fails',
    () async {
      final notifier = container.read(playerStateProvider.notifier);
      final queue = container.read(playbackQueueProvider.notifier);
      final scene1 = createTestScene('1');
      final scene2 = createTestScene('2');

      queue.setSequence([scene1, scene2], 1);
      await notifier.attachController(scene2, mockPlayer, mockVideoController);

      await notifier.playPrevious();

      expect(container.read(playbackQueueProvider).currentIndex, 1);
      expect(container.read(playerStateProvider).activeScene?.id, '2');
    },
  );
}

class _FakeAppCastService extends AppCastService {
  final session = _FakeCastSession();
  int restartCalls = 0;
  dc.CastMedia? lastMedia;

  @override
  CastState build() => CastState();

  void activate({bool localWasPlaying = false}) {
    state = state.copyWith(
      activeSession: session,
      isCasting: true,
      localWasPlaying: localWasPlaying,
    );
  }

  void setRemotePosition(Duration position) {
    state = state.copyWith(remotePosition: position);
  }

  void completeRemoteMedia() {
    state = state.copyWith(
      remoteIsPlaying: false,
      completedMediaCount: state.completedMediaCount + 1,
    );
  }

  @override
  Future<void> restartActiveSessionWithMedia(
    dc.CastMedia media, {
    Duration localResumePosition = Duration.zero,
    bool localWasPlaying = false,
  }) async {
    restartCalls++;
    lastMedia = media;
    state = state.copyWith(
      localResumePosition: localResumePosition,
      localWasPlaying: localWasPlaying,
      remotePosition: localResumePosition,
      remoteIsPlaying: true,
    );
  }

  @override
  Future<void> stopCasting() async {
    state = state.copyWith(
      isCasting: false,
      clearActiveSession: true,
      clearLocalHandoff: true,
    );
  }
}

class _FakeCastSession extends dc.CastSession {
  _FakeCastSession()
    : super(
        dc.CastDevice(
          id: 'fake',
          name: 'Fake Cast',
          protocol: dc.CastProtocol.chromecast,
          address: InternetAddress.loopbackIPv4,
          port: 8009,
        ),
      );

  @override
  Future<void> connect() async {}
  @override
  Future<void> disconnect() async {}
  @override
  Future<void> loadMedia(dc.CastMedia media) async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> play() async {}
  @override
  Future<void> seek(Duration position) async {}
  @override
  Future<void> setSubtitle(dc.CastSubtitle? subtitle) async {}
  @override
  Future<void> setVolume(double volume) async {}
  @override
  Future<void> stop() async {}
}

class _FakeAudioFocus extends PlaybackAudioFocus {
  bool enabled = false;
  bool granted = true;
  bool fail = false;
  Completer<bool>? pending;
  final operations = <bool>[];

  @override
  bool get supported => enabled;

  @override
  Future<bool> setActive(bool active) async {
    operations.add(active);
    if (active && fail) throw StateError('focus request failed');
    return active ? (pending?.future ?? Future.value(granted)) : true;
  }

  @override
  Future<void> dispose() async {
    onInterruption = null;
    await setActive(false);
  }
}

// Minimal mock for PlayerState (media_kit)
class _RecordingPlayerState extends PlayerState {
  final starts = <(String, Duration?)>[];

  @override
  Future<void> playScene(
    Scene scene,
    String streamUrl, {
    String? mimeType,
    String? streamLabel,
    String? streamSource,
    Map<String, String>? httpHeaders,
    Duration? initialPosition,
    bool force = false,
  }) {
    starts.add((scene.id, initialPosition));
    return super.playScene(
      scene,
      streamUrl,
      mimeType: mimeType,
      streamLabel: streamLabel,
      streamSource: streamSource,
      httpHeaders: httpHeaders,
      initialPosition: initialPosition,
      force: force,
    );
  }
}

class PlayerStateData extends Mock implements mk.PlayerState {
  @override
  mk.Track get track => const mk.Track();
  @override
  final bool playing;
  @override
  final Duration position;
  @override
  final Duration duration;
  @override
  final Duration buffer;
  @override
  final double rate;
  @override
  final bool buffering;
  @override
  final int? width;
  @override
  final mk.VideoParams videoParams;

  PlayerStateData({
    this.playing = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.buffer = Duration.zero,
    this.rate = 1.0,
    this.buffering = false,
    this.width,
    this.videoParams = const mk.VideoParams(),
  });
}

// Minimal mock for PlayerStream (media_kit)
class CustomPlayerStream extends Mock implements mk.PlayerStream {
  @override
  final Stream<bool> playing;
  @override
  final Stream<bool> completed;
  @override
  final Stream<Duration> position;
  @override
  final Stream<Duration> duration;

  @override
  Stream<Duration> get buffer => const Stream.empty();
  @override
  Stream<double> get volume => const Stream.empty();
  @override
  Stream<double> get rate => const Stream.empty();
  @override
  Stream<mk.Playlist> get playlist => const Stream.empty();
  @override
  Stream<bool> get buffering => const Stream.empty();
  @override
  Stream<mk.AudioParams> get audioParams => const Stream.empty();
  @override
  Stream<mk.VideoParams> get videoParams => const Stream.empty();
  @override
  Stream<int?> get width => const Stream.empty();
  @override
  Stream<int?> get height => const Stream.empty();
  @override
  Stream<String> get error => const Stream.empty();
  Stream<List<mk.SubtitleTrack>> get subtitleTracks => const Stream.empty();

  CustomPlayerStream(
    this.playing,
    this.completed,
    this.position,
    this.duration,
  );
}
