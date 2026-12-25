/// GUI end-to-end test: drives the real app against a Stash server seeded by
/// https://github.com/Alchemist-Aloha/stash-test-server.
///
/// Devices cannot read host environment variables, so the server is passed
/// with `--dart-define`; the test skips when `STASH_URL` is empty:
///
/// ```bash
/// set -a; source ../stash-test-server/stash-test-server.env; set +a
/// flutter test integration_test -d linux \
///   --dart-define="STASH_URL=$STASH_URL" \
///   --dart-define="STASH_API_KEY=$STASH_API_KEY" \
///   --dart-define="STASH_USERNAME=$STASH_USERNAME" \
///   --dart-define="STASH_PASSWORD=$STASH_PASSWORD"
/// ```
///
/// On the Android emulator the host's loopback is `http://10.0.2.2:9999`.
///
/// Profiles and stored credentials stay in memory; session cookies use a
/// disposable support directory instead of the developer's app data.
library;

import 'dart:io' show HttpClient, Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../test/support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/data/preferences/one_time_tips.dart';
import 'package:stash_app_flutter/core/presentation/widgets/bottom_sheet_panel_chrome.dart';
import 'package:stash_app_flutter/core/presentation/widgets/filter_widgets.dart';
import 'package:stash_app_flutter/features/navigation/presentation/widgets/mini_player.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_queue_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_settings.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scene_details_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/widgets/player_surface.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_card.dart';
import 'package:stash_app_flutter/features/playback/presentation/widgets/video_controls/video_progress_bar.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';
import 'package:stash_app_flutter/core/utils/environment.dart';
import 'package:stash_app_flutter/main.dart' as app;
import 'package:wakelock_plus/wakelock_plus.dart';

import 'e2e_helpers.dart';
import 'stash_scene_fixture.dart';

const _hostSupportDir = String.fromEnvironment('STASH_E2E_SUPPORT_DIR');

// Only enable against a disposable database and copy of the media files.
const _deleteFixtureFiles = bool.fromEnvironment('STASH_E2E_DELETE_FILES');

// Values from stash-test-server fixtures/profile.json (pinned by tag v2).
const _excludedSceneTitle = 'Ember Field';
const _captionedSceneTitle = 'Coastal Drift';
const _tabs = <(IconData, Set<String>)>[
  (Icons.people, {'Mara Quill', 'Theo Vance', 'Iris Kade', 'June Ash'}),
  (
    Icons.business,
    {'Meridian Media Group', 'Aurora Pictures', 'Northwind Studio'},
  ),
  (Icons.local_offer, {'Abstract', 'Fractal', 'Geometry', 'Nature', 'Ocean'}),
  (
    Icons.perm_media,
    {'Ocean Studies', 'Geometry Pack', 'Favourites Selection'},
  ),
];

Future<void> _search(
  WidgetTester tester,
  AppLocalizations l10n,
  String query,
) async {
  await tapWhenReady(tester, find.byTooltip(l10n.common_search));
  final field = find.byWidgetPredicate(
    (widget) =>
        widget is TextField &&
        widget.decoration?.hintText == l10n.scenes_search_hint,
    description: 'scene search field',
  );
  await pumpUntil(tester, field);
  await tester.enterText(field, query);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await pumpUntil(tester, field, gone: true);
}

