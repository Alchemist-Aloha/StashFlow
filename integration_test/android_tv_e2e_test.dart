/// Live Android TV integration test designed for a 4K Android TV emulator
/// (`Android_TV_55_4K_API_36`) against a seeded `stash-test-server` instance.
library;

import 'dart:io' show HttpClient;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/one_time_tips.dart';
import 'package:stash_app_flutter/core/tv/android_tv_provider.dart';
import 'package:stash_app_flutter/core/tv/tv_focus_widgets.dart';
import 'package:stash_app_flutter/core/tv/tv_key_handler.dart';
import 'package:stash_app_flutter/features/performers/presentation/widgets/performer_card.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scene_info_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scenes_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/player_settings.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_card.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/server_profile_card.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/server_profile_drawer.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';
import 'package:stash_app_flutter/main.dart' as app;

import 'e2e_helpers.dart';
import 'stash_scene_fixture.dart';

// Handcrafted stash-test-server fixture with a tag but no related media
// strips, so the remote test does not depend on background image prefetch.
const _navigationSceneTitle = 'Pulse Lab';

bool _isFocusedInside(Finder container) {
  final primary = FocusManager.instance.primaryFocus;
  final context = primary?.context;
  if (context == null || primary is FocusScopeNode) return false;
  final targets = container.evaluate().toSet();
  if (targets.contains(context) ||
      targets.any((target) => Focus.maybeOf(target) == primary)) {
    return true;
  }
  var focused = false;
  context.visitAncestorElements((ancestor) {
    focused = targets.contains(ancestor);
    return !focused;
  });
  return focused;
}

Future<void> _pressKey(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump(const Duration(milliseconds: 180));
}

Future<void> _moveFocusTo(
  WidgetTester tester,
  Finder target, {
  LogicalKeyboardKey direction = LogicalKeyboardKey.arrowDown,
  int maxSteps = 12,
  String? label,
}) async {
  for (var i = 0; i < maxSteps; i++) {
    if (_isFocusedInside(target)) return;
    await _pressKey(tester, direction);
    expect(
      isTvEditingText(),
      isFalse,
      reason: 'D-pad traversal must never auto-open IME (${label ?? target})',
    );
  }
  expect(
    _isFocusedInside(target),
    isTrue,
    reason:
        'Failed to reach ${label ?? target} with $direction in $maxSteps steps',
  );
}

