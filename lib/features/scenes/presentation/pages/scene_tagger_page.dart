import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';

import '../../../../core/data/repositories/graphql_saved_filter_repository.dart';
import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/domain/entities/filter_options.dart';
import '../../../performers/presentation/providers/performer_list_provider.dart';
import '../../../../core/data/server_profiles/server_profiles_provider.dart';
import '../providers/stashbox_provider.dart';
import '../../domain/entities/scene.dart';
import '../../domain/entities/scene_filter.dart';
import '../../domain/entities/scene_saved_filter_config.dart';
import '../providers/scene_list_provider.dart';
import '../scene_sort.dart';
import '../widgets/scene_filter_panel.dart';
import '../widgets/scene_tool_layout.dart';
import '../providers/scene_tagger_controller.dart';
import '../widgets/tagger/tagger_scene_card.dart';

class SceneTaggerPage extends ConsumerStatefulWidget {
  const SceneTaggerPage({super.key});

  @override
  ConsumerState<SceneTaggerPage> createState() => _SceneTaggerPageState();
}

class _SceneTaggerPageState extends ConsumerState<SceneTaggerPage> {
  static const _sortOptions = [
    SceneSortField.date,
    SceneSortField.title,
    SceneSortField.createdAt,
    SceneSortField.updatedAt,
    SceneSortField.duration,
    SceneSortField.random,
  ];

  final _searchController = TextEditingController();
  final _nextSceneFocus = FocusNode(debugLabel: 'Next tagger scene');
  String? _focusSceneId;
  late final _presetsFuture = ref
      .read(savedFilterRepositoryProvider)
      .findAll(mode: 'SCENES', fromRaw: SceneSavedFilterConfig.fromRaw);
  late final SceneTaggerController _tagger = SceneTaggerController(
    sceneRepository: ref.read(sceneRepositoryProvider),
    scrapeRepository: ref.read(sceneScrapeRepositoryProvider),
    performers: ref.read(performerRepositoryProvider),
    prefs: ref.read(sharedPreferencesProvider),
    profileId: ref.read(activeProfileProvider)?.id,
    readQuery: () => _searchController.text,
    onPerformersCreated: () => ref.invalidate(performerListProvider),
  )..addListener(_onTaggerChanged);

