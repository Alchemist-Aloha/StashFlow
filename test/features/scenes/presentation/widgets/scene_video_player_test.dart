import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart' as mk;
import 'package:mockito/mockito.dart';

import '../../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_video_player.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/global_fullscreen_overlay.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_settings.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/stream_resolver.dart';
import 'package:stash_app_flutter/core/data/graphql/media_headers_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/data/services/cast_service.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/presentation/widgets/stash_image.dart';

class MockPlayerState extends PlayerState {
  static String? lastPlayedSceneId;
  static Scene? initialActiveScene;
  static mk.Player? initialPlayer;
  static int fullscreenEntryRequests = 0;
  static String? lastStreamUrl;
  static Duration? lastPosition;
  static Duration? lastSeek;

  @override
  GlobalPlayerState build() =>
      GlobalPlayerState(activeScene: initialActiveScene, player: initialPlayer);

  @override
  Future<void> playScene(
    Scene scene,
    String streamUrl, {
    String? mimeType,
    String? streamLabel,
    String? streamSource,
    Map<String, String>? httpHeaders,
    bool? prewarmAttempted,
    bool? prewarmSucceeded,
    int? prewarmLatencyMs,
    Duration? initialPosition,
    bool force = false,
  }) async {
    lastPlayedSceneId = scene.id;
    lastStreamUrl = streamUrl;
    lastPosition = initialPosition;
    state = state.copyWith(activeScene: scene, isPlaying: true);
  }

  @override
  Future<void> seek(Duration position) async => lastSeek = position;

  void setVideoSize(int width, int height) {
    state = state.copyWith(videoWidth: width, videoHeight: height);
  }

  @override
  void requestEnterFullscreen() {
    fullscreenEntryRequests++;
    super.requestEnterFullscreen();
  }
}

class _DelayedPlayerState extends MockPlayerState {
  final startupGate = Completer<void>();

  @override
  Future<void> playScene(
    Scene scene,
    String streamUrl, {
    String? mimeType,
    String? streamLabel,
    String? streamSource,
    Map<String, String>? httpHeaders,
    bool? prewarmAttempted,
    bool? prewarmSucceeded,
    int? prewarmLatencyMs,
    Duration? initialPosition,
    bool force = false,
  }) async {
    MockPlayerState.lastPlayedSceneId = scene.id;
    state = state.copyWith(activeScene: scene, isPlaying: true);
    await startupGate.future;
  }
}

Future<StreamChoice?> mockNullStreamResolver(Scene scene) async => null;