Future<void> _tvEditFocusedField(
  WidgetTester tester,
  Finder gateFinder,
  String text,
) async {
  expect(_isFocusedInside(gateFinder), isTrue);
  expect(isTvEditingText(), isFalse);

  // Confirm enters edit mode.
  await _pressKey(tester, LogicalKeyboardKey.select);
  await pumpUntilCondition(tester, isTvEditingText, 'enter TV text edit mode');

  // Type text into the active EditableText controller.
  final editable = tester.widget<EditableText>(
    find.descendant(of: gateFinder, matching: find.byType(EditableText)),
  );
  editable.controller.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );
  await tester.pump(const Duration(milliseconds: 120));

  // Back exits edit mode cleanly without dismissing ServerProfileDrawer.
  await tester.binding.handlePopRoute();
  await pumpUntilCondition(
    tester,
    () => !isTvEditingText() && _isFocusedInside(gateFinder),
    'exit TV text edit mode back to gate',
  );
  expect(find.byType(ServerProfileDrawer), findsOneWidget);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;

  testWidgets(
    'Android TV 4K password setup and six-button library browsing',
    skip: stashUrl.isEmpty,
    timeout: const Timeout(Duration(minutes: 5)),
    (tester) async {
      expect(stashApiKey, isNotEmpty, reason: 'pass STASH_API_KEY');
      expect(stashUsername, isNotEmpty, reason: 'pass STASH_USERNAME');
      expect(stashPassword, isNotEmpty, reason: 'pass STASH_PASSWORD');

      final detectedTv = await AndroidTvPlatform.detect();
      expect(
        detectedTv,
        isTrue,
        reason: 'This test must run on an Android TV device/emulator',
      );

      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({
        'app_language': 'en',
        'last_app_update_check_timestamp':
            DateTime.now().millisecondsSinceEpoch,
        for (final tip in OneTimeTip.values) tip.key: false,
        PlayerSettingsStore.playEndBehaviorKey: 'stop',
      });

      final l10n = lookupAppLocalizations(const Locale('en'));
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

      // 1. Setup Required dialog -> Configure Now is autofocused on TV; press
      //    Confirm directly (no touch/tap).
      final configure = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(l10n.common_configure_now),
      );
      await pumpUntil(tester, configure);
      await pumpUntilCondition(
        tester,
        () => _isFocusedInside(configure),
        'Configure Now autofocused on TV',
      );
      await _pressKey(tester, LogicalKeyboardKey.select);

      // 2. Empty ServerSettingsPage -> Add Server Profile is autofocused; press
      //    Confirm directly to open ServerProfileDrawer.
      final addProfileBtn = find.text(l10n.settings_server_profile_add);
      await pumpUntil(tester, addProfileBtn);
      await pumpUntilCondition(
        tester,
        () => _isFocusedInside(addProfileBtn),
        'Add Server Profile autofocused on TV',
      );
      await _pressKey(tester, LogicalKeyboardKey.select);
      await pumpUntil(tester, find.byType(ServerProfileDrawer));

      // 3. ServerProfileDrawer pure D-pad traversal & Password Login test
      //    (including wrong password error recovery -> correct password -> Save).
      final nameGate = find.ancestor(
        of: find.text(l10n.settings_server_profile_name),
        matching: find.byType(TvTextFieldGate),
      );
      final urlGate = find.ancestor(
        of: find.text(l10n.common_url),
        matching: find.byType(TvTextFieldGate),
      );
      final passwordModeOption = find.text(l10n.settings_server_auth_password);
      final testBtn = find.text(l10n.settings_server_test);
      final cancelBtn = find.widgetWithText(TextButton, l10n.common_cancel);
      final saveBtn = find.widgetWithText(ElevatedButton, l10n.common_save);

      await pumpUntilCondition(
        tester,
        () => _isFocusedInside(nameGate),
        'Profile Name gate autofocused in browse mode',
      );
      expect(isTvEditingText(), isFalse);

      await _tvEditFocusedField(tester, nameGate, 'TV Password');

      await _moveFocusTo(tester, urlGate, label: 'URL gate');
      await _tvEditFocusedField(tester, urlGate, stashUrl);

      await _moveFocusTo(
        tester,
        passwordModeOption,
        label: 'Username and password option',
      );
      await _pressKey(tester, LogicalKeyboardKey.select);
      await pumpUntil(tester, find.text(l10n.settings_server_username));

      final usernameGate = find.ancestor(
        of: find.text(l10n.settings_server_username),
        matching: find.byType(TvTextFieldGate),
      );
      final passwordGate = find.ancestor(
        of: find.text(l10n.settings_server_password),
        matching: find.byType(TvTextFieldGate),
      );

      // Move Down past Show more into Username without getting trapped.
      await _moveFocusTo(tester, usernameGate, label: 'Username gate');
      await _tvEditFocusedField(tester, usernameGate, stashUsername);

      // Verify D-pad Up returns cleanly to Username and password, then Down
      // returns to Password.
      await _moveFocusTo(
        tester,
        passwordModeOption,
        direction: LogicalKeyboardKey.arrowUp,
        label: 'Username and password via Up',
      );
      await _moveFocusTo(tester, passwordGate, label: 'Password gate');

      // Test password visibility toggle via D-pad Right / Left.
      await _pressKey(tester, LogicalKeyboardKey.arrowRight);
      await _pressKey(tester, LogicalKeyboardKey.select);
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      await _pressKey(tester, LogicalKeyboardKey.arrowLeft);
      expect(_isFocusedInside(passwordGate), isTrue);

      // First enter a wrong password and verify Test Connection shows an error
      // AND restores TV focus to the Test Connection button.
      await _tvEditFocusedField(tester, passwordGate, 'wrong-password');
      await _moveFocusTo(tester, testBtn, label: 'Test Connection');
      await _pressKey(tester, LogicalKeyboardKey.select);
      await pumpUntil(
        tester,
        find.textContaining('Error:'),
        timeout: const Duration(seconds: 20),
      );
      await pumpUntilCondition(
        tester,
        () => _isFocusedInside(testBtn),
        'Test Connection focus restored after failed test',
      );

      // Navigate back Up to Password, enter correct password, re-test -> passes.
      await _moveFocusTo(
        tester,
        passwordGate,
        direction: LogicalKeyboardKey.arrowUp,
        label: 'Password gate for retry',
      );
      await _tvEditFocusedField(tester, passwordGate, stashPassword);
      await _moveFocusTo(tester, testBtn, label: 'Test Connection retry');
      await _pressKey(tester, LogicalKeyboardKey.select);
      await pumpUntil(
        tester,
        find.textContaining('v0.'),
        timeout: const Duration(seconds: 20),
      );
      await pumpUntilCondition(
        tester,
        () => _isFocusedInside(testBtn),
        'Test Connection focus restored after successful test',
      );

      // Navigate Down to bottom action row (Cancel -> Right -> Save) and Save.
      await _pressKey(tester, LogicalKeyboardKey.arrowDown);
      if (_isFocusedInside(cancelBtn)) {
        await _pressKey(tester, LogicalKeyboardKey.arrowRight);
      }
      expect(_isFocusedInside(saveBtn), isTrue);
      await _pressKey(tester, LogicalKeyboardKey.select);
      await pumpUntil(tester, find.byType(ServerProfileDrawer), gone: true);

      // 4. Populated ServerSettingsPage: verify profile card connected and
      //    Edit button is reachable via D-pad Right, then close drawer via Back.
      final profileCard = find.byType(ServerProfileCard).first;
      await pumpUntil(tester, profileCard);
      await pumpUntil(
        tester,
        find.byIcon(Icons.check_circle_outline),
        timeout: const Duration(seconds: 20),
      );
      await pumpUntilCondition(
        tester,
        () => _isFocusedInside(profileCard),
        'ServerProfileCard focused on ServerSettingsPage',
      );
      await _pressKey(tester, LogicalKeyboardKey.arrowRight);
      await _pressKey(tester, LogicalKeyboardKey.select);
      await pumpUntil(tester, find.byType(ServerProfileDrawer));
      await tester.binding.handlePopRoute();
      await pumpUntil(tester, find.byType(ServerProfileDrawer), gone: true);

      // 5. Return to library and verify Android TV shell & 6-button navigation.
      await backTo(tester, '/scenes');
      await pumpUntil(
        tester,
        find.byWidgetPredicate((w) => w is SceneCard && !w.skeletonize),
      );

      expect(find.byKey(const Key('tv_overscan_padding')), findsOneWidget);
      expect(find.byKey(const Key('tv_navigation_rail')), findsOneWidget);
      expect(find.byKey(const Key('list_page_refresh')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ScenesPage),
          matching: find.byType(FloatingActionButton),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(SceneCard).first,
          matching: find.byIcon(Icons.more_vert),
        ),
        findsNothing,
      );

      // Select Search from Quick Menu. The bulk fixtures change what is
      // visible in the initial grid; search for the named scene explicitly.
      expect(AndroidTvPlatform.dispatchLongBack(), isTrue);
      final quickMenu = find.byType(Dialog);
      await pumpUntil(tester, find.text(l10n.tv_quick_menu));
      final searchAction = find.descendant(
        of: quickMenu,
        matching: find.text(l10n.common_search),
      );
      await pumpUntilCondition(
        tester,
        () => _isFocusedInside(searchAction),
        'Quick Menu Search autofocused',
      );
      await _pressKey(tester, LogicalKeyboardKey.select);
      final searchField = find.byWidgetPredicate(
        (w) =>
            w is TextField && w.decoration?.hintText == l10n.scenes_search_hint,
      );
      await pumpUntil(tester, searchField);
      await tester.enterText(searchField, _navigationSceneTitle);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await pumpUntil(tester, searchField, gone: true);

      // Verify Long-Press Confirm on a SceneCard opens SceneInfoPage.
      final cardFinder = sceneCard(_navigationSceneTitle);
      await pumpUntil(tester, cardFinder);
      await _moveFocusTo(tester, cardFinder);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      // Real Android device runs wall-clock timers, not FakeAsync.
      await Future<void>.delayed(const Duration(milliseconds: 550));
      await tester.pump();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await pumpUntil(tester, find.byType(SceneInfoPage));
      await tester.binding.handlePopRoute();
      await pumpUntil(tester, find.byType(SceneInfoPage), gone: true);

      // Open SceneDetailsPage via Short Confirm and verify TV 2-column layout.
      await _moveFocusTo(tester, cardFinder);
      final sceneId = tester.widget<SceneCard>(cardFinder).scene.id;
      final server = HttpClient();
      addTearDown(() => server.close(force: true));
      final original = await readStashScene(server, sceneId);
      addTearDown(() => restoreStashScene(server, sceneId, original));
      final container = ProviderScope.containerOf(tester.element(cardFinder));
      final player = container.read(playerStateProvider.notifier);
      try {
        await _pressKey(tester, LogicalKeyboardKey.select);
        final video = find.byKey(const Key('tv_inline_video_focus'));
        final actions = find.byKey(const Key('scene_action_buttons'));
        await pumpUntil(tester, video);
        await pumpUntilCondition(
          tester,
          () => _isFocusedInside(video),
          'inline video autofocused',
        );
        await _pressKey(tester, LogicalKeyboardKey.arrowRight);
        expect(_isFocusedInside(find.text('Abstract')), isTrue);
        await _moveFocusTo(
          tester,
          video,
          direction: LogicalKeyboardKey.arrowLeft,
          maxSteps: 4,
        );
        await _moveFocusTo(tester, actions, maxSteps: 4);

        // Return to scenes grid.
        await backTo(tester, '/scenes');
        await pumpUntil(tester, find.byKey(const Key('tv_navigation_rail')));

        // Root Back focuses the rail; Down and Confirm select Performers.
        await tester.binding.handlePopRoute();
        final railScenes = find.byKey(const Key('tv_rail_tab_scenes'));
        await pumpUntilCondition(
          tester,
          () => _isFocusedInside(railScenes),
          'root Back focuses the Scenes rail destination',
        );
        final railPerformers = find.byKey(const Key('tv_rail_tab_performers'));
        await _pressKey(tester, LogicalKeyboardKey.arrowDown);
        expect(_isFocusedInside(railPerformers), isTrue);
        await _pressKey(tester, LogicalKeyboardKey.select);
        await pumpUntil(
          tester,
          find.byWidgetPredicate((w) => w is PerformerCard && !w.skeletonize),
        );
      } finally {
        player.stop();
        await pumpUntilCondition(
          tester,
          () => player.currentVideoController == null,
          'the native playback session to release',
        );
      }
    },
  );
}
