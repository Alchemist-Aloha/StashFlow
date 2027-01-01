import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/tv/android_tv_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_controls_layout.dart';
import 'package:stash_app_flutter/features/setup/presentation/pages/settings/interface_settings_page.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/settings_page_shell.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_settings.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/entity_gallery_filter_scope.dart';

import '../../../../../helpers/test_helpers.dart';

void main() {
  late SharedPreferencesWithCache prefs;

  setUp(() async {
    seedPreferences({});
    prefs = await openPreferences();
  });

  testWidgets('InterfaceSettingsPage no longer shows app language', (
    tester,
  ) async {
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const InterfaceSettingsPage(),
    );
    await tester.pumpAndSettle();

    expect(find.text('App Language'), findsNothing);
  });

  testWidgets(
    'InterfaceSettingsPage saves actual scene video miniplayer toggle',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: const InterfaceSettingsPage(),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SettingsPageBody), findsOneWidget);
      expect(find.text('Show Edit Button'), findsNothing);
      expect(find.text('Use actual scene video in miniplayer'), findsOneWidget);
      expect(
        find.textContaining('Show the live scene video surface'),
        findsOneWidget,
      );

      final toggle = find.descendant(
        of: find.widgetWithText(
          SwitchListTile,
          'Use actual scene video in miniplayer',
        ),
        matching: find.byType(Switch),
      );

      expect(tester.widget<Switch>(toggle).value, isTrue);

      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(tester.widget<Switch>(toggle).value, isFalse);
      expect(
        prefs.getBool(PlayerSettingsStore.useActualSceneVideoInMiniPlayerKey),
        isFalse,
      );
    },
  );

  testWidgets(
    'bottom spacer defaults off and retains its offset across toggles and reloads',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final toggle = find.byKey(const Key('mini-player-bottom-spacer-toggle'));
      final slider = find.byKey(const Key('mini-player-bottom-offset-slider'));
      Future<void> pumpSettings() async {
        await pumpTestWidget(
          tester,
          prefs: prefs,
          child: const InterfaceSettingsPage(),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(toggle, 200);
        await tester.pumpAndSettle();
      }

      await pumpSettings();
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      expect(slider, findsNothing);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await tester.ensureVisible(slider);
      expect(tester.widget<Slider>(slider).value, 64);
      tester.widget<Slider>(slider).onChanged!(120);
      await tester.pumpAndSettle();
      expect(prefs.getBool('mini_player_bottom_spacer_enabled'), isTrue);
      expect(prefs.getDouble('mini_player_bottom_offset'), 120);

      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(slider, findsNothing);
      expect(prefs.getBool('mini_player_bottom_spacer_enabled'), isFalse);
      expect(prefs.getDouble('mini_player_bottom_offset'), 120);

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpSettings();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(slider).value, 120);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (name, size, platform, tv, shown) in [
    ('a tablet', const Size(800, 1200), TargetPlatform.android, false, true),
    (
      'a narrow desktop window',
      const Size(500, 900),
      TargetPlatform.linux,
      false,
      true,
    ),
    (
      'a landscape phone',
      const Size(900, 400),
      TargetPlatform.android,
      false,
      false,
    ),
    ('Android TV', const Size(960, 640), TargetPlatform.android, true, false),
  ]) {
    testWidgets(
      'scene details layout is ${shown ? 'offered' : 'hidden'} on $name',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await pumpTestWidget(
          tester,
          prefs: prefs,
          overrides: [androidTvModeProvider.overrideWithValue(tv)],
          child: const InterfaceSettingsPage(),
        );
        await tester.pumpAndSettle();

        final layout = find.byKey(
          const Key('scene-details-layout'),
          skipOffstage: false,
        );
        expect(layout, shown ? findsOneWidget : findsNothing);
        if (shown) {
          SegmentedButton<String> button() => tester.widget(layout);
          expect(button().selected, {'columns'});
          await tester.ensureVisible(layout);
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(of: layout, matching: find.text('Theater mode')),
          );
          await tester.pumpAndSettle();
          expect(button().selected, {'theater'});
          expect(prefs.getBool(TheaterModeNotifier.storageKey), isTrue);

          // The player's button edits the same value.
          await ProviderScope.containerOf(tester.element(layout))
              .read(theaterModeProvider.notifier)
              .toggle();
          await tester.pumpAndSettle();
          expect(button().selected, {'columns'});
        }
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(platform),
    );
  }

  testWidgets('InterfaceSettingsPage offers no list layout choices', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const InterfaceSettingsPage(),
    );
    await tester.pumpAndSettle();

    final segmentValues = tester
        .widgetList<SegmentedButton<String>>(
          find.byType(SegmentedButton<String>, skipOffstage: false),
        )
        .expand((button) => button.segments.map((segment) => segment.value));
    expect(segmentValues, containsAll(['grid', 'tiktok']));
    expect(segmentValues, isNot(contains('list')));
  });

  testWidgets('InterfaceSettingsPage saves performer list grid columns', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const InterfaceSettingsPage(),
    );
    await tester.pumpAndSettle();

    final slider = find.byKey(const Key('performer-list-grid-columns-slider'));

    await tester.scrollUntilVisible(slider, 200);
    tester.widget<Slider>(slider).onChanged!(5);
    await tester.pumpAndSettle();

    expect(prefs.getInt('performer_grid_columns_v2'), 5);
  });

  testWidgets('InterfaceSettingsPage saves the entity image filter method', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const InterfaceSettingsPage(),
    );
    await tester.pumpAndSettle();

    expect(find.text('Entity image filtering'), findsOneWidget);
    expect(find.text('Direct entity'), findsOneWidget);

    await tester.tap(find.text('Related galleries'));
    await tester.pumpAndSettle();

    expect(
      prefs.getString(entityImageFilterMethodPreferenceKey),
      EntityImageFilterMethod.relatedGalleries.name,
    );
  });

  testWidgets('InterfaceSettingsPage saves the random filter toggle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const InterfaceSettingsPage(),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Respect active filters for random scene'),
      findsOneWidget,
    );

    final toggle = find.descendant(
      of: find.widgetWithText(
        SwitchListTile,
        'Respect active filters for random scene',
      ),
      matching: find.byType(Switch),
    );

    expect(tester.widget<Switch>(toggle).value, isTrue);

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(prefs.getBool('scene_random_respect_active_filter'), isFalse);
  });

  testWidgets('InterfaceSettingsPage saves top app bar auto-hide', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const InterfaceSettingsPage(),
    );
    await tester.pumpAndSettle();

    final toggle = find.descendant(
      of: find.widgetWithText(
        SwitchListTile,
        'Hide top app bar while scrolling',
      ),
      matching: find.byType(Switch),
    );

    expect(tester.widget<Switch>(toggle).value, isFalse);
    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(prefs.getBool('auto_hide_top_app_bar'), isTrue);
  });

  testWidgets('InterfaceSettingsPage saves and reloads scene progress toggle', (
    tester,
  ) async {
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const InterfaceSettingsPage(),
    );
    await tester.pumpAndSettle();

    final tile = find.widgetWithText(
      SwitchListTile,
      'Show scene playback progress',
    );
    await tester.scrollUntilVisible(tile, 150);
    final toggle = find.descendant(of: tile, matching: find.byType(Switch));
    expect(tester.widget<Switch>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(prefs.getBool('show_scene_playback_progress'), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const InterfaceSettingsPage(),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(tile, 150);
    expect(tester.widget<Switch>(toggle).value, isFalse);
  });

  testWidgets('unset scene metadata is off with an existing server', (
    tester,
  ) async {
    await prefs.setString('server_base_url', 'https://stash.example');
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const InterfaceSettingsPage(),
    );
    await tester.pumpAndSettle();

    final section = find.widgetWithText(
      SwitchListTile,
      'Show scene metadata section',
    );
    await tester.scrollUntilVisible(section, 150);
    expect(tester.widget<SwitchListTile>(section).value, isFalse);
    expect(find.text('Hide scene metadata by default'), findsNothing);
  });

  testWidgets(
    'new installs can enable metadata and keep the default-collapse choice',
    (tester) async {
      Future<void> openSettings() async {
        await pumpTestWidget(
          tester,
          prefs: prefs,
          child: const InterfaceSettingsPage(),
        );
        await tester.pumpAndSettle();
      }

      final section = find.widgetWithText(
        SwitchListTile,
        'Show scene metadata section',
      );
      final collapse = find.widgetWithText(
        SwitchListTile,
        'Hide scene metadata by default',
      );

      Future<void> tapSwitch(Finder tile) async {
        await Scrollable.ensureVisible(tester.element(tile), alignment: 0.3);
        await tester.tap(
          find.descendant(of: tile, matching: find.byType(Switch)),
        );
        await tester.pumpAndSettle();
      }

      await openSettings();
      await tester.scrollUntilVisible(section, 150);
      expect(tester.widget<SwitchListTile>(section).value, isFalse);
      expect(collapse, findsNothing);

      await tapSwitch(section);
      expect(tester.widget<SwitchListTile>(collapse).value, isTrue);
      await tapSwitch(collapse);
      await tapSwitch(section);
      expect(collapse, findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await openSettings();
      await tester.scrollUntilVisible(section, 150);
      expect(tester.widget<SwitchListTile>(section).value, isFalse);
      expect(collapse, findsNothing);
      await tapSwitch(section);
      expect(tester.widget<SwitchListTile>(collapse).value, isFalse);
    },
  );
}
