import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene_filter.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_queue_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_details_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_playback_adapter.dart';

import '../../../../helpers/test_helpers.dart';

final _testGraphQLSceneRepositoryProvider =
    NotifierProvider<_TestGraphQLSceneRepository, GraphQLSceneRepository>(
      _TestGraphQLSceneRepository.new,
    );

class _TestGraphQLSceneRepository extends Notifier<GraphQLSceneRepository> {
  @override
  GraphQLSceneRepository build() => MockGraphQLSceneRepository();
}

class _DelayedPageRepository extends MockGraphQLSceneRepository {
  final nextPage = Completer<List<Scene>>();

  @override
  Future<List<Scene>> findScenes({
    int? page,
    int? perPage,
    String? filter,
    String? sort,
    bool descending = true,
    bool? organized,
    bool? performerFavorite,
    String? performerId,
    String? studioId,
    String? tagId,
    SceneFilter? sceneFilter,
  }) {
    if (page == 2) return nextPage.future;
    return Future.value([_scene(filter == 'new' ? 'new' : 'initial')]);
  }
}

Scene _scene(String id) {
  return Scene(
    id: id,
    title: 'Scene $id',
    date: DateTime(2024, 1, 1),
    rating100: null,
    oCounter: 0,
    organized: false,
    interactive: false,
    resumeTime: 0,
    playCount: 0,
    playDuration: 0,
    files: const [],
    paths: const ScenePaths(screenshot: '', preview: '', stream: ''),
    urls: const [],
    studioId: null,
    studioName: null,
    studioImagePath: null,
    performerIds: const [],
    performerNames: const [],
    performerImagePaths: const [],
    tagIds: const [],
    tagNames: const [],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    seedPreferences({});
  });

  test('scene list rebuilds when the repository dependency changes', () async {
    final prefs = await openPreferences();
    final firstRepo = MockGraphQLSceneRepository()..setData([_scene('old')]);
    final secondRepo = MockGraphQLSceneRepository()..setData([_scene('new')]);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sceneRepositoryProvider.overrideWith(
          (ref) => ref.watch(_testGraphQLSceneRepositoryProvider),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(_testGraphQLSceneRepositoryProvider.notifier).state =
        firstRepo;

    expect(
      (await container.read(sceneListProvider.future)).map((scene) => scene.id),
      ['old'],
    );

    container.read(_testGraphQLSceneRepositoryProvider.notifier).state =
        secondRepo;

    expect(
      (await container.read(sceneListProvider.future)).map((scene) => scene.id),
      ['new'],
    );
  });

  test('scene list ignores an old next page after a search rebuild', () async {
    final prefs = await openPreferences();
    final repository = _DelayedPageRepository();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sceneRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container.read(sceneListProvider.future);
    final notifier = container.read(sceneListProvider.notifier);
    final oldRequest = notifier.fetchNextPage();

    container.read(sceneSearchQueryProvider.notifier).update('new');
    expect(
      (await container.read(sceneListProvider.future)).map((scene) => scene.id),
      ['new'],
    );

    repository.nextPage.complete([_scene('stale')]);
    await oldRequest;

    expect(
      container.read(sceneListProvider).requireValue.map((scene) => scene.id),
      ['new'],
    );
    expect(notifier.isLoadingMore, isFalse);
  });

  group('confirmed scene changes', () {
    late MockGraphQLSceneRepository repository;
    late ProviderContainer container;

    // Enough for a second page, where a list reload would lose the scene.
    setUp(() async {
      final scenes = [for (var i = 0; i < 60; i++) _scene('$i')];
      repository = MockGraphQLSceneRepository()
        ..setData(scenes)
        ..findScenesResponses.addAll([
          scenes.sublist(0, 40),
          scenes.sublist(40),
        ]);
      container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(await openPreferences()),
          sceneRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
    });

    test('update every copy in place and keep later pages', () async {
      await container.read(sceneListProvider.future);
      await container.read(sceneListProvider.notifier).fetchNextPage();
      await container.read(sceneDetailsProvider('50').future);
      final listCalls = repository.findSceneCalls.length;
      container
          .read(playbackQueueProvider.notifier)
          .setSequence([_scene('49'), _scene('50')], 1, queueId: 'strip');

      container.read(applySceneChangeProvider)(
        '50',
        (scene) => scene.copyWith(rating100: 80),
      );
      await container.pump();

      final list = container.read(sceneListProvider).requireValue;
      expect(list, hasLength(60));
      expect(list[50].rating100, 80);
      expect(list[49].rating100, isNull);
      final strip = container.read(playbackQueueProvider).queues['strip']!;
      expect(strip.currentIndex, 1);
      expect(strip.sequence.map((s) => s.rating100), [null, 80]);
      expect(
        container.read(sceneDetailsProvider('50')).requireValue.rating100,
        80,
      );
      expect(repository.findSceneCalls, hasLength(listCalls));
      expect(repository.getSceneByIdRefreshValues, hasLength(1));
    });

    test('do not load anything that is not already loaded', () async {
      container.read(applySceneChangeProvider)('50', (scene) => scene);
      await container.pump();
      expect(repository.findSceneCalls, isEmpty);
      expect(repository.getSceneByIdRefreshValues, isEmpty);
    });

    test('refresh loads once and updates the list entry', () async {
      await container.read(sceneListProvider.future);
      await container.read(sceneDetailsProvider('5').future);
      repository.data[5] = _scene('5').copyWith(title: 'Edited');

      await container.read(sceneDetailsProvider('5').notifier).refresh();

      expect(repository.getSceneByIdRefreshValues, [false, true]);
      final list = container.read(sceneListProvider).requireValue;
      expect(list, hasLength(40));
      expect(list[5].title, 'Edited');
    });

    test('playback activity updates details without fetching them', () async {
      final activityProvider = Provider(ScenePlaybackActivity.new);
      final activity = container.read(activityProvider);
      await activity.save('5', 10, 10);
      expect(repository.getSceneByIdRefreshValues, isEmpty);

      await container.read(sceneDetailsProvider('5').future);
      await activity.incrementPlayCount('5');
      await activity.save('5', 42, 30);
      await activity.save('5', 72, 30);

      final scene = container.read(sceneDetailsProvider('5')).requireValue;
      expect(scene.playCount, 1);
      expect(scene.lastPlayedAt, isNotNull);
      expect(scene.resumeTime, 72);
      expect(scene.playDuration, 60);
      expect(repository.getSceneByIdRefreshValues, hasLength(1));
    });
  });
}
