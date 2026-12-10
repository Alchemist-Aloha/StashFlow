import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/navigation/presentation/shell_page.dart';
import 'package:stash_app_flutter/core/presentation/widgets/list_page_scaffold.dart';
import 'package:stash_app_flutter/core/presentation/widgets/grid_utils.dart';
import 'package:stash_app_flutter/features/galleries/presentation/widgets/gallery_card.dart';
import 'package:stash_app_flutter/core/presentation/widgets/frosted_surface.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/presentation/providers/desktop_capabilities_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_card.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/features/navigation/presentation/widgets/mini_player.dart';
import 'package:stash_app_flutter/core/presentation/providers/layout_settings_provider.dart';
import 'package:stash_app_flutter/core/presentation/widgets/bottom_sheet_panel_chrome.dart';
import 'package:stash_app_flutter/core/presentation/widgets/filter_bottom_sheet_scaffold.dart';
import 'package:stash_app_flutter/core/presentation/widgets/list_sort_bottom_sheet.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../../helpers/test_helpers.dart';

class _ActivePlayerState extends PlayerState {
  _ActivePlayerState(this.scene);

  final Scene scene;

  @override
  GlobalPlayerState build() => GlobalPlayerState(activeScene: scene);

  void clearScene() => state = GlobalPlayerState();

  void enterFullscreen() => state = state.copyWith(isFullScreen: true);
}

Scene _activeScene() => Scene(
  id: 'active',
  title: 'Active scene',
  date: DateTime(2024),
  rating100: null,
  oCounter: 0,
  organized: true,
  interactive: false,
  resumeTime: null,
  playCount: 0,
  playDuration: null,
  files: const [],
  urls: const [],
  paths: const ScenePaths(screenshot: null, preview: null, stream: null),
  studioId: null,
  studioName: null,
  studioImagePath: null,
  performerIds: const [],
  performerNames: const [],
  performerImagePaths: const [],
  tagIds: const [],
  tagNames: const [],
);

