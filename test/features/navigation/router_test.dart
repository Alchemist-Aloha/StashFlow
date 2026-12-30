import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/features/navigation/presentation/router.dart';
import 'package:stash_app_flutter/features/performers/presentation/pages/performer_details_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scene_details_page.dart';
import 'package:stash_app_flutter/features/studios/presentation/pages/studio_details_page.dart';

void main() {
  for (final extra in [null, true, 'unexpected payload']) {
    testWidgets('edit routes tolerate unavailable entity extras: $extra', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final router = container.listen(routerProvider, (_, _) {}).read();
      // Exercise the production route builders without starting media/network UI.
      await tester.pumpWidget(const SizedBox());
      final context = tester.element(find.byType(SizedBox));
      for (final (path, pageType) in [
        ('/scenes/scene/s1/edit', SceneDetailsPage),
        ('/performers/performer/p1/edit', PerformerDetailsPage),
        ('/studios/studio/s1/edit', StudioDetailsPage),
      ]) {
        final matches = router.configuration.findMatch(
          Uri.parse(path),
          extra: extra,
        );
        final match = matches.last;
        expect(matches.isError, isFalse);
        final state = match.buildState(
          router.configuration,
          matches,
          metadata: const {},
        );
        final page = match.route.builder!(context, state);
        expect(page.runtimeType, pageType);
      }
    });
  }

  testWidgets('scene routes pass on the requested start position', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.listen(routerProvider, (_, _) {}).read();
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    for (final path in ['/scenes/scene/s1', '/scene/s1']) {
      final matches = router.configuration.findMatch(
        Uri.parse('$path?t=12.5'),
        extra: true,
      );
      final state = matches.last.buildState(
        router.configuration,
        matches,
        metadata: const {},
      );
      final route = matches.last.route;
      final built =
          route.pageBuilder?.call(context, state) ??
          route.builder!(context, state);
      final page =
          (built is CustomTransitionPage ? built.child : built)
              as SceneDetailsPage;
      expect(page.startPosition, const Duration(milliseconds: 12500));
      expect(page.autoPlayOnMount, isTrue);
    }
  });

  testWidgets('pages above the tab shell stay above it', (tester) async {
    GoRoute page(String path, [List<RouteBase> routes = const []]) => GoRoute(
      path: path,
      builder: (_, state) => Text(state.uri.path),
      routes: routes,
    );
    final router = AppRouter(
      initialLocation: '/scenes',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                page('/scenes', [page('scene/:id'), page('folder/media')]),
              ],
            ),
            StatefulShellBranch(
              routes: [
                page('/performers', [page('performer/:id')]),
              ],
            ),
          ],
        ),
        page('/tools'),
        page('/scene/:id', [page('edit')]),
        page('/folder/media'),
        page('/performer/:id'),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    // Inside the shell, details keep their tab route.
    unawaited(router.push('/scenes/scene/1'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/scenes/scene/1');
    router.pop();
    await tester.pumpAndSettle();

    unawaited(router.push('/tools'));
    await tester.pumpAndSettle();
    unawaited(router.push('/scene/1'));
    await tester.pumpAndSettle();
    unawaited(router.pushReplacement('/scenes/scene/2'));
    await tester.pumpAndSettle();
    expect(find.text('/scene/2'), findsOneWidget);
    for (final (path, shown) in [
      ('/performers/performer/3', '/performer/3'),
      ('/scenes/scene/2/edit', '/scene/2/edit'),
      ('/scenes/folder/media?path=%2Fa', '/folder/media'),
    ]) {
      unawaited(router.push(path));
      await tester.pumpAndSettle();
      expect(find.text(shown), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
    }
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('/tools'), findsOneWidget);
  });

  test('top-level details cover every tab details page', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.listen(routerProvider, (_, _) {}).read();
    for (final path in [
      '/scene/1/edit',
      '/folder/media?path=%2Fa',
      '/performer/1/edit',
      '/performer/1/media',
      '/performer/1/galleries',
      '/studio/1/edit',
      '/studio/1/media',
      '/studio/1/galleries',
      '/tag/1/media',
      '/tag/1/galleries',
      '/group/1/media',
      '/gallery/1/image/2',
      '/image/1',
    ]) {
      expect(
        router.configuration.findMatch(Uri.parse(path)).isError,
        isFalse,
        reason: path,
      );
    }
  });

  test('disposing the provider disposes its router', () {
    final container = ProviderContainer();
    final router = container.read(routerProvider);
    container.dispose();
    expect(router.refresh, throwsFlutterError);
  });
}
