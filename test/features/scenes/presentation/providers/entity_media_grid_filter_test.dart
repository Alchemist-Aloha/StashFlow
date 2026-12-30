import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/domain/entities/criterion.dart';
import 'package:stash_app_flutter/core/domain/entities/filter_options.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene_filter.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/entity_media_filter_scope.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';

import '../../../../helpers/test_helpers.dart';

class _DelayedPaginationRepository extends MockGraphQLSceneRepository {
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
    return super.findScenes(
      page: page,
      perPage: perPage,
      filter: filter,
      sort: sort,
      descending: descending,
      organized: organized,
      sceneFilter: sceneFilter,
    );
  }
}

/// One full entity-media page (30 scenes), so the grid asks for page 2.
List<Scene> _fullPage() => [
  for (var i = 0; i < 30; i++)
    Scene(
      id: 'scene-$i',
      title: 'Scene $i',
      date: DateTime(2024),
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
    ),
];

Future<ProviderContainer> _containerWith(
  MockGraphQLSceneRepository repository, [
  Map<String, Object> initialValues = const {},
]) async {
  seedPreferences(initialValues);
  final prefs = await openPreferences();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      sceneRepositoryProvider.overrideWithValue(repository),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('applying a query ignores an old in-flight pagination result', () async {
    final repository = _DelayedPaginationRepository()..withData(_fullPage());
    final container = await _containerWith(repository);
    const kind = EntityMediaFilterKind.performer;
    final provider = entityMediaGridProvider(kind, 'page-performer');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);

    final pagination = container.read(provider.notifier).fetchNextPage();
    expect(container.read(provider.notifier).isLoadingMore, true);
    container
        .read(entityMediaSortProvider(kind).notifier)
        .setSort(sort: 'title', descending: false);
    await container.read(provider.future);
    expect(container.read(provider.notifier).isLoadingMore, false);

    repository.nextPage.complete([]);
    await pagination;
    expect(container.read(provider.notifier).hasMore, true);
    expect(repository.lastFindScenesPage, 1);
  });

  test('group media defaults to ascending scene number in group', () async {
    final repository = MockGraphQLSceneRepository();
    final container = await _containerWith(repository);
    const kind = EntityMediaFilterKind.group;
    final preview = entityMediaPreviewProvider(kind, 'page-entity');
    container.listen(preview, (_, _) {});
    await container.read(preview.future);
    expect(repository.lastFindScenesSort, 'group_scene_number');
    expect(repository.lastFindScenesDescending, false);

    final notifier = container.read(entityMediaSortProvider(kind).notifier);
    notifier.setSort(sort: 'title');
    notifier.setSort();
    expect(container.read(entityMediaSortProvider(kind)), (
      sort: 'group_scene_number',
      descending: false,
      randomSeed: null,
    ));
  });

  for (final kind in EntityMediaFilterKind.values.where(
    (kind) => kind != EntityMediaFilterKind.group,
  )) {
    test('$kind preview and grid share the random order', () async {
      final repository = MockGraphQLSceneRepository();
      final container = await _containerWith(repository);
      if (kind == EntityMediaFilterKind.folder) {
        // Folders open in file order, so random has to be picked.
        container
            .read(entityMediaSortProvider(kind).notifier)
            .setSort(sort: 'random');
      }
      final preview = entityMediaPreviewProvider(kind, 'page-entity');
      final grid = entityMediaGridProvider(kind, 'page-entity');
      container.listen(preview, (_, _) {});
      container.listen(grid, (_, _) {});

      await container.read(preview.future);
      final previewCall = repository.findSceneCalls.first;
      await container.read(grid.future);
      final gridCall = repository.findSceneCalls.last;
      final seed = container.read(entityMediaRandomSeedProvider(kind));
      expect(previewCall.sort, 'random_$seed');
      expect(gridCall.sort, previewCall.sort);
      expect(gridCall.descending, previewCall.descending);
      expect(gridCall.sceneFilter, previewCall.sceneFilter);

      final callsBeforeReshuffle = repository.findSceneCalls.length;
      container.read(entityMediaRandomSeedProvider(kind).notifier).next();
      await container.read(preview.future);
      await container.read(grid.future);
      final nextSeed = container.read(entityMediaRandomSeedProvider(kind));
      expect(
        repository.findSceneCalls
            .skip(callsBeforeReshuffle)
            .map((call) => call.sort),
        ['random_$nextSeed', 'random_$nextSeed'],
      );
    });

    test('$kind preview follows saved and newly applied sorting', () async {
      final repository = MockGraphQLSceneRepository();
      final container = await _containerWith(repository, {
        'entity_media_${kind.name}_sort_field': 'title',
        'entity_media_${kind.name}_sort_descending': false,
      });
      final preview = entityMediaPreviewProvider(kind, 'page-entity');
      container.listen(preview, (_, _) {});
      await container.read(preview.future);
      expect(repository.lastFindScenesSort, 'title');
      expect(repository.lastFindScenesDescending, false);

      container
          .read(entityMediaSortProvider(kind).notifier)
          .setSort(sort: 'rating', descending: true);
      await container.read(preview.future);
      expect(repository.lastFindScenesSort, 'rating');
      expect(repository.lastFindScenesDescending, true);

      final otherKind = EntityMediaFilterKind.values.firstWhere(
        (other) => other != kind,
      );
      container
          .read(entityMediaSortProvider(otherKind).notifier)
          .setSort(sort: 'date');
      expect(container.read(entityMediaSortProvider(kind)).sort, 'rating');

      container.read(entityMediaSortProvider(kind).notifier).setSort();
      await container.read(preview.future);
      expect(
        repository.lastFindScenesSort,
        kind == EntityMediaFilterKind.folder ? 'path' : startsWith('random_'),
      );
    });

    test('$kind media grid reloads when query settings are applied', () async {
      final repository = MockGraphQLSceneRepository()..withData(_fullPage());
      final container = await _containerWith(repository);
      final provider = entityMediaGridProvider(kind, 'page-entity');
      container.listen(provider, (_, _) {});
      await container.read(provider.future);

      await container.read(provider.notifier).fetchNextPage();
      expect(repository.lastFindScenesPage, 2);

      container
          .read(entityMediaSortProvider(kind).notifier)
          .setSort(sort: 'title', descending: false);
      await container.read(provider.future);
      expect(repository.lastFindScenesPage, 1);
      expect(repository.lastFindScenesSort, 'title');
      expect(repository.lastFindScenesDescending, false);
      expect(container.read(provider.notifier).hasMore, true);

      final callsBeforeFilter = repository.findSceneCalls.length;
      container
          .read(entityMediaFilterStateProvider(kind).notifier)
          .update(const SceneFilter(rating100: IntCriterion(value: 80)));
      container
          .read(entityMediaOrganizedOnlyProvider(kind).notifier)
          .set(OrganizedFilter.organized);
      await container.read(provider.future);
      expect(repository.findSceneCalls.length, callsBeforeFilter + 1);
      expect(repository.lastFindScenesPage, 1);
      expect(repository.lastFindScenesSceneFilter?.rating100?.value, 80);
      expect(repository.findSceneCalls.last.organized, true);
      expect(repository.lastFindScenesSort, 'title');
      expect(repository.lastFindScenesDescending, false);
      final scopedFilter = sceneFilterForEntityMedia(
        filter: SceneFilter.empty(),
        kind: kind,
        entityId: 'page-entity',
      );
      expect(
        repository.lastFindScenesSceneFilter?.performers,
        scopedFilter.performers,
      );
      expect(
        repository.lastFindScenesSceneFilter?.studios,
        scopedFilter.studios,
      );
      expect(repository.lastFindScenesSceneFilter?.tags, scopedFilter.tags);
      expect(repository.lastFindScenesSceneFilter?.groups, scopedFilter.groups);
      expect(repository.lastFindScenesSceneFilter?.path, scopedFilter.path);

      container
          .read(entityMediaSearchQueryProvider(kind).notifier)
          .update('search');
      await container.read(provider.future);
      expect(repository.lastFindScenesFilter, 'search');
      expect(repository.lastFindScenesPage, 1);
    });
  }

  test('performer media grid overwrites saved performer filter with page performer', () async {
    final repository = MockGraphQLSceneRepository();
    final container = await _containerWith(repository);

    container
        .read(
          entityMediaFilterStateProvider(EntityMediaFilterKind.performer)
              .notifier,
        )
        .update(
          const SceneFilter(
            performers: MultiCriterion(value: ['preset-performer']),
            tags: HierarchicalMultiCriterion(value: ['preset-tag']),
          ),
        );

    await container.read(
      entityMediaGridProvider(
        EntityMediaFilterKind.performer,
        'page-performer',
      ).future,
    );

    expect(repository.lastFindScenesSceneFilter?.performers?.value, [
      'page-performer',
    ]);
    expect(repository.lastFindScenesSceneFilter?.tags?.value, ['preset-tag']);
  });

  test(
    'entity media grids do not inherit scene list sort and filters',
    () async {
      final repository = MockGraphQLSceneRepository();
      final container = await _containerWith(repository);

      container
          .read(sceneSortProvider.notifier)
          .setSort(sort: 'title', descending: false);
      container
          .read(sceneFilterStateProvider.notifier)
          .update(const SceneFilter(rating100: IntCriterion(value: 80)));

      await container.read(
        entityMediaGridProvider(
          EntityMediaFilterKind.performer,
          'page-performer',
        ).future,
      );

      expect(repository.lastFindScenesSort, startsWith('random_'));
      expect(repository.lastFindScenesDescending, true);
      expect(repository.lastFindScenesSceneFilter?.rating100, isNull);
      expect(repository.lastFindScenesSceneFilter?.performers?.value, [
        'page-performer',
      ]);
    },
  );

  test('entity media grid can overwrite group filters from a preset', () {
    final presetFilter = const SceneFilter(
      groups: HierarchicalMultiCriterion(value: ['preset-group']),
      studios: HierarchicalMultiCriterion(value: ['preset-studio']),
    );

    final scopedFilter = presetFilter.copyWith(
      groups: const HierarchicalMultiCriterion(value: ['page-group']),
    );

    expect(scopedFilter.groups?.value, ['page-group']);
    expect(scopedFilter.studios?.value, ['preset-studio']);
  });

  test('refresh reshuffles a random grid and its preview strip', () async {
    final repository = MockGraphQLSceneRepository();
    final container = await _containerWith(repository);
    const kind = EntityMediaFilterKind.performer;
    container
        .read(entityMediaSortProvider(kind).notifier)
        .setSort(sort: 'random', descending: false);
    final provider = entityMediaGridProvider(kind, 'performer-1');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    final before = repository.lastFindScenesSort;
    expect(before, startsWith('random_'));

    await container.read(provider.notifier).refresh();
    final after = repository.lastFindScenesSort;
    expect(after, startsWith('random_'));
    expect(after, isNot(before));

    await container.read(
      entityMediaPreviewProvider(kind, 'performer-1').future,
    );
    expect(repository.lastFindScenesSort, after);
  });
}
