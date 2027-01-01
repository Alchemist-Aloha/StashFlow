import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dart_cast/dart_cast.dart' as dc;

import 'dart:convert';
import 'dart:async';
import 'dart:io';

import '../../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/data/services/cast_service.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/vtt_service.dart';
import 'package:mockito/mockito.dart';
import 'package:media_kit/media_kit.dart' as mk;
import 'package:media_kit_video/media_kit_video.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/sprite_info.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_controls_layout.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_queue_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/widgets/native_video_controls.dart';
import 'package:stash_app_flutter/features/playback/presentation/widgets/scrubbing_preview.dart';
import 'package:stash_app_flutter/features/playback/presentation/widgets/video_controls/video_progress_bar.dart';
import 'package:stash_app_flutter/features/playback/presentation/widgets/video_controls/video_playback_controls.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/presentation/providers/desktop_capabilities_provider.dart';
import 'package:stash_app_flutter/core/tv/android_tv_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_view_mode.dart';

class FakePlayer extends Mock implements mk.Player {
  FakePlayer({this.isPlaying = false});

  final bool isPlaying;

  @override
  mk.PlayerStream get stream => MockPlayerStream();

  @override
  mk.PlayerState get state => mk.PlayerState(
    playing: isPlaying,
    position: const Duration(seconds: 20),
    duration: const Duration(seconds: 100),
    width: 1920,
    height: 1080,
  );

  @override
  Future<void> seek(Duration position) async {}
}

class MockVttService implements VttService {
  @override
  String? get apiKey => null;

  @override
  Future<List<SpriteInfo>?> fetchSpriteInfo(
    String vttUrl,
    Map<String, String>? headers,
  ) async => const [
    SpriteInfo(
      url: 'https://example.com/sprite.jpg',
      start: 0,
      end: 100,
      x: 0,
      y: 0,
      w: 160,
      h: 90,
    ),
  ];
}

class ActivePlayerState extends PlayerState {
  ActivePlayerState(
    this.scene, {
    this.controlsAutoHideSeconds = 2,
    this.preparingPip = false,
    this.fullscreen = false,
  });

  final Scene scene;
  final bool fullscreen;
  final int controlsAutoHideSeconds;
  final bool preparingPip;
  int volumeChanges = 0;

  @override
  Future<void> setVolume(double volume) async => volumeChanges++;

  @override
  bool get isPreparingPip => preparingPip;

  @override
  GlobalPlayerState build() => GlobalPlayerState(
    activeScene: scene,
    controlsAutoHideSeconds: controlsAutoHideSeconds,
    isFullScreen: fullscreen,
  );
}

class _FeedbackRepository extends Fake implements GraphQLSceneRepository {
  final calls = <Object>[];
  bool fail = false;

  Future<void> _record(Object call) async {
    if (fail) throw Exception('offline');
    calls.add(call);
  }

  @override
  Future<void> updateSceneRating(String id, int rating100) =>
      _record((id, rating100));

  @override
  Future<void> incrementSceneOCounter(String id) => _record(id);
}

/// Errors emitted by every [MockPlayerStream].
final _playerErrors = StreamController<String>.broadcast();

class MockPlayerStream extends Fake implements mk.PlayerStream {
  @override
  Stream<bool> get playing => const Stream.empty();

  @override
  Stream<String> get error => _playerErrors.stream;

  @override
  Stream<bool> get completed => const Stream.empty();

  @override
  Stream<Duration> get position => const Stream.empty();

  @override
  Stream<Duration> get duration => const Stream.empty();

  @override
  Stream<double> get volume => const Stream.empty();

  @override
  Stream<double> get rate => const Stream.empty();

  @override
  Stream<int> get width => const Stream.empty();

  @override
  Stream<int> get height => const Stream.empty();

  @override
  Stream<bool> get buffering => const Stream.empty();

  @override
  Stream<mk.Playlist> get playlist => const Stream.empty();

  @override
  Stream<mk.AudioParams> get audioParams => const Stream.empty();

  @override
  Stream<mk.VideoParams> get videoParams => const Stream.empty();

  Stream<List<mk.AudioTrack>> get audioTracks => const Stream.empty();

  Stream<List<mk.VideoTrack>> get videoTracks => const Stream.empty();

  Stream<List<mk.SubtitleTrack>> get subtitleTracks => const Stream.empty();

  Stream<mk.AudioTrack> get audioTrack => const Stream.empty();

  Stream<mk.VideoTrack> get videoTrack => const Stream.empty();

  Stream<mk.SubtitleTrack> get subtitleTrack => const Stream.empty();

  @override
  Stream<List<String>> get subtitle => const Stream.empty();
}

class FakeVideoController extends Mock implements VideoController {
  FakeVideoController({this.isPlaying = false});

  final bool isPlaying;

  @override
  mk.Player get player => FakePlayer(isPlaying: isPlaying);

  @override
  ValueNotifier<PlatformVideoController?> get notifier => ValueNotifier(null);

  @override
  Future<void> get waitUntilFirstFrameRendered async {}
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

  int playCalls = 0;
  int pauseCalls = 0;

  @override
  Future<void> play() async {
    playCalls++;
    stateMachine.forceState(dc.SessionState.playing);
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    stateMachine.forceState(dc.SessionState.paused);
  }

  @override
  Future<void> connect() async {}

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> loadMedia(dc.CastMedia media) async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> setSubtitle(dc.CastSubtitle? subtitle) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  setUpAll(() {
    mk.MediaKit.ensureInitialized();
    seedPreferences({});
  });