void main() {
  group('ListPageScaffold', () {
    testWidgets('search banner follows a query changed outside the field', (
      tester,
    ) async {
      final query = ValueNotifier('Ember Field');
      addTearDown(query.dispose);
      await pumpTestWidget(
        tester,
        child: ValueListenableBuilder<String>(
          valueListenable: query,
          builder: (context, value, _) => ListPageScaffold<int>(
            title: 'Scenes',
            searchHint: 'Search...',
            onSearchChanged: (_) {},
            searchQuery: value,
            provider: const AsyncValue.data([1]),
            itemBuilder: (_, item, _, _) => Text('Item $item'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Searching for: "Ember Field"'), findsOneWidget);

      // E.g. loading a saved filter that has no search text.
      query.value = '';
      await tester.pumpAndSettle();
      expect(find.textContaining('Searching for'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('primary list title stays larger than detail app bar titles', (
      tester,
    ) async {
      await pumpTestWidget(
        tester,
        child: Column(
          children: [
            Expanded(
              child: ListPageScaffold<int>(
                title: 'Primary title',
                searchHint: 'Search...',
                onSearchChanged: (_) {},
                provider: const AsyncValue.data([1]),
                itemBuilder: (_, item, _, _) => Text('Item $item'),
              ),
            ),
            AppBar(title: const Text('Detail title')),
          ],
        ),
      );
      await tester.pumpAndSettle();

      double titleSize(String text) =>
          tester
              .widget<RichText>(
                find.descendant(
                  of: find.text(text),
                  matching: find.byType(RichText),
                ),
              )
              .text
              .style!
              .fontSize ??
          14;
      expect(titleSize('Primary title'), 22);
      expect(
        titleSize('Primary title'),
        greaterThan(titleSize('Detail title')),
      );
    });

    for (final bottomInset in [0.0, 66.0]) {
      testWidgets('action pill clears bottom inset $bottomInset', (
        tester,
      ) async {
        await pumpTestWidget(
          tester,
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(padding: EdgeInsets.only(bottom: bottomInset)),
              child: ListPageScaffold<int>(
                title: 'Test Title',
                searchHint: 'Search...',
                onSearchChanged: (_) {},
                provider: const AsyncValue.data([1]),
                itemBuilder: (_, item, _, _) => Text('Item $item'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final pill = find.ancestor(
          of: find.byIcon(Icons.filter_list),
          matching: find.byType(FrostedSurface),
        );
        final page = find.byType(ListPageScaffold<int>);
        expect(
          tester.getRect(pill).bottom,
          tester.getRect(page).bottom - bottomInset - 16,
        );
        expect(tester.getRect(pill).center.dx, tester.getRect(page).center.dx);
        expect(
          tester.getSize(pill).width,
          lessThan(tester.getSize(page).width),
        );
      });
    }

    for (final layout in ['list', 'grid', 'masonry']) {
      for (final scale in [0.8, 1.5]) {
        for (final bottomInset in [0.0, 66.0]) {
          testWidgets(
            '$layout final item clears pill at scale $scale / inset $bottomInset',
            (tester) async {
              final controller = ScrollController();
              addTearDown(controller.dispose);
              await pumpTestWidget(
                tester,
                child: Builder(
                  builder: (context) => Theme(
                    data: AppTheme.buildTheme(
                      Brightness.light,
                      Colors.teal,
                      fontSizeFactor: scale,
                    ),
                    child: MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(padding: EdgeInsets.only(bottom: bottomInset)),
                      child: ListPageScaffold<int>(
                        title: 'Library',
                        searchHint: 'Search...',
                        onSearchChanged: (_) {},
                        hideAppBar: true,
                        scrollController: controller,
                        provider: AsyncValue.data(List.generate(60, (i) => i)),
                        useResponsiveGrid: false,
                        useMasonry: layout == 'masonry',
                        gridDelegate: layout == 'list'
                            ? null
                            : const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                              ),
                        itemBuilder: (_, item, _, _) => SizedBox(
                          key: ValueKey('row-$item'),
                          height: 80,
                          child: Text('Item $item'),
                        ),
                        actions: [
                          SizedBox(
                            height: 48 * scale,
                            child: IconButton(
                              icon: const Icon(Icons.filter_list),
                              onPressed: () {},
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              controller.jumpTo(controller.position.maxScrollExtent);
              await tester.pumpAndSettle();
              final pill = find.ancestor(
                of: find.byIcon(Icons.filter_list),
                matching: find.byType(FrostedSurface),
              );
              expect(
                tester.getRect(find.byKey(const ValueKey('row-59'))).bottom,
                lessThanOrEqualTo(tester.getRect(pill).top + 0.01),
              );
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }

    testWidgets('pill clearance follows child height changes', (tester) async {
      late StateSetter updateAction;
      var height = 48.0;
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<int>(
          title: 'Library',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: const AsyncValue.data([1]),
          itemBuilder: (_, item, _, _) => Text('Item $item'),
          actions: [
            StatefulBuilder(
              builder: (context, setState) {
                updateAction = setState;
                return SizedBox(height: height, width: 48);
              },
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      final initialPadding = tester
          .widget<ListView>(find.byType(ListView))
          .padding!
          .resolve(TextDirection.ltr)
          .bottom;
      updateAction(() => height = 96);
      await tester.pumpAndSettle();
      final updatedPadding = tester
          .widget<ListView>(find.byType(ListView))
          .padding!
          .resolve(TextDirection.ltr)
          .bottom;
      expect(updatedPadding - initialPadding, 48);
    });

    for (final width in [400.0, 1024.0]) {
      for (final scale in [0.8, 1.5]) {
        testWidgets(
          'spacer moves shell controls together at width $width / scale $scale',
          (tester) async {
            tester.view.physicalSize = Size(width, 1000);
            tester.view.devicePixelRatio = 1;
            tester.view.padding = const FakeViewPadding(bottom: 24);
            tester.view.viewPadding = const FakeViewPadding(bottom: 24);
            addTearDown(() {
              tester.view.resetPhysicalSize();
              tester.view.resetDevicePixelRatio();
              tester.view.resetPadding();
              tester.view.resetViewPadding();
            });

            SharedPreferences.setMockInitialValues({});
            final prefs = await SharedPreferences.getInstance();
            final scene = _activeScene();
            final router = GoRouter(
              initialLocation: '/home',
              routes: [
                StatefulShellRoute.indexedStack(
                  builder: (context, state, navigationShell) =>
                      ShellPage(navigationShell: navigationShell),
                  branches: [
                    StatefulShellBranch(
                      routes: [
                        GoRoute(
                          path: '/home',
                          builder: (context, state) => ListPageScaffold<int>(
                            title: 'Test Title',
                            searchHint: 'Search...',
                            onSearchChanged: (_) {},
                            provider: const AsyncValue.data([1]),
                            itemBuilder: (_, item, _, _) => Text('Item $item'),
                            actions: [
                              IconButton(
                                icon: const Icon(Icons.filter_list),
                                onPressed: () =>
                                    showFrostedPanelBottomSheet<void>(
                                      context: context,
                                      builder: (_) => FilterBottomSheetScaffold(
                                        title: 'Filters',
                                        onReset: () {},
                                        body: const Text('Filter options'),
                                        onApply: () {},
                                        onSaveDefault: () async {},
                                      ),
                                    ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.sort),
                                onPressed: () =>
                                    showFrostedPanelBottomSheet<void>(
                                      context: context,
                                      builder: (_) =>
                                          ListSortBottomSheet<String>(
                                            title: 'Sort',
                                            options: const ['Title'],
                                            initialOption: 'Title',
                                            initialDescending: false,
                                            resetOption: 'Title',
                                            resetDescending: false,
                                            optionLabel: (option) => option,
                                            onApply: (_, _) {},
                                            onSaveDefault: () async {},
                                          ),
                                    ),
                              ),
                            ],
                            floatingActionButton: FloatingActionButton.small(
                              onPressed: () {},
                              child: const Icon(Icons.casino_outlined),
                            ),
                          ),
                        ),
                      ],
                    ),
                    StatefulShellBranch(
                      routes: [
                        GoRoute(
                          path: '/other',
                          builder: (context, state) => const Scaffold(),
                        ),
                      ],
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
                  playerStateProvider.overrideWith(
                    () => _ActivePlayerState(scene),
                  ),
                  desktopCapabilitiesProvider.overrideWithValue(false),
                ],
                child: MaterialApp.router(
                  localizationsDelegates: appLocalizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: AppTheme.buildTheme(
                    Brightness.light,
                    Colors.teal,
                    fontSizeFactor: scale,
                  ),
                  darkTheme: AppTheme.darkTheme,
                  routerConfig: router,
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(
              find.byType(NavigationBar),
              width < 600 ? findsOneWidget : findsNothing,
            );
            expect(find.byType(MiniPlayer), findsOneWidget);
            final container = ProviderScope.containerOf(
              tester.element(find.byType(ShellPage)),
            );
            final pill = find.ancestor(
              of: find.byIcon(Icons.filter_list),
              matching: find.byType(FrostedSurface),
            );
            Rect playerRect() => tester.getRect(find.byType(MiniPlayer));
            Rect fabRect() => tester.getRect(find.byType(FloatingActionButton));
            Rect pillRect() => tester.getRect(pill);
            final initialPlayer = playerRect();
            final initialFab = fabRect();
            final initialPill = pillRect();
            final pageContext = tester.element(
              find.byType(ListPageScaffold<int>),
            );
            final initialInsets = MediaQuery.of(pageContext);
            expect(initialFab.bottom, lessThanOrEqualTo(initialPlayer.top));
            expect(initialPill.bottom, lessThanOrEqualTo(initialPlayer.top));

            Future<double> panelBottom(IconData icon) async {
              await tester.tap(find.byIcon(icon));
              await tester.pumpAndSettle();
              final bottom = tester.getRect(find.byType(FrostedPanel)).bottom;
              Navigator.of(tester.element(find.byType(FrostedPanel))).pop();
              await tester.pumpAndSettle();
              return bottom;
            }

            final initialFilterBottom = await panelBottom(Icons.filter_list);
            final initialSortBottom = await panelBottom(Icons.sort);
            await container
                .read(miniPlayerBottomSpacerEnabledProvider.notifier)
                .set(true);
            await tester.pumpAndSettle();
            expect(
              playerRect().bottom,
              closeTo(initialPlayer.bottom - 64, 0.01),
            );
            expect(fabRect().bottom, closeTo(initialFab.bottom - 64, 0.01));
            expect(pillRect().bottom, closeTo(initialPill.bottom - 64, 0.01));
            expect(
              await panelBottom(Icons.filter_list),
              closeTo(initialFilterBottom - 64, 0.01),
            );
            expect(
              await panelBottom(Icons.sort),
              closeTo(initialSortBottom - 64, 0.01),
            );

            await container
                .read(miniPlayerBottomOffsetProvider.notifier)
                .set(120);
            await tester.pumpAndSettle();
            expect(
              playerRect().bottom,
              closeTo(initialPlayer.bottom - 120, 0.01),
            );
            expect(fabRect().bottom, closeTo(initialFab.bottom - 120, 0.01));
            expect(pillRect().bottom, closeTo(initialPill.bottom - 120, 0.01));
            expect(
              MediaQuery.of(pageContext).padding.bottom,
              initialInsets.padding.bottom + 120,
            );
            expect(
              MediaQuery.of(pageContext).viewPadding.bottom,
              initialInsets.viewPadding.bottom + 120,
            );

            await container
                .read(miniPlayerBottomSpacerEnabledProvider.notifier)
                .set(false);
            await tester.pumpAndSettle();
            expect(playerRect(), initialPlayer);
            expect(fabRect(), initialFab);
            expect(pillRect(), initialPill);

            await container
                .read(miniPlayerBottomSpacerEnabledProvider.notifier)
                .set(true);
            (container.read(playerStateProvider.notifier) as _ActivePlayerState)
                .clearScene();
            await tester.pumpAndSettle();
            expect(find.byType(MiniPlayer), findsNothing);
            expect(
              MediaQuery.of(pageContext).padding.bottom,
              initialInsets.padding.bottom - MiniPlayer.height + 120,
            );
            (container.read(playerStateProvider.notifier) as _ActivePlayerState)
                .enterFullscreen();
            await tester.pumpAndSettle();
            expect(MediaQuery.of(pageContext).padding.bottom, anyOf(0.0, 24.0));
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    test('avoids layout-driven paging and duplicate repaint boundaries', () {
      final source = File(
        'lib/core/presentation/widgets/list_page_scaffold.dart',
      ).readAsStringSync();

      expect(source, isNot(contains('onPageSizeChanged')));
      expect(source, isNot(contains('_reportPageSize')));
      expect(source, isNot(contains('_measuredItemExtent')));
      expect(source, isNot(contains('RepaintBoundary(')));
      for (final path in [
        'lib/features/images/presentation/widgets/image_card.dart',
        'lib/features/performers/presentation/widgets/performer_card.dart',
        'lib/features/scenes/presentation/widgets/scene_card.dart',
      ]) {
        expect(
          File(path).readAsStringSync(),
          isNot(contains('RepaintBoundary(')),
          reason: path,
        );
      }
    });

    for (final configured in [false, true]) {
      testWidgets('error state when server configured=$configured', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({
          if (configured) 'server_base_url': 'https://stash.local',
        });
        await pumpTestWidget(
          tester,
          prefs: await SharedPreferences.getInstance(),
          child: ListPageScaffold<String>(
            title: 'Test Title',
            searchHint: 'Search...',
            onSearchChanged: (_) {},
            provider: const AsyncValue.error(
              GraphQLConnectionFailure(GraphQLFailureKind.unauthorized),
              StackTrace.empty,
            ),
            itemBuilder: (context, item, mw, mh) => Text(item),
          ),
        );
        await tester.pump();

        expect(
          find.text('Configure Now'),
          configured ? findsNothing : findsOneWidget,
        );
        expect(
          find.text(
            'Access denied. Check your server credentials and permissions.',
          ),
          configured ? findsOneWidget : findsNothing,
        );
      });
    }

    for (final scale in [0.8, 1.5]) {
      for (final gallery in [false, true]) {
        for (final withHeader in [false, true]) {
          testWidgets(
            'masonry loading fits narrow screens ($scale, gallery: $gallery, header: $withHeader)',
            (tester) async {
              tester.view.physicalSize = const Size(320, 640);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              await pumpTestWidget(
                tester,
                child: Theme(
                  data: AppTheme.buildTheme(
                    Brightness.light,
                    Colors.teal,
                    fontSizeFactor: scale,
                  ),
                  child: Builder(
                    builder: (context) => ListPageScaffold<String>(
                      title: 'Loading',
                      searchHint: 'Search',
                      onSearchChanged: (_) {},
                      provider: const AsyncValue.loading(),
                      useMasonry: true,
                      gridDelegate: GridUtils.createDelegate(context),
                      padding: GridUtils.defaultPadding(context),
                      scrollHeader: withHeader ? const Text('Header') : null,
                      loadingItemBuilder: (context, isGrid, index) {
                        expect(isGrid, isTrue);
                        return gallery
                            ? const GalleryCard.skeleton()
                            : SceneCard.skeleton();
                      },
                    ),
                  ),
                ),
              );
              await tester.pump();

              expect(find.byType(SliverMasonryGrid), findsOneWidget);
              expect(
                find.byType(gallery ? GalleryCard : SceneCard),
                findsWidgets,
              );
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }

    testWidgets('shows loading state correctly', (WidgetTester tester) async {
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: const AsyncValue.loading(),
          itemBuilder: (context, item, mw, mh) => Text(item),
        ),
      );
      await tester.pump();

      expect(find.text('Test Title'), findsOneWidget);
      expect(find.byType(SceneCard), findsWidgets);
    });

    testWidgets('auto-hides on scroll down and shows on scroll up', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'auto_hide_top_app_bar': true});
      final prefs = await SharedPreferences.getInstance();

      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: ListPageScaffold<int>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: AsyncValue.data(List.generate(50, (index) => index)),
          itemBuilder: (context, item, mw, mh) =>
              SizedBox(height: 80, child: Text('Item $item')),
        ),
      );
      await tester.pumpAndSettle();

      final slide = find.byKey(const Key('top-app-bar-slide'));
      expect(tester.widget<AnimatedSlide>(slide).offset, Offset.zero);

      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedSlide>(slide).offset, const Offset(0, -1));
      ExcludeFocus barFocus() => tester.widget<ExcludeFocus>(
        find.descendant(of: slide, matching: find.byType(ExcludeFocus)).first,
      );
      expect(barFocus().excluding, isTrue);

      await tester.drag(find.byType(ListView).first, const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedSlide>(slide).offset, Offset.zero);
      expect(barFocus().excluding, isFalse);
    });

    testWidgets('frosts the auto-hide bar while rows scroll behind it', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues({'auto_hide_top_app_bar': true});
      final prefs = await SharedPreferences.getInstance();

      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: Builder(
          builder: (context) => MediaQuery(
            // The shell publishes the mini player band as a bottom inset.
            data: MediaQuery.of(context)
                .copyWith(padding: const EdgeInsets.only(bottom: 66)),
            child: ListPageScaffold<int>(
              title: 'Test Title',
              searchHint: 'Search...',
              onSearchChanged: (_) {},
              provider: AsyncValue.data(List.generate(30, (index) => index)),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
              ),
              itemBuilder: (context, item, mw, mh) =>
                  SizedBox(height: 80, child: Text('Item $item')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The header is glass: a real backdrop blur sits behind the bar.
      expect(
        find.descendant(
          of: find.byKey(const Key('top-app-bar-slide')),
          matching: find.byType(BackdropFilter),
        ),
        findsOneWidget,
      );

      // Rows travel behind the header: the bar height is scroll padding rather
      // than a box offset, so the viewport still reaches the screen edge and
      // the frosted bar has artwork to frost. The floating band's height is
      // reserved at the other end so no row ends up stuck under it.
      final grid = tester.widget<GridView>(find.byType(GridView).first);
      final resolved = grid.padding!.resolve(TextDirection.ltr);
      expect(resolved.top, kToolbarHeight);
      expect(resolved.bottom, 66);
    });

    testWidgets('auto-hide keeps a fixed inset and blurs only when shown', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'auto_hide_top_app_bar': true});
      final prefs = await SharedPreferences.getInstance();

      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: ListPageScaffold<int>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: AsyncValue.data(List.generate(50, (index) => index)),
          itemBuilder: (context, item, mw, mh) =>
              SizedBox(height: 80, child: Text('Item $item')),
        ),
      );
      await tester.pumpAndSettle();
      double topPadding() => tester
          .widget<ListView>(find.byType(ListView).first)
          .padding!
          .resolve(TextDirection.ltr)
          .top;
      final before = topPadding();

      final blur = find.descendant(
        of: find.byKey(const Key('top-app-bar-slide')),
        matching: find.byType(BackdropFilter),
      );
      expect(blur, findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 50));
      expect(topPadding(), before);
      // Still blurring mid-slide; dropped once the bar is fully off screen.
      expect(blur, findsOneWidget);
      await tester.pumpAndSettle();
      expect(topPadding(), before);
      expect(
        tester
            .widget<AnimatedSlide>(find.byKey(const Key('top-app-bar-slide')))
            .offset,
        const Offset(0, -1),
      );
      expect(blur, findsNothing);

      await tester.drag(find.byType(ListView).first, const Offset(0, 100));
      await tester.pump();
      expect(blur, findsOneWidget);
    });

    testWidgets('docked bar is frosted with rows scrolling under it', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'auto_hide_top_app_bar': false});
      final prefs = await SharedPreferences.getInstance();

      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: ListPageScaffold<int>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: AsyncValue.data(List.generate(50, (index) => index)),
          itemBuilder: (context, item, mw, mh) =>
              SizedBox(height: 80, child: Text('Item $item')),
        ),
      );
      await tester.pumpAndSettle();
      final bar = find.byKey(const Key('top-app-bar-slide'));
      final blur = find.descendant(
        of: bar,
        matching: find.byType(BackdropFilter),
      );
      expect(blur, findsOneWidget);
      expect(
        tester
            .widget<ListView>(find.byType(ListView).first)
            .padding!
            .resolve(TextDirection.ltr)
            .top,
        kToolbarHeight,
      );

      // Without auto-hide the bar never slides away.
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedSlide>(bar).offset, Offset.zero);
      expect(blur, findsOneWidget);
    });

    testWidgets('custom bodies such as the feed keep a fixed app bar', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'auto_hide_top_app_bar': true});
      final prefs = await SharedPreferences.getInstance();

      await pumpTestWidget(
        tester,
        prefs: prefs,
        child: ListPageScaffold<int>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: const AsyncValue.data([1, 2, 3]),
          customBody: PageView(
            key: const Key('feed-body'),
            scrollDirection: Axis.vertical,
            children: const [Text('Page 1'), Text('Page 2'), Text('Page 3')],
          ),
          itemBuilder: (context, item, mw, mh) => Text('Item $item'),
        ),
      );
      await tester.pumpAndSettle();

      // Swiping to the next feed page must not hide the bar.
      await tester.drag(
        find.byKey(const Key('feed-body')),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('Page 2'), findsOneWidget);
      expect(
        tester
            .widget<AnimatedSlide>(find.byKey(const Key('top-app-bar-slide')))
            .offset,
        Offset.zero,
      );
      expect(find.text('Test Title'), findsOneWidget);
    });

    testWidgets('shows empty state correctly', (WidgetTester tester) async {
      const emptyMessage = 'Nothing here';
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: const AsyncValue.data([]),
          emptyMessage: emptyMessage,
          itemBuilder: (context, item, mw, mh) => Text(item),
        ),
      );
      await tester.pump();

      expect(find.text(emptyMessage), findsOneWidget);
    });

    testWidgets('requests the next page when the first page fits on screen', (
      WidgetTester tester,
    ) async {
      var fetches = 0;
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: const AsyncValue.data(['Only item']),
          onFetchNextPage: () async {
            fetches++;
          },
          itemBuilder: (context, item, mw, mh) => ListTile(title: Text(item)),
        ),
      );
      await tester.pumpAndSettle();

      expect(fetches, greaterThan(0));
    });

    testWidgets('pagination errors keep items visible and offer retry', (
      tester,
    ) async {
      var fail = true;
      var calls = 0;
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: const AsyncValue.data(['Loaded item']),
          onFetchNextPage: () async {
            calls++;
            if (fail) {
              throw const GraphQLConnectionFailure(GraphQLFailureKind.timeout);
            }
          },
          itemBuilder: (context, item, mw, mh) => ListTile(title: Text(item)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Loaded item'), findsOneWidget);
      expect(find.text('The request timed out. Try again.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final failedCalls = calls;
      fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(calls, greaterThan(failedCalls));
      expect(find.text('Loaded item'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows list view when gridDelegate is null', (
      WidgetTester tester,
    ) async {
      final items = ['Item 1', 'Item 2', 'Item 3'];
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: AsyncValue.data(items),
          itemBuilder: (context, item, mw, mh) => ListTile(title: Text(item)),
        ),
      );
      await tester.pump();

      expect(find.byType(ListView), findsOneWidget);
      for (final item in items) {
        expect(find.text(item), findsOneWidget);
      }
      expect(
        (tester.widget<ListView>(find.byType(ListView)).childrenDelegate
                as SliverChildBuilderDelegate)
            .addRepaintBoundaries,
        isTrue,
      );
    });

    testWidgets('uses always-scrollable physics when refresh is available', (
      WidgetTester tester,
    ) async {
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: const AsyncValue.data(['Item 1']),
          onRefresh: () async {},
          itemBuilder: (context, item, mw, mh) => ListTile(title: Text(item)),
        ),
      );
      await tester.pump();

      expect(
        tester.widget<ListView>(find.byType(ListView)).physics,
        isA<AlwaysScrollableScrollPhysics>(),
      );
    });

    testWidgets('shows refresh action only on desktop and invokes it', (
      WidgetTester tester,
    ) async {
      var refreshCount = 0;

      Future<void> pump({required bool isDesktop, bool searchOnly = false}) =>
          pumpTestWidget(
            tester,
            overrides: [
              desktopCapabilitiesProvider.overrideWithValue(isDesktop),
            ],
            child: ListPageScaffold<String>(
              title: 'Test Title',
              searchOnlyAppBar: searchOnly,
              searchHint: 'Search...',
              onSearchChanged: (_) {},
              provider: const AsyncValue.data(['Item 1']),
              onRefresh: () async => refreshCount++,
              itemBuilder: (context, item, mw, mh) =>
                  ListTile(title: Text(item)),
            ),
          );

      await pump(isDesktop: true);
      await tester.tap(find.byKey(const Key('list_page_refresh')));
      await tester.pump();
      expect(refreshCount, 1);

      await pump(isDesktop: false);
      expect(find.byKey(const Key('list_page_refresh')), findsNothing);

      await pump(isDesktop: true, searchOnly: true);
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.actions, hasLength(1));
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byKey(const Key('list_page_refresh')), findsNothing);
      expect(find.byIcon(Icons.construction), findsNothing);
      expect(find.byIcon(Icons.settings), findsNothing);
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      expect(refreshCount, 2);
    });

    testWidgets('shows grid view when gridDelegate is provided', (
      WidgetTester tester,
    ) async {
      final items = ['Item 1', 'Item 2', 'Item 3'];
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: AsyncValue.data(items),
          useResponsiveGrid: false,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemBuilder: (context, item, mw, mh) => GridTile(child: Text(item)),
        ),
      );
      await tester.pump();

      expect(find.byType(GridView), findsOneWidget);
      for (final item in items) {
        expect(find.text(item), findsOneWidget);
      }
      expect(
        (tester.widget<GridView>(find.byType(GridView)).childrenDelegate
                as SliverChildBuilderDelegate)
            .addRepaintBoundaries,
        isTrue,
      );
    });

    testWidgets(
      'uses two viewports of cache and grid density controls cached item count',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 600));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final items = List<String>.generate(100, (index) => 'Item $index');

        Future<({ScrollCacheExtent? cacheExtent, int builtCount})> pumpGrid(
          int columns,
        ) async {
          final builtItems = <String>{};
          await pumpTestWidget(
            tester,
            child: ListPageScaffold<String>(
              title: 'Test Title',
              searchHint: 'Search...',
              onSearchChanged: (_) {},
              provider: AsyncValue.data(items),
              hideAppBar: true,
              useResponsiveGrid: false,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
              ),
              itemBuilder: (context, item, mw, mh) {
                builtItems.add(item);
                return GridTile(child: Text(item));
              },
            ),
          );
          await tester.pump();

          final grid = tester.widget<GridView>(find.byType(GridView));
          return (
            cacheExtent: grid.scrollCacheExtent,
            builtCount: builtItems.length,
          );
        }

        final twoColumns = await pumpGrid(2);
        final fiveColumns = await pumpGrid(5);

        expect(twoColumns.cacheExtent, const ScrollCacheExtent.viewport(2.0));
        expect(fiveColumns.cacheExtent, const ScrollCacheExtent.viewport(2.0));
        expect(fiveColumns.builtCount, greaterThan(twoColumns.builtCount));
      },
    );

    testWidgets('uses configured cache for list and masonry layouts', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final items = List<String>.generate(30, (index) => 'Item $index');

      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'List',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: AsyncValue.data(items),
          hideAppBar: true,
          itemBuilder: (context, item, mw, mh) => Text(item),
        ),
      );
      await tester.pump();
      expect(
        tester.widget<ListView>(find.byType(ListView)).scrollCacheExtent,
        const ScrollCacheExtent.viewport(2.0),
      );

      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Masonry',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: AsyncValue.data(items),
          hideAppBar: true,
          useResponsiveGrid: false,
          useMasonry: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
          ),
          itemBuilder: (context, item, mw, mh) => Text(item),
        ),
      );
      await tester.pump();
      final masonryViewport = tester.widget<Viewport>(
        find.descendant(
          of: find.byType(MasonryGridView),
          matching: find.byType(Viewport),
        ),
      );
      expect(
        masonryViewport.scrollCacheExtent,
        const ScrollCacheExtent.pixels(1800),
      );
      expect(
        (tester
                    .widget<MasonryGridView>(find.byType(MasonryGridView))
                    .childrenDelegate
                as SliverChildBuilderDelegate)
            .addRepaintBoundaries,
        isTrue,
      );
    });

    testWidgets('toggles search bar when search icon is tapped', (
      WidgetTester tester,
    ) async {
      String searchQuery = '';
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search hint...',
          onSearchChanged: (val) => searchQuery = val,
          provider: const AsyncValue.data(['Item 1']),
          itemBuilder: (context, item, mw, mh) => Text(item),
        ),
      );
      await tester.pump();

      // Initially, search icon is visible
      expect(find.byIcon(Icons.search), findsOneWidget);

      // Tap search icon (this opens SearchAnchor view)
      await tester.tap(find.byIcon(Icons.search));
      await tester.pump();

      // Now, Search view is open
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Search hint...'), findsOneWidget); // Hint text

      // Type in search field
      await tester.enterText(find.byType(TextField), 'hello');

      // Submit search to close view and trigger callback
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(searchQuery, 'hello');

      // Check that the "Searching for" bar is visible
      expect(find.textContaining('Searching for: "hello"'), findsOneWidget);

      // Tap close icon in the searching for bar to clear search
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();

      // Back to initial state, search query cleared
      expect(searchQuery, '');
    });

    testWidgets('places tools button between search and settings actions', (
      WidgetTester tester,
    ) async {
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: const AsyncValue.data(['Item 1']),
          itemBuilder: (context, item, mw, mh) => Text(item),
        ),
      );
      await tester.pump();

      final searchX = tester.getCenter(find.byIcon(Icons.search)).dx;
      final toolsX = tester.getCenter(find.byIcon(Icons.construction)).dx;
      final settingsX = tester.getCenter(find.byIcon(Icons.settings)).dx;

      expect(searchX, lessThan(toolsX));
      expect(toolsX, lessThan(settingsX));
    });

    testWidgets('displays custom sortBar', (WidgetTester tester) async {
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: const AsyncValue.loading(),
          sortBar: const Text('Custom Sort Bar'),
          itemBuilder: (context, item, mw, mh) => Text(item),
        ),
      );
      await tester.pump();

      expect(find.text('Custom Sort Bar'), findsOneWidget);
    });

    testWidgets('displays custom floatingActionButton', (
      WidgetTester tester,
    ) async {
      await pumpTestWidget(
        tester,
        child: ListPageScaffold<String>(
          title: 'Test Title',
          searchHint: 'Search...',
          onSearchChanged: (_) {},
          provider: const AsyncValue.loading(),
          floatingActionButton: const FloatingActionButton(
            onPressed: null,
            child: Icon(Icons.add),
          ),
          itemBuilder: (context, item, mw, mh) => Text(item),
        ),
      );
      await tester.pump();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('shows long-press tooltip affordance on the title', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            locale: const Locale.fromSubtags(
              languageCode: 'zh',
              scriptCode: 'Hans',
            ),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ListPageScaffold<String>(
              title: 'Test Title',
              searchHint: 'Search...',
              onSearchChanged: (_) {},
              provider: const AsyncValue.data(['Item 1']),
              itemBuilder: (context, item, mw, mh) => Text(item),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final title = find.text('Test Title');
      expect(title, findsOneWidget);

      expect(
        find.byWidgetPredicate(
          (widget) => widget is Tooltip && widget.message == '长按查看资料库统计',
        ),
        findsOneWidget,
      );
    });
  });
}
