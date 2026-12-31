import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_queue_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_playlist_paging.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/entity_media_filter_scope.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/scene_navigation.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../../helpers/test_helpers.dart';
import '../../../integration_navigation_test.dart' show createTestScene;
import '../../../support/preferences_fixture.dart';

class _RandomSceneList extends SceneList {
  _RandomSceneList(this.request);
  final Future<Scene?> Function() request;

  @override
  Future<List<Scene>> build() async => const [];

  @override
  Future<Scene?> getRandomScene({
    String? performerId,
    String? studioId,
    String? tagId,
    String? excludeSceneId,
  }) => request();
}

void main() {
  test('details locations round-trip through the parser', () {
    final marker = Uri.parse(SceneNavigation.detailsPath('7', start: 12.345));
    expect(SceneNavigation.sceneIdOf(marker), '7');
    expect(SceneNavigation.isDetails(marker), isTrue);
    expect(
      SceneNavigation.startPositionOf(marker),
      const Duration(milliseconds: 12345),
    );

    final edit = Uri.parse('/scenes/scene/7/edit');
    expect(SceneNavigation.sceneIdOf(edit), '7');
    expect(SceneNavigation.isDetails(edit), isFalse);
    expect(SceneNavigation.sceneIdOf(Uri.parse('/scene/7')), '7');
    expect(SceneNavigation.sceneIdOf(Uri.parse('/scenes/markers')), isNull);
    for (final value in ['', 'x', '-1', 'NaN', 'Infinity']) {
      expect(
        SceneNavigation.startPositionOf(Uri.parse('/scene/7?t=$value')),
        isNull,
      );
    }
  });

  testWidgets('random opens once per request, reports errors, then recovers', (
    tester,
  ) async {
    var calls = 0;
    var response = Completer<Scene?>();
    final opened = <String>[];
    late BuildContext page;
    late WidgetRef widgetRef;
    final router = GoRouter(
      initialLocation: '/scenes',
      routes: [
        GoRoute(
          path: '/scenes',
          builder: (_, _) => Consumer(
            builder: (context, ref, _) {
              page = context;
              widgetRef = ref;
              return const Scaffold(body: Text('list'));
            },
          ),
          routes: [
            GoRoute(
              path: 'scene/:id',
              builder: (context, state) {
                opened.add(state.pathParameters['id']!);
                return Scaffold(
                  body: TextButton(
                    onPressed: () => SceneNavigation.back(context),
                    child: const Text('back'),
                  ),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: '/scene/:id',
          builder: (context, _) => TextButton(
            onPressed: () => SceneNavigation.back(context),
            child: const Text('back'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sceneListProvider.overrideWith(
            () => _RandomSceneList(() {
              calls++;
              return response.future;
            }),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<Scene?> open() =>
        widgetRef.read(sceneRandomNavigationProvider).open(page);

    unawaited(open());
    expect(await open(), isNull);
    expect(calls, 1);
    response.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(opened, isEmpty);

    response = Completer()..complete(createTestScene(id: '9', title: 'Nine'));
    unawaited(open());
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(opened.toSet(), {'9'});

    // Back works with history and on a direct link without any.
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/scenes');
    router.go('/scene/9');
    await tester.pumpAndSettle();
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/scenes');
  });

  for (final (kind, entityId) in [
    (EntityMediaFilterKind.tag, 't'),
    (EntityMediaFilterKind.folder, r'C:\media\100% new'),
  ]) {
    test('paging a $kind grid extends the queue opened from it', () async {
      seedPreferences({});
      final prefs = await openPreferences();
      final scenes = [
        for (var i = 0; i < 40; i++) createTestScene(id: '$i', title: '$i'),
      ];
      final repository = MockGraphQLSceneRepository()
        ..findScenesResponses.addAll([
          scenes.take(30).toList(),
          scenes.skip(30).toList(),
        ]);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sceneRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final grid = entityMediaGridProvider(kind, entityId);
      final firstPage = await container.read(grid.future);
      final queueId = entityMediaQueueId(kind, entityId);
      container
          .read(playbackQueueProvider.notifier)
          .setSequenceForScene(queueId, firstPage, '29');

      final loadPage = container.read(playlistPageLoaderProvider);
      expect(await loadPage(queueId), isTrue);

      final queue = container.read(playbackQueueProvider).activeQueue;
      expect(queue.sequence, hasLength(40));
      expect(queue.adjacent('29', 1)?.id, '30');
      expect(await loadPage(queueId), isFalse);
    });
  }
}
