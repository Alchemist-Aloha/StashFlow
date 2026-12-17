import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';

import '../../../../core/data/graphql/graphql_client.dart';
import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/data/repositories/graphql_saved_filter_repository.dart';
import '../../../playback/data/repositories/playback_media.dart';
import '../../../../core/data/graphql/url_resolver.dart';
import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/domain/entities/scraped/scraped_scene.dart';
import '../../../../core/domain/entities/scraped/scraped_performer.dart';
import '../../../../core/presentation/widgets/stash_image.dart';
import '../../../../core/domain/entities/filter_options.dart';
import '../../../performers/presentation/providers/performer_list_provider.dart';
import '../../../setup/presentation/providers/server_profiles_provider.dart';
import '../../../setup/presentation/providers/stashbox_provider.dart';
import '../../domain/entities/scene.dart';
import '../../domain/entities/scene_filter.dart';
import '../../domain/entities/scene_saved_filter_config.dart';
import '../../data/utils/scrape_normalizer.dart';
import '../providers/scene_list_provider.dart';
import '../../../playback/presentation/providers/player_settings.dart';
import '../scene_sort.dart';
import '../widgets/scene_filter_panel.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/utils/format_duration.dart';
import '../widgets/scene_tool_layout.dart';
import '../widgets/preview_video_controls_theme.dart';

class SceneTaggerPage extends ConsumerStatefulWidget {
  const SceneTaggerPage({super.key});

  @override
  ConsumerState<SceneTaggerPage> createState() => _SceneTaggerPageState();
}

class _TaggerResult {
  _TaggerResult.matches(this.matches, this.endpoint) : error = null;

  _TaggerResult.error(this.error) : matches = null, endpoint = null;

  final String? endpoint;
  bool createPerformers = false;

  final List<ScrapedScene>? matches;
  final String? error;
}

Iterable<ScrapedPerformer> _unmatchedPerformers(ScrapedScene scraped) =>
    scraped.performers.where(
      (performer) =>
          (performer.storedId?.trim().isEmpty ?? true) &&
          (performer.name?.trim().isNotEmpty ?? false),
    );

String _performerLabel(ScrapedPerformer performer) {
  final name = performer.name!.trim();
  final qualifier = performer.disambiguation?.trim() ?? '';
  return qualifier.isEmpty ? name : '$name ($qualifier)';
}

enum _TaggerMode { currentPage, randomUnorganized }

class _SceneTaggerPageState extends ConsumerState<SceneTaggerPage> {
  static const _pageSizeOptions = [10, 25, 50, 100];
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

  List<Scene> get _visibleScenes =>
      _mode == _TaggerMode.randomUnorganized && _hideUnmatched
      ? _randomMatches
      : _scenes;
  late final _presetsFuture = ref
      .read(savedFilterRepositoryProvider)
      .findAll(mode: 'SCENES', fromRaw: SceneSavedFilterConfig.fromRaw);
  List<Scene> _scenes = [];
  // Index matches as they arrive instead of filtering the whole run per scrape.
  final List<Scene> _randomMatches = [];
  bool _hideUnmatched = true;
  int _loadGeneration = 0;
  final Map<String, _TaggerResult> _results = {};
  final Map<String, int> _selectedMatchIndexes = {};
  final Set<String> _expandedSceneIds = <String>{};
  final _savingSceneIds = <String>{};
  _TaggerMode _mode = _TaggerMode.currentPage;
  int _page = 1;
  int _pageSize = 25;
  int _totalSceneCount = 0;
  String? _sort = 'date';
  bool _descending = true;
  SceneFilter _filter = SceneFilter.empty();
  OrganizedFilter _organized = OrganizedFilter.all;
  String? _selectedStashBoxEndpoint;
  bool _loadingScenes = true;
  bool _scraping = false;
  bool _stopRequested = false;
  bool _configExpanded = true;
  int _scrapedCount = 0;
  ({String message, VoidCallback retry})? _loadError;
  String? _activePreviewSceneId;
  late final String _settingsKey;

  void _restoreSettings() {
    final profileId = ref.read(activeProfileProvider)?.id;
    _settingsKey = 'scene_tagger_settings_${profileId ?? 'default'}';
    final raw = ref.read(sharedPreferencesProvider).getString(_settingsKey);
    if (raw == null) return;
    try {
      final settings = jsonDecode(raw) as Map<String, dynamic>;
      _filter = SceneFilter.fromJson(
        settings['filter'] as Map<String, dynamic>,
      );
      _organized = OrganizedFilter.fromBool(settings['organized'] as bool?);
      _mode = _TaggerMode.values.byName(settings['mode'] as String);
      _hideUnmatched = settings['hideUnmatched'] as bool;
      _configExpanded = settings['configExpanded'] as bool;
      final size = settings['pageSize'];
      if (_pageSizeOptions.contains(size)) _pageSize = size as int;
      _sort = settings['sort'] as String?;
      _descending = settings['descending'] as bool;
      _selectedStashBoxEndpoint = settings['endpoint'] as String?;
    } on Object catch (error, stackTrace) {
      // Invalid saved criteria can throw cast errors as well as format errors.
      AppLogStore.instance.addError(
        'restoreSettings',
        error,
        stackTrace,
        source: 'scene_tagger_page',
      );
    }
  }

