import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/data/repositories/graphql_saved_filter_repository.dart';
import '../../../../core/domain/entities/filter_options.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/providers/list_scroll_controller_provider.dart';
import '../../../../core/presentation/widgets/list_page_scaffold.dart';
import '../../../../core/presentation/widgets/list_sort_bottom_sheet.dart';
import '../../../../core/presentation/widgets/bottom_sheet_panel_chrome.dart';
import '../../../../core/presentation/widgets/saved_filter_dialog.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../domain/entities/group_saved_filter_config.dart';
import '../widgets/group_cover.dart';
import '../widgets/group_filter_panel.dart';
import '../providers/group_list_provider.dart';
import '../../domain/entities/group.dart';

enum _GroupSortOption {
  name,
  random,
  sceneCount,
  rating,
  oCounter,
  createdAt,
  updatedAt,
  date,
  duration,
  tagCount,
  subGroupDescription,
  subGroupOrder,
}

class GroupsPage extends ConsumerStatefulWidget {
  const GroupsPage({super.key});

  @override
  ConsumerState<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends ConsumerState<GroupsPage> {
  _GroupSortOption _sortOption = _GroupSortOption.name;
  bool _sortDescending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final sortConfig = ref.read(groupSortProvider);
      setState(() {
        _sortOption = _sortOptionForKey(sortConfig.sort);
        _sortDescending = sortConfig.descending;
      });
      _applyServerSort(_sortOption);
    });
  }

  void _onSearchChanged(String query) {
    ref.read(groupSearchQueryProvider.notifier).update(query);
  }

  void _applyServerSort(_GroupSortOption option) {
    final sortKey = switch (option) {
      _GroupSortOption.name => 'name',
      _GroupSortOption.random => 'random',
      _GroupSortOption.sceneCount => 'scenes_count',
      _GroupSortOption.rating => 'rating',
      _GroupSortOption.oCounter => 'o_counter',
      _GroupSortOption.createdAt => 'created_at',
      _GroupSortOption.updatedAt => 'updated_at',
      _GroupSortOption.date => 'date',
      _GroupSortOption.duration => 'duration',
      _GroupSortOption.tagCount => 'tag_count',
      _GroupSortOption.subGroupDescription => 'sub_group_description',
      _GroupSortOption.subGroupOrder => 'sub_group_order',
    };

    ref
        .read(groupListProvider.notifier)
        .setSort(sort: sortKey, descending: _sortDescending);
  }

  _GroupSortOption _sortOptionForKey(String? sort) {
    return switch (sort) {
      'name' => _GroupSortOption.name,
      'random' => _GroupSortOption.random,
      'scenes_count' || 'scene_count' => _GroupSortOption.sceneCount,
      'rating100' || 'rating' => _GroupSortOption.rating,
      'o_counter' => _GroupSortOption.oCounter,
      'created_at' => _GroupSortOption.createdAt,
      'updated_at' => _GroupSortOption.updatedAt,
      'date' => _GroupSortOption.date,
      'duration' => _GroupSortOption.duration,
      'tag_count' => _GroupSortOption.tagCount,
      'sub_group_description' => _GroupSortOption.subGroupDescription,
      'sub_group_order' => _GroupSortOption.subGroupOrder,
      _ => _GroupSortOption.name,
    };
  }

  String _sortLabel(_GroupSortOption option) {
    switch (option) {
      case _GroupSortOption.name:
        return context.l10n.sort_name;
      case _GroupSortOption.random:
        return context.l10n.sort_random;
      case _GroupSortOption.sceneCount:
        return context.l10n.sort_scene_count;
      case _GroupSortOption.rating:
        return context.l10n.sort_rating;
      case _GroupSortOption.oCounter:
        return context.l10n.sort_o_counter;
      case _GroupSortOption.createdAt:
        return context.l10n.sort_created_at;
      case _GroupSortOption.updatedAt:
        return context.l10n.sort_updated_at;
      case _GroupSortOption.date:
        return context.l10n.common_date;
      case _GroupSortOption.duration:
        return context.l10n.scenes_sort_duration;
      case _GroupSortOption.tagCount:
        return context.l10n.sort_tag_count;
      case _GroupSortOption.subGroupDescription:
        return context.l10n.sort_sub_group_description;
      case _GroupSortOption.subGroupOrder:
        return context.l10n.sort_sub_group_order;
    }
  }

  void _showSortPanel() {
    unawaited(
      showFrostedPanelBottomSheet<void>(
        context: context,
        builder: (context) => ListSortBottomSheet<_GroupSortOption>(
          title: context.l10n.common_sort,
          options: _GroupSortOption.values,
          commonOptions: const [
            _GroupSortOption.name,
            _GroupSortOption.date,
            _GroupSortOption.rating,
            _GroupSortOption.duration,
            _GroupSortOption.sceneCount,
            _GroupSortOption.random,
            _GroupSortOption.updatedAt,
          ],
          initialOption: _sortOption,
          initialDescending: _sortDescending,
          resetOption: _GroupSortOption.name,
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
              ref.read(groupSortProvider.notifier).saveAsDefault(),
        ),
      ),
    );
  }

  void _showFilterPanel() {
    unawaited(
      showFrostedPanelBottomSheet<void>(
        context: context,
        builder: (context) => const GroupFilterPanel(),
      ),
    );
  }

  void _showSavedFilterDialog() {
    final sortConfig = ref.read(groupSortProvider);
    final currentFilter = ref.read(groupListFilterProvider);

    unawaited(
      showFrostedPanelBottomSheet<void>(
        context: context,
        builder: (context) => SavedFilterDialog<GroupSavedFilterConfig>(
          searchQuery: ref.read(groupSearchQueryProvider),
          sort: sortConfig.sort,
          descending: sortConfig.descending,
          activeFilterCount: _activeFilterCount(),
          defaultSortLabel: 'name',
          saveSuccessMessage: context.l10n.saved_item('Group filter'),
          loadPresets: () => ref
              .read(savedFilterRepositoryProvider)
              .findAll(
                mode: 'GROUPS',
                fromRaw: (raw) => GroupSavedFilterConfig.fromServerPayload(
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
                  input: GroupSavedFilterConfig(
                    id: existingId,
                    name: name,
                    searchQuery: ref.read(groupSearchQueryProvider),
                    sort: sortConfig.sort,
                    descending: sortConfig.descending,
                    filter: currentFilter,
                  ).toSaveInput(),
                  fromRaw: (raw) => GroupSavedFilterConfig.fromServerPayload(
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

  void _applySavedFilterConfig(GroupSavedFilterConfig config) {
    setState(() {
      _sortOption = _sortOptionForKey(config.sort);
      _sortDescending = config.descending;
    });

    ref.read(groupSearchQueryProvider.notifier).update(config.searchQuery);
    ref.read(groupListProvider.notifier).setFilter(config.filter);
    ref
        .read(groupSortProvider.notifier)
        .setSort(sort: config.sort ?? 'name', descending: config.descending);
    ref.invalidate(groupListProvider);
  }

  int _activeFilterCount() {
    return activeFilterCount(ref.read(groupListFilterProvider).toJson());
  }

  @override
  Widget build(BuildContext context) {
    final dims = context.dimensions;
    final cardMargin = EdgeInsets.symmetric(
      horizontal: dims.spacingMedium,
      vertical: dims.spacingSmall / 2,
    );
    final groupsAsync = ref.watch(groupListProvider);
    final activeFilterCount = _activeFilterCount();
    final scrollController = ref.watch(
      listScrollControllerProvider(ListScrollTarget.group),
    );
    final hasSortOverride =
        _sortOption != _GroupSortOption.name || _sortDescending;

    return ListPageScaffold<Group>(
      onSortPressed: _showSortPanel,
      onFilterPressed: _showFilterPanel,
      title: context.l10n.groups_title,
      searchHint: context.l10n.common_search_placeholder,
      onSearchChanged: _onSearchChanged,
      searchQuery: ref.watch(groupSearchQueryProvider),
      provider: groupsAsync,
      scrollController: scrollController,
      onRefresh: () => ref.read(groupListProvider.notifier).refresh(),
      onFetchNextPage: () =>
          ref.read(groupListProvider.notifier).fetchNextPage(),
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
            if (activeFilterCount > 0)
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
      padding: EdgeInsets.symmetric(vertical: dims.spacingSmall),
      itemBuilder: (context, group, memCacheWidth, memCacheHeight) => Card(
        margin: cardMargin,
        color: Theme.of(context).colorScheme.primaryContainer
            .withValues(alpha: 0.3),
        child: ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            child: GroupCover(
              imagePath: group.frontImagePath,
              width: 40 * context.dimensions.fontSizeFactor,
              height: 60 * context.dimensions.fontSizeFactor,
              memCacheWidth:
                  (40 *
                          context.dimensions.fontSizeFactor *
                          MediaQuery.devicePixelRatioOf(context))
                      .ceil(),
            ),
          ),
          onTap: () => context.push('/groups/group/${group.id}'),
          title: Text(
            group.name.isEmpty ? context.l10n.groups_unnamed : group.name,
            style: context.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(context.l10n.common_id(group.id.toString())),
          trailing: group.sceneCount != null
              ? Text(
                  context.l10n.nScenes(group.sceneCount!),
                  style: context.textTheme.bodySmall,
                )
              : null,
        ),
      ),
      loadingItemBuilder: (context, isGrid, index) => Skeletonizer(
        enabled: true,
        effect: const ShimmerEffect(duration: Duration(seconds: 2)),
        child: Card(
          margin: cardMargin,
          color: Theme.of(context).colorScheme.primaryContainer
              .withValues(alpha: 0.3),
          child: ListTile(
            leading: const Icon(Icons.group_work),
            title: Text(
              context.l10n.loading,
              style: context.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
