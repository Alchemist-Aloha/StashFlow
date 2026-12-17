import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/entities/studio_filter.dart';
import '../providers/studio_list_provider.dart';
import '../widgets/studio_filter_panel.dart';
import '../../../../core/presentation/providers/navigation_customization_provider.dart';

import '../../../../core/presentation/providers/list_scroll_controller_provider.dart';
import '../../../../core/presentation/widgets/list_page_scaffold.dart';
import '../../../../core/presentation/widgets/list_sort_bottom_sheet.dart';
import '../../../../core/presentation/widgets/bottom_sheet_panel_chrome.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/data/repositories/graphql_saved_filter_repository.dart';
import '../../../../core/domain/entities/filter_options.dart';
import '../../../../core/presentation/widgets/saved_filter_dialog.dart';
import '../../domain/entities/studio.dart';
import '../../domain/entities/studio_saved_filter_config.dart';

enum _StudioSortOption {
  name,
  tagCount,
  random,
  rating,
  scenesDuration,
  scenesSize,
  latestScene,
  galleryCount,
  imageCount,
  sceneCount,
  childCount,
  oCounter,
  oCounterAll,
  performerCount,
  performerCountAll,
  markerCount,
  createdAt,
  updatedAt,
}

class StudiosPage extends ConsumerStatefulWidget {
  const StudiosPage({super.key});

  @override
  ConsumerState<StudiosPage> createState() => _StudiosPageState();
}