  testWidgets('renders controls normally', (tester) async {
    final scene = _buildScene();
    await _pumpControls(tester, scene: scene);

    expect(find.byType(NativeVideoControls), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    final context = tester.element(find.byType(NativeVideoControls));
    final button = tester.widget<IconButton>(
      find.byKey(const Key('video_play_pause_button')),
    );
    expect(
      button.style?.backgroundColor?.resolve(const <WidgetState>{}),
      Theme.of(context).colorScheme.primary,
    );
    expect(
      button.style?.minimumSize?.resolve(const <WidgetState>{})?.width,
      56,
    );
    expect(
      tester.getCenter(find.byKey(const Key('video_transport_controls'))),
      tester.getCenter(find.byType(NativeVideoControls)),
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('video_play_pause_button')),
        matching: find.byType(VideoPlaybackControls),
      ),
      findsNothing,
    );
  });

  testWidgets('hides controls before Android captures the PiP transition', (
    tester,
  ) async {
    await _pumpControls(tester, scene: _buildScene(), preparingPip: true);
    expect(find.byType(NativeVideoControls), findsOneWidget);
    expect(find.byKey(const Key('video_play_pause_button')), findsNothing);
    expect(find.byType(VideoProgressBar), findsNothing);
  });

  testWidgets('queue navigation keeps play centered at either end', (
    tester,
  ) async {
    final first = _buildScene();
    final second = _buildScene(id: 'next_scene_id');
    await _pumpControls(tester, scene: first);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(NativeVideoControls)),
    );
    container.read(playbackQueueProvider.notifier).setSequence([
      first,
      second,
    ], 0);
    await tester.pump();

    IconButton previous = tester.widget(
      find.ancestor(
        of: find.byIcon(Icons.skip_previous_rounded),
        matching: find.byType(IconButton),
      ),
    );
    IconButton next = tester.widget(
      find.ancestor(
        of: find.byIcon(Icons.skip_next_rounded),
        matching: find.byType(IconButton),
      ),
    );
    expect(previous.onPressed, isNull);
    expect(next.onPressed, isNotNull);
    expect(
      previous.style?.minimumSize?.resolve(const <WidgetState>{})?.width,
      48,
    );
    final playCenter = tester.getCenter(
      find.byKey(const Key('video_play_pause_button')),
    );
    expect(playCenter, tester.getCenter(find.byType(NativeVideoControls)));

    // Availability follows the playing scene, here the last of its queue.
    container.read(playbackQueueProvider.notifier).setSequence([
      second,
      first,
    ], 0);
    await tester.pump();

    previous = tester.widget(
      find.ancestor(
        of: find.byIcon(Icons.skip_previous_rounded),
        matching: find.byType(IconButton),
      ),
    );
    next = tester.widget(
      find.ancestor(
        of: find.byIcon(Icons.skip_next_rounded),
        matching: find.byType(IconButton),
      ),
    );
    expect(previous.onPressed, isNotNull);
    expect(next.onPressed, isNull);
    expect(
      tester.getCenter(find.byKey(const Key('video_play_pause_button'))),
      playCenter,
    );
  });

  testWidgets('center transport stays clear of bottom controls inline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 180);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final first = _buildScene();
    final second = _buildScene(id: 'next_scene_id');
    await _pumpControls(tester, scene: first);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(NativeVideoControls)),
    );
    container.read(playbackQueueProvider.notifier).setSequence([
      first,
      second,
    ], 0);
    await tester.pump();

    final transport = tester.getRect(
      find.byKey(const Key('video_transport_controls')),
    );
    final bottomControls = tester.getRect(
      find.byWidgetPredicate(
        (w) =>
            w is VideoPlaybackControls &&
            w.placement == PlayerControlPlacement.bottom,
      ),
    );
    expect(transport.overlaps(bottomControls), isFalse);
  });

  for (final fullscreen in [false, true]) {
    for (final scale in [0.8, 1.0, 1.5]) {
      testWidgets(
        'desktop/web transport is bottom left (fullscreen=$fullscreen, scale=$scale)',
        (tester) async {
          tester.view.physicalSize = const Size(640, 360);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final first = _buildScene();
          await _pumpControls(
            tester,
            scene: first,
            isDesktop: true,
            scale: scale,
            onFullScreenToggle: () {},
          );
          final container = ProviderScope.containerOf(
            tester.element(find.byType(NativeVideoControls)),
          );
          container.read(playbackQueueProvider.notifier).setSequence([
            first,
            _buildScene(id: 'next_scene_id'),
          ], 0);
          container
              .read(playerStateProvider.notifier)
              .setFullScreen(fullscreen);
          await tester.pump();

          final transportFinder = find.byKey(
            const Key('video_transport_controls'),
          );
          expect(transportFinder, findsOneWidget);
          expect(
            find.ancestor(
              of: transportFinder,
              matching: find.byType(VideoPlaybackControls),
            ),
            findsOneWidget,
          );
          final transport = tester.getRect(transportFinder);
          final progress = tester.getRect(find.byType(VideoProgressBar));
          final player = tester.getRect(find.byType(NativeVideoControls));
          expect(transport.top, greaterThanOrEqualTo(progress.bottom));
          expect(transport.left, lessThan(player.left + 20));
          final play = find.byKey(const Key('video_play_pause_button'));
          final playCenter = tester.getCenter(play);
          expect(
            tester.getCenter(find.byIcon(Icons.skip_previous_rounded)).dx,
            lessThan(playCenter.dx),
          );
          expect(
            tester.getCenter(find.byIcon(Icons.skip_next_rounded)).dx,
            greaterThan(playCenter.dx),
          );

          container.read(playbackQueueProvider.notifier).setIndex(1);
          await tester.pump();
          expect(tester.getCenter(play), playCenter);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('can render without visible controls', (tester) async {
    final scene = _buildScene();
    await _pumpControls(tester, scene: scene, showControls: false);

    expect(find.byType(NativeVideoControls), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
    expect(find.byType(VideoProgressBar), findsNothing);
  });

  testWidgets('drag seek feedback stays centered when preview appears', (
    tester,
  ) async {
    final scene = _buildScene(vttPath: '/api/vtt');
    await _pumpControls(tester, scene: scene);

    final feedback = find.byKey(const Key('video_seek_feedback'));
    final initialCenter = tester.getCenter(feedback);
    final playerRect = tester.getRect(find.byType(NativeVideoControls));
    final gesture = await tester.startGesture(
      Offset(playerRect.left + playerRect.width / 4, playerRect.center.dy),
    );

    await gesture.moveBy(const Offset(80, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(ScrubbingPreview), findsOneWidget);
    expect(tester.getCenter(feedback), initialCenter);

    await gesture.up();
  });

  testWidgets('touch double-tap seeks and further taps keep seeking', (
    tester,
  ) async {
    await _pumpControls(tester, scene: _buildScene());
    final rect = tester.getRect(find.byType(NativeVideoControls));
    final right = Offset(rect.left + rect.width * 0.75, rect.center.dy);
    final controlsShown = find.byType(VideoProgressBar).evaluate().length;

    await tester.tapAt(right);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(right);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('+10s'), findsOneWidget);

    // A third tap inside the streak window adds another step, no double tap.
    await tester.tapAt(right);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('+20s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(VideoProgressBar).evaluate().length, controlsShown);

    // Dragging right after a tap seek still seeks.
    final gesture = await tester.startGesture(right);
    await gesture.moveBy(const Offset(-80, 0));
    await tester.pump();
    expect(find.textContaining(RegExp(r'^-\d+s$')), findsOneWidget);
    await gesture.up();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('mobile ignores touches in the top dead zone', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await _pumpControls(tester, scene: _buildScene(), revealControls: false);
      final rect = tester.getRect(find.byType(NativeVideoControls));
      expect(
        find.byKey(const Key('video_top_touch_dead_zone')),
        findsOneWidget,
      );

      final top = Offset(rect.left + rect.width * 0.75, rect.top + 8);
      await tester.tapAt(top);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(top);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('+10s'), findsNothing);
      await tester.pump(const Duration(seconds: 1));

      final below = Offset(top.dx, rect.center.dy);
      await tester.tapAt(below);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(below);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('+10s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('touch drags from the side edges do not seek', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      // Android reports a wider Back zone on the right than the minimum.
      tester.view.systemGestureInsets = const FakeViewPadding(right: 180);
      addTearDown(tester.view.reset);
      final verticalDrags = <double>[];
      await _pumpControls(
        tester,
        scene: _buildScene(),
        revealControls: false,
        onInlineVerticalDrag: verticalDrags.add,
      );
      final rect = tester.getRect(find.byType(NativeVideoControls));
      final seeking = find.textContaining(RegExp(r'^[+-]\d+s$'));
      Future<void> drag(
        double x,
        Offset by, {
        PointerDeviceKind kind = PointerDeviceKind.touch,
        required bool seeks,
      }) async {
        final gesture = await tester.startGesture(
          Offset(x, rect.center.dy),
          kind: kind,
        );
        for (var i = 0; i < 4; i++) {
          await gesture.moveBy(by / 4);
        }
        await tester.pump();
        expect(seeking, seeks ? findsOneWidget : findsNothing);
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));
      }

      const right = Offset(200, 0);
      await drag(rect.left + 10, right, seeks: false);
      await drag(rect.left + 40, right, seeks: true);
      await drag(rect.right - 50, -right, seeks: false);
      await drag(rect.right - 70, -right, seeks: true);
      await drag(
        rect.left + 10,
        right,
        kind: PointerDeviceKind.mouse,
        seeks: true,
      );
      expect(verticalDrags, isEmpty);
      await drag(rect.left + 10, const Offset(0, 100), seeks: false);
      expect(verticalDrags, isNotEmpty);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('mouse double-click toggles fullscreen without seeking', (
    tester,
  ) async {
    var toggles = 0;
    await _pumpControls(
      tester,
      scene: _buildScene(),
      isDesktop: true,
      onFullScreenToggle: () => toggles++,
    );
    final rect = tester.getRect(find.byType(NativeVideoControls));
    final right = Offset(rect.left + rect.width * 0.75, rect.center.dy);

    await tester.tapAt(right, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(right, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 50));

    expect(toggles, 1);
    expect(find.text('+10s'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('inline touch drags report vertical movement to the host', (
    tester,
  ) async {
    var dragged = 0.0;
    await _pumpControls(
      tester,
      scene: _buildScene(),
      onInlineVerticalDrag: (dy) => dragged += dy,
    );
    final center = tester.getCenter(find.byType(NativeVideoControls));
    await tester.timedDragFrom(
      center + const Offset(120, 0),
      const Offset(0, 120),
      const Duration(milliseconds: 200),
    );
    expect(dragged, greaterThan(64));

    dragged = 0;
    await tester.timedDragFrom(
      center,
      const Offset(120, 0),
      const Duration(milliseconds: 200),
    );
    expect(dragged, 0);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('swipe seek sensitivity multiplies the seek distance', (
    tester,
  ) async {
    Future<int> swipe(int? sensitivity) async {
      seedPreferences({'video_swipe_seek_sensitivity': ?sensitivity});
      await tester.pumpWidget(const SizedBox());
      await _pumpControls(tester, scene: _buildScene());
      final rect = tester.getRect(find.byType(NativeVideoControls));
      final gesture = await tester.startGesture(
        Offset(rect.left + rect.width / 4, rect.center.dy),
      );
      // The first move only wins the gesture arena and picks the axis.
      await gesture.moveBy(const Offset(40, 0));
      await gesture.moveBy(Offset(rect.width / 2, 0));
      await tester.pump();
      final label = tester
          .widget<Text>(find.textContaining(RegExp(r'^\+\d+s$')))
          .data!;
      await gesture.up();
      await tester.pump(const Duration(seconds: 1));
      return int.parse(label.substring(1, label.length - 1));
    }

    final base = await swipe(null);
    expect(base, greaterThan(0));
    expect(await swipe(5), closeTo(base * 5, 3));
    // An out-of-range stored value falls back to the default.
    expect(await swipe(6), base);
  });

  testWidgets('mouse drag seeks even when it moves mostly vertically', (
    tester,
  ) async {
    await _pumpControls(tester, scene: _buildScene(), isDesktop: true);
    final rect = tester.getRect(find.byType(NativeVideoControls));
    final gesture = await tester.startGesture(
      Offset(rect.left + rect.width / 4, rect.center.dy),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(10, 40));
    await gesture.moveBy(const Offset(80, 10));
    await tester.pump();

    expect(find.textContaining(RegExp(r'^\+\d+s$')), findsOneWidget);
    await gesture.up();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'shows subtitle generation menu when no captions and caption path is null',
    (tester) async {
      final scene = _buildScene(captions: const [], captionPath: null);
      await _pumpControls(tester, scene: scene);

      expect(find.byIcon(Icons.subtitles_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'shows subtitle generation menu when no captions and caption path is empty',
    (tester) async {
      final scene = _buildScene(captions: const [], captionPath: '   ');
      await _pumpControls(tester, scene: scene);

      expect(find.byIcon(Icons.subtitles_rounded), findsOneWidget);
    },
  );

  testWidgets('shows subtitle generation menu when only vtt path is present', (
    tester,
  ) async {
    final scene = _buildScene(captions: const [], vttPath: '/api/vtt');
    await _pumpControls(tester, scene: scene);

    expect(find.byIcon(Icons.subtitles_rounded), findsOneWidget);
  });

  testWidgets(
    'shows subtitle generation menu when only caption endpoint exists but no vtt/metadata',
    (tester) async {
      final scene = _buildScene(
        captions: const [],
        captionPath: '/api/caption',
      );
      await _pumpControls(tester, scene: scene);

      expect(find.byIcon(Icons.subtitles_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'does not show Default option when captions metadata exists but vtt path is empty',
    (tester) async {
      final scene = _buildScene(
        captions: const [VideoCaption(languageCode: 'en', captionType: 'srt')],
        vttPath: ' ',
      );
      await _pumpControls(tester, scene: scene);

      expect(find.byIcon(Icons.subtitles_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.subtitles_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Default'), findsNothing);
      expect(find.text('EN (srt)'), findsOneWidget);
    },
  );

  testWidgets('marks None as selected when subtitle language is null', (
    tester,
  ) async {
    final scene = _buildScene(
      captions: const [VideoCaption(languageCode: 'en', captionType: 'srt')],
      vttPath: '/api/vtt',
    );
    await _pumpControls(tester, scene: scene);

    await tester.tap(find.byIcon(Icons.subtitles_rounded));
    await tester.pumpAndSettle();

    expect(find.text('None'), findsOneWidget);
  });

  testWidgets('marks Unknown (srt) as selected for 00/srt selection', (
    tester,
  ) async {
    final scene = _buildScene(
      captions: const [VideoCaption(languageCode: '00', captionType: 'srt')],
      captionPath: null,
    );
    await _pumpControls(tester, scene: scene);

    await tester.tap(find.byIcon(Icons.subtitles_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Unknown (srt)'), findsOneWidget);
  });

  testWidgets('inline controls start hidden', (tester) async {
    await _pumpControls(
      tester,
      scene: _buildScene(),
      onInlineBack: () {},
      revealControls: false,
    );

    expect(
      find.byKey(const Key('video_play_pause_button')).hitTestable(),
      findsNothing,
    );
  });

  testWidgets('a failed start reveals hidden inline controls', (tester) async {
    await _pumpControls(
      tester,
      scene: _buildScene(),
      onInlineBack: () {},
      revealControls: false,
    );
    final playPause = find
        .byKey(const Key('video_play_pause_button'))
        .hitTestable();
    expect(playPause, findsNothing);

    // Browsers report blocked autoplay as a player error while paused.
    _playerErrors.add('play() failed because the user did not interact');
    await tester.pump(const Duration(milliseconds: 350));

    expect(playPause, findsOneWidget);
  });

  testWidgets('inline back control follows video controls visibility', (
    tester,
  ) async {
    var backPressed = false;

    await _pumpControls(
      tester,
      scene: _buildScene(),
      isPlaying: true,
      onInlineBack: () => backPressed = true,
    );

    expect(find.byKey(const Key('inline_video_back_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('inline_video_back_button')));
    await tester.pump();

    expect(backPressed, isTrue);

    await tester.pump(const Duration(milliseconds: 2100));

    expect(
      find.byKey(const Key('inline_video_back_button')).hitTestable(),
      findsNothing,
    );
    expect(
      find.byKey(const Key('video_play_pause_button')).hitTestable(),
      findsNothing,
    );
  });

  testWidgets('playing controls respect the selected auto-hide delay', (
    tester,
  ) async {
    await _pumpControls(
      tester,
      scene: _buildScene(),
      isPlaying: true,
      controlsAutoHideSeconds: 5,
      onInlineBack: () {},
    );

    await tester.pump(const Duration(seconds: 4));
    expect(
      find.byKey(const Key('inline_video_back_button')).hitTestable(),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 1100));
    expect(
      find.byKey(const Key('inline_video_back_button')).hitTestable(),
      findsNothing,
    );
  });

  testWidgets('hidden controls leave keyboard focus until a key reveals them', (
    tester,
  ) async {
    await _pumpControls(
      tester,
      scene: _buildScene(),
      isPlaying: true,
      isDesktop: true,
      onInlineBack: () {},
    );
    final back = find.byKey(const Key('inline_video_back_button'));
    FocusNode backNode() => Focus.of(
      tester.element(find.descendant(of: back, matching: find.byType(Icon))),
    );

    await tester.pump(const Duration(milliseconds: 2100));
    expect(back.hitTestable(), findsNothing);
    expect(backNode().canRequestFocus, isFalse);

    // A key on the player surface brings the controls back for traversal.
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(back.hitTestable(), findsOneWidget);
    expect(backNode().canRequestFocus, isTrue);

    // Keyboard focus on a control holds the controls open past auto-hide.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    backNode().requestFocus();
    await tester.pump(const Duration(milliseconds: 2100));
    expect(back.hitTestable(), findsOneWidget);
    expect(backNode().hasPrimaryFocus, isTrue);
  });

  testWidgets('the theater button shows only where the host supports it', (
    tester,
  ) async {
    final button = find.byKey(const Key('video_theater_button'));
    await _pumpControls(tester, scene: _buildScene());
    expect(button, findsNothing);

    await tester.pumpWidget(const SizedBox());
    var toggles = 0;
    await _pumpControls(
      tester,
      scene: _buildScene(),
      onTheaterToggle: () => toggles++,
    );
    await tester.ensureVisible(button);
    await tester.tap(button);
    expect(toggles, 1);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('the wheel changes volume only outside theater mode', (
    tester,
  ) async {
    await _pumpControls(tester, scene: _buildScene(), onTheaterToggle: () {});
    final container = ProviderScope.containerOf(
      tester.element(find.byType(NativeVideoControls)),
    );
    final player =
        container.read(playerStateProvider.notifier) as ActivePlayerState;
    Future<void> wheel() => tester.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(400, 100),
        scrollDelta: Offset(0, 50),
      ),
    );

    await wheel();
    expect(player.volumeChanges, 1);
    await container.read(theaterModeProvider.notifier).toggle();
    addTearDown(() async {
      await (await openPreferences()).remove(TheaterModeNotifier.storageKey);
    });
    await wheel();
    expect(player.volumeChanges, 1);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a full top-right layout stays clear of Back on a phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 220);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await openPreferences();
    addTearDown(() => prefs.remove(PlayerControlsLayoutNotifier.inlineKey));
    await prefs.setString(
      PlayerControlsLayoutNotifier.inlineKey,
      jsonEncode([
        for (final id in ['fullscreen', 'playlist', 'speed', 'random'])
          {'id': id, 'visible': true, 'placement': 'topRight'},
      ]),
    );
    await _pumpControls(
      tester,
      scene: _buildScene(),
      scale: 1.5,
      onInlineBack: () {},
      onRandomScene: () {},
    );

    expect(tester.takeException(), isNull);
    final controls = tester.getRect(
      find.byKey(const Key('video_top_right_controls')),
    );
    expect(controls.right, lessThanOrEqualTo(390));
    expect(
      controls.left,
      greaterThanOrEqualTo(
        tester.getRect(find.byKey(const Key('inline_video_back_button'))).right,
      ),
    );
  });

  testWidgets('fullscreen rates the scene and adds to its O-count', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _FeedbackRepository();
    final scene = _buildScene().copyWith(rating100: 70, oCounter: 12);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          desktopCapabilitiesProvider.overrideWithValue(false),
          sharedPreferencesProvider.overrideWithValue(await openPreferences()),
          sceneRepositoryProvider.overrideWithValue(repository),
          playerStateProvider.overrideWith(
            () => ActivePlayerState(scene, fullscreen: true),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(Brightness.light, Colors.teal),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => NativeVideoControls(
                controller: FakeVideoController(),
                onFullScreenToggle: () {},
                onRandomScene: () {},
                scene: ref.watch(playerStateProvider).activeScene!,
                isFullscreenSurface: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    final rating = find.byKey(const Key('video_rating_button'));
    if (rating.hitTestable().evaluate().isEmpty) {
      await tester.tapAt(const Offset(195, 600));
      await tester.pump(const Duration(milliseconds: 350));
    }
    final oCount = find.byKey(const Key('video_o_count_button'));
    Finder text(Finder button, String value) =>
        find.descendant(of: button, matching: find.text(value));

    expect(text(rating, '3.50'), findsOneWidget);
    final playlist = find.byKey(const Key('fullscreen_playlist_button'));
    expect(
      tester.getRect(rating).right,
      lessThanOrEqualTo(tester.getRect(oCount).left),
    );
    expect(
      tester.getRect(oCount).right,
      lessThanOrEqualTo(tester.getRect(playlist).left),
    );
    final shown = tester.getRect(
      find.byKey(const Key('video_top_right_controls')),
    );
    final random = find.byKey(const Key('fullscreen_random_scene_button'));
    expect(tester.getRect(random).right, lessThanOrEqualTo(shown.right));
    await tester.tap(oCount);
    await tester.pump();
    expect(text(oCount, '13'), findsOneWidget);

    await tester.tap(rating);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.star_border).last);
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(text(rating, '5'), findsOneWidget);
    expect(repository.calls, [scene.id, (scene.id, 100)]);

    // A failure keeps the confirmed count and says so.
    repository.fail = true;
    if (oCount.hitTestable().evaluate().isEmpty) {
      await tester.tapAt(const Offset(195, 600));
      await tester.pump(const Duration(milliseconds: 350));
    }
    await tester.tap(oCount);
    await tester.pump();
    expect(text(oCount, '13'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('inline controls follow the saved button layout', (tester) async {
    final prefs = await openPreferences();
    addTearDown(() => prefs.remove(PlayerControlsLayoutNotifier.inlineKey));
    await prefs.setString(
      PlayerControlsLayoutNotifier.inlineKey,
      jsonEncode([
        {'id': 'fullscreen', 'visible': true, 'placement': 'topRight'},
        {'id': 'playlist', 'visible': true, 'placement': 'topRight'},
        {'id': 'cast', 'visible': false, 'placement': 'bottom'},
      ]),
    );
    await _pumpControls(tester, scene: _buildScene());

    expect(find.byIcon(Icons.cast_rounded), findsNothing);
    final fullscreen = tester.getCenter(
      find.byKey(const Key('video_fullscreen_button')),
    );
    final playlist = tester.getCenter(
      find.byKey(const Key('inline_video_playlist_button')),
    );
    expect(fullscreen.dy, playlist.dy);
    expect(fullscreen.dx, lessThan(playlist.dx));
    expect(
      fullscreen.dy,
      lessThan(tester.getCenter(find.byType(NativeVideoControls)).dy),
    );
  });

  testWidgets('renders grey top gradient behind inline back row', (
    tester,
  ) async {
    await _pumpControls(tester, scene: _buildScene(), onInlineBack: () {});

    expect(find.byKey(const Key('inline_video_top_gradient')), findsOneWidget);
    final topGradient = tester.widget<Container>(
      find.byKey(const Key('inline_video_top_gradient')),
    );
    final bottomGradient = tester.widget<Container>(
      find.byKey(const Key('inline_video_bottom_gradient')),
    );
    final top =
        (topGradient.decoration! as BoxDecoration).gradient! as LinearGradient;
    final bottom =
        (bottomGradient.decoration! as BoxDecoration).gradient!
            as LinearGradient;
    expect(top.begin, Alignment.topCenter);
    expect(bottom.begin, Alignment.bottomCenter);
    expect(bottom.colors, top.colors);

    final playlist = tester.widget<IconButton>(
      find.byKey(const Key('inline_video_playlist_button')),
    );
    final fullscreen = tester.widget<IconButton>(
      find.byKey(const Key('video_fullscreen_button')),
    );
    expect(
      fullscreen.style?.minimumSize?.resolve(const <WidgetState>{}),
      playlist.style?.minimumSize?.resolve(const <WidgetState>{}),
    );
    expect(
      fullscreen.style?.foregroundColor?.resolve(const <WidgetState>{}),
      playlist.style?.foregroundColor?.resolve(const <WidgetState>{}),
    );
    final transport = tester.widget<Container>(
      find.byKey(const Key('video_transport_controls')),
    );
    expect(transport.decoration, isNull);
  });

  testWidgets('renders grey top gradient behind fullscreen back row', (
    tester,
  ) async {
    await _pumpControls(
      tester,
      scene: _buildScene(),
      onFullScreenToggle: () {},
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(NativeVideoControls)),
    );
    container.read(playerStateProvider.notifier).setFullScreen(true);
    await tester.pump();

    expect(
      find.byKey(const Key('fullscreen_video_top_gradient')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('fullscreen_video_bottom_gradient')),
      findsOneWidget,
    );
    final playlist = tester.widget<IconButton>(
      find.byKey(const Key('fullscreen_playlist_button')),
    );
    final fullscreen = tester.widget<IconButton>(
      find.byKey(const Key('video_fullscreen_button')),
    );
    expect(
      fullscreen.style?.minimumSize?.resolve(const <WidgetState>{}),
      playlist.style?.minimumSize?.resolve(const <WidgetState>{}),
    );
    expect(
      fullscreen.style?.foregroundColor?.resolve(const <WidgetState>{}),
      playlist.style?.foregroundColor?.resolve(const <WidgetState>{}),
    );
  });

  testWidgets('play button resumes an active cast session', (tester) async {
    final scene = _buildScene();
    await _pumpControls(tester, scene: scene);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(NativeVideoControls)),
    );
    final session = _FakeCastSession();
    session.stateMachine.forceState(dc.SessionState.playing);
    await container
        .read(castServiceProvider.notifier)
        .setActiveSession(session, localWasPlaying: true);
    await tester.pump();

    // Casting and playing: the button pauses the remote.
    await tester.tap(find.byKey(const Key('video_play_pause_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(session.pauseCalls, 1);
    expect(container.read(castServiceProvider).remoteIsPlaying, isFalse);

    // Paused: the same button has to resume the remote, not the local player.
    await tester.tap(find.byKey(const Key('video_play_pause_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(session.playCalls, 1);
    expect(container.read(castServiceProvider).remoteIsPlaying, isTrue);
  });

  testWidgets(
    'fullscreen controls render and trigger the random scene button',
    (tester) async {
      var randomPressed = false;

      await _pumpControls(
        tester,
        scene: _buildScene(),
        onFullScreenToggle: () {},
        onRandomScene: () => randomPressed = true,
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(NativeVideoControls)),
      );
      container.read(playerStateProvider.notifier).setFullScreen(true);
      await tester.pump();

      final randomButton = find.byKey(
        const Key('fullscreen_random_scene_button'),
      );
      expect(randomButton, findsOneWidget);

      await tester.tap(randomButton);
      await tester.pump();

      expect(randomPressed, isTrue);
    },
  );

  group('Android TV fullscreen controller', () {
    tearDown(AndroidTvPlatform.resetForTest);

    testWidgets(
      'Left/Right seek when hidden, Confirm toggles UI on, D-pad selects elements, Progress Bar seeks, and Confirm clicks selected buttons',
      (tester) async {
        final tvPlayer = _TvRecordingPlayer(
          playing: true,
          position: const Duration(seconds: 30),
          duration: const Duration(seconds: 120),
        );
        var fullscreenToggled = 0;
        await _pumpTvFullscreenControls(
          tester,
          tvPlayer,
          onFullScreenToggle: () => fullscreenToggled++,
        );

        // Fullscreen starts with UI visible and Play/Pause focused.
        final playPauseFinder = find.byKey(
          const Key('video_play_pause_button'),
        );
        expect(playPauseFinder, findsOneWidget);
        expect(
          Focus.of(
            tester.element(
              find
                  .descendant(of: playPauseFinder, matching: find.byType(Icon))
                  .first,
            ),
          ).hasFocus,
          isTrue,
        );

        // 1. Back hides UI while staying in fullscreen (does not toggle fullscreen).
        expect(AndroidTvPlatform.dispatchBackInterceptor(), isTrue);
        await tester.pumpAndSettle();
        expect(fullscreenToggled, 0);
        final bottomGradient = tester.widget<AnimatedOpacity>(
          find.ancestor(
            of: find.byKey(const Key('fullscreen_video_bottom_gradient')),
            matching: find.byType(AnimatedOpacity),
          ),
        );
        expect(bottomGradient.opacity, 0.0);
        // The still-mounted inline surface must not consume the next Back.
        expect(AndroidTvPlatform.dispatchBackInterceptor(), isFalse);

        // 2. While UI is hidden, Right seeks +10s and Left seeks -10s without
        //    opening the controls UI.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tvPlayer.seeks.last, const Duration(seconds: 40));

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tvPlayer.seeks.last, const Duration(seconds: 50));

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tvPlayer.seeks.last, const Duration(seconds: 40));

        // UI must remain hidden while seeking via Left/Right.
        final stillHidden = tester.widget<AnimatedOpacity>(
          find.ancestor(
            of: find.byKey(const Key('fullscreen_video_bottom_gradient')),
            matching: find.byType(AnimatedOpacity),
          ),
        );
        expect(stillHidden.opacity, 0.0);

        // Let transient seek pill clear.
        await tester.pump(const Duration(milliseconds: 900));

        // 3. While UI is hidden, short Confirm toggles UI ON (does NOT pause).
        final pauseCountBefore = tvPlayer.pauseCalls;
        await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
        await tester.pump(const Duration(milliseconds: 80));
        await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(tvPlayer.pauseCalls, pauseCountBefore);
        final nowVisible = tester.widget<AnimatedOpacity>(
          find.ancestor(
            of: find.byKey(const Key('fullscreen_video_bottom_gradient')),
            matching: find.byType(AnimatedOpacity),
          ),
        );
        expect(nowVisible.opacity, 1.0);

        // 4. With UI ON and Play/Pause selected, Confirm clicks Play/Pause.
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tvPlayer.pauseCalls, pauseCountBefore + 1);

        // 5. D-pad Up selects Progress Bar; Left/Right seeks while selected.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pumpAndSettle();
        final progressFinder = find.byKey(const Key('tv_video_progress_bar'));
        expect(
          Focus.of(
            tester.element(
              find
                  .descendant(
                    of: progressFinder,
                    matching: find.byType(AnimatedContainer),
                  )
                  .first,
            ),
          ).hasFocus,
          isTrue,
        );

        final seeksBeforeBar = tvPlayer.seeks.length;
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tvPlayer.seeks.length, seeksBeforeBar + 1);
        expect(tvPlayer.seeks.last, const Duration(seconds: 50));

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tvPlayer.seeks.last, const Duration(seconds: 40));

        // 6. D-pad Up moves to Top Bar, Left selects the Back button, and
        //    Confirm clicks it to exit fullscreen.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pumpAndSettle();
        final topBackIcon = find.byIcon(Icons.arrow_back_rounded);
        for (var i = 0; i < 3; i++) {
          if (Focus.of(tester.element(topBackIcon)).hasFocus) break;
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          await tester.pumpAndSettle();
        }
        expect(Focus.of(tester.element(topBackIcon)).hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(fullscreenToggled, 1);

        // Let auto-hide/reset timers settle cleanly before test teardown.
        await tester.pump(const Duration(seconds: 6));
      },
    );

    testWidgets(
      'revealing the HUD after auto-hide returns to the progress bar',
      (tester) async {
        final tvPlayer = _TvRecordingPlayer(
          playing: true,
          position: const Duration(seconds: 30),
          duration: const Duration(seconds: 120),
        );
        await _pumpTvFullscreenControls(tester, tvPlayer);
        bool progressFocused() => Focus.of(
          tester.element(
            find
                .descendant(
                  of: find.byKey(const Key('tv_video_progress_bar')),
                  matching: find.byType(AnimatedContainer),
                )
                .first,
          ),
        ).hasFocus;
        double hudOpacity() => tester
            .widget<AnimatedOpacity>(
              find.ancestor(
                of: find.byKey(const Key('fullscreen_video_bottom_gradient')),
                matching: find.byType(AnimatedOpacity),
              ),
            )
            .opacity;

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pumpAndSettle();
        expect(progressFocused(), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tvPlayer.seeks.last, const Duration(seconds: 40));

        // Playback continues, so the HUD auto-hides after its 5s delay.
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        expect(hudOpacity(), 0.0);

        // Confirm reveals the HUD (does not pause) with the progress bar still
        // selected, so Right keeps seeking.
        await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
        await tester.pump(const Duration(milliseconds: 80));
        await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(hudOpacity(), 1.0);
        expect(tvPlayer.pauseCalls, 0);
        expect(progressFocused(), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tvPlayer.seeks.last, const Duration(seconds: 50));

        await tester.pump(const Duration(seconds: 6));
      },
    );
  });
}

/// Pumps fullscreen [NativeVideoControls] in Android TV mode around [tvPlayer].
Future<void> _pumpTvFullscreenControls(
  WidgetTester tester,
  _TvRecordingPlayer tvPlayer, {
  VoidCallback? onFullScreenToggle,
}) async {
  tester.view.physicalSize = const Size(960, 540);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  seedPreferences({});
  final prefs = await openPreferences();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        desktopCapabilitiesProvider.overrideWithValue(false),
        androidTvModeProvider.overrideWithValue(true),
        sharedPreferencesProvider.overrideWithValue(prefs),
        vttServiceProvider.overrideWithValue(MockVttService()),
        playerStateProvider.overrideWith(
          () => _TvFullscreenPlayerState(_buildScene()),
        ),
      ],
      child: AndroidTvScope(
        isAndroidTv: true,
        child: MaterialApp(
          theme: AppTheme.buildTheme(
            Brightness.dark,
            Colors.teal,
            isAndroidTv: true,
          ),
          home: Scaffold(
            body: Stack(
              children: [
                ExcludeFocus(
                  child: Offstage(
                    child: NativeVideoControls(
                      controller: _TvRecordingVideoController(tvPlayer),
                      scene: _buildScene(),
                    ),
                  ),
                ),
                NativeVideoControls(
                  controller: _TvRecordingVideoController(tvPlayer),
                  onFullScreenToggle: onFullScreenToggle,
                  scene: _buildScene(),
                  isFullscreenSurface: true,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

class _TvRecordingPlayer extends Mock implements mk.Player {
  _TvRecordingPlayer({
    required this.playing,
    required this.position,
    required this.duration,
  });

  bool playing;
  Duration position;
  final Duration duration;
  final List<Duration> seeks = [];
  int playCalls = 0;
  int pauseCalls = 0;

  @override
  mk.PlayerStream get stream => MockPlayerStream();

  @override
  mk.PlayerState get state => mk.PlayerState(
    playing: playing,
    position: position,
    duration: duration,
    width: 1920,
    height: 1080,
  );

  @override
  Future<void> seek(Duration target) async {
    seeks.add(target);
    position = target;
  }

  @override
  Future<void> play() async {
    playCalls++;
    playing = true;
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    playing = false;
  }
}

class _TvRecordingVideoController extends Fake implements VideoController {
  _TvRecordingVideoController(this.player);

  @override
  final mk.Player player;
}

class _TvFullscreenPlayerState extends PlayerState {
  _TvFullscreenPlayerState(this.scene);

  final Scene scene;

  @override
  GlobalPlayerState build() => GlobalPlayerState(
    activeScene: scene,
    isFullScreen: true,
    fullscreenPhase: FullscreenPhase.fullscreen,
    controlsAutoHideSeconds: 5,
  );
}

Scene _buildScene({
  String id = 'test_scene_id',
  List<VideoCaption> captions = const [],
  String? captionPath,
  String? vttPath,
}) {
  return Scene(
    id: id,
    title: 'Test Scene',
    date: DateTime(2025, 1, 1),
    rating100: 0,
    oCounter: 0,
    organized: false,
    interactive: false,
    resumeTime: null,
    playCount: 0,
    playDuration: 0,
    files: const [],
    urls: const [],
    captions: captions,
    paths: ScenePaths(
      screenshot: null,
      preview: null,
      stream: null,
      caption: captionPath,
      vtt: vttPath,
      sprite: null,
    ),
    studioId: '',
    studioName: '',
    studioImagePath: null,
    performerIds: const [],
    performerNames: const [],
    performerImagePaths: const [],
    tagIds: const [],
    tagNames: const [],
  );
}

Future<void> _pumpControls(
  WidgetTester tester, {
  required Scene scene,
  bool showControls = true,
  bool isPlaying = false,
  int controlsAutoHideSeconds = 2,
  bool isDesktop = false,
  double scale = 1,
  bool preparingPip = false,
  VoidCallback? onInlineBack,
  VoidCallback? onFullScreenToggle,
  VoidCallback? onRandomScene,
  VoidCallback? onTheaterToggle,
  ValueChanged<double>? onInlineVerticalDrag,
  bool revealControls = true,
}) async {
  final mockController = FakeVideoController(isPlaying: isPlaying);

  final mockPrefs = await openPreferences();
  final controls = NativeVideoControls(
    controller: mockController,
    onInlineBack: onInlineBack,
    onFullScreenToggle: onFullScreenToggle,
    onRandomScene: onRandomScene,
    onTheaterToggle: onTheaterToggle,
    onInlineVerticalDrag: onInlineVerticalDrag,
    showControls: showControls,
    scene: scene,
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        desktopCapabilitiesProvider.overrideWithValue(isDesktop),
        sharedPreferencesProvider.overrideWithValue(mockPrefs),
        vttServiceProvider.overrideWithValue(MockVttService()),
        playerStateProvider.overrideWith(
          () => ActivePlayerState(
            scene,
            controlsAutoHideSeconds: controlsAutoHideSeconds,
            preparingPip: preparingPip,
          ),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.buildTheme(
          Brightness.light,
          Colors.teal,
          fontSizeFactor: scale,
        ),
        darkTheme: AppTheme.darkTheme,
        home: Scaffold(body: controls),
      ),
    ),
  );

  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));

  // Inline controls open hidden; tap the surface like a user to reveal them.
  if (revealControls && showControls) {
    await tester.tapAt(tester.getCenter(find.byType(NativeVideoControls)));
    await tester.pump(const Duration(milliseconds: 350));
  }
}