Future<StreamChoice?> mockStreamResolver(Scene scene) async =>
    const StreamChoice(
      url: 'http://test.com/stream.mp4',
      mimeType: 'video/mp4',
      label: 'direct',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferencesWithCache prefs;

  setUp(() async {
    seedPreferences({'server_base_url': 'http://localhost:9999'});
    prefs = await openPreferences();
    MockPlayerState.initialActiveScene = null;
    MockPlayerState.initialPlayer = null;
    MockPlayerState.fullscreenEntryRequests = 0;
  });

  final testScene = Scene(
    id: 's1',
    title: 'Test Scene',
    date: DateTime(2024, 1, 1),
    rating100: 40,
    oCounter: 5,
    organized: true,
    interactive: false,
    resumeTime: null,
    playCount: 10,
    playDuration: 0,
    files: [],
    urls: [],
    paths: const ScenePaths(
      screenshot: 'http://test.com/screenshot.jpg',
      preview: null,
      stream: 'http://test.com/stream.mp4',
    ),
    studioId: 'st1',
    studioName: 'Test Studio',
    studioImagePath: null,
    performerIds: [],
    performerNames: [],
    performerImagePaths: [],
    tagIds: [],
    tagNames: [],
  );

  testWidgets('SceneVideoPlayer renders initial placeholder with play button', (
    tester,
  ) async {
    MockPlayerState.lastPlayedSceneId = null;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          playerStateProvider.overrideWith(MockPlayerState.new),
          streamResolverProvider.overrideWithValue(mockNullStreamResolver),
          mediaHeadersProvider.overrideWithValue(const {}),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(body: SceneVideoPlayer(scene: testScene)),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(find.byType(AspectRatio), findsWidgets);
    expect(find.byKey(const Key('inline_video_back_button')), findsOneWidget);
    final sceneImage = tester.widget<StashImage>(find.byType(StashImage));
    expect(sceneImage.imageUrl, testScene.paths.screenshot);
    expect(sceneImage.fit, BoxFit.contain);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == Colors.black,
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == const Color(0x99000000),
      ),
      findsOneWidget,
    );

    // The play button should be visible since this scene is not active.
    final iconFinder = find.byIcon(Icons.play_arrow_rounded);
    expect(iconFinder, findsOneWidget);
    expect(
      find.ancestor(of: iconFinder, matching: find.byType(IconButton)),
      findsOneWidget,
    );
  });

  for (final active in [false, true]) {
    for (final (width, height, expectedRatio) in [
      (2560, 1080, 16 / 9),
      (1920, 1080, 16 / 9),
      (1440, 1080, 4 / 3),
      (1080, 1920, 9 / 16),
    ]) {
      testWidgets(
        'inline ratio caps at 16:9 ($width x $height, active=$active)',
        (tester) async {
          final scene = testScene.copyWith(
            files: [
              SceneFile(
                format: null,
                width: width,
                height: height,
                videoCodec: null,
                audioCodec: null,
                bitRate: null,
                duration: null,
                frameRate: null,
              ),
            ],
          );
          MockPlayerState.initialActiveScene = active ? scene : null;
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                playerStateProvider.overrideWith(MockPlayerState.new),
                streamResolverProvider.overrideWithValue(
                  mockNullStreamResolver,
                ),
                mediaHeadersProvider.overrideWithValue(const {}),
              ],
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: SceneVideoPlayer(scene: scene),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();

          final ratioFinder = find.descendant(
            of: find.byType(SceneVideoPlayer),
            matching: find.byType(AspectRatio),
          );
          expect(
            tester.widget<AspectRatio>(ratioFinder).aspectRatio,
            expectedRatio,
          );
          final size = tester.getSize(ratioFinder);
          expect(size.height, closeTo(size.width / expectedRatio, 0.001));

          final container = ProviderScope.containerOf(
            tester.element(find.byType(SceneVideoPlayer)),
          );
          (container.read(playerStateProvider.notifier) as MockPlayerState)
              .setVideoSize(width, height);
          await tester.pump();
          expect(
            tester.widget<AspectRatio>(ratioFinder).aspectRatio,
            expectedRatio,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('an inactive player ignores the size of the playing video', (
    tester,
  ) async {
    final scene = testScene.copyWith(
      files: const [
        SceneFile(
          format: null,
          width: 1440,
          height: 1080,
          videoCodec: null,
          audioCodec: null,
          bitRate: null,
          duration: null,
          frameRate: null,
        ),
      ],
    );
    MockPlayerState.initialActiveScene = testScene.copyWith(id: 'other');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          playerStateProvider.overrideWith(MockPlayerState.new),
          streamResolverProvider.overrideWithValue(mockNullStreamResolver),
          mediaHeadersProvider.overrideWithValue(const {}),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(body: SceneVideoPlayer(scene: scene)),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SceneVideoPlayer)),
    );
    (container.read(playerStateProvider.notifier) as MockPlayerState)
        .setVideoSize(720, 1280);
    await tester.pump();

    final ratio = find.descendant(
      of: find.byType(SceneVideoPlayer),
      matching: find.byType(AspectRatio),
    );
    expect(tester.widget<AspectRatio>(ratio).aspectRatio, 4 / 3);
  });

  testWidgets(
    'inactive inline back button uses the active control position and pops',
    (tester) async {
      final router = GoRouter(
        initialLocation: '/scenes',
        routes: [
          GoRoute(
            path: '/scenes',
            builder: (context, state) => Scaffold(
              body: TextButton(
                onPressed: () => context.push('/scenes/scene/s1'),
                child: const Text('Open scene'),
              ),
            ),
            routes: [
              GoRoute(
                path: 'scene/:id',
                builder: (context, state) =>
                    Scaffold(body: SceneVideoPlayer(scene: testScene)),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            playerStateProvider.overrideWith(MockPlayerState.new),
            streamResolverProvider.overrideWithValue(mockNullStreamResolver),
            mediaHeadersProvider.overrideWithValue(const {}),
          ],
          child: MaterialApp.router(
            theme: AppTheme.darkTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.tap(find.text('Open scene'));
      await tester.pumpAndSettle();

      final back = find.byKey(const Key('inline_video_back_button'));
      expect(back, findsOneWidget);
      final playerTopLeft = tester.getTopLeft(
        find.descendant(
          of: find.byType(SceneVideoPlayer),
          matching: find.byType(AspectRatio),
        ),
      );
      final backTopLeft = tester.getTopLeft(back);
      expect(backTopLeft.dx - playerTopLeft.dx, 8);
      expect(backTopLeft.dy - playerTopLeft.dy, 8);

      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Open scene'), findsOneWidget);
    },
  );

  testWidgets('SceneVideoPlayer auto-starts when mount autoplay is forced', (
    tester,
  ) async {
    MockPlayerState.lastPlayedSceneId = null;
    final autoplayScene = Scene(
      id: 's2',
      title: 'Autoplay Scene',
      date: DateTime(2024, 1, 2),
      rating100: 40,
      oCounter: 5,
      organized: true,
      interactive: false,
      resumeTime: null,
      playCount: 10,
      playDuration: 0,
      files: [],
      urls: [],
      paths: const ScenePaths(
        screenshot: null,
        preview: null,
        stream: 'http://test.com/stream.mp4',
      ),
      studioId: 'st1',
      studioName: 'Test Studio',
      studioImagePath: null,
      performerIds: [],
      performerNames: [],
      performerImagePaths: [],
      tagIds: [],
      tagNames: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          playerStateProvider.overrideWith(MockPlayerState.new),
          streamResolverProvider.overrideWithValue(mockStreamResolver),
          mediaHeadersProvider.overrideWithValue(const {}),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SceneVideoPlayer(scene: autoplayScene, autoPlayOnMount: true),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(MockPlayerState.lastPlayedSceneId, autoplayScene.id);
    expect(MockPlayerState.fullscreenEntryRequests, 0);
  });

  testWidgets('preferred fullscreen opens while playback is still starting', (
    tester,
  ) async {
    MockPlayerState.lastPlayedSceneId = null;
    final playerState = _DelayedPlayerState();
    await prefs.setBool(
      PlayerSettingsStore.enterFullscreenOnNavigationKey,
      true,
    );
    final router = GoRouter(
      initialLocation: '/scenes/scene/s1',
      routes: [
        GoRoute(
          path: '/scenes/scene/:id',
          builder: (context, state) => Scaffold(
            body: Stack(
              children: [
                SceneVideoPlayer(scene: testScene, autoPlayOnMount: true),
                const Positioned.fill(child: GlobalFullscreenOverlay()),
              ],
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          playerStateProvider.overrideWith(() => playerState),
          streamResolverProvider.overrideWithValue(mockStreamResolver),
          mediaHeadersProvider.overrideWithValue(const {}),
        ],
        child: MaterialApp.router(
          theme: AppTheme.darkTheme,
          routerConfig: router,
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SceneVideoPlayer)),
    );
    expect(MockPlayerState.lastPlayedSceneId, testScene.id);
    expect(MockPlayerState.fullscreenEntryRequests, 1);
    expect(container.read(playerStateProvider).isFullScreen, isTrue);
    expect(
      find.byKey(const ValueKey('global_fullscreen_overlay_slide')),
      findsOneWidget,
    );

    playerState.startupGate.complete();
    await tester.pump();

    final notifier = container.read(playerStateProvider.notifier);
    notifier.requestExitFullscreen();
    notifier.markFullscreenExited();
    await tester.pump();

    expect(container.read(playerStateProvider).isFullScreen, isFalse);
    expect(MockPlayerState.fullscreenEntryRequests, 1);
  });

  testWidgets('preferred fullscreen does not affect details-only navigation', (
    tester,
  ) async {
    MockPlayerState.initialActiveScene = testScene;
    await prefs.setBool(
      PlayerSettingsStore.enterFullscreenOnNavigationKey,
      true,
    );
    final router = GoRouter(
      initialLocation: '/scenes/scene/s1',
      routes: [
        GoRoute(
          path: '/scenes/scene/:id',
          builder: (context, state) =>
              Scaffold(body: SceneVideoPlayer(scene: testScene)),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          playerStateProvider.overrideWith(MockPlayerState.new),
          streamResolverProvider.overrideWithValue(mockStreamResolver),
          mediaHeadersProvider.overrideWithValue(const {}),
        ],
        child: MaterialApp.router(
          theme: AppTheme.darkTheme,
          routerConfig: router,
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(MockPlayerState.fullscreenEntryRequests, 0);
  });

  testWidgets('active scene does not resume local audio while casting', (
    tester,
  ) async {
    final player = _MockMediaPlayer();
    MockPlayerState.initialActiveScene = testScene;
    MockPlayerState.initialPlayer = player;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          playerStateProvider.overrideWith(MockPlayerState.new),
          castServiceProvider.overrideWith(_CastingAppCastService.new),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(body: SceneVideoPlayer(scene: testScene)),
        ),
      ),
    );
    await tester.pump();

    expect(player.playCalls, 0);
  });

  Widget app(Widget home, StreamResolver resolver) => ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      playerStateProvider.overrideWith(MockPlayerState.new),
      streamResolverProvider.overrideWithValue(resolver),
      mediaHeadersProvider.overrideWithValue(const {}),
    ],
    child: MaterialApp(
      theme: AppTheme.darkTheme,
      home: Scaffold(body: home),
    ),
  );

  testWidgets('a slow stream never plays under the scene that replaced it', (
    tester,
  ) async {
    MockPlayerState.lastPlayedSceneId = null;
    final requests = {
      's1': Completer<StreamChoice?>(),
      's2': Completer<StreamChoice?>(),
    };
    Future<StreamChoice?> resolver(Scene scene) => requests[scene.id]!.future;
    void complete(String id) => requests[id]!.complete(
      StreamChoice(url: 'http://test.com/$id.mp4', mimeType: 'video/mp4'),
    );
    final second = testScene.copyWith(id: 's2');
    await tester.pumpWidget(
      app(SceneVideoPlayer(scene: testScene, autoPlayOnMount: true), resolver),
    );
    await tester.pump();
    await tester.pumpWidget(
      app(SceneVideoPlayer(scene: second, autoPlayOnMount: true), resolver),
    );
    await tester.pump();

    complete('s1');
    await tester.pump();
    expect(MockPlayerState.lastPlayedSceneId, isNull);
    complete('s2');
    await tester.pump();
    expect(MockPlayerState.lastPlayedSceneId, 's2');
    expect(MockPlayerState.lastStreamUrl, 'http://test.com/s2.mp4');
  });

  for (final active in [false, true]) {
    testWidgets('a requested start position is used (active=$active)', (
      tester,
    ) async {
      MockPlayerState.lastPosition = null;
      MockPlayerState.lastSeek = null;
      final scene = testScene.copyWith(resumeTime: 90);
      MockPlayerState.initialActiveScene = active ? scene : null;
      const start = Duration(milliseconds: 12500);
      await tester.pumpWidget(
        app(
          SceneVideoPlayer(
            scene: scene,
            autoPlayOnMount: true,
            startPosition: start,
          ),
          mockStreamResolver,
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(MockPlayerState.lastPosition, active ? isNull : start);
      expect(MockPlayerState.lastSeek, active ? start : isNull);
    });
  }

  testWidgets('top-level scene alias always starts the navigated scene', (
    tester,
  ) async {
    MockPlayerState.lastPlayedSceneId = null;
    MockPlayerState.initialActiveScene = testScene;
    await prefs.setBool('video_direct_play_on_navigation', false);
    final targetScene = testScene.copyWith(id: 's2', title: 'Target Scene');
    final router = GoRouter(
      initialLocation: '/scene/s2',
      routes: [
        GoRoute(
          path: '/scene/:id',
          builder: (context, state) =>
              Scaffold(body: SceneVideoPlayer(scene: targetScene)),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          playerStateProvider.overrideWith(MockPlayerState.new),
          streamResolverProvider.overrideWithValue(mockStreamResolver),
          mediaHeadersProvider.overrideWithValue(const {}),
        ],
        child: MaterialApp.router(
          theme: AppTheme.darkTheme,
          routerConfig: router,
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(MockPlayerState.lastPlayedSceneId, targetScene.id);
  });
}

class _MockMediaPlayer extends Mock implements mk.Player {
  int playCalls = 0;

  @override
  mk.PlayerState get state => const mk.PlayerState();

  @override
  Future<void> play() async => playCalls++;
}

class _CastingAppCastService extends AppCastService {
  @override
  CastState build() => CastState(isCasting: true);
}