  void _onTaggerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _tagger; // Restores settings and starts the first load.
  }

  @override
  void dispose() {
    _tagger.dispose();
    _searchController.dispose();
    _nextSceneFocus.dispose();
    super.dispose();
  }

  void _reload({bool resetPage = true}) {
    _focusSceneId = null;
    _tagger.reload(resetPage: resetPage);
  }

  void _removeSceneFromResults(String sceneId, BuildContext? cardContext) {
    final visible = _tagger.visibleScenes;
    final index = visible.indexWhere((scene) => scene.id == sceneId);
    final hasNext = index >= 0 && index + 1 < visible.length;
    // Anchor the vacated slot before the lazy list lays out shorter cards.
    if (hasNext && cardContext != null) {
      unawaited(Scrollable.ensureVisible(cardContext));
    }
    final next = _tagger.removeScene(sceneId);
    _focusSceneId = next;
    if (next != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _focusSceneId != next) return;
        final target = _nextSceneFocus.context;
        if (target == null || !target.mounted) return;
        _nextSceneFocus.requestFocus();
        unawaited(Scrollable.ensureVisible(target));
      });
    }
  }

  Future<void> _applySelectedScrapedScene(
    Scene scene,
    BuildContext cardContext,
  ) async {
    final outcome = await _tagger.applySelected(scene);
    if (!mounted) return;
    switch (outcome) {
      case TaggerApplySaved():
        _removeSceneFromResults(
          scene.id,
          cardContext.mounted ? cardContext : null,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.saved_item(scene.title))),
        );
      case TaggerApplyFailed(:final error, :final pendingPerformer):
        final message = context.requestErrorMessage(error);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.failed_to_save(
                pendingPerformer == null
                    ? message
                    : '$pendingPerformer: $message',
              ),
            ),
          ),
        );
      case TaggerApplySkipped():
        break;
    }
  }

  void _applyPreset(SceneSavedFilterConfig preset) {
    _searchController.text = preset.searchQuery;
    _focusSceneId = null;
    _tagger.applyPreset(preset);
  }

  Future<void> _openFilterPanel() async {
    Future<void> apply(SceneFilter filter, OrganizedFilter organized) {
      _focusSceneId = null;
      return _tagger.applyFilter(filter, organized);
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SceneFilterPanel(
        initialFilter: _tagger.filter,
        initialOrganized: _tagger.organized,
        onApply: apply,
        onSaveDefault: apply,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stashBoxesAsync = ref.watch(stashBoxEndpointsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.scene_tagger),
        actions: [
          IconButton(
            tooltip: context.l10n.common_refresh,
            onPressed: _tagger.scraping
                ? null
                : () => _reload(resetPage: false),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SceneToolLayout(
        controlsBuilder: (isWide) =>
            _buildControls(stashBoxesAsync, showHeading: isWide),
        results: _buildResultsScaffold(context),
        configExpanded: _tagger.configExpanded,
        onToggleConfig: _tagger.toggleConfigExpanded,
        compactConfigHeightFactor: 0.48,
      ),
    );
  }

  Widget _buildResultsScaffold(BuildContext context) {
    final showPagination =
        _tagger.mode == TaggerMode.currentPage &&
        !_tagger.loadingScenes &&
        _tagger.loadError == null;
    return CustomScrollView(
      key: ValueKey('scene_tagger_results_${_tagger.mode.name}'),
      slivers: [
        if (showPagination)
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 8),
            sliver: SliverToBoxAdapter(
              child: KeyedSubtree(
                key: const ValueKey('scene_tagger_pagination_top'),
                child: _buildPaginationBar(),
              ),
            ),
          ),
        _buildResultSliver(context),
        if (showPagination)
          SliverPadding(
            padding: const EdgeInsets.only(top: 4, bottom: 24),
            sliver: SliverToBoxAdapter(
              child: KeyedSubtree(
                key: const ValueKey('scene_tagger_pagination_bottom'),
                child: _buildPaginationBar(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPaginationBar() {
    return SceneToolPaginationBar(
      page: _tagger.page,
      totalPages: _tagger.totalPages,
      onPrevious: _tagger.page > 1
          ? () => _tagger.goToPage(_tagger.page - 1)
          : null,
      onNext: _tagger.page < _tagger.totalPages
          ? () => _tagger.goToPage(_tagger.page + 1)
          : null,
    );
  }

  Widget _buildResultSliver(BuildContext context) {
    if (_tagger.loadError case final error?) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _ErrorBanner(
          message: context.requestErrorMessage(error.error),
          onRetry: error.retry,
        ),
      );
    }
    if (_tagger.loadingScenes) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final random = _tagger.mode == TaggerMode.randomUnorganized;
    final scenes = _tagger.visibleScenes;
    if (scenes.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: SceneToolEmptyResults(
          icon: Icons.manage_search_rounded,
          message: !random
              ? context.l10n.no_scenes_match_configuration
              : _tagger.hideUnmatched
              ? context.l10n.no_matched_scenes_yet
              : context.l10n.scenes_no_results_found,
        ),
      );
    }

    return SliverList.builder(
      itemCount: scenes.length,
      itemBuilder: (context, index) {
        final scene = scenes[index];
        final result = _tagger.resultFor(scene.id);
        final selectedMatchIndex = _tagger.selectedMatchIndex(
          scene.id,
          result?.matches,
        );
        return TaggerSceneCard(
          key: ValueKey('tagger_scene_${scene.id}'),
          scene: scene,
          result: result,
          selectedMatchIndex: selectedMatchIndex,
          expanded: _tagger.isExpanded(scene.id),
          saving: _tagger.isSaving(scene.id),
          isPreviewActive: _tagger.activePreviewSceneId == scene.id,
          onOpen: () => context.go('/scene/${scene.id}'),
          openFocus: _focusSceneId == scene.id ? _nextSceneFocus : null,
          onApply: (card) => _applySelectedScrapedScene(scene, card),
          onSkip: (card) => _removeSceneFromResults(scene.id, card),
          onCreatePerformersChanged: (create) =>
              _tagger.setCreatePerformers(scene.id, create),
          onSelectMatch: (selectedIndex) =>
              _tagger.selectMatch(scene.id, selectedIndex),
          onToggleExpanded: () => _tagger.toggleExpanded(scene.id),
          onPreviewActivate: () => _tagger.setActivePreview(scene.id),
        );
      },
    );
  }

  Widget _buildControls(
    AsyncValue<List<StashBoxEndpoint>> stashBoxesAsync, {
    required bool showHeading,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dims = context.dimensions;
    final random = _tagger.mode == TaggerMode.randomUnorganized;
    final canEditPageOptions = !random && !_tagger.scraping;
    final gap = SizedBox(height: dims.spacingSmall * 1.5);
    final menuTheme = theme.inputDecorationTheme.copyWith(
      contentPadding: EdgeInsets.all(dims.spacingSmall),
    );
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppTheme.radiusExtraLarge),
      child: Padding(
        padding: EdgeInsets.symmetric(
          // The compact scroll view already supplies a horizontal gutter.
          horizontal: showHeading ? dims.spacingMedium : dims.spacingSmall,
          vertical: dims.spacingMedium,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHeading) ...[
              SceneToolPanelHeading(
                icon: Icons.tune_rounded,
                title: context.l10n.configuration,
              ),
              SizedBox(height: dims.spacingMedium),
            ],
            DropdownMenu<TaggerMode>(
              expandedInsets: EdgeInsets.zero,
              inputDecorationTheme: menuTheme,
              selectOnly: true,
              maxLines: null,
              enabled: !_tagger.scraping,
              initialSelection: _tagger.mode,
              label: Text(context.l10n.mode),
              dropdownMenuEntries: [
                DropdownMenuEntry(
                  value: TaggerMode.currentPage,
                  label: context.l10n.scene_tagger_current_page,
                ),
                DropdownMenuEntry(
                  value: TaggerMode.randomUnorganized,
                  label: context.l10n.scene_tagger_random_unorganized,
                ),
              ],
              onSelected: (value) {
                if (value == null || value == _tagger.mode) return;
                _focusSceneId = null;
                _tagger.setMode(value);
              },
            ),
            if (random)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.scene_tagger_hide_unmatched),
                value: _tagger.hideUnmatched,
                onChanged: _tagger.setHideUnmatched,
              )
            else ...[
              gap,
              TextField(
                enabled: !_tagger.scraping,
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: context.l10n.common_search,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: const OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _reload(),
              ),
            ],
            gap,
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: DropdownMenu<int>(
                    inputDecorationTheme: menuTheme,
                    selectOnly: true,
                    enabled: canEditPageOptions,
                    showTrailingIcon: !random,
                    expandedInsets: EdgeInsets.zero,
                    initialSelection: _tagger.pageSize,
                    label: Text(context.l10n.page_size),
                    dropdownMenuEntries: SceneTaggerController.pageSizeOptions
                        .map(
                          (size) =>
                              DropdownMenuEntry(value: size, label: '$size'),
                        )
                        .toList(growable: false),
                    onSelected: (value) {
                      if (value == null) return;
                      _focusSceneId = null;
                      _tagger.setPageSize(value);
                    },
                  ),
                ),
                SizedBox(width: dims.spacingSmall),
                Expanded(
                  flex: 5,
                  child: DropdownMenu<String>(
                    inputDecorationTheme: menuTheme,
                    selectOnly: true,
                    maxLines: null,
                    expandedInsets: EdgeInsets.zero,
                    enabled: canEditPageOptions,
                    showTrailingIcon: !random,
                    initialSelection: random
                        ? SceneSortField.random.key
                        : _tagger.sort,
                    label: Text(context.l10n.sort),
                    dropdownMenuEntries: [
                      for (final field in _sortOptions)
                        DropdownMenuEntry(
                          value: field.key,
                          label: field.label(context),
                        ),
                    ],
                    onSelected: (value) {
                      _focusSceneId = null;
                      _tagger.setSort(value);
                    },
                  ),
                ),
              ],
            ),
            gap,
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: true, label: Text(context.l10n.desc)),
                ButtonSegment(value: false, label: Text(context.l10n.asc)),
              ],
              selected: {random || _tagger.descending},
              onSelectionChanged: !canEditPageOptions
                  ? null
                  : (selection) {
                      _focusSceneId = null;
                      _tagger.setDescending(selection.first);
                    },
            ),
            if (!random) ...[
              gap,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _tagger.scraping ? null : _openFilterPanel,
                      icon: const Icon(Icons.filter_list_rounded),
                      label: Text(context.l10n.filter),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FutureBuilder<List<SceneSavedFilterConfig>>(
                      future: _presetsFuture,
                      builder: (context, snapshot) {
                        final presets = snapshot.data ?? const [];
                        return PopupMenuButton<SceneSavedFilterConfig>(
                          tooltip: context.l10n.load_preset,
                          enabled: !_tagger.scraping && presets.isNotEmpty,
                          onSelected: _applyPreset,
                          itemBuilder: (context) => [
                            for (final preset in presets)
                              PopupMenuItem(
                                value: preset,
                                child: Text(preset.name),
                              ),
                          ],
                          child: IgnorePointer(
                            child: OutlinedButton.icon(
                              onPressed: _tagger.scraping || presets.isEmpty
                                  ? null
                                  : () {},
                              icon: const Icon(Icons.bookmark_rounded),
                              label: Text(context.l10n.preset),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
            Padding(
              padding: EdgeInsets.symmetric(vertical: dims.spacingMedium),
              child: const Divider(height: 1),
            ),
            stashBoxesAsync.when(
              data: (stashBoxes) {
                final endpoint =
                    stashBoxes.any((box) => box.endpoint == _tagger.endpoint)
                    ? _tagger.endpoint
                    : stashBoxes.firstOrNull?.endpoint;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownMenu<String>(
                      expandedInsets: EdgeInsets.zero,
                      enabled: !_tagger.scraping,
                      inputDecorationTheme: menuTheme,
                      selectOnly: true,
                      leadingIcon: const Icon(Icons.cloud_sync_rounded),
                      initialSelection: endpoint,
                      label: Text(context.l10n.stash_box_scraper),
                      dropdownMenuEntries: stashBoxes
                          .map(
                            (box) => DropdownMenuEntry(
                              value: box.endpoint,
                              label: box.name.isEmpty ? box.endpoint : box.name,
                            ),
                          )
                          .toList(growable: false),
                      onSelected: (value) {
                        _tagger.setEndpoint(value);
                      },
                    ),
                    gap,
                    FilledButton.icon(
                      onPressed:
                          endpoint == null ||
                              _tagger.scraping ||
                              _tagger.loadingScenes ||
                              (_tagger.mode == TaggerMode.currentPage &&
                                  !_tagger.hasScenes)
                          ? null
                          : () {
                              _focusSceneId = null;
                              unawaited(_tagger.startTagging(endpoint));
                            },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      icon: _tagger.scraping
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sell_rounded),
                      label: Text(context.l10n.start_tagging),
                    ),
                    if (_tagger.scraping)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: OutlinedButton.icon(
                          onPressed: _tagger.requestStop,
                          icon: const Icon(Icons.stop_circle_outlined),
                          label: Text(context.l10n.stop),
                        ),
                      ),
                    gap,
                    Material(
                      color: colors.primaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.query_stats_rounded,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _tagger.mode == TaggerMode.randomUnorganized
                                    ? context.l10n.scene_tagger_checked_count(
                                        _tagger.scrapedCount,
                                      )
                                    : context.l10n.scene_tagger_progress(
                                        _tagger.scrapedCount,
                                        _tagger.sceneCount,
                                      ),
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(
                context.l10n.unable_to_load_stash_boxes(
                  context.requestErrorMessage(error),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.errorContainer,
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 44,
              color: colors.onErrorContainer,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onErrorContainer),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.common_retry),
            ),
          ],
        ),
      ),
    );
  }
}