class _StudiosPageState extends ConsumerState<StudiosPage> {
  _StudioSortOption _sortOption = _StudioSortOption.name;
  bool _sortDescending = false;
  String? _lastRandomStudioId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final sortConfig = ref.read(studioSortProvider);
      setState(() {
        _sortOption = _sortOptionForKey(sortConfig.sort);
        _sortDescending = sortConfig.descending;
      });
      _applyServerSort(_sortOption);
    });
  }

  void _onSearchChanged(String query) {
    ref.read(studioSearchQueryProvider.notifier).update(query);
  }

  void _applyServerSort(_StudioSortOption option) {
    final sortKey = switch (option) {
      _StudioSortOption.name => 'name',
      _StudioSortOption.tagCount => 'tag_count',
      _StudioSortOption.random => 'random',
      _StudioSortOption.rating => 'rating',
      _StudioSortOption.scenesDuration => 'scenes_duration',
      _StudioSortOption.scenesSize => 'scenes_size',
      _StudioSortOption.latestScene => 'latest_scene',
      _StudioSortOption.galleryCount => 'galleries_count',
      _StudioSortOption.imageCount => 'images_count',
      _StudioSortOption.sceneCount => 'scenes_count',
      _StudioSortOption.childCount => 'child_count',
      _StudioSortOption.oCounter => 'o_counter',
      _StudioSortOption.oCounterAll => 'o_counter_all',
      _StudioSortOption.performerCount => 'performer_count',
      _StudioSortOption.performerCountAll => 'performer_count_all',
      _StudioSortOption.markerCount => 'scene_markers_count',
      _StudioSortOption.createdAt => 'created_at',
      _StudioSortOption.updatedAt => 'updated_at',
    };

    ref
        .read(studioListProvider.notifier)
        .setSort(sort: sortKey, descending: _sortDescending);
  }

  _StudioSortOption _sortOptionForKey(String? sort) {
    return switch (sort) {
      'name' => _StudioSortOption.name,
      'tag_count' => _StudioSortOption.tagCount,
      'random' => _StudioSortOption.random,
      'rating' => _StudioSortOption.rating,
      'scenes_duration' => _StudioSortOption.scenesDuration,
      'scenes_size' => _StudioSortOption.scenesSize,
      'latest_scene' => _StudioSortOption.latestScene,
      'galleries_count' || 'gallery_count' => _StudioSortOption.galleryCount,
      'images_count' || 'image_count' => _StudioSortOption.imageCount,
      'scenes_count' => _StudioSortOption.sceneCount,
      'child_count' => _StudioSortOption.childCount,
      'o_counter' => _StudioSortOption.oCounter,
      'o_counter_all' => _StudioSortOption.oCounterAll,
      'performer_count' => _StudioSortOption.performerCount,
      'performer_count_all' => _StudioSortOption.performerCountAll,
      'scene_markers_count' => _StudioSortOption.markerCount,
      'created_at' => _StudioSortOption.createdAt,
      'updated_at' => _StudioSortOption.updatedAt,
      _ => _StudioSortOption.name,
    };
  }

  String _sortLabel(_StudioSortOption option) {
    switch (option) {
      case _StudioSortOption.name:
        return context.l10n.sort_name;
      case _StudioSortOption.tagCount:
        return context.l10n.sort_tag_count;
      case _StudioSortOption.random:
        return context.l10n.sort_random;
      case _StudioSortOption.rating:
        return context.l10n.sort_rating;
      case _StudioSortOption.scenesDuration:
        return context.l10n.sort_scenes_duration;
      case _StudioSortOption.scenesSize:
        return context.l10n.sort_scenes_size;
      case _StudioSortOption.latestScene:
        return context.l10n.sort_latest_scene;
      case _StudioSortOption.galleryCount:
        return context.l10n.sort_galleries_count;
      case _StudioSortOption.imageCount:
        return context.l10n.sort_images_count;
      case _StudioSortOption.sceneCount:
        return context.l10n.sort_scene_count;
      case _StudioSortOption.childCount:
        return context.l10n.sort_child_count;
      case _StudioSortOption.oCounter:
        return context.l10n.sort_o_count;
      case _StudioSortOption.oCounterAll:
        return context.l10n.sort_o_count_all;
      case _StudioSortOption.performerCount:
        return context.l10n.sort_performers_count;
      case _StudioSortOption.performerCountAll:
        return context.l10n.sort_performers_count_all;
      case _StudioSortOption.markerCount:
        return context.l10n.sort_scene_marker_count;
      case _StudioSortOption.createdAt:
        return context.l10n.sort_created_at;
      case _StudioSortOption.updatedAt:
        return context.l10n.sort_updated_at;
    }
  }

  void _showSortPanel() {
    unawaited(
      showFrostedPanelBottomSheet<void>(
        context: context,
        builder: (context) => ListSortBottomSheet<_StudioSortOption>(
          title: context.l10n.studios_sort_title,
          options: _StudioSortOption.values,
          commonOptions: const [
            _StudioSortOption.name,
            _StudioSortOption.rating,
            _StudioSortOption.sceneCount,
            _StudioSortOption.latestScene,
            _StudioSortOption.random,
            _StudioSortOption.updatedAt,
          ],
          initialOption: _sortOption,
          initialDescending: _sortDescending,
          resetOption: _StudioSortOption.name,
          resetDescending: false,
          optionLabel: _sortLabel,
          onApply: (option, descending) {
            setState(() {
              _sortOption = option;
              _sortDescending = descending;
            });
            _applyServerSort(option);
          },
          onSaveDefault: () =>
              ref.read(studioSortProvider.notifier).saveAsDefault(),
          saveDefaultSuccessMessage: context.l10n.studios_sort_saved,
        ),
      ),
    );
  }

  void _showFilterPanel() {
    unawaited(
      showFrostedPanelBottomSheet<void>(
        context: context,
        builder: (context) => const StudioFilterPanel(),
      ),
    );
  }

  int _activeFilterCount(StudioFilter filter) {
    return activeFilterCount(filter.toJson());
  }

  void _showSavedFilterDialog() {
    final sortConfig = ref.read(studioSortProvider);
    final filter = ref.read(studioFilterStateProvider);

    unawaited(
      showFrostedPanelBottomSheet<void>(
        context: context,
        builder: (context) => SavedFilterDialog<StudioSavedFilterConfig>(
          searchQuery: ref.read(studioSearchQueryProvider),
          sort: sortConfig.sort,
          descending: sortConfig.descending,
          activeFilterCount: _activeFilterCount(filter),
          defaultSortLabel: 'name',
          saveSuccessMessage: context.l10n.saved_item('Studio filter'),
          loadPresets: () => ref
              .read(savedFilterRepositoryProvider)
              .findAll(
                mode: 'STUDIOS',
                fromRaw: (raw) => StudioSavedFilterConfig.fromServerPayload(
                  id: raw['id'] as String,
                  name: raw['name'] as String,
                  findFilter: raw['find_filter'],
                  objectFilter: raw['object_filter'],
                ),
              ),
          savePreset: ({required String name, String? existingId}) {
            return ref
                .read(savedFilterRepositoryProvider)
                .save(
                  input: StudioSavedFilterConfig(
                    id: existingId,
                    name: name,
                    searchQuery: ref.read(studioSearchQueryProvider),
                    sort: sortConfig.sort,
                    descending: sortConfig.descending,
                    filter: ref.read(studioFilterStateProvider),
                  ).toSaveInput(),
                  fromRaw: (raw) => StudioSavedFilterConfig.fromServerPayload(
                    id: raw['id'] as String,
                    name: raw['name'] as String,
                    findFilter: raw['find_filter'],
                    objectFilter: raw['object_filter'],
                  ),
                );
          },
          deletePreset: (id) =>
              ref.read(savedFilterRepositoryProvider).delete(id: id),
          onLoad: _applySavedFilterConfig,
        ),
      ),
    );
  }

  void _applySavedFilterConfig(StudioSavedFilterConfig config) {
    setState(() {
      _sortOption = _sortOptionForKey(config.sort);
      _sortDescending = config.descending;
    });

    ref.read(studioSearchQueryProvider.notifier).update(config.searchQuery);
    ref.read(studioFilterStateProvider.notifier).update(config.filter);
    ref
        .read(studioSortProvider.notifier)
        .setSort(sort: config.sort ?? 'name', descending: config.descending);
    ref.invalidate(studioListProvider);
  }

  Future<void> _openRandomStudio() async {
    final randomStudio = await ref
        .read(studioListProvider.notifier)
        .getRandomStudio(excludeStudioId: _lastRandomStudioId);
    if (!mounted) return;

    if (randomStudio == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.studios_no_random)));
      return;
    }

    _lastRandomStudioId = randomStudio.id;
    unawaited(context.push('/studios/studio/${randomStudio.id}'));
  }

  @override
  Widget build(BuildContext context) {
    final studiosAsync = ref.watch(studioListProvider);
    final filterState = ref.watch(studioFilterStateProvider);
    final randomNavigationEnabled = ref.watch(randomNavigationEnabledProvider);

    final scrollController = ref.watch(
      listScrollControllerProvider(ListScrollTarget.studio),
    );
    final hasSortOverride =
        _sortOption != _StudioSortOption.name || _sortDescending;

    return ListPageScaffold<Studio>(
      onSortPressed: _showSortPanel,
      onFilterPressed: _showFilterPanel,
      title: context.l10n.studios_title,
      searchHint: context.l10n.common_search_placeholder,
      onSearchChanged: _onSearchChanged,
      searchQuery: ref.watch(studioSearchQueryProvider),
      provider: studiosAsync,
      scrollController: scrollController,
      onRefresh: () => ref.read(studioListProvider.notifier).refresh(),
      onFetchNextPage: () =>
          ref.read(studioListProvider.notifier).fetchNextPage(),
      actions: [
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.sort),
              tooltip: context.l10n.common_sort,
              onPressed: _showSortPanel,
            ),
            if (hasSortOverride)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: context.colors.secondary,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
                ),
              ),
          ],
        ),
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              tooltip: context.l10n.common_filter,
              onPressed: _showFilterPanel,
            ),
            if (filterState != StudioFilter.empty())
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: context.colors.secondary,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
                ),
              ),
          ],
        ),
        IconButton(
          tooltip: context.l10n.common_saved_filters,
          icon: const Icon(Icons.bookmarks_outlined),
          onPressed: _showSavedFilterDialog,
        ),
      ],
      padding: EdgeInsets.symmetric(vertical: context.dimensions.spacingSmall),
      itemBuilder: (context, studio, memCacheWidth, memCacheHeight) => Card(
        margin: EdgeInsets.symmetric(
          horizontal: context.dimensions.spacingMedium,
          vertical: 4,
        ),
        color: Theme.of(context).colorScheme.primaryContainer
            .withValues(alpha: 0.3),
        child: ListTile(
          onTap: () => context.push('/studios/studio/${studio.id}'),
          title: Text(
            studio.name,
            style: context.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          trailing: Text(
            context.l10n.nScenes(studio.sceneCount),
            style: context.textTheme.bodySmall,
          ),
        ),
      ),
      loadingItemBuilder: (context, isGrid, index) => Skeletonizer(
        enabled: true,
        effect: const ShimmerEffect(duration: Duration(seconds: 2)),
        child: Card(
          margin: EdgeInsets.symmetric(
            horizontal: context.dimensions.spacingMedium,
            vertical: 4,
          ),
          color: Theme.of(context).colorScheme.primaryContainer
              .withValues(alpha: 0.3),
          child: ListTile(
            title: Text(
              context.l10n.loading,
              style: context.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: Text('0', style: context.textTheme.bodySmall),
          ),
        ),
      ),
      floatingActionButton: randomNavigationEnabled
          ? studiosAsync.maybeWhen(
              data: (studios) => FloatingActionButton.small(
                onPressed: _openRandomStudio,
                tooltip: context.l10n.random_studio,
                child: const Icon(Icons.casino_outlined),
              ),
              orElse: () => null,
            )
          : null,
    );
  }
}