Future<void> _exerciseSceneSearch(
  WidgetTester tester,
  AppLocalizations l10n,
) async {
  final filter = find.byTooltip(l10n.common_filter);
  final apply = find.text(l10n.common_apply_filters);
  final organized = find.byWidgetPredicate(
    (widget) =>
        widget is BooleanCriterionInput &&
        widget.label == l10n.common_organized,
  );
  await _search(tester, l10n, _excludedSceneTitle);
  await pumpUntil(tester, sceneCard(_excludedSceneTitle));
  expect(find.byType(SceneCard), findsOneWidget);

  await tapWhenReady(tester, filter);
  await tapWhenReady(
    tester,
    find.descendant(of: organized, matching: find.text(l10n.common_yes)),
  );
  await tapWhenReady(tester, apply);
  await pumpUntil(tester, find.text(l10n.common_no_items));
  expect(find.byType(SceneCard), findsNothing);

  await _search(tester, l10n, sceneTitle);
  await pumpUntil(tester, sceneCard(sceneTitle));
  expect(find.byType(SceneCard), findsOneWidget);

  await _search(tester, l10n, _excludedSceneTitle);
  await pumpUntil(tester, find.text(l10n.common_no_items));
  await tapWhenReady(tester, filter);
  await tapWhenReady(tester, find.text(l10n.common_reset));
  await tapWhenReady(tester, apply);
  await pumpUntil(tester, sceneCard(_excludedSceneTitle));
  expect(find.byType(SceneCard), findsOneWidget);

  // The server-seeded preset clears the active search and changes list order.
  final presets = find.byTooltip(l10n.common_saved_filters);
  final topRated = find.text('Top rated');
  await tapWhenReady(tester, presets);
  await tapWhenReady(tester, topRated);
  await pumpUntil(tester, topRated, gone: true);
  await pumpUntil(
    tester,
    find.text(l10n.common_searching_for(_excludedSceneTitle)),
    gone: true,
  );
  List<int> visibleRatings() => [
    for (final card in tester.widgetList<SceneCard>(find.byType(SceneCard)))
      card.scene.rating100 ?? -1,
  ];
  await pumpUntilCondition(tester, () {
    final ratings = visibleRatings();
    return ratings.length > 1 &&
        [for (var i = 1; i < ratings.length; i++) ratings[i] <= ratings[i - 1]]
            .every((ordered) => ordered);
  }, 'unfiltered scenes in descending rating order after applying Top rated');

  await _search(tester, l10n, sceneTitle);
  await pumpUntil(tester, sceneCard(sceneTitle));
}

Future<void> _exerciseExpandedPanelHeights(
  WidgetTester tester,
  AppLocalizations l10n,
) async {
  final panel = find.descendant(
    of: find.byType(BottomSheet),
    matching: find.byType(FrostedPanel),
  );
  await tapWhenReady(tester, find.byTooltip(l10n.common_filter));
  await pumpUntil(tester, panel);
  await tester.pump(const Duration(milliseconds: 350));
  final filterBounds = tester.getRect(panel);
  await tester.binding.handlePopRoute();
  await pumpUntil(tester, panel, gone: true);

  await tapWhenReady(tester, find.byTooltip(l10n.common_saved_filters));
  await pumpUntil(tester, find.text('Top rated'));
  await tester.pump(const Duration(milliseconds: 350));
  expect(tester.getRect(panel), filterBounds);
  expect(find.text(l10n.save_preset).hitTestable(), findsOneWidget);
  await tapWhenReady(tester, find.text(l10n.common_close));
  await pumpUntil(tester, panel, gone: true);
}

