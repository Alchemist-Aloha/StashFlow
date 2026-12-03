import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/presentation/providers/app_language_provider.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/presentation/widgets/list_page_scaffold.dart';
import 'package:stash_app_flutter/core/presentation/widgets/media_card_text.dart';
import 'package:stash_app_flutter/core/tv/android_tv_provider.dart';
import 'package:stash_app_flutter/core/tv/tv_focus_widgets.dart';
import 'package:stash_app_flutter/core/tv/tv_key_handler.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/navigation/presentation/widgets/tv_navigation_rail.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/navigation_tabs_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/server_profile_card.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/server_profile_drawer.dart';
import 'package:stash_app_flutter/features/setup/domain/models/server_profile.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';

Widget _wrapTestApp({
  required Widget child,
  required bool isAndroidTv,
  required SharedPreferences prefs,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      androidTvModeProvider.overrideWithValue(isAndroidTv),
    ],
    child: AndroidTvScope(
      isAndroidTv: isAndroidTv,
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        theme: AppTheme.buildTheme(
          Brightness.dark,
          const Color(0xFF0F766E),
          isAndroidTv: isAndroidTv,
        ),
        home: child,
      ),
    ),
  );
}

// Models a mounted focus target in a retained section not yet laid out.
class _UnlaidSection extends SingleChildRenderObjectWidget {
  const _UnlaidSection({required super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderUnlaidSection();
}

class _RenderUnlaidSection extends RenderProxyBox {
  @override
  void performLayout() => size = constraints.smallest;

  @override
  void paint(PaintingContext context, Offset offset) {}

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(AndroidTvPlatform.resetForTest);

  testWidgets('unlaid detail sections do not trap D-pad traversal', (
    tester,
  ) async {
    final scope = TvFocusScopeNode();
    addTearDown(scope.dispose);
    final first = FocusNode();
    addTearDown(first.dispose);
    final next = FocusNode();
    addTearDown(next.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FocusScope(
            node: scope,
            child: Column(
              children: [
                TextButton(
                  focusNode: first,
                  autofocus: true,
                  onPressed: () {},
                  child: const Text('Video'),
                ),
                _UnlaidSection(
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('Retained section'),
                  ),
                ),
                TextButton(
                  focusNode: next,
                  onPressed: () {},
                  child: const Text('Scene actions'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(first.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(next.hasPrimaryFocus, isTrue);
  });

  group('classifyTvRemoteKey', () {
    test('maps all 6 core Android TV remote keys', () {
      expect(
        classifyTvRemoteKey(LogicalKeyboardKey.arrowUp),
        TvRemoteButton.up,
      );
      expect(
        classifyTvRemoteKey(LogicalKeyboardKey.arrowDown),
        TvRemoteButton.down,
      );
      expect(
        classifyTvRemoteKey(LogicalKeyboardKey.arrowLeft),
        TvRemoteButton.left,
      );
      expect(
        classifyTvRemoteKey(LogicalKeyboardKey.arrowRight),
        TvRemoteButton.right,
      );
      expect(
        classifyTvRemoteKey(LogicalKeyboardKey.select),
        TvRemoteButton.confirm,
      );
      expect(
        classifyTvRemoteKey(LogicalKeyboardKey.enter),
        TvRemoteButton.confirm,
      );
      expect(
        classifyTvRemoteKey(LogicalKeyboardKey.gameButtonA),
        TvRemoteButton.confirm,
      );
      expect(
        classifyTvRemoteKey(LogicalKeyboardKey.goBack),
        TvRemoteButton.back,
      );
      expect(
        classifyTvRemoteKey(LogicalKeyboardKey.escape),
        TvRemoteButton.back,
      );
      expect(classifyTvRemoteKey(LogicalKeyboardKey.keyA), isNull);
    });
  });

  group('AndroidTvPlatform LIFO long-back dispatch', () {
    test('invokes most recently registered handler first', () {
      final calls = <String>[];
      final remove1 = AndroidTvPlatform.registerLongBackHandler(() {
        calls.add('first');
        return true;
      });
      final remove2 = AndroidTvPlatform.registerLongBackHandler(() {
        calls.add('second');
        return true;
      });

      expect(AndroidTvPlatform.dispatchLongBack(), isTrue);
      expect(calls, ['second']);

      remove2();
      expect(AndroidTvPlatform.dispatchLongBack(), isTrue);
      expect(calls, ['second', 'first']);

      remove1();
      expect(AndroidTvPlatform.dispatchLongBack(), isFalse);
    });
  });

  group('TvFocusHighlight & MediaCardMetadata isolation', () {
    testWidgets('short and long Confirm trigger distinct actions on TV', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var taps = 0;
      var longPresses = 0;

      await tester.pumpWidget(
        _wrapTestApp(
          isAndroidTv: true,
          prefs: prefs,
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                child: TvFocusHighlight(
                  autofocus: true,
                  onTap: () => taps++,
                  onLongPress: () => longPresses++,
                  child: MediaCardMetadata(
                    title: 'Sample Scene',
                    subtitle: 'Studio',
                    onMore: () => longPresses++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Internal More icon button is hidden on TV so 1 D-pad press = 1 card.
      expect(find.byIcon(Icons.more_vert), findsNothing);

      // Short Confirm press (< 450ms) triggers onTap only.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(taps, 1);
      expect(longPresses, 0);

      // Long Confirm hold (>= 450ms) triggers onLongPress only (not onTap).
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 500));
      expect(longPresses, 1);
      expect(taps, 1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(taps, 1);
      expect(longPresses, 1);
    });

    testWidgets('non-TV mode keeps MediaCardMetadata More button intact', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _wrapTestApp(
          isAndroidTv: false,
          prefs: prefs,
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                child: TvFocusHighlight(
                  onTap: () {},
                  onLongPress: () {},
                  child: MediaCardMetadata(
                    title: 'Sample Scene',
                    subtitle: 'Studio',
                    onMore: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.more_vert), findsOneWidget);
    });
  });

  group('TvNavigationRail', () {
    testWidgets(
      'expands on focus, navigates with D-pad, and shows Now Playing',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final railKey = GlobalKey<TvNavigationRailState>();
        final focusScopeNode = FocusScopeNode();
        addTearDown(focusScopeNode.dispose);

        var selected = 0;
        var movedRight = 0;
        var openedNowPlaying = 0;

        const tabs = [
          NavigationTab(type: NavigationTabType.scenes),
          NavigationTab(type: NavigationTabType.performers),
          NavigationTab(type: NavigationTabType.galleries),
        ];

        await tester.pumpWidget(
          _wrapTestApp(
            isAndroidTv: true,
            prefs: prefs,
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => Row(
                  children: [
                    TvNavigationRail(
                      key: railKey,
                      visibleTabs: tabs,
                      selectedIndex: selected,
                      focusScopeNode: focusScopeNode,
                      activeSceneId: 'scene-42',
                      isPlaying: true,
                      onOpenNowPlaying: () => openedNowPlaying++,
                      onDestinationSelected: (idx) =>
                          setState(() => selected = idx),
                      onMoveRight: () => movedRight++,
                    ),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Starts collapsed (76dp).
        expect(
          tester.getSize(find.byKey(const Key('tv_navigation_rail'))).width,
          76.0,
        );

        // Focus selected destination -> rail expands to 220dp with labels.
        railKey.currentState!.focusSelectedDestination();
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byKey(const Key('tv_navigation_rail'))).width,
          220.0,
        );
        expect(find.text('Performers'), findsOneWidget);
        expect(find.byKey(const Key('tv_rail_now_playing')), findsOneWidget);

        // Move Down to Performers and Confirm to select it.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(selected, 1);

        // Press Right -> moves focus back to content.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(movedRight, 1);

        // Tap Now Playing item.
        await tester.tap(find.byKey(const Key('tv_rail_now_playing')));
        expect(openedNowPlaying, 1);
      },
    );
  });

  group('ListPageScaffold TV vs non-TV layout', () {
    testWidgets(
      'promotes actions to top bar on TV and opens Quick Menu on Long Back',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        var randomPressed = 0;
        var sortPressed = 0;
        var filterPressed = 0;

        await tester.pumpWidget(
          _wrapTestApp(
            isAndroidTv: true,
            prefs: prefs,
            child: ListPageScaffold<String>(
              title: 'Scenes',
              searchHint: 'Search',
              onSearchChanged: (_) {},
              provider: const AsyncData(['A', 'B', 'C']),
              onRefresh: () async {},
              onSortPressed: () => sortPressed++,
              onFilterPressed: () => filterPressed++,
              actions: [
                IconButton(
                  key: const Key('test_sort_action'),
                  icon: const Icon(Icons.sort),
                  onPressed: () {},
                ),
              ],
              floatingActionButton: FloatingActionButton.small(
                onPressed: () => randomPressed++,
                tooltip: 'Random Scene',
                child: const Icon(Icons.casino_outlined),
              ),
              itemBuilder: (context, item, _, _) =>
                  ListTile(title: Text(item), onTap: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Top toolbar contains promoted action, Random button, and Refresh button.
        expect(find.byKey(const Key('test_sort_action')), findsOneWidget);
        expect(find.byKey(const Key('tv_toolbar_random')), findsOneWidget);
        expect(find.byKey(const Key('list_page_refresh')), findsOneWidget);
        // Floating bottom FAB is not rendered on TV.
        expect(find.byType(FloatingActionButton), findsNothing);

        await tester.tap(find.byKey(const Key('tv_toolbar_random')));
        expect(randomPressed, 1);

        // Long-Press Back dispatches contextual TV Quick Menu.
        expect(AndroidTvPlatform.dispatchLongBack(), isTrue);
        await tester.pumpAndSettle();
        expect(find.text('Quick Menu'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(sortPressed, 1);
        expect(filterPressed, 0);

        expect(AndroidTvPlatform.dispatchLongBack(), isTrue);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(sortPressed, 1);
        expect(filterPressed, 1);

        expect(AndroidTvPlatform.dispatchLongBack(), isTrue);
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        // D-pad Down from a focused top-bar action must traverse into the list
        // items (regression test: top bar must not trap focus in a FocusScope).
        Focus.of(
          tester.element(
            find.descendant(
              of: find.byKey(const Key('test_sort_action')),
              matching: find.byIcon(Icons.sort),
            ),
          ),
        ).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        final primaryCtx = FocusManager.instance.primaryFocus?.context;
        expect(primaryCtx, isNotNull);
        expect(
          find
                  .ancestor(
                    of: find.byWidget(primaryCtx!.widget),
                    matching: find.byType(ListTile),
                  )
                  .evaluate()
                  .isNotEmpty ||
              find
                  .descendant(
                    of: find.byType(ListTile),
                    matching: find.byWidget(primaryCtx.widget),
                  )
                  .evaluate()
                  .isNotEmpty,
          isTrue,
          reason: 'D-pad Down from top bar should reach list items below',
        );
      },
    );

    testWidgets('keeps floating bottom pill and FAB on non-TV tablet', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _wrapTestApp(
          isAndroidTv: false,
          prefs: prefs,
          child: ListPageScaffold<String>(
            title: 'Scenes',
            searchHint: 'Search',
            onSearchChanged: (_) {},
            provider: const AsyncData(['A', 'B']),
            onRefresh: () async {},
            actions: [
              IconButton(
                key: const Key('test_sort_action'),
                icon: const Icon(Icons.sort),
                onPressed: () {},
              ),
            ],
            floatingActionButton: FloatingActionButton.small(
              onPressed: () {},
              child: const Icon(Icons.casino_outlined),
            ),
            itemBuilder: (context, item, _, _) => ListTile(title: Text(item)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tv_toolbar_random')), findsNothing);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byKey(const Key('test_sort_action')), findsOneWidget);
      // On non-TV, the frosted top bar overlays the scroll view so rows scroll
      // beneath it.
      expect(
        tester.getTopLeft(find.byType(Scrollable)).dy,
        lessThan(tester.getBottomLeft(find.byType(AppBar)).dy),
      );
    });

    testWidgets(
      'docks top app bar above the scroll viewport on TV so top items are never obscured after D-pad scrolling',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        tester.view.physicalSize = const Size(960, 540);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final items = List.generate(12, (i) => 'Scene $i');
        await tester.pumpWidget(
          _wrapTestApp(
            isAndroidTv: true,
            prefs: prefs,
            child: ListPageScaffold<String>(
              title: 'Scenes',
              searchHint: 'Search',
              onSearchChanged: (_) {},
              provider: AsyncData(items),
              onRefresh: () async {},
              useMasonry: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, item, _, _) => TvFocusHighlight(
                onTap: () {},
                child: SizedBox(
                  height: item == 'Scene 0' ? 420 : 200,
                  child: Card(child: Center(child: Text(item))),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
        final scrollViewTop = tester.getTopLeft(find.byType(Scrollable)).dy;
        expect(
          scrollViewTop,
          greaterThanOrEqualTo(appBarBottom),
          reason: 'On Android TV, the scrollable viewport must start below the top app bar',
        );

        final firstCard = find.ancestor(
          of: find.text('Scene 0'),
          matching: find.byType(Card),
        );
        expect(
          tester.getTopLeft(firstCard).dy,
          greaterThanOrEqualTo(appBarBottom),
        );

        // Focus a card further down, scroll down, then traverse back up to
        // Scene 0 and verify it is still completely below the top app bar.
        final card6 = find.ancestor(
          of: find.text('Scene 6'),
          matching: find.byType(TvFocusHighlight),
        );
        Focus.of(
          tester.element(
            find.descendant(of: card6, matching: find.byType(Card)),
          ),
        ).requestFocus();
        await tester.pumpAndSettle();

        for (var i = 0; i < 4; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
          await tester.pumpAndSettle();
        }

        expect(
          tester.getTopLeft(firstCard).dy,
          greaterThanOrEqualTo(appBarBottom),
          reason: 'Top scene card must remain completely clear of the top app bar after scrolling up with D-pad',
        );
      },
    );
  });

  group('TvModalFocusTrap', () {
    testWidgets('Confirm activates controls, but holding it only applies', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var applied = 0;
      var selected = false;
      var organized = false;
      var descending = true;
      final switchFocus = FocusNode();
      addTearDown(switchFocus.dispose);

      await tester.pumpWidget(
        _wrapTestApp(
          isAndroidTv: true,
          prefs: prefs,
          child: Scaffold(
            body: TvModalFocusTrap(
              onQuickApply: () => applied++,
              child: Center(
                child: StatefulBuilder(
                  builder: (context, setState) => Column(
                    children: [
                      ChoiceChip(
                        autofocus: true,
                        label: const Text('Sort by name'),
                        selected: selected,
                        onSelected: (value) => setState(() => selected = value),
                      ),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: true, label: Text('Descending')),
                          ButtonSegment(value: false, label: Text('Ascending')),
                        ],
                        selected: {descending},
                        onSelectionChanged: (value) =>
                            setState(() => descending = value.single),
                      ),
                      SwitchListTile(
                        focusNode: switchFocus,
                        title: const Text('Organized only'),
                        value: organized,
                        onChanged: (value) => setState(() => organized = value),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(selected, isTrue);
      expect(applied, 0);

      Focus.of(tester.element(find.text('Ascending'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(descending, isFalse);

      switchFocus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.gameButtonA);
      await tester.pumpAndSettle();
      expect(organized, isTrue);
      expect(applied, 0);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
      expect(applied, 0);
      expect(organized, isTrue);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(applied, 1);
      expect(organized, isTrue);
    });
  });

  group('ServerProfileDrawer TV D-pad navigation', () {
    bool isFocusedInside(WidgetTester tester, Finder container) {
      final primaryCtx = FocusManager.instance.primaryFocus?.context;
      if (primaryCtx == null) return false;
      final primaryFinder = find.byWidget(primaryCtx.widget);
      return find
              .descendant(of: container, matching: primaryFinder)
              .evaluate()
              .isNotEmpty ||
          find
              .ancestor(of: container, matching: primaryFinder)
              .evaluate()
              .isNotEmpty;
    }

    testWidgets(
      'traverses full form without auto-opening IME, switches to Password Login, enters/exits edit mode cleanly, and reaches Save',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        tester.view.physicalSize = const Size(960, 540);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var drawerDismissed = false;
        await tester.pumpWidget(
          _wrapTestApp(
            isAndroidTv: true,
            prefs: prefs,
            child: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      await showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => const ServerProfileDrawer(),
                      );
                      drawerDismissed = true;
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        // Autofocus lands on Profile Name in browse mode (not editing text so
        // Android TV Gboard does not auto-open and trap D-pad).
        final nameGate = find.ancestor(
          of: find.text('Profile Name'),
          matching: find.byType(TvTextFieldGate),
        );
        expect(nameGate, findsOneWidget);
        expect(isFocusedInside(tester, nameGate), isTrue);
        expect(isTvEditingText(), isFalse);

        // D-pad Down moves smoothly through URL, Allow self-signed, API Key,
        // and lands on Username and password without ever opening IME.
        final passwordOption = find.text('Username and password');
        var reachedPasswordOption = false;
        for (var i = 0; i < 6; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          expect(
            isTvEditingText(),
            isFalse,
            reason: 'Traversing with D-pad must not open IME automatically',
          );
          if (Focus.of(tester.element(passwordOption)).hasFocus) {
            reachedPasswordOption = true;
            break;
          }
        }
        expect(reachedPasswordOption, isTrue);

        // Select Username and password with Confirm.
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();

        final usernameGate = find.ancestor(
          of: find.text('Username'),
          matching: find.byType(TvTextFieldGate),
        );
        final passwordGate = find.ancestor(
          of: find.text('Password'),
          matching: find.byType(TvTextFieldGate),
        );
        expect(usernameGate, findsOneWidget);
        expect(passwordGate, findsOneWidget);

        // D-pad Down from Password Login reaches Username gate (passing Show more).
        var reachedUsername = false;
        for (var i = 0; i < 4; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          expect(isTvEditingText(), isFalse);
          if (isFocusedInside(tester, usernameGate)) {
            reachedUsername = true;
            break;
          }
        }
        expect(
          reachedUsername,
          isTrue,
          reason:
              'D-pad Down from Password Login should reach the Username gate',
        );

        // Confirm enters edit mode on Username; Back (escape) exits edit mode
        // back to the browse gate WITHOUT dismissing ServerProfileDrawer.
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(isTvEditingText(), isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(isTvEditingText(), isFalse);
        expect(drawerDismissed, isFalse);
        expect(isFocusedInside(tester, usernameGate), isTrue);

        // Re-enter edit mode and verify Android system back (handlePopRoute /
        // PopScope) also exits edit mode without dismissing the modal drawer.
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(isTvEditingText(), isTrue);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(isTvEditingText(), isFalse);
        expect(drawerDismissed, isFalse);
        expect(isFocusedInside(tester, usernameGate), isTrue);

        // D-pad Up from Username returns cleanly to Password Login.
        var returnedToPasswordOption = false;
        for (var i = 0; i < 4; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
          await tester.pumpAndSettle();
          if (Focus.of(tester.element(passwordOption)).hasFocus) {
            returnedToPasswordOption = true;
            break;
          }
        }
        expect(returnedToPasswordOption, isTrue);

        // Continue Down to Show more and press Confirm -> focus moves cleanly
        // to the newly revealed Basic Auth option rather than dropping focus.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(find.text('Basic Auth'), findsOneWidget);
        expect(
          Focus.of(tester.element(find.text('Basic Auth'))).hasFocus,
          isTrue,
        );

        // Continue Down all the way through Password, Test Connection, to Save.
        final saveButton = find.widgetWithText(ElevatedButton, 'Save');
        var reachedSave = false;
        for (var i = 0; i < 12; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          expect(isTvEditingText(), isFalse);
          if (isFocusedInside(tester, saveButton)) {
            reachedSave = true;
            break;
          }
          // If Down landed on Cancel in the bottom Wrap row, Right moves to Save.
          final cancelButton = find.widgetWithText(TextButton, 'Cancel');
          if (isFocusedInside(tester, cancelButton)) {
            await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
            await tester.pumpAndSettle();
            if (isFocusedInside(tester, saveButton)) {
              reachedSave = true;
              break;
            }
          }
        }
        expect(
          reachedSave,
          isTrue,
          reason: 'D-pad navigation should reach the Save button cleanly',
        );
      },
    );

    testWidgets(
      'Password visibility IconButton is reachable via D-pad Right without trapping Up/Down',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        tester.view.physicalSize = const Size(960, 540);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrapTestApp(
            isAndroidTv: true,
            prefs: prefs,
            child: const Scaffold(body: ServerProfileDrawer()),
          ),
        );
        await tester.pumpAndSettle();

        // Navigate down to the API Key TvTextFieldGate.
        final apiKeyGate = find.ancestor(
          of: find.text('API Key').last,
          matching: find.byType(TvTextFieldGate),
        );
        var reachedApiKey = false;
        for (var i = 0; i < 8; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          if (isFocusedInside(tester, apiKeyGate)) {
            reachedApiKey = true;
            break;
          }
        }
        expect(reachedApiKey, isTrue);

        // D-pad Right moves to the visibility toggle IconButton and toggles it.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.visibility), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.visibility_off), findsOneWidget);

        // D-pad Left returns to the API Key field gate.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(isFocusedInside(tester, apiKeyGate), isTrue);
      },
    );

    testWidgets(
      'pressing Down out of an active edit field and immediately Up returns to the field gate',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        tester.view.physicalSize = const Size(960, 540);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrapTestApp(
            isAndroidTv: true,
            prefs: prefs,
            child: const Scaffold(body: ServerProfileDrawer()),
          ),
        );
        await tester.pumpAndSettle();

        // Enter edit mode on Profile Name (simulating Android TV floating
        // Gboard where Back dismisses IME without unfocusing EditableText).
        final nameGate = find.ancestor(
          of: find.text('Profile Name'),
          matching: find.byType(TvTextFieldGate),
        );
        final urlGate = find.ancestor(
          of: find.text('URL'),
          matching: find.byType(TvTextFieldGate),
        );
        expect(isFocusedInside(tester, nameGate), isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pumpAndSettle();
        expect(isTvEditingText(), isTrue);

        // Press Down directly out of edit mode -> must exit edit mode and land
        // on URL gate.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(isTvEditingText(), isFalse);
        expect(isFocusedInside(tester, urlGate), isTrue);

        // Immediately press Up -> must return cleanly to Profile Name gate
        // (regression test for DirectionalFocusTraversalPolicy history trap).
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pumpAndSettle();
        expect(isTvEditingText(), isFalse);
        expect(
          isFocusedInside(tester, nameGate),
          isTrue,
          reason: 'Reversing direction after exiting edit mode via Down must return to the field gate',
        );
      },
    );
  });

  group('ServerProfileCard TV D-pad navigation', () {
    testWidgets('separates card activation and edit button for D-pad Right', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var edited = 0;
      const profile = ServerProfile(
        id: 'p1',
        name: 'Home Stash',
        baseUrl: 'http://10.0.2.2:9999',
        authMode: AuthMode.apiKey,
      );

      await tester.pumpWidget(
        _wrapTestApp(
          isAndroidTv: true,
          prefs: prefs,
          child: Scaffold(
            body: ServerProfileCard(
              profile: profile,
              autofocus: true,
              onEdit: () => edited++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Long Confirm on focused profile card opens Edit.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(edited, 1);

      // D-pad Right moves to Edit IconButton, Confirm triggers onEdit again.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(edited, 2);
    });
  });
}
