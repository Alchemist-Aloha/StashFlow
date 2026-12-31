import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/domain/entities/criterion.dart';
import '../../../../core/domain/entities/filter_options.dart';
import '../../../../core/presentation/providers/list_pagination.dart';
import '../../../../core/presentation/providers/list_random_seed_provider.dart';
import '../../../../core/presentation/providers/saved_list_defaults.dart';
import '../../../playback/presentation/providers/playback_queue_provider.dart';
import '../../domain/entities/scene.dart';
import '../../domain/entities/scene_filter.dart';
import 'scene_list_provider.dart';

part 'entity_media_filter_scope.g.dart';

/// What a scoped scene list belongs to. A [folder]'s entity ID is its server path.
enum EntityMediaFilterKind { performer, studio, tag, group, folder }

SceneFilter sceneFilterForEntityMedia({
  required SceneFilter filter,
  required EntityMediaFilterKind kind,
  required String entityId,
}) {
  return switch (kind) {
    EntityMediaFilterKind.performer => filter.copyWith(
      performers: MultiCriterion(value: [entityId]),
    ),
    EntityMediaFilterKind.studio => filter.copyWith(
      studios: HierarchicalMultiCriterion(value: [entityId]),
    ),
    EntityMediaFilterKind.tag => filter.copyWith(
      tags: HierarchicalMultiCriterion(value: [entityId]),
    ),
    EntityMediaFilterKind.group => filter.copyWith(
      groups: HierarchicalMultiCriterion(value: [entityId]),
    ),
    EntityMediaFilterKind.folder => filter.copyWith(
      // A regex because the server's other path matches include subfolders.
      path: StringCriterion(
        value: '^${RegExp.escape(entityId)}[\\\\/][^\\\\/]+\$',
        modifier: CriterionModifier.matchesRegex,
      ),
    ),
  };
}

/// The playback queue filled by [kind]'s media grid for [entityId].
String entityMediaQueueId(EntityMediaFilterKind kind, String entityId) =>
    switch (kind) {
      EntityMediaFilterKind.performer => PlaybackQueueIds.performerMedia(
        entityId,
      ),
      EntityMediaFilterKind.studio => PlaybackQueueIds.studioMedia(entityId),
      EntityMediaFilterKind.tag => PlaybackQueueIds.tagMedia(entityId),
      EntityMediaFilterKind.group => PlaybackQueueIds.groupMedia(entityId),
      EntityMediaFilterKind.folder => PlaybackQueueIds.folderMedia(entityId),
    };

/// Names the saved defaults of [kind]'s grids.
String _listName(EntityMediaFilterKind kind) => 'entity_media_${kind.name}';

@Riverpod(keepAlive: true)
class EntityMediaSort extends _$EntityMediaSort with SavedListSort {
  @override
  String get listName => _listName(kind);

  @override
  ListSort build(EntityMediaFilterKind kind) => readSavedSort(
    sort: defaultSortFor(kind),
    descending: defaultDescendingFor(kind),
  );

  /// Applies [sort]; `null` restores the kind's default sort and direction.
  @override
  void setSort({String? sort, bool descending = true}) => super.setSort(
    sort: sort ?? defaultSortFor(kind),
    descending: sort == null ? defaultDescendingFor(kind) : descending,
  );

  /// Sort used when none is saved. Groups are ordered collections, so they
  /// open in their own scene order, and folders in file order.
  static String defaultSortFor(EntityMediaFilterKind kind) => switch (kind) {
    EntityMediaFilterKind.group => 'group_scene_number',
    EntityMediaFilterKind.folder => 'path',
    _ => 'random',
  };

  /// Direction paired with [defaultSortFor].
  static bool defaultDescendingFor(EntityMediaFilterKind kind) =>
      kind != EntityMediaFilterKind.group &&
      kind != EntityMediaFilterKind.folder;
}

@Riverpod(keepAlive: true)
class EntityMediaSearchQuery extends _$EntityMediaSearchQuery {
  @override
  String build(EntityMediaFilterKind kind) => '';

  void update(String query) => state = query;
}

@Riverpod(keepAlive: true)
class EntityMediaFilterState extends _$EntityMediaFilterState {
  @override
  SceneFilter build(EntityMediaFilterKind kind) {
    final prefs = ref.watch(sharedPreferencesProvider);
    return readSavedFilter(prefs, _storageKey(kind), SceneFilter.fromJson) ??
        SceneFilter.empty();
  }

  void update(SceneFilter filter) => state = filter;
  void clear() => state = SceneFilter.empty();

  Future<void> saveAsDefault() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_storageKey(kind), jsonEncode(state.toJson()));
  }

  static String _storageKey(EntityMediaFilterKind kind) =>
      '${_listName(kind)}_filter_state';
}

@Riverpod(keepAlive: true)
class EntityMediaOrganizedOnly extends _$EntityMediaOrganizedOnly {
  @override
  OrganizedFilter build(EntityMediaFilterKind kind) {
    final prefs = ref.watch(sharedPreferencesProvider);
    return readSavedOrganized(prefs, _listName(kind));
  }