Future<void> _exerciseDeletePlayingScene(
  WidgetTester tester,
  AppLocalizations l10n,
) async {
  final cards = find.byType(SceneCard);
  await pumpUntil(tester, cards);
  final container = ProviderScope.containerOf(tester.element(cards.first));
  final player = container.read(playerStateProvider.notifier);
  final queue = container.read(playbackQueueProvider.notifier);
  await pumpUntilCondition(
    tester,
    () => queue.state.sequence.length >= 4,
    'the scene grid to populate the main playback queue',
  );
  final sequence = queue.state.sequence;
  final deleted = sequence[1];
  final successor = sequence[2];
  final following = sequence[3];
  final card = find.byWidgetPredicate(
    (widget) => widget is SceneCard && widget.scene.id == deleted.id,
  );
  final client = HttpClient();
  addTearDown(() => client.close(force: true));
  expect(await stashSceneExists(client, deleted.id), isTrue);
  await unlinkScenePreviews(client, [deleted.id, successor.id, following.id]);

  Future<void> waitForPlayback(String id) => pumpUntilCondition(tester, () {
    final state = container.read(playerStateProvider);
    final media = state.player?.state;
    return state.activeScene?.id == id &&
        media != null &&
        media.playing &&
        (media.width ?? 0) > 0 &&
        media.position > const Duration(milliseconds: 500);
  }, 'scene $id to decode and play');

  Finder control(String id, String tooltip) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is PlayerSurface && widget.scene.id == id,
    ),
    matching: find.byTooltip(tooltip),
  );

  Future<void> revealTransport(String id) async {
    final pause = control(id, l10n.common_pause);
    await pumpUntil(tester, pause);
    if (pause.hitTestable().evaluate().isEmpty) {
      await tester.tap(pause, warnIfMissed: false);
      await pumpUntil(tester, pause.hitTestable());
    }
  }

  try {
    await tapWhenReady(tester, card);
    await waitForPlayback(deleted.id);
    final oldPlayer = container.read(playerStateProvider).player;
    expect(queue.state.activeQueueId, PlaybackQueueIds.main);
    expect(queue.state.currentIndex, 1);

    final handle = find.byKey(const Key('scene_panel_handle')).hitTestable();
    if (handle.evaluate().isNotEmpty) {
      await tester.drag(handle, Offset(0, -tester.getCenter(handle).dy));
    }
    await pumpUntil(tester, find.byKey(const Key('scene_action_buttons')));

    final more = find.byKey(const Key('scene_action_more'));
    if (more.evaluate().isNotEmpty) await tapWhenReady(tester, more);
    await tapWhenReady(tester, find.byKey(const Key('scene_action_delete')));
    await tapWhenReady(tester, find.widgetWithText(ChoiceChip, l10n.files));
    await tapWhenReady(
      tester,
      find.widgetWithText(FilledButton, l10n.common_delete),
    );

    await waitForPlayback(successor.id);
    expect(container.read(playerStateProvider).player, isNot(same(oldPlayer)));
    expect(location(tester), '/scenes/scene/${successor.id}');
    await pumpUntilCondition(
      tester,
      () => !container.read(sceneListProvider).isLoading,
      'the scene list to finish loading',
    );
    await tester.pump();

    await revealTransport(successor.id);
    final next = control(successor.id, l10n.common_skip_next);
    final previous = control(successor.id, l10n.common_skip_previous);
    expect(previous.hitTestable(), findsOneWidget);
    final previousButton = find.ancestor(
      of: previous,
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(previousButton).onPressed, isNotNull);
    expect(next.hitTestable(), findsOneWidget);
    await tapWhenReady(tester, next);
    await waitForPlayback(following.id);
    await revealTransport(following.id);
    await tapWhenReady(
      tester,
      control(following.id, l10n.common_skip_previous),
    );
    await waitForPlayback(successor.id);
    expect(await stashSceneExists(client, deleted.id), isFalse);
    await backTo(tester, '/scenes');
    await pumpUntil(tester, find.byType(SceneCard));
    expect(
      find.byKey(ValueKey('scene_card_${deleted.id}')),
      findsNothing,
      reason: 'the deleted scene must be gone on Back',
    );
    expect(
      container
          .read(sceneListProvider)
          .requireValue
          .take(3)
          .map((scene) => scene.id),
      [sequence.first.id, successor.id, following.id],
      reason: 'deleting a scene must not reshuffle the random sort',
    );
  } finally {
    player.stop();
    await pumpUntilCondition(
      tester,
      () => player.currentVideoController == null,
      'native playback to release after the deletion test',
    );
  }
}

/// Shows a server caption while signed in with a session cookie, which mpv
/// must send with the caption request too.
Future<void> _exerciseSubtitles(
  WidgetTester tester,
  AppLocalizations l10n,
) async {
  final context = tester.element(find.byType(SceneCard).first);
  final container = ProviderScope.containerOf(context);
  await _search(tester, l10n, _captionedSceneTitle);
  final card = sceneCard(_captionedSceneTitle);
  await pumpUntil(tester, card);
  final scene = tester.widget<SceneCard>(card).scene;
  final server = HttpClient();
  addTearDown(() => server.close(force: true));
  final original = await readStashScene(server, scene.id);
  addTearDown(() => restoreStashScene(server, scene.id, original));

  await tapWhenReady(tester, card);
  // Finders that skip offstage widgets, and so taps, crash on this page: it
  // keeps a related strip alive off screen that has not been laid out.
  await pumpUntilCondition(tester, () {
    final playback = container.read(playerStateProvider);
    final player = playback.player;
    return playback.activeScene?.id == scene.id &&
        player != null &&
        player.state.playing &&
        (player.state.width ?? 0) > 0;
  }, 'the captioned scene to play');
  final notifier = container.read(playerStateProvider.notifier);
  final player = container.read(playerStateProvider).player!;
  await player.pause();
  await player.seek(const Duration(seconds: 2));

  // The first cue of stash-test-server's English WebVTT and German SRT.
  final english = find.text(
    'The tide rolls in over the test pattern.',
    skipOffstage: false,
  );
  final german = find.text(
    'Die Flut rollt über das Testbild.',
    skipOffstage: false,
  );
  await notifier.setSubtitle('en', captionType: 'vtt');
  await pumpUntil(tester, english);
  await notifier.setSubtitle('de', captionType: 'srt');
  await pumpUntil(tester, german);
  expect(english, findsNothing);

  // Stash has no such track, so the working one stays shown and selected.
  await notifier.setSubtitle('fr', captionType: 'srt');
  expect(container.read(playerStateProvider).selectedSubtitleLanguage, 'de');
  await pumpUntil(tester, german);
  await notifier.setSubtitle('none');
  await pumpUntil(tester, german, gone: true);

  notifier.stop();
  await backTo(tester, '/scenes');
  await pumpUntil(
    tester,
    find.byType(SceneDetailsPage, skipOffstage: false),
    gone: true,
  );
}

