import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/tv/android_tv_provider.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/stream_resolver.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_settings.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/pages/settings/playback_settings_page.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/settings_page_shell.dart';

import '../../../../../helpers/test_helpers.dart' as helpers;

import 'package:stash_app_flutter/features/playback/presentation/providers/local_caption_settings.dart';

class _NoDownloadedModels extends LocalCaptionSettingsNotifier {
  @override
  LocalCaptionSettings build() => const LocalCaptionSettings(loading: false);
}

Future<void> pumpTestWidget(
  WidgetTester tester, {
  SharedPreferencesWithCache? prefs,
  required Widget child,
  List<dynamic> overrides = const [],
}) => helpers.pumpTestWidget(
  tester,
  prefs: prefs,
  child: child,
  overrides: [
    localCaptionSettingsProvider.overrideWith(_NoDownloadedModels.new),
    ...overrides,
  ],
);

void main() {
  late SharedPreferencesWithCache prefs;

  setUp(() async {
    seedPreferences({'video_gravity_orientation': true});
    prefs = await openPreferences();
  });

  for (final scale in [0.5, 2.0]) {
    testWidgets(
      'Android audio focus defaults on and persists independently at scale $scale',
      (tester) async {
        tester.view.physicalSize = const Size(400, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        Future<void> open() async {
          await pumpTestWidget(
            tester,
            prefs: prefs,
            child: Theme(
              data: AppTheme.buildTheme(
                Brightness.light,
                Colors.teal,
                fontSizeFactor: scale,
              ),
              child: const PlaybackSettingsPage(),
            ),
          );
          await tester.pumpAndSettle();
        }

        await open();
        final tile = find.widgetWithText(
          SwitchListTile,
          'Pause when other apps play media',
        );
        await tester.ensureVisible(tile);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(tile).value, isTrue);
        expect(
          PlayerSettingsStore(prefs).load().enableBackgroundPlayback,
          isTrue,
        );
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(
          prefs.getBool(PlayerSettingsStore.respectAudioFocusKey),
          isFalse,
        );
        final container = ProviderScope.containerOf(
          tester.element(find.byType(PlaybackSettingsPage)),
        );
        expect(container.read(playerStateProvider).respectAudioFocus, isFalse);
        await tester.pumpWidget(const SizedBox());
        await open();
        expect(tester.widget<SwitchListTile>(tile).value, isFalse);
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }

  testWidgets('desktop hides background playback and always enables it', (
    tester,
  ) async {
    await prefs.setBool(PlayerSettingsStore.enableBackgroundPlaybackKey, false);
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pause when other apps play media'), findsNothing);
    expect(find.text('Background Playback'), findsNothing);
    expect(PlayerSettingsStore(prefs).load().enableBackgroundPlayback, isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  for (final saved in <bool?>[null, false, true]) {
    testWidgets('Android auto-PiP defaults off and preserves saved $saved', (
      tester,
    ) async {
      if (saved != null) {
        await prefs.setBool(PlayerSettingsStore.autoPipKey, saved);
      }
      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: const PlaybackSettingsPage(),
      );
      await tester.pumpAndSettle();
      final tile = find.byKey(const Key('settings_auto_pip'));
      await tester.ensureVisible(tile);
      expect(tester.widget<SwitchListTile>(tile).value, saved ?? false);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(PlaybackSettingsPage)),
      );
      expect(
        container.read(playerStateProvider.notifier).autoPip,
        saved ?? false,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  testWidgets('Android background-only options follow background playback', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();
    const dependent = [
      'Pause when other apps play media',
      'Picture-in-picture on leave',
      'System media controls',
    ];
    for (final title in dependent) {
      expect(find.text(title), findsOneWidget);
    }
    await tester.tap(
      find.widgetWithText(SwitchListTile, 'Background Playback'),
    );
    await tester.pumpAndSettle();
    for (final title in dependent) {
      expect(find.text(title), findsNothing);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('default resolution shows only for transcoded sources', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();
    expect(find.text('Default Resolution'), findsNothing);

    await tester.tap(find.text('Default Stream Source'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HLS').last);
    await tester.pumpAndSettle();
    expect(prefs.getString(defaultStreamSourceKey), 'hls');
    expect(find.text('Default Resolution'), findsOneWidget);

    await tester.tap(find.text('Default Resolution'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('720p').last);
    await tester.pumpAndSettle();
    expect(prefs.getString(defaultStreamResolutionKey), 'STANDARD_HD');
  });

  testWidgets(
    'mpv selectors persist, pair direct output, and restore defaults',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: const PlaybackSettingsPage(),
      );
      await tester.pumpAndSettle();
      final store = PlayerSettingsStore(prefs);
      expect(store.loadVideoConfiguration().vo, isNull);
      expect(store.loadVideoConfiguration().hwdec, isNull);

      Future<void> select(String title, String option) async {
        await tester.ensureVisible(find.text(title));
        await tester.pumpAndSettle();
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        final choice = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(option),
        );
        await tester.ensureVisible(choice);
        await tester.pumpAndSettle();
        await tester.tap(choice);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await select(
        'Video output (vo)',
        'Direct Android output (mediacodec_embed)',
      );
      expect(prefs.getString(PlayerSettingsStore.mpvVoKey), 'mediacodec_embed');
      expect(prefs.getString(PlayerSettingsStore.mpvHwdecKey), 'mediacodec');
      expect(store.loadVideoConfiguration().vo, 'mediacodec_embed');
      expect(store.loadVideoConfiguration().hwdec, 'mediacodec');

      await select('Hardware decoding (hwdec)', 'Software decoding (no)');
      expect(prefs.getString(PlayerSettingsStore.mpvVoKey), 'default');
      expect(prefs.getString(PlayerSettingsStore.mpvHwdecKey), 'no');
      expect(store.loadVideoConfiguration().vo, isNull);
      expect(store.loadVideoConfiguration().hwdec, 'no');
      await select('Video output (vo)', 'GPU output (gpu)');
      expect(store.loadVideoConfiguration().vo, 'gpu');
      expect(store.loadVideoConfiguration().hwdec, 'no');

      // Reopening the settings page must show the persisted pair.
      await tester.pumpWidget(const SizedBox());
      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: const PlaybackSettingsPage(),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Hardware decoding (hwdec)'));
      await tester.pumpAndSettle();
      expect(find.text('Software decoding (no)'), findsOneWidget);
      expect(find.textContaining('GPU output (gpu)'), findsOneWidget);

      await select('Video output (vo)', 'GPU next output (gpu-next, Android)');
      expect(store.loadVideoConfiguration().vo, 'gpu-next');
      await select('Video output (vo)', 'Platform default');
      await select('Hardware decoding (hwdec)', 'Platform default');
      expect(store.loadVideoConfiguration().vo, isNull);
      expect(store.loadVideoConfiguration().hwdec, isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('desktop mpv selectors exclude Android-only choices', (
    tester,
  ) async {
    await prefs.setString(PlayerSettingsStore.mpvVoKey, 'mediacodec_embed');
    await prefs.setString(PlayerSettingsStore.mpvHwdecKey, 'mediacodec');
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();
    final title = find.text('Video output (vo)');
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.text('Embedded output (libmpv)'), findsOneWidget);
    expect(find.text('GPU output (gpu)'), findsNothing);
    expect(find.text('GPU next output (gpu-next, Android)'), findsNothing);
    expect(find.text('Embedded software output (libmpv)'), findsOneWidget);
    expect(find.text('Direct Android output (mediacodec_embed)'), findsNothing);
    await tester.tap(find.text('Embedded output (libmpv)'));
    await tester.pumpAndSettle();
    expect(PlayerSettingsStore(prefs).loadVideoConfiguration().vo, 'libmpv');

    await tester.ensureVisible(find.text('Hardware decoding (hwdec)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hardware decoding (hwdec)'));
    await tester.pumpAndSettle();
    expect(find.text('Software decoding (no)'), findsOneWidget);
    expect(find.text('Android hardware decoder (mediacodec)'), findsNothing);
    expect(
      find.text('Android hardware decoder, copy-back (mediacodec-copy)'),
      findsNothing,
    );
    expect(find.text('VA-API decoding (vaapi)'), findsOneWidget);
    expect(find.text('NVIDIA decoding (nvdec)'), findsOneWidget);
    expect(find.text('VDPAU decoding, copy-back (vdpau-copy)'), findsOneWidget);
    await tester.tap(find.text('VA-API decoding, copy-back (vaapi-copy)'));
    await tester.pumpAndSettle();
    expect(
      PlayerSettingsStore(prefs).loadVideoConfiguration().hwdec,
      'vaapi-copy',
    );
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    await tester.tap(title);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Embedded software output (libmpv)'));
    await tester.pumpAndSettle();
    final software = PlayerSettingsStore(prefs).loadVideoConfiguration();
    expect(software.vo, 'libmpv');
    expect(software.enableHardwareAcceleration, isFalse);
    await tester.pumpWidget(const SizedBox());
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Embedded software output (libmpv)'),
      findsOneWidget,
    );
    expect(prefs.getString(PlayerSettingsStore.mpvVoKey), 'libmpv-software');
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets(
    'rendering selectors and custom config validate, save and reset',
    (tester) async {
      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: const PlaybackSettingsPage(),
      );
      await tester.pumpAndSettle();
      final interpolation = find.text('Frame interpolation (interpolation)');
      await tester.ensureVisible(interpolation);
      await tester.pumpAndSettle();
      await tester.tap(interpolation);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enabled (yes)'));
      await tester.pumpAndSettle();
      final store = PlayerSettingsStore(prefs);
      expect(store.loadMpvProperties()['video-sync'], 'display-resample');
      final editor = find.byType(TextField).last;
      await tester.ensureVisible(editor);
      await tester.pumpAndSettle();
      await tester.enterText(editor, 'vo=gpu');
      final save = find.widgetWithText(FilledButton, 'Save').last;
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Use supported option=value lines (maximum 16,384 characters).',
        ),
        findsOneWidget,
      );
      expect(prefs.containsKey(PlayerSettingsStore.mpvConfKey), isFalse);
      await tester.enterText(editor, 'tscale=linear\ndeband=yes');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(store.loadMpvProperties()['tscale'], 'linear');
      expect(store.mpvConf, 'tscale=linear\ndeband=yes');
      await tester.enterText(editor, '');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(store.mpvConf, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  for (final scale in [0.5, 2.0]) {
    for (final width in [400.0, 1200.0]) {
      for (final brightness in Brightness.values) {
        testWidgets(
          'mpv settings fit width $width, scale $scale, $brightness',
          (tester) async {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            await pumpTestWidget(
              tester,
              prefs: prefs,
              child: Theme(
                data: AppTheme.buildTheme(
                  brightness,
                  Colors.teal,
                  fontSizeFactor: scale,
                ),
                child: const PlaybackSettingsPage(),
              ),
            );
            await tester.pumpAndSettle();
            final interpolation = find.text(
              'Frame interpolation (interpolation)',
            );
            await tester.ensureVisible(interpolation);
            await tester.pumpAndSettle();
            await tester.tap(interpolation);
            await tester.pumpAndSettle();
            expect(find.byType(BottomSheet), findsOneWidget);
            expect(tester.takeException(), isNull);
            await tester.tap(find.text('Enabled (yes)'));
            await tester.pumpAndSettle();
            final editor = find.byType(TextField).last;
            await tester.ensureVisible(editor);
            await tester.pumpAndSettle();
            expect(tester.getRect(editor).left, greaterThanOrEqualTo(0));
            expect(tester.getRect(editor).right, lessThanOrEqualTo(width));
            await tester.ensureVisible(
              find.widgetWithText(FilledButton, 'Save').last,
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('PlaybackSettingsPage renders gravity orientation toggle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SettingsPanelCard), findsWidgets);
    expect(find.text('Gravity-controlled orientation'), findsOneWidget);
    expect(
      find.textContaining('Allow rotating between matching orientations'),
      findsOneWidget,
    );

    // Find the switch that is part of the gravity orientation ListTile
    // We can use descendant search
    final gravitySwitch = find.descendant(
      of: find.ancestor(
        of: find.text('Gravity-controlled orientation'),
        matching: find.byType(SwitchListTile),
      ),
      matching: find.byType(Switch),
    );

    expect(tester.widget<Switch>(gravitySwitch).value, isTrue);

    await tester.tap(gravitySwitch);
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(gravitySwitch).value, isFalse);
    expect(prefs.getBool('video_gravity_orientation'), isFalse);
  });

  testWidgets(
    'existing playback selectors persist choices from bottom sheets',
    (tester) async {
      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: const PlaybackSettingsPage(),
      );
      await tester.pumpAndSettle();
      for (final (title, option, key, value) in [
        (
          'End-of-playback behavior',
          'Loop current scene',
          'video_play_end_behavior',
          'loop',
        ),
        (
          'Default Subtitle Language',
          'Japanese',
          'default_subtitle_language',
          'ja',
        ),
        (
          'Subtitle Text Alignment',
          'Right',
          'subtitle_text_alignment',
          'right',
        ),
      ]) {
        await tester.ensureVisible(find.text(title));
        await tester.pumpAndSettle();
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        final choice = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(option),
        );
        await tester.ensureVisible(choice);
        await tester.pumpAndSettle();
        await tester.tap(choice);
        await tester.pumpAndSettle();
        expect(prefs.getString(key), value);
      }
      final state = ProviderScope.containerOf(
        tester.element(find.byType(PlaybackSettingsPage)),
      ).read(playerStateProvider);
      expect(state.playEndBehavior, VideoEndBehavior.loop);
      expect(state.defaultSubtitleLanguage, 'ja');
      expect(state.subtitleTextAlignment, 'right');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('PlaybackSettingsPage omits the obsolete sceneStreams toggle', (
    tester,
  ) async {
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prefer sceneStreams first'), findsNothing);
  });

  testWidgets('PlaybackSettingsPage omits the direct-play setting', (
    tester,
  ) async {
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();

    expect(find.text('Direct-play on scene navigation'), findsNothing);
  });

  testWidgets(
    'PlaybackSettingsPage defaults preferred fullscreen off and persists it',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: const PlaybackSettingsPage(),
      );
      await tester.pumpAndSettle();

      final title = find.text('Open scenes in fullscreen');
      expect(title, findsOneWidget);
      await tester.ensureVisible(title);
      final fullscreenSwitch = find.descendant(
        of: find.ancestor(of: title, matching: find.byType(SwitchListTile)),
        matching: find.byType(Switch),
      );

      expect(tester.widget<Switch>(fullscreenSwitch).value, isFalse);

      await tester.tap(fullscreenSwitch);
      await tester.pumpAndSettle();

      expect(tester.widget<Switch>(fullscreenSwitch).value, isTrue);
      expect(prefs.getBool('video_enter_fullscreen_on_navigation'), isTrue);
    },
  );

  testWidgets(
    'PlaybackSettingsPage renders feed random start position toggle and updates prefs',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: const PlaybackSettingsPage(),
      );
      await tester.pumpAndSettle();

      expect(find.text('Start feed at a random position'), findsOneWidget);
      expect(
        find.textContaining('start from a random position between 0% and 90%'),
        findsOneWidget,
      );

      final feedRandomSwitch = find.descendant(
        of: find.ancestor(
          of: find.text('Start feed at a random position'),
          matching: find.byType(SwitchListTile),
        ),
        matching: find.byType(Switch),
      );

      expect(tester.widget<Switch>(feedRandomSwitch).value, isFalse);

      await tester.tap(feedRandomSwitch);
      await tester.pumpAndSettle();

      expect(tester.widget<Switch>(feedRandomSwitch).value, isTrue);
      expect(prefs.getBool('feed_start_random'), isTrue);
    },
  );

  testWidgets('resume-position changes update the live player state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();

    final title = find.text('Resume from last playing position');
    await tester.ensureVisible(title);
    final resumeSwitch = find.descendant(
      of: find.ancestor(of: title, matching: find.byType(SwitchListTile)),
      matching: find.byType(Switch),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PlaybackSettingsPage)),
      listen: false,
    );

    expect(container.read(playerStateProvider).resumePlayPosition, isTrue);
    await tester.tap(resumeSwitch);
    await tester.pumpAndSettle();

    expect(prefs.getBool('video_resume_play_position'), isFalse);
    expect(container.read(playerStateProvider).resumePlayPosition, isFalse);
  });

  testWidgets('stream timeout defaults to 30 seconds and is saved', (
    tester,
  ) async {
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();
    final setting = find.byKey(const Key('stream-timeout-slider'));
    final slider = find.descendant(of: setting, matching: find.byType(Slider));
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(slider).value, 30);
    await tester.drag(slider, const Offset(2000, 0));
    await tester.pumpAndSettle();

    expect(prefs.getInt(PlayerSettingsStore.networkTimeout.key), 120);
  });

  testWidgets('swipe seek sensitivity is saved', (tester) async {
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();
    final slider = find.byKey(const Key('swipe-seek-sensitivity-slider'));
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    expect(find.text('1×'), findsOneWidget);
    await tester.drag(slider, const Offset(2000, 0));
    await tester.pumpAndSettle();

    expect(prefs.getInt(PlayerSettingsStore.swipeSeekSensitivityKey), 5);
    expect(find.text('5×'), findsOneWidget);
  });

  testWidgets('controls auto-hide slider persists and updates live state', (
    tester,
  ) async {
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const PlaybackSettingsPage(),
    );
    await tester.pumpAndSettle();

    final title = find.text('Player controls auto-hide delay');
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    expect(find.text('2s'), findsOneWidget);
    final sliderFinder = find.byType(Slider).first;
    final slider = tester.widget<Slider>(sliderFinder);
    expect(slider.min, 1);
    expect(slider.max, 10);
    expect(slider.divisions, 9);

    slider.onChanged!(4);
    await tester.pump();
    expect(find.text('4s'), findsOneWidget);
    slider.onChangeEnd!(4);
    await tester.pumpAndSettle();

    expect(prefs.getInt(PlayerSettingsStore.controlsAutoHideSecondsKey), 4);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PlaybackSettingsPage)),
      listen: false,
    );
    expect(container.read(playerStateProvider).controlsAutoHideSeconds, 4);
  });

  for (final scale in [0.5, 2.0]) {
    testWidgets(
      'TV slider exits vertically and adjusts horizontally at $scale',
      (tester) async {
        await pumpTestWidget(
          tester,
          prefs: prefs,
          child: AndroidTvScope(
            isAndroidTv: true,
            child: Theme(
              data: AppTheme.buildTheme(
                Brightness.dark,
                Colors.teal,
                fontSizeFactor: scale,
                isAndroidTv: true,
              ),
              child: const PlaybackSettingsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final slider = find.byType(Slider).first;
        final sliderControl = tester.widget<FocusableActionDetector>(
          find.descendant(
            of: slider,
            matching: find.byType(FocusableActionDetector),
          ),
        );
        sliderControl.focusNode!.requestFocus();
        await tester.ensureVisible(slider);
        await tester.pumpAndSettle();

        Future<void> press(LogicalKeyboardKey key) async {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
        }

        void expectFocusWithin(Finder control) {
          expect(
            find.ancestor(
              of: find.byElementPredicate(
                (e) => e == FocusManager.instance.primaryFocus?.context,
              ),
              matching: control,
            ),
            findsOneWidget,
          );
        }

        const delayKey = PlayerSettingsStore.controlsAutoHideSecondsKey;
        await press(LogicalKeyboardKey.arrowRight);
        expect(find.text('3s'), findsOneWidget);
        expect(prefs.getInt(delayKey), 3);

        await press(LogicalKeyboardKey.arrowDown);
        expectFocusWithin(find.byKey(const Key('player_controls_layout_tile')));
        expect(prefs.getInt(delayKey), 3);

        await press(LogicalKeyboardKey.arrowUp);
        expectFocusWithin(slider);
        await press(LogicalKeyboardKey.arrowLeft);
        expect(find.text('2s'), findsOneWidget);
        expect(prefs.getInt(delayKey), 2);

        await press(LogicalKeyboardKey.arrowUp);
        expectFocusWithin(
          find.widgetWithText(ListTile, 'Default Stream Source'),
        );
        expect(prefs.getInt(delayKey), 2);
      },
    );
  }
}