  Future<void> _saveSettings() async {
    final filter = _filter.toJson()
      ..remove('searchQuery')
      ..removeWhere((_, value) => value == null);
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          _settingsKey,
          jsonEncode({
            'mode': _mode.name,
            'hideUnmatched': _hideUnmatched,
            'configExpanded': _configExpanded,
            'pageSize': _pageSize,
            'sort': _sort,
            'descending': _descending,
            'organized': _organized.toBool(),
            'filter': filter,
            'endpoint': _selectedStashBoxEndpoint,
          }),
        );
  }

  void _changeSettings(VoidCallback change, {bool reload = true}) {
    setState(change);
    unawaited(_saveSettings());
    if (reload) _reloadForMode();
  }

  @override
  void initState() {
    super.initState();
    _restoreSettings();
    if (_mode == _TaggerMode.currentPage) {
      unawaited(Future.microtask(_loadScenes));
    } else {
      _loadingScenes = false;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nextSceneFocus.dispose();
    super.dispose();
  }

  void _resetResults() {
    _focusSceneId = null;
    _loadError = null;
    _results.clear();
    _randomMatches.clear();
    _selectedMatchIndexes.clear();
    _expandedSceneIds.clear();
    _activePreviewSceneId = null;
    _scrapedCount = 0;
  }

  Future<void> _loadScenes() async {
    final generation = ++_loadGeneration;
    setState(() {
      _loadingScenes = true;
      _resetResults();
    });

    try {
      final repository = ref.read(sceneRepositoryProvider);
      final scenePage = await repository.findScenesPage(
        page: _page,
        perPage: _pageSize,
        filter: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        sort: _sort,
        descending: _descending,
        organized: _organized.toBool() ?? _filter.organized,
        sceneFilter: _filter,
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _scenes = scenePage.scenes;
        _totalSceneCount = scenePage.totalCount;
      });
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'loadScenes',
        error,
        stackTrace,
        source: 'scene_tagger_page',
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _loadError = (
          message: context.requestErrorMessage(error),
          retry: _loadScenes,
        );
      });
    } finally {
      if (mounted && generation == _loadGeneration) {
        setState(() {
          _loadingScenes = false;
        });
      }
    }
  }

  void _clearRandomModeList() {
    setState(() {
      _loadGeneration++;
      _loadingScenes = false;
      _resetResults();
      _scenes = [];
      _page = 1;
      _totalSceneCount = 0;
    });
  }

  void _reloadForMode({bool resetPage = true}) {
    if (resetPage) {
      _page = 1;
    }
    if (_mode == _TaggerMode.currentPage) {
      unawaited(_loadScenes());
    } else {
      _clearRandomModeList();
    }
  }

  void _goToPage(int page) {
    if (_loadingScenes || page < 1 || page > _totalPages) return;
    setState(() => _page = page);
    unawaited(_loadScenes());
  }

  int get _totalPages {
    if (_totalSceneCount <= 0) return 1;
    return (_totalSceneCount + _pageSize - 1) ~/ _pageSize;
  }

  Future<void> _startTagging(String stashBoxEndpoint) async {
    switch (_mode) {
      case _TaggerMode.currentPage:
        await _startCurrentPageTagging(stashBoxEndpoint);
        break;
      case _TaggerMode.randomUnorganized:
        await _startRandomUnorganizedTagging(stashBoxEndpoint);
        break;
    }
  }

  Future<void> _startCurrentPageTagging(String stashBoxEndpoint) async {
    if (_scraping || _scenes.isEmpty) return;
    setState(() {
      _scraping = true;
      _stopRequested = false;
      _resetResults();
    });

    final repository = ref.read(sceneRepositoryProvider);
    for (final scene in _scenes) {
      if (_stopRequested) break;
      try {
        final matches = await repository.scrapeSingleScene(
          stashBoxEndpoint: stashBoxEndpoint,
          sceneId: scene.id,
        );
        if (!mounted) return;
        setState(() {
          _results[scene.id] = _TaggerResult.matches(matches, stashBoxEndpoint);
          _selectedMatchIndexes[scene.id] = 0;
          _scrapedCount += 1;
        });
      } on Exception catch (error, stackTrace) {
        AppLogStore.instance.addError(
          'startCurrentPageTagging',
          error,
          stackTrace,
          source: 'scene_tagger_page',
        );
        if (!mounted) return;
        setState(() {
          _results[scene.id] = _TaggerResult.error(error.toString());
          _scrapedCount += 1;
        });
      }
    }

    _finishScraping();
  }

  Future<void> _startRandomUnorganizedTagging(String stashBoxEndpoint) async {
    if (_scraping) return;
    setState(() {
      _scraping = true;
      _stopRequested = false;
      _resetResults();
      _scenes = [];
    });

    final repository = ref.read(sceneRepositoryProvider);
    final randomSort = 'random_${DateTime.now().microsecondsSinceEpoch}';

    try {
      var page = 1;
      while (!_stopRequested) {
        final candidates = await repository.findScenes(
          page: page,
          perPage: _pageSize,
          sort: randomSort,
          descending: true,
          organized: false,
          sceneFilter: SceneFilter.empty(),
        );
        if (!mounted || _stopRequested || candidates.isEmpty) break;

        for (final scene in candidates) {
          if (_stopRequested) break;
          try {
            final matches = await repository.scrapeSingleScene(
              stashBoxEndpoint: stashBoxEndpoint,
              sceneId: scene.id,
            );
            if (!mounted) return;
            setState(() {
              _scrapedCount += 1;
              _scenes.add(scene);
              _results[scene.id] = _TaggerResult.matches(
                matches,
                stashBoxEndpoint,
              );
              if (matches.isNotEmpty) _randomMatches.add(scene);
            });
          } on Exception catch (error, stackTrace) {
            AppLogStore.instance.addError(
              'startRandomUnorganizedTagging',
              error,
              stackTrace,
              source: 'scene_tagger_page',
            );
            if (!mounted) return;
            setState(() {
              _scrapedCount += 1;
              _scenes.add(scene);
              _results[scene.id] = _TaggerResult.error(error.toString());
            });
          }
        }

        page += 1;
      }
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'startRandomUnorganizedTagging',
        error,
        stackTrace,
        source: 'scene_tagger_page',
      );
      if (!mounted) return;
      setState(() {
        _loadError = (
          message: context.requestErrorMessage(error),
          retry: () => _startRandomUnorganizedTagging(stashBoxEndpoint),
        );
      });
    }

    _finishScraping();
  }

  void _finishScraping() {
    if (mounted) {
      setState(() {
        _scraping = false;
        _stopRequested = false;
      });
    }
  }

  void _removeSceneFromResults(String sceneId, BuildContext? cardContext) {
    final visible = _visibleScenes;
    final index = visible.indexWhere((scene) => scene.id == sceneId);
    final next = index >= 0 && index + 1 < visible.length
        ? visible[index + 1].id
        : null;
    // Anchor the vacated slot before the lazy list lays out shorter cards.
    if (next != null && cardContext != null) {
      unawaited(Scrollable.ensureVisible(cardContext));
    }
    setState(() {
      _focusSceneId = next;
      if (_mode == _TaggerMode.randomUnorganized) {
        _scenes.removeWhere((scene) => scene.id == sceneId);
        _randomMatches.removeWhere((scene) => scene.id == sceneId);
      } else {
        _scenes = _scenes.where((scene) => scene.id != sceneId).toList();
      }
      _results.remove(sceneId);
      _selectedMatchIndexes.remove(sceneId);
      _expandedSceneIds.remove(sceneId);
      if (_activePreviewSceneId == sceneId) {
        _activePreviewSceneId = null;
      }
    });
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

  int _selectedMatchIndex(String sceneId, List<ScrapedScene>? matches) {
    final available = matches?.length ?? 0;
    if (available <= 1) {
      return 0;
    }
    final current = _selectedMatchIndexes[sceneId] ?? 0;
    if (current < 0) return 0;
    if (current >= available) return available - 1;
    return current;
  }

  Future<void> _applySelectedScrapedScene(
    Scene scene,
    BuildContext cardContext,
  ) async {
    final result = _results[scene.id];
    final matches = result?.matches;
    if (matches == null || matches.isEmpty) return;
    final selectedIndex = _selectedMatchIndex(scene.id, matches);
    final scraped = matches[selectedIndex];
    if (_savingSceneIds.contains(scene.id)) return;
    setState(() => _savingSceneIds.add(scene.id));

    String? pendingPerformer;
    try {
      final scenes = ref.read(sceneRepositoryProvider);
      final performerIds = _storedIds(
        scraped.performers.map((p) => p.storedId),
      );
      if (result!.createPerformers) {
        final performers = ref.read(performerRepositoryProvider);
        for (final performer in _unmatchedPerformers(scraped).toSet()) {
          pendingPerformer = _performerLabel(performer);
          final id = await performers.resolveOrCreateScrapedPerformer(
            performer,
            endpoint: result.endpoint!,
          );
          performerIds.add(id);
          pendingPerformer = null;
        }
        if (mounted) ref.invalidate(performerListProvider);
      }
      await scenes.saveScrapedScene(
        sceneId: scene.id,
        scraped: scraped,
        mergeValues: true,
        tagIds: _storedIds(scraped.tags.map((t) => t.storedId))
            .toList(growable: false),
        performerIds: performerIds.toList(growable: false),
      );
      if (!mounted) return;
      if (!identical(_results[scene.id], result)) return;
      _removeSceneFromResults(
        scene.id,
        cardContext.mounted ? cardContext : null,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.saved_item(scene.title))),
      );
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'applySelectedScrapedScene',
        error,
        stackTrace,
        source: 'scene_tagger_page',
      );
      if (!mounted || !identical(_results[scene.id], result)) return;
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
    } finally {
      if (mounted) setState(() => _savingSceneIds.remove(scene.id));
    }
  }

  Set<String> _storedIds(Iterable<String?> ids) => {
    for (final id in ids)
      if (id != null && id.trim().isNotEmpty) id.trim(),
  };

  void _applyPreset(SceneSavedFilterConfig preset) {
    _changeSettings(() {
      _searchController.text = preset.searchQuery;
      _sort = preset.sort ?? _sort;
      _descending = preset.descending;
      _filter = preset.filter;
      if (preset.perPage != null && _pageSizeOptions.contains(preset.perPage)) {
        _pageSize = preset.perPage!;
      }
    });
  }

  Future<void> _openFilterPanel() async {
    Future<void> apply(SceneFilter filter, OrganizedFilter organized) {
      _filter = filter;
      _organized = organized;
      _reloadForMode();
      return _saveSettings();
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SceneFilterPanel(
        initialFilter: _filter,
        initialOrganized: _organized,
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
            onPressed: _scraping
                ? null
                : () => _reloadForMode(resetPage: false),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SceneToolLayout(
        controlsBuilder: (isWide) =>
            _buildControls(stashBoxesAsync, showHeading: isWide),
        results: _buildResultsScaffold(context),
        configExpanded: _configExpanded,
        onToggleConfig: () => _changeSettings(
          () => _configExpanded = !_configExpanded,
          reload: false,
        ),
        compactConfigHeightFactor: 0.48,
      ),
    );
  }

  Widget _buildResultsScaffold(BuildContext context) {
    final showPagination =
        _mode == _TaggerMode.currentPage &&
        !_loadingScenes &&
        _loadError == null;
    return CustomScrollView(
      key: ValueKey('scene_tagger_results_${_mode.name}'),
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
      page: _page,
      totalPages: _totalPages,
      onPrevious: _page > 1 ? () => _goToPage(_page - 1) : null,
      onNext: _page < _totalPages ? () => _goToPage(_page + 1) : null,
    );
  }

  Widget _buildResultSliver(BuildContext context) {
    if (_loadError case final error?) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _ErrorBanner(message: error.message, onRetry: error.retry),
      );
    }
    if (_loadingScenes) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final random = _mode == _TaggerMode.randomUnorganized;
    final scenes = _visibleScenes;
    if (scenes.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: SceneToolEmptyResults(
          icon: Icons.manage_search_rounded,
          message: !random
              ? context.l10n.no_scenes_match_configuration
              : _hideUnmatched
              ? context.l10n.no_matched_scenes_yet
              : context.l10n.scenes_no_results_found,
        ),
      );
    }

    return SliverList.builder(
      itemCount: scenes.length,
      itemBuilder: (context, index) {
        final scene = scenes[index];
        final result = _results[scene.id];
        final selectedMatchIndex = _selectedMatchIndex(
          scene.id,
          result?.matches,
        );
        return _TaggerSceneCard(
          key: ValueKey('tagger_scene_${scene.id}'),
          scene: scene,
          result: result,
          selectedMatchIndex: selectedMatchIndex,
          expanded: _expandedSceneIds.contains(scene.id),
          saving: _savingSceneIds.contains(scene.id),
          isPreviewActive: _activePreviewSceneId == scene.id,
          onOpen: () => context.go('/scene/${scene.id}'),
          openFocus: _focusSceneId == scene.id ? _nextSceneFocus : null,
          onApply: (card) => _applySelectedScrapedScene(scene, card),
          onSkip: (card) => _removeSceneFromResults(scene.id, card),
          onCreatePerformersChanged: (create) => setState(() {
            result!.createPerformers = create;
          }),
          onSelectMatch: (selectedIndex) {
            setState(() {
              result!.createPerformers = false;
              _selectedMatchIndexes[scene.id] = selectedIndex;
            });
          },
          onToggleExpanded: () {
            setState(() {
              if (_expandedSceneIds.contains(scene.id)) {
                _expandedSceneIds.remove(scene.id);
              } else {
                _expandedSceneIds.add(scene.id);
              }
            });
          },
          onPreviewActivate: () {
            setState(() {
              _activePreviewSceneId = scene.id;
            });
          },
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
    final random = _mode == _TaggerMode.randomUnorganized;
    final canEditPageOptions = !random && !_scraping;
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
            DropdownMenu<_TaggerMode>(
              expandedInsets: EdgeInsets.zero,
              inputDecorationTheme: menuTheme,
              selectOnly: true,
              maxLines: null,
              enabled: !_scraping,
              initialSelection: _mode,
              label: Text(context.l10n.mode),
              dropdownMenuEntries: [
                DropdownMenuEntry(
                  value: _TaggerMode.currentPage,
                  label: context.l10n.scene_tagger_current_page,
                ),
                DropdownMenuEntry(
                  value: _TaggerMode.randomUnorganized,
                  label: context.l10n.scene_tagger_random_unorganized,
                ),
              ],
              onSelected: (value) {
                if (value == null || value == _mode) return;
                _changeSettings(() => _mode = value);
              },
            ),
            if (random)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.scene_tagger_hide_unmatched),
                value: _hideUnmatched,
                onChanged: (hide) => _changeSettings(() {
                  _hideUnmatched = hide;
                  if (hide &&
                      _results[_activePreviewSceneId]?.matches?.isNotEmpty !=
                          true) {
                    _activePreviewSceneId = null;
                  }
                }, reload: false),
              )
            else ...[
              gap,
              TextField(
                enabled: !_scraping,
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: context.l10n.common_search,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: const OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _reloadForMode(),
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
                    initialSelection: _pageSize,
                    label: Text(context.l10n.page_size),
                    dropdownMenuEntries: _pageSizeOptions
                        .map(
                          (size) =>
                              DropdownMenuEntry(value: size, label: '$size'),
                        )
                        .toList(growable: false),
                    onSelected: (value) {
                      if (value == null) return;
                      _changeSettings(() => _pageSize = value);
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
                        : _sort,
                    label: Text(context.l10n.sort),
                    dropdownMenuEntries: [
                      for (final field in _sortOptions)
                        DropdownMenuEntry(
                          value: field.key,
                          label: field.label(context),
                        ),
                    ],
                    onSelected: (value) {
                      _changeSettings(() => _sort = value);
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
              selected: {random || _descending},
              onSelectionChanged: !canEditPageOptions
                  ? null
                  : (selection) {
                      _changeSettings(() => _descending = selection.first);
                    },
            ),
            if (!random) ...[
              gap,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _scraping ? null : _openFilterPanel,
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
                          enabled: !_scraping && presets.isNotEmpty,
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
                              onPressed: _scraping || presets.isEmpty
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
                    stashBoxes.any(
                      (box) => box.endpoint == _selectedStashBoxEndpoint,
                    )
                    ? _selectedStashBoxEndpoint
                    : stashBoxes.firstOrNull?.endpoint;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownMenu<String>(
                      expandedInsets: EdgeInsets.zero,
                      enabled: !_scraping,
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
                        _changeSettings(
                          () => _selectedStashBoxEndpoint = value,
                          reload: false,
                        );
                      },
                    ),
                    gap,
                    FilledButton.icon(
                      onPressed:
                          endpoint == null ||
                              _scraping ||
                              _loadingScenes ||
                              (_mode == _TaggerMode.currentPage &&
                                  _scenes.isEmpty)
                          ? null
                          : () => _startTagging(endpoint),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      icon: _scraping
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sell_rounded),
                      label: Text(context.l10n.start_tagging),
                    ),
                    if (_scraping)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: OutlinedButton.icon(
                          onPressed: () => setState(() {
                            _stopRequested = true;
                          }),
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
                                _mode == _TaggerMode.randomUnorganized
                                    ? context.l10n.scene_tagger_checked_count(
                                        _scrapedCount,
                                      )
                                    : context.l10n.scene_tagger_progress(
                                        _scrapedCount,
                                        _scenes.length,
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

class _TaggerSceneCard extends StatelessWidget {
  const _TaggerSceneCard({
    super.key,
    required this.scene,
    required this.result,
    required this.selectedMatchIndex,
    required this.expanded,
    required this.isPreviewActive,
    required this.onOpen,
    required this.openFocus,
    required this.saving,
    required this.onApply,
    required this.onSkip,
    required this.onSelectMatch,
    required this.onCreatePerformersChanged,
    required this.onToggleExpanded,
    required this.onPreviewActivate,
  });

  final Scene scene;
  final _TaggerResult? result;
  final int selectedMatchIndex;
  final bool expanded;
  final bool isPreviewActive;
  final VoidCallback onOpen;
  final FocusNode? openFocus;
  final bool saving;
  final ValueChanged<BuildContext> onApply;
  final ValueChanged<BuildContext> onSkip;
  final ValueChanged<int> onSelectMatch;
  final ValueChanged<bool> onCreatePerformersChanged;
  final VoidCallback onToggleExpanded;
  final VoidCallback onPreviewActivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final matches = result?.matches ?? const <ScrapedScene>[];
    final hasMatches = matches.isNotEmpty;
    final safeSelectedIndex = hasMatches
        ? selectedMatchIndex.clamp(0, matches.length - 1)
        : 0;
    final scraped = hasMatches ? matches[safeSelectedIndex] : null;
    final dims = context.dimensions;
    final l10n = context.l10n;
    final image = scraped?.image;
    final unmatched = scraped == null
        ? ''
        : _unmatchedPerformers(scraped).map(_performerLabel).toSet().join(', ');
    final local = _ScenePreviewPlayer(
      key: ValueKey('scene_preview_player_${scene.id}'),
      scene: scene,
      isActive: isPreviewActive,
      onActivate: onPreviewActivate,
    );
    final hasImage = image != null && image.trim().isNotEmpty;
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return Card(
      margin: EdgeInsets.only(bottom: dims.spacingMedium),
      elevation: 0,
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      ),
      child: Padding(
        padding: EdgeInsets.all(dims.spacingSmall * 1.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: dims.spacingMedium,
                    children: [
                      Text(
                        '- ${l10n.local_scene_title}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.error,
                        ),
                      ),
                      if (hasMatches)
                        Text(
                          '+ ${l10n.scraped_metadata_title}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  focusNode: openFocus,
                  tooltip: l10n.open_scene,
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new),
                ),
              ],
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = landscape || constraints.maxWidth >= 720;
                final gap = dims.spacingSmall;
                final width = horizontal && hasImage
                    ? (constraints.maxWidth - gap) / 2
                    : constraints.maxWidth;
                final height = (width * 9 / 16).clamp(
                  0.0,
                  200.0 * dims.fontSizeFactor,
                );
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    SizedBox(width: width, height: height, child: local),
                    if (hasImage)
                      SizedBox(
                        width: width,
                        child: _ScrapedImagePreview(
                          key: ValueKey('selected_scraped_image_${scene.id}'),
                          image: image,
                          height: height,
                        ),
                      ),
                  ],
                );
              },
            ),
            if (result != null && !hasMatches)
              Padding(
                padding: EdgeInsets.only(top: dims.spacingSmall),
                child: Text(
                  result!.error == null
                      ? l10n.scene_tagger_no_match
                      : l10n.common_error(result!.error!),
                ),
              ),
            _MetadataDiff(scene: scene, scraped: scraped),
            if (matches.length > 1) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onToggleExpanded,
                  icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
                  label: Text(
                    expanded
                        ? 'Collapse results'
                        : 'Show ${matches.length - 1} more result${matches.length == 2 ? '' : 's'}',
                  ),
                ),
              ),
            ],
            if (expanded && matches.length > 1) ...[
              const SizedBox(height: 8),
              for (var index = 0; index < matches.length; index++) ...[
                _ExpandedScrapedMatchCard(
                  sceneId: scene.id,
                  index: index,
                  total: matches.length,
                  scraped: matches[index],
                  selected: index == safeSelectedIndex,
                  onSelect: saving ? null : () => onSelectMatch(index),
                ),
                if (index < matches.length - 1) const SizedBox(height: 8),
              ],
            ],
            if (unmatched.isNotEmpty)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  l10n.scene_tagger_create_performers(unmatched),
                  style: theme.textTheme.bodyMedium,
                ),
                value: result!.createPerformers,
                onChanged: saving
                    ? null
                    : (value) => onCreatePerformersChanged(value!),
              ),
            SizedBox(height: dims.spacingMedium),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: TextButton.icon(
                    onPressed: saving ? null : () => onSkip(context),
                    icon: const Icon(Icons.skip_next_rounded),
                    label: Text(context.l10n.skip),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FilledButton.icon(
                    onPressed: saving || scraped == null
                        ? null
                        : () => onApply(context),
                    icon: saving
                        ? SizedBox.square(
                            dimension: dims.spacingMedium,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(context.l10n.apply),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetadataDiff extends StatelessWidget {
  const _MetadataDiff({this.scene, required this.scraped});

  final Scene? scene;
  final ScrapedScene? scraped;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final local = scene;
    final remote = scraped;
    final file = local?.files.firstOrNull;
    final fields = [
      (l10n.common_title, local?.title, remote?.title),
      (
        l10n.duration_title,
        _formatDuration(file?.duration),
        _formatDuration(remote?.duration),
      ),
      (l10n.common_date, _date(local?.date), _date(remote?.date)),
      (l10n.scenes_field_studio, local?.studioName, remote?.studio?.name),
      (
        l10n.nav_performers,
        local?.performerNames.join(', '),
        remote?.performers.map((p) => p.name).join(', '),
      ),
      (
        l10n.nav_tags,
        local?.tagNames.join(', '),
        remote?.tags.map((t) => t.name).join(', '),
      ),
      (l10n.common_details, local?.details, remote?.details),
      (l10n.scenes_field_urls, local?.urls.join(', '), remote?.urls.join(', ')),
    ];
    final theme = Theme.of(context);
    final gap = context.dimensions.spacingSmall;
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final path = local?.path?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (path != null && path.isNotEmpty) ...[
          SizedBox(height: gap),
          Text(l10n.scenes_field_path, style: labelStyle),
          SelectableText(path, style: theme.textTheme.bodyMedium),
        ],
        for (final (label, before, after) in fields)
          if ((before?.trim().isNotEmpty ?? false) ||
              (after?.trim().isNotEmpty ?? false))
            Padding(
              padding: EdgeInsets.only(top: gap),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(label, style: labelStyle),
                  if (before != null && before.trim().isNotEmpty)
                    _DiffLine(
                      text: before,
                      added: false,
                      details: label == l10n.common_details,
                    ),
                  if (after != null && after.trim().isNotEmpty)
                    _DiffLine(
                      text: after,
                      added: true,
                      details: label == l10n.common_details,
                    ),
                ],
              ),
            ),
        if (file != null) ...[
          SizedBox(height: gap),
          Text(l10n.files, style: labelStyle),
          SelectableText(
            '${file.width ?? 0}×${file.height ?? 0}',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }

  static String? _date(DateTime? value) =>
      value?.toIso8601String().split('T').first;
}

class _DiffLine extends StatelessWidget {
  const _DiffLine({
    required this.text,
    required this.added,
    required this.details,
  });

  final String text;
  final bool added;
  final bool details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = added ? theme.colorScheme.primary : theme.colorScheme.error;
    final gap = context.dimensions.spacingSmall;
    return ColoredBox(
      color: color.withValues(alpha: 0.07),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gap, vertical: gap / 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: gap * 2,
              child: Text(
                added ? '+' : '-',
                semanticsLabel: added
                    ? context.l10n.scraped_metadata_title
                    : context.l10n.local_scene_title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: details
                  ? _DetailsText(key: ValueKey((added, text)), text: text)
                  : SelectableText(text, style: theme.textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsText extends StatefulWidget {
  const _DetailsText({super.key, required this.text});
  final String text;

  @override
  State<_DetailsText> createState() => _DetailsTextState();
}

class _DetailsTextState extends State<_DetailsText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 4,
        )..layout(maxWidth: constraints.maxWidth);
        final overflow = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (overflow && !_expanded)
              Text(
                widget.text,
                style: style,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              )
            else
              SelectableText(widget.text, style: style),
            if (overflow)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(
                  _expanded
                      ? context.l10n.details_show_less
                      : context.l10n.details_show_more,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ExpandedScrapedMatchCard extends StatelessWidget {
  const _ExpandedScrapedMatchCard({
    required this.sceneId,
    required this.index,
    required this.total,
    required this.scraped,
    required this.selected,
    required this.onSelect,
  });

  final String sceneId;
  final int index;
  final int total;
  final ScrapedScene scraped;
  final bool selected;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.scene_tagger_result_count(index + 1, total),
              ),
            ),
            if (selected)
              Chip(label: Text(context.l10n.selected))
            else
              Flexible(
                child: OutlinedButton(
                  key: ValueKey('select_scraped_${sceneId}_$index'),
                  onPressed: onSelect,
                  child: Text(context.l10n.select),
                ),
              ),
          ],
        ),
        if (scraped.image?.trim().isNotEmpty ?? false)
          _ScrapedImagePreview(
            key: ValueKey('expanded_scraped_image_${sceneId}_$index'),
            image: scraped.image!,
            height: 140 * context.dimensions.fontSizeFactor,
          ),
        _MetadataDiff(scraped: scraped),
      ],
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

String? _formatDuration(num? seconds) =>
    seconds != null && seconds.isFinite && seconds > 0
    ? formatClockDuration(seconds)
    : null;

class _ScenePreviewPlayer extends ConsumerStatefulWidget {
  const _ScenePreviewPlayer({
    required this.scene,
    required this.isActive,
    required this.onActivate,
    super.key,
  });

  final Scene scene;
  final bool isActive;
  final VoidCallback onActivate;

  @override
  ConsumerState<_ScenePreviewPlayer> createState() =>
      _ScenePreviewPlayerState();
}

class _ScenePreviewPlayerState extends ConsumerState<_ScenePreviewPlayer> {
  Player? _player;
  VideoController? _controller;
  StreamSubscription<Object>? _errorSubscription;
  bool _initializing = false;
  String? _error;

  String? get _thumbnailUrl {
    final screenshot = widget.scene.paths.screenshot?.trim();
    if (screenshot != null && screenshot.isNotEmpty) {
      return screenshot;
    }
    final preview = widget.scene.paths.preview?.trim();
    if (preview != null && preview.isNotEmpty) {
      return preview;
    }
    return null;
  }

  String? get _streamUrl {
    final raw = widget.scene.paths.stream?.trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final graphqlEndpoint = Uri.tryParse(ref.read(serverUrlProvider));
    if (graphqlEndpoint == null) {
      return raw;
    }
    return resolveGraphqlMediaUrl(
      rawUrl: raw,
      graphqlEndpoint: graphqlEndpoint,
    );
  }

  @override
  void didUpdateWidget(covariant _ScenePreviewPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene.id != widget.scene.id) {
      unawaited(_disposePlayer());
      return;
    }
    if (oldWidget.isActive && !widget.isActive) {
      unawaited(_disposePlayer());
      return;
    }
    if (!oldWidget.isActive && widget.isActive) {
      unawaited(_ensurePlayerAndPlay());
    }
  }

  @override
  void dispose() {
    unawaited(_disposePlayer());
    super.dispose();
  }

  Future<void> _ensurePlayerAndPlay() async {
    if (_initializing) return;
    final streamUrl = _streamUrl;
    if (streamUrl == null || streamUrl.isEmpty) {
      setState(() {
        _error = 'Preview unavailable';
      });
      return;
    }

    if (_player != null && _controller != null) {
      setState(() {
        _error = null;
      });
      await _player!.play();
      return;
    }

    setState(() {
      _initializing = true;
      _error = null;
    });

    final player = Player();
    final controller = VideoController(
      player,
      configuration: PlayerSettingsStore(ref.read(sharedPreferencesProvider))
          .loadVideoConfiguration(),
    );
    _player = player;
    _controller = controller;

    _errorSubscription = player.stream.error.listen((error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
    });

    try {
      final request = await ref.read(preparePlaybackRequestProvider)(streamUrl);
      if (!mounted || _player != player) return;

      await PlayerSettingsStore(ref.read(sharedPreferencesProvider))
          .applyMpvProperties(player);
      await player.open(
        createPlaybackMedia(request.url, httpHeaders: request.headers),
        play: true,
      );
    } on Object catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'ensurePlayerAndPlay',
        error,
        stackTrace,
        source: 'scene_tagger_page',
      );
      // Playback recovery must also handle non-Exception plugin failures.
      _error = error.toString();
    } finally {
      if (mounted) {
        setState(() {
          _initializing = false;
        });
      }
    }
  }

  Future<void> _disposePlayer() async {
    await _errorSubscription?.cancel();
    _errorSubscription = null;

    final player = _player;
    _player = null;
    _controller = null;
    if (player != null) {
      await player.dispose();
    }

    if (!mounted) return;
    setState(() {
      _initializing = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final hasActiveVideo = widget.isActive && controller != null;
    final thumbnailUrl = _thumbnailUrl;
    final dims = context.dimensions;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: Colors.black,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: hasActiveVideo
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    PreviewVideoControlsTheme(
                      child: Video(
                        controller: controller,
                        controls: taggerVideoControls,
                      ),
                    ),
                    if (_initializing)
                      const IgnorePointer(
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    if (_error != null && _error!.isNotEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    if (thumbnailUrl != null)
                      StashImage(
                        key: ValueKey(
                          'scene_preview_thumbnail_${widget.scene.id}',
                        ),
                        imageUrl: thumbnailUrl,
                        fit: BoxFit.cover,
                      )
                    else
                      const Center(
                        child: Icon(
                          Icons.movie_outlined,
                          color: Colors.white54,
                          size: 40,
                        ),
                      ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                      ),
                    ),
                    Center(
                      child: Container(
                        key: ValueKey(
                          'scene_preview_activate_${widget.scene.id}',
                        ),
                        width: dims.buttonHeight + dims.spacingSmall,
                        height: dims.buttonHeight + dims.spacingSmall,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24, width: 1.5),
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 36 * dims.fontSizeFactor,
                        ),
                      ),
                    ),
                    if (_error != null && _error!.isNotEmpty)
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 8,
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: Colors.white70),
                        ),
                      ),
                    // Topmost so the focus highlight and ripple show over
                    // the artwork; also gives the control a spoken name.
                    Positioned.fill(
                      child: Semantics(
                        button: true,
                        enabled: _streamUrl != null,
                        label: context.l10n.common_play,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            key: ValueKey(
                              'scene_preview_play_${widget.scene.id}',
                            ),
                            onTap: _streamUrl == null
                                ? null
                                : widget.onActivate,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ScrapedImagePreview extends StatefulWidget {
  const _ScrapedImagePreview({
    super.key,
    required this.image,
    required this.height,
  });

  final String image;
  final double height;

  @override
  State<_ScrapedImagePreview> createState() => _ScrapedImagePreviewState();
}

class _ScrapedImagePreviewState extends State<_ScrapedImagePreview> {
  late String _trimmedImage;
  Uint8List? _imageBytes;

  @override
  void initState() {
    super.initState();
    _updateCachedImage();
  }

  @override
  void didUpdateWidget(covariant _ScrapedImagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) {
      _updateCachedImage();
    }
  }

  void _updateCachedImage() {
    _trimmedImage = widget.image.trim();
    _imageBytes = _scrapedImageBytes(_trimmedImage);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: _imageBytes != null
              ? Image.memory(
                  excludeFromSemantics: true,
                  _imageBytes!,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stackTrace) =>
                      const _ScrapedImageFallback(),
                )
              : StashImage(imageUrl: _trimmedImage, fit: BoxFit.cover),
        ),
      ),
    );
  }
}

Uint8List? _scrapedImageBytes(String image) {
  final coverImage = normalizedSceneCoverImage(image);
  if (coverImage == null) return null;
  try {
    return base64Decode(coverImage.split(',').last);
  } on FormatException catch (error, stackTrace) {
    AppLogStore.instance.addError(
      'scrapedImageBytes',
      error,
      stackTrace,
      source: 'scene_tagger_page',
    );
    return null;
  }
}

class _ScrapedImageFallback extends StatelessWidget {
  const _ScrapedImageFallback();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Icon(Icons.broken_image_outlined, color: colors.onSurfaceVariant),
    );
  }
}