Future<void> _exerciseScene(WidgetTester tester, AppLocalizations l10n) async {
  final card = sceneCard(sceneTitle);
  final id = tester.widget<SceneCard>(card).scene.id;
  final server = HttpClient();
  addTearDown(() => server.close(force: true));
  final original = await readStashScene(server, id);
  addTearDown(() => restoreStashScene(server, id, original));
  final container = ProviderScope.containerOf(tester.element(card));
  final playerNotifier = container.read(playerStateProvider.notifier);
  final surface = find.byWidgetPredicate(
    (widget) =>
        widget is PlayerSurface && widget.scene.id == id && widget.showControls,
    description: 'player surface for $sceneTitle',
  );
  final rating = find.byKey(const Key('scene_rating_controls'));
  final oneStar = find.descendant(of: rating, matching: find.text('1'));
  final miniPlayer = find.byType(MiniPlayer);
  Future<void> openScene() async {
    await tapWhenReady(tester, card);
    await pumpUntil(tester, surface);
    await pumpUntil(tester, miniPlayer, gone: true);
    expect(location(tester), '/scenes/scene/$id');
  }

  Future<void> stopScene() async {
    await backTo(tester, '/scenes');
    await pumpUntil(tester, miniPlayer);
    await tapWhenReady(
      tester,
      find.descendant(
        of: miniPlayer,
        matching: find.byTooltip(l10n.common_close),
      ),
    );
    await pumpUntil(tester, miniPlayer, gone: true);
    await pumpUntilCondition(
      tester,
      () => playerNotifier.currentVideoController == null,
      'the native playback session to release',
    );
  }

  Future<void> revealRating() async {
    final title = find.descendant(
      of: find.byKey(const Key('scene_header_title')),
      matching: find.text(sceneTitle),
    );
    await pumpUntil(tester, title.hitTestable());

    // The title is pinned outside the list. Raise the panel by its handle so
    // portrait video leaves enough room for the rating row to be tapped.
    final handle = find.byKey(const Key('scene_panel_handle')).hitTestable();
    await pumpUntil(tester, handle);
    await tester.drag(handle, Offset(0, -tester.getCenter(handle).dy));
    await pumpUntil(tester, rating.hitTestable());
  }

  try {
    await openScene();
    final player = tester.widget<PlayerSurface>(surface).controller.player;
    final initialPosition = player.state.position;
    await pumpUntilCondition(
      tester,
      () =>
          player.state.playing &&
          (player.state.width ?? 0) > 0 &&
          player.state.position >
              initialPosition + const Duration(milliseconds: 500),
      'authenticated native playback to decode video and advance',
    );

    Future<void> setPlaying(bool playing) async {
      final tooltip = playing ? l10n.common_play : l10n.common_pause;
      final button = find.descendant(
        of: surface,
        matching: find.byTooltip(tooltip),
      );
      // Inline controls open hidden and auto-hide while playing; reveal them
      // by tapping the video like a viewer would. Tap through the finder, not
      // tapAt: macOS renders into a non-implicit view that tapAt never reaches.
      if (button.hitTestable().evaluate().isEmpty) {
        await pumpUntil(tester, button);
        await tester.tap(button.first, warnIfMissed: false);
        await pumpUntil(tester, button.hitTestable());
      }
      await tapWhenReady(tester, button);
      await pumpUntilCondition(
        tester,
        () => player.state.playing == playing,
        playing ? 'playback to start' : 'playback to pause',
      );
    }

    // Pause first so uninterrupted playback cannot satisfy the seek check.
    await setPlaying(false);

    final slider = find.descendant(
      of: find.byType(VideoProgressBar),
      matching: find.byType(Slider),
    );
    final midpoint = player.state.duration ~/ 2;
    expect(
      player.state.position,
      lessThan(midpoint - const Duration(seconds: 2)),
    );
    await tapWhenReady(tester, slider);
    await pumpUntilCondition(
      tester,
      () =>
          (player.state.position - midpoint).abs() < const Duration(seconds: 1),
      'the native position to seek to the middle of the video',
    );
    final seekedAt = player.state.position;
    await setPlaying(true);
    await pumpUntilCondition(
      tester,
      () =>
          player.state.position > seekedAt + const Duration(milliseconds: 250),
      'playback to advance after the seek',
    );
    await setPlaying(false);
    final pausedAt = player.state.position;

    await revealRating();
    expect(oneStar, findsNothing);
    await tapWhenReady(tester, rating);
    await tapWhenReady(tester, find.byTooltip(l10n.scene_rating_stars(1)));
    await tapWhenReady(tester, find.text(l10n.common_apply));
    await pumpUntil(tester, oneStar);
    await stopScene();

    final saved = await readStashScene(server, id);
    expect(saved['rating100'], 20);
    expect(saved['resume_time'], closeTo(pausedAt.inMilliseconds / 1000, 1));

    await openScene();
    final resumed = tester.widget<PlayerSurface>(surface).controller.player;
    expect(resumed, isNot(same(player)));
    await pumpUntilCondition(
      tester,
      () =>
          resumed.state.playing &&
          (resumed.state.width ?? 0) > 0 &&
          resumed.state.position > Duration.zero,
      'reopened scene to decode video in a new session',
    );
    expect(
      resumed.state.position.inMilliseconds / 1000,
      closeTo(saved['resume_time'] as num, 2),
      reason: 'the new player should start at the saved position, not zero',
    );
    await revealRating();
    expect(oneStar, findsOneWidget);

    // Returning through the mini-player must keep the active native session.
    await backTo(tester, '/scenes');
    await tapWhenReady(
      tester,
      find.descendant(
        of: miniPlayer,
        matching: find.byTooltip(l10n.common_pause),
      ),
    );
    await pumpUntilCondition(
      tester,
      () => !resumed.state.playing,
      'the mini-player to pause the active session',
    );
    final miniPosition = resumed.state.position;
    await tapWhenReady(
      tester,
      find.descendant(of: miniPlayer, matching: find.text(sceneTitle)),
    );
    await pumpUntil(tester, miniPlayer, gone: true);
    await pumpUntil(tester, surface);
    expect(location(tester), '/scenes/scene/$id');
    expect(
      tester.widget<PlayerSurface>(surface).controller.player,
      same(resumed),
    );
    expect(resumed.state.position, greaterThanOrEqualTo(miniPosition));

    await stopScene();
  } finally {
    if (playerNotifier.currentVideoController != null) {
      playerNotifier.stop();
      await pumpUntilCondition(
        tester,
        () => playerNotifier.currentVideoController == null,
        'playback cleanup before restoring the fixture',
      );
    }
  }
}