  void set(OrganizedFilter value) => state = value;

  Future<void> saveAsDefault() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_storageKey(kind), state.name);
  }

  static String _storageKey(EntityMediaFilterKind kind) =>
      '${_listName(kind)}_organized_only_v2';
}

/// Random seed shared by the details-page strip and its View all grid.
NotifierProvider<ListRandomSeedNotifier, int> entityMediaRandomSeedProvider(
  EntityMediaFilterKind kind,
) => listRandomSeedProvider(_listName(kind));

@riverpod
FutureOr<List<Scene>> entityMediaPreview(
  Ref ref,
  EntityMediaFilterKind kind,
  String entityId,
) async {
  ref.keepAlive();
  final sortConfig = ref.watch(entityMediaSortProvider(kind));
  final sort = sortConfig.sort == 'random'
      ? 'random_${ref.watch(entityMediaRandomSeedProvider(kind))}'
      : sortConfig.sort;
  final repository = ref.read(sceneRepositoryProvider);

  return repository.findScenes(
    page: 1,
    perPage: 24,
    sort: sort,
    descending: sortConfig.descending,
    sceneFilter: sceneFilterForEntityMedia(
      filter: SceneFilter.empty(),
      kind: kind,
      entityId: entityId,
    ),
  );
}

@riverpod
class EntityMediaGrid extends _$EntityMediaGrid with ListPagination<Scene> {
  static const int _perPage = 30;
  EntityMediaFilterKind? _kind;
  String? _entityId;

  @override
  FutureOr<List<Scene>> build(EntityMediaFilterKind kind, String entityId) {
    ref.keepAlive();
    ref.watch(entityMediaSearchQueryProvider(kind));
    final sortConfig = ref.watch(entityMediaSortProvider(kind));
    ref.watch(entityMediaFilterStateProvider(kind));
    ref.watch(entityMediaOrganizedOnlyProvider(kind));
    if (sortConfig.sort == 'random') {
      ref.watch(entityMediaRandomSeedProvider(kind));
    }
    final generation = resetPagination();
    _kind = kind;
    _entityId = entityId;
    return _fetchFirstPage(kind, entityId, generation);
  }

  Future<List<Scene>> _fetchFirstPage(
    EntityMediaFilterKind kind,
    String entityId,
    int generation,
  ) async {
    final firstPage = await _fetchPage(kind: kind, entityId: entityId, page: 1);
    // A short page is the last one; this also stops layout-driven paging.
    updatePagination(firstPage, _perPage, generation);
    return firstPage;
  }

  Future<List<Scene>> _fetchPage({
    required EntityMediaFilterKind kind,
    required String entityId,
    required int page,
  }) async {
    final query = ref.read(entityMediaSearchQueryProvider(kind));
    final sortConfig = ref.read(entityMediaSortProvider(kind));
    final baseFilter = ref.read(entityMediaFilterStateProvider(kind));
    final filter = sceneFilterForEntityMedia(
      filter: baseFilter,
      kind: kind,
      entityId: entityId,
    );
    final organizedFilter = ref.read(entityMediaOrganizedOnlyProvider(kind));
    final repository = ref.read(sceneRepositoryProvider);
    var effectiveSort = sortConfig.sort;
    if (effectiveSort == 'random') {
      effectiveSort = 'random_${ref.read(entityMediaRandomSeedProvider(kind))}';
    }

    return repository.findScenes(
      page: page,
      perPage: _perPage,
      filter: query.isEmpty ? null : query,
      sort: effectiveSort,
      descending: sortConfig.descending,
      organized: organizedFilter.toBool() ?? filter.organized,
      sceneFilter: filter,
    );
  }

  /// Pull-to-refresh: reloads from the first page with a new random seed, so
  /// random order reshuffles like the main lists. The seed is shared with the
  /// details-page preview strip, which reshuffles with it.
  Future<void> refresh() async {
    final kind = _kind;
    if (kind != null) {
      ref.read(entityMediaRandomSeedProvider(kind).notifier).next();
    }
    ref.invalidateSelf();
    await future;
  }

  Future<void> fetchNextPage() async {
    final kind = _kind;
    final entityId = _entityId;
    if (kind == null || entityId == null) return;

    await loadNextPage(
      perPage: _perPage,
      fetch: (page) => _fetchPage(kind: kind, entityId: entityId, page: page),
      onLoaded: (_) {
        // The queue exists once a scene was opened from this grid.
        final queueId = entityMediaQueueId(kind, entityId);
        if (!ref.read(playbackQueueProvider).queues.containsKey(queueId)) {
          return;
        }
        ref
            .read(playbackQueueProvider.notifier)
            .setSequence(
              state.requireValue,
              -1,
              queueId: queueId,
              activate: false,
            );
      },
    );
  }
}