class _IsolatedSupportPath extends PathProviderPlatform {
  _IsolatedSupportPath(this.inner, this.supportPath);

  final PathProviderPlatform inner;
  final String supportPath;

  @override
  Future<String> getApplicationSupportPath() async => supportPath;

  @override
  Future<String?> getTemporaryPath() => inner.getTemporaryPath();

  @override
  Future<String?> getApplicationCachePath() => inner.getApplicationCachePath();

  @override
  Future<String?> getApplicationDocumentsPath() =>
      inner.getApplicationDocumentsPath();
}

// Headless Linux need not provide the desktop power-management portal.
class _NoopWakelock implements WakelockPlusLinuxPlugin {
  @override
  bool get isMock => true;

  @override
  Future<void> toggle({required bool enable}) async {}

  @override
  Future<bool> get enabled async => false;
}

void main() {
  // The waits below drive frames explicitly. Avoid extra live/pointer frames
  // contending with native player startup on hosted Apple runners.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;

  testWidgets(
    _deleteFixtureFiles
        ? 'removes the playing scene from the random-sorted list and keeps transport navigation'
        : 'connects with both auth modes, filters the library, and plays and edits a scene',
    skip: stashUrl.isEmpty,
    timeout: const Timeout(Duration(minutes: 10)),
    (tester) async {
      expect(stashApiKey, isNotEmpty, reason: 'pass STASH_API_KEY');
      expect(stashUsername, isNotEmpty, reason: 'pass STASH_USERNAME');
      expect(stashPassword, isNotEmpty, reason: 'pass STASH_PASSWORD');
      expect(
        isTestMode,
        isFalse,
        reason: 'native playback needs real app mode',
      );
      await verifyStashFixture();

      final platform = PathProviderPlatform.instance;
      var supportPath = _hostSupportDir;
      if (supportPath.isEmpty) {
        final cacheDir = await getTemporaryDirectory();
        // macOS can return the sandbox cache path before it exists.
        await cacheDir.create(recursive: true);
        final support = await cacheDir.createTemp('stashflow-e2e-support-');
        supportPath = support.path;
        // Best-effort: late app writes can race the recursive delete (ENOTEMPTY).
        addTearDown(
          () => support
              .delete(recursive: true)
              .then<void>((_) {}, onError: (Object _) {}),
        );
      }
      PathProviderPlatform.instance = _IsolatedSupportPath(
        platform,
        supportPath,
      );
      addTearDown(() => PathProviderPlatform.instance = platform);
      FlutterSecureStorage.setMockInitialValues({});
      seedPreferences({
        'app_language': 'en',
        if (_deleteFixtureFiles) 'scene_sort_field': 'random',
        'last_app_update_check_timestamp':
            DateTime.now().millisecondsSinceEpoch,
        // Keep the short fixture from auto-advancing; leave resume enabled.
        for (final tip in OneTimeTip.values) tip.key: false,
        PlayerSettingsStore.playEndBehaviorKey: 'stop',
        PlayerSettingsStore.controlsAutoHideSecondsKey:
            PlayerSettingsStore.maxControlsAutoHideSeconds,
      });
      if (Platform.isLinux) {
        final wakelock = wakelockPlusPlatformInstance;
        wakelockPlusPlatformInstance = _NoopWakelock();
        addTearDown(() => wakelockPlusPlatformInstance = wakelock);
      }
      final l10n = lookupAppLocalizations(const Locale('en'));

      // Keep the test binding's error handlers active while pumping the app.
      final onError = FlutterError.onError;
      final onPlatformError = PlatformDispatcher.instance.onError;
      final print = debugPrint;
      try {
        await app.main();
      } finally {
        FlutterError.onError = onError;
        PlatformDispatcher.instance.onError = onPlatformError;
        debugPrint = print;
      }

      final configure = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(l10n.common_configure_now),
      );
      await tapWhenReady(tester, configure);
      const apiProfile = 'stash-test-server-api-key';
      await fillProfile(tester, l10n, apiProfile);
      await tester.enterText(
        field(l10n.settings_server_auth_apikey),
        stashApiKey,
      );
      await testAndSaveProfile(tester, l10n, apiProfile);

      await backTo(tester, '/scenes');
      await pumpUntil(tester, find.byType(SceneCard));
      await _exerciseExpandedPanelHeights(tester, l10n);
      await switchToPasswordProfile(tester, l10n);
      if (_deleteFixtureFiles) {
        await _exerciseDeletePlayingScene(tester, l10n);
        return;
      }
      await _exerciseSceneSearch(tester, l10n);
      await _exerciseScene(tester, l10n);
      await _exerciseSubtitles(tester, l10n);

      for (final (icon, names) in _tabs) {
        final tab = navTab(icon);
        await pumpUntil(tester, tab);
        await tester.tap(tab.first);
        await pumpUntil(tester, anyText(names));
      }
    },
  );
}
