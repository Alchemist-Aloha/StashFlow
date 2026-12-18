import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/domain/entities/filter_options.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../performers/data/repositories/graphql_performer_repository.dart';
import '../../data/repositories/graphql_scene_repository.dart';
import '../../data/repositories/graphql_scene_scrape_repository.dart';
import '../../domain/entities/scene.dart';
import '../../domain/entities/scene_filter.dart';
import '../../domain/entities/scene_saved_filter_config.dart';
import '../widgets/tagger/tagger_result.dart';

enum TaggerMode { currentPage, randomUnorganized }

/// Result of saving a scene's selected stash-box match.
sealed class TaggerApplyOutcome {
  const TaggerApplyOutcome();
}

/// The match was saved and the scene left the result list.
final class TaggerApplySaved extends TaggerApplyOutcome {
  const TaggerApplySaved();
}

/// Saving failed; [pendingPerformer] names the performer being created.
final class TaggerApplyFailed extends TaggerApplyOutcome {
  const TaggerApplyFailed(this.error, this.pendingPerformer);
  final Object error;
  final String? pendingPerformer;
}

/// Nothing happened, or the result was replaced while saving.
final class TaggerApplySkipped extends TaggerApplyOutcome {
  const TaggerApplySkipped();
}

/// Owns the scene tagger's settings, scene list and scrape runs.
///
/// The page owns focus, scrolling and messages; it listens to this controller
/// and must [dispose] it. [readQuery] supplies the current search text.
class SceneTaggerController extends ChangeNotifier {
  SceneTaggerController({
    required this.sceneRepository,
    required this.scrapeRepository,
    required this.performers,
    required this.prefs,
    required String? profileId,
    required this.readQuery,
    required this.onPerformersCreated,
  }) : _settingsKey = 'scene_tagger_settings_${profileId ?? 'default'}' {
    _restoreSettings();
    if (_mode == TaggerMode.currentPage) {
      unawaited(Future.microtask(_loadScenes));
    } else {
      _loadingScenes = false;
    }
  }

  static const pageSizeOptions = [10, 25, 50, 100];

  final GraphQLSceneRepository sceneRepository;
  final GraphQLSceneScrapeRepository scrapeRepository;
  final GraphQLPerformerRepository performers;
  final SharedPreferencesWithCache prefs;
  final String Function() readQuery;
  final VoidCallback onPerformersCreated;
  final String _settingsKey;

  bool _disposed = false;
  List<Scene> _scenes = [];
  // Index matches as they arrive instead of filtering the whole run per scrape.
  final List<Scene> _randomMatches = [];
  bool _hideUnmatched = true;
  int _loadGeneration = 0;
  final Map<String, TaggerResult> _results = {};
  final Map<String, int> _selectedMatchIndexes = {};
  final Set<String> _expandedSceneIds = <String>{};
  final Set<String> _savingSceneIds = <String>{};
  TaggerMode _mode = TaggerMode.currentPage;
  int _page = 1;
  int _pageSize = 25;
  int _totalSceneCount = 0;
  String? _sort = 'date';
  bool _descending = true;
  SceneFilter _filter = SceneFilter.empty();
  OrganizedFilter _organized = OrganizedFilter.all;
  String? _endpoint;
  bool _loadingScenes = true;
  bool _scraping = false;
  bool _stopRequested = false;
  bool _configExpanded = true;
  int _scrapedCount = 0;
  ({Object error, Future<void> Function() retry})? _loadError;
  String? _activePreviewSceneId;

  TaggerMode get mode => _mode;
  bool get hideUnmatched => _hideUnmatched;
  bool get configExpanded => _configExpanded;
  int get page => _page;
  int get pageSize => _pageSize;
  String? get sort => _sort;
  bool get descending => _descending;
  SceneFilter get filter => _filter;
  OrganizedFilter get organized => _organized;
  String? get endpoint => _endpoint;
  bool get loadingScenes => _loadingScenes;
  bool get scraping => _scraping;
  bool get hasScenes => _scenes.isNotEmpty;
  int get sceneCount => _scenes.length;
  int get scrapedCount => _scrapedCount;
  ({Object error, Future<void> Function() retry})? get loadError => _loadError;
  String? get activePreviewSceneId => _activePreviewSceneId;
  TaggerResult? resultFor(String sceneId) => _results[sceneId];
  bool isExpanded(String sceneId) => _expandedSceneIds.contains(sceneId);
  bool isSaving(String sceneId) => _savingSceneIds.contains(sceneId);

  List<Scene> get visibleScenes =>
      _mode == TaggerMode.randomUnorganized && _hideUnmatched
      ? _randomMatches
      : _scenes;

  int get totalPages {
    if (_totalSceneCount <= 0) return 1;
    return (_totalSceneCount + _pageSize - 1) ~/ _pageSize;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _update([VoidCallback? change]) {
    if (_disposed) return;
    change?.call();
    notifyListeners();
  }

  void _restoreSettings() {
    final raw = prefs.getString(_settingsKey);
    if (raw == null) return;
    try {
      final settings = jsonDecode(raw) as Map<String, dynamic>;
      _filter = SceneFilter.fromJson(
        settings['filter'] as Map<String, dynamic>,
      );
      _organized = OrganizedFilter.fromBool(settings['organized'] as bool?);
      _mode = TaggerMode.values.byName(settings['mode'] as String);
      _hideUnmatched = settings['hideUnmatched'] as bool;
      _configExpanded = settings['configExpanded'] as bool;
      final size = settings['pageSize'];
      if (pageSizeOptions.contains(size)) _pageSize = size as int;
      _sort = settings['sort'] as String?;
      _descending = settings['descending'] as bool;
      _endpoint = settings['endpoint'] as String?;
    } on Object catch (error, stackTrace) {
      // Invalid saved criteria can throw cast errors as well as format errors.
      AppLogStore.instance.addError(
        'restoreSettings',
        error,
        stackTrace,
        source: 'scene_tagger_controller',
      );
    }
  }

  Future<void> _saveSettings() async {
    final filter = _filter.toJson()
      ..remove('searchQuery')
      ..removeWhere((_, value) => value == null);
    await prefs.setString(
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
        'endpoint': _endpoint,
      }),
    );
  }

  void _changeSettings(VoidCallback change, {bool reload = true}) {
    _update(change);
    unawaited(_saveSettings());
    if (reload) this.reload();
  }

  void setMode(TaggerMode value) => _changeSettings(() => _mode = value);
  void setPageSize(int value) => _changeSettings(() => _pageSize = value);
  void setSort(String? value) => _changeSettings(() => _sort = value);
  void setDescending(bool value) => _changeSettings(() => _descending = value);
  void setEndpoint(String? value) =>
      _changeSettings(() => _endpoint = value, reload: false);
  void toggleConfigExpanded() =>
      _changeSettings(() => _configExpanded = !_configExpanded, reload: false);

  void setHideUnmatched(bool hide) => _changeSettings(() {
    _hideUnmatched = hide;
    if (hide && _results[_activePreviewSceneId]?.matches?.isNotEmpty != true) {
      _activePreviewSceneId = null;
    }
  }, reload: false);

  /// Applies a saved preset's sort, filter and page size; the caller applies
  /// its search text before this reloads.
  void applyPreset(SceneSavedFilterConfig preset) => _changeSettings(() {
    _sort = preset.sort ?? _sort;
    _descending = preset.descending;
    _filter = preset.filter;
    if (preset.perPage != null && pageSizeOptions.contains(preset.perPage)) {
      _pageSize = preset.perPage!;
    }
  });

  Future<void> applyFilter(SceneFilter filter, OrganizedFilter organized) {
    _filter = filter;
    _organized = organized;
    reload();
    return _saveSettings();
  }

  void toggleExpanded(String sceneId) => _update(() {
    if (!_expandedSceneIds.remove(sceneId)) _expandedSceneIds.add(sceneId);
  });

  void setCreatePerformers(String sceneId, bool create) =>
      _update(() => _results[sceneId]?.createPerformers = create);

  void selectMatch(String sceneId, int index) => _update(() {
    _results[sceneId]?.createPerformers = false;
    _selectedMatchIndexes[sceneId] = index;
  });

  void setActivePreview(String? sceneId) =>
      _update(() => _activePreviewSceneId = sceneId);

  void requestStop() => _update(() => _stopRequested = true);

  void _resetResults() {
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
    _update(() {
      _loadingScenes = true;
      _resetResults();
    });

    try {
      final query = readQuery().trim();
      final scenePage = await sceneRepository.findScenesPage(
        page: _page,
        perPage: _pageSize,
        filter: query.isEmpty ? null : query,
        sort: _sort,
        descending: _descending,
        organized: _organized.toBool() ?? _filter.organized,
        sceneFilter: _filter,
      );
      if (generation != _loadGeneration) return;
      _update(() {
        _scenes = scenePage.scenes;
        _totalSceneCount = scenePage.totalCount;
      });
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'loadScenes',
        error,
        stackTrace,
        source: 'scene_tagger_controller',
      );
      if (generation != _loadGeneration) return;
      _update(() => _loadError = (error: error, retry: _loadScenes));
    } finally {
      if (generation == _loadGeneration) {
        _update(() => _loadingScenes = false);
      }
    }
  }

  void _clearRandomModeList() => _update(() {
    _loadGeneration++;
    _loadingScenes = false;
    _resetResults();
    _scenes = [];
    _page = 1;
    _totalSceneCount = 0;
  });

  /// Reloads the current page, or clears a random run's list.
  void reload({bool resetPage = true}) {
    if (resetPage) _page = 1;
    if (_mode == TaggerMode.currentPage) {
      unawaited(_loadScenes());
    } else {
      _clearRandomModeList();
    }
  }

  void goToPage(int page) {
    if (_loadingScenes || page < 1 || page > totalPages) return;
    _update(() => _page = page);
    unawaited(_loadScenes());
  }

  Future<void> startTagging(String stashBoxEndpoint) => switch (_mode) {
    TaggerMode.currentPage => _startCurrentPageTagging(stashBoxEndpoint),
    TaggerMode.randomUnorganized => _startRandomUnorganizedTagging(
      stashBoxEndpoint,
    ),
  };

  Future<void> _startCurrentPageTagging(String stashBoxEndpoint) async {
    if (_scraping || _scenes.isEmpty) return;
    _update(() {
      _scraping = true;
      _stopRequested = false;
      _resetResults();
    });

    for (final scene in _scenes) {
      if (_stopRequested) break;
      try {
        final matches = await scrapeRepository.scrapeSingleScene(
          stashBoxEndpoint: stashBoxEndpoint,
          sceneId: scene.id,
        );
        if (_disposed) return;
        _update(() {
          _results[scene.id] = TaggerResult.matches(matches, stashBoxEndpoint);
          _selectedMatchIndexes[scene.id] = 0;
          _scrapedCount += 1;
        });
      } on Exception catch (error, stackTrace) {
        AppLogStore.instance.addError(
          'startCurrentPageTagging',
          error,
          stackTrace,
          source: 'scene_tagger_controller',
        );
        if (_disposed) return;
        _update(() {
          _results[scene.id] = TaggerResult.error(error.toString());
          _scrapedCount += 1;
        });
      }
    }

    _finishScraping();
  }

  Future<void> _startRandomUnorganizedTagging(String stashBoxEndpoint) async {
    if (_scraping) return;
    _update(() {
      _scraping = true;
      _stopRequested = false;
      _resetResults();
      _scenes = [];
    });

    final randomSort = 'random_${DateTime.now().microsecondsSinceEpoch}';

    try {
      var page = 1;
      while (!_stopRequested) {
        final candidates = await sceneRepository.findScenes(
          page: page,
          perPage: _pageSize,
          sort: randomSort,
          descending: true,
          organized: false,
          sceneFilter: SceneFilter.empty(),
        );
        if (_disposed || _stopRequested || candidates.isEmpty) break;

        for (final scene in candidates) {
          if (_stopRequested) break;
          try {
            final matches = await scrapeRepository.scrapeSingleScene(
              stashBoxEndpoint: stashBoxEndpoint,
              sceneId: scene.id,
            );
            if (_disposed) return;
            _update(() {
              _scrapedCount += 1;
              _scenes.add(scene);
              _results[scene.id] = TaggerResult.matches(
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
              source: 'scene_tagger_controller',
            );
            if (_disposed) return;
            _update(() {
              _scrapedCount += 1;
              _scenes.add(scene);
              _results[scene.id] = TaggerResult.error(error.toString());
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
        source: 'scene_tagger_controller',
      );
      if (_disposed) return;
      _update(
        () => _loadError = (
          error: error,
          retry: () => _startRandomUnorganizedTagging(stashBoxEndpoint),
        ),
      );
    }

    _finishScraping();
  }

  void _finishScraping() => _update(() {
    _scraping = false;
    _stopRequested = false;
  });

  /// Removes [sceneId] and returns the id of the scene that followed it.
  String? removeScene(String sceneId) {
    final visible = visibleScenes;
    final index = visible.indexWhere((scene) => scene.id == sceneId);
    final next = index >= 0 && index + 1 < visible.length
        ? visible[index + 1].id
        : null;
    _update(() {
      if (_mode == TaggerMode.randomUnorganized) {
        _scenes.removeWhere((scene) => scene.id == sceneId);
        _randomMatches.removeWhere((scene) => scene.id == sceneId);
      } else {
        _scenes = _scenes.where((scene) => scene.id != sceneId).toList();
      }
      _results.remove(sceneId);
      _selectedMatchIndexes.remove(sceneId);
      _expandedSceneIds.remove(sceneId);
      if (_activePreviewSceneId == sceneId) _activePreviewSceneId = null;
    });
    return next;
  }

  /// The selected match index for [sceneId], clamped to [matches].
  int selectedMatchIndex(String sceneId, List<Object?>? matches) {
    final available = matches?.length ?? 0;
    if (available <= 1) return 0;
    final current = _selectedMatchIndexes[sceneId] ?? 0;
    if (current < 0) return 0;
    if (current >= available) return available - 1;
    return current;
  }

  /// Saves the selected match for [scene].
  ///
  /// On [TaggerApplySaved] the scene is still listed; the caller removes it
  /// with [removeScene] once it has anchored scrolling.
  Future<TaggerApplyOutcome> applySelected(Scene scene) async {
    final result = _results[scene.id];
    final matches = result?.matches;
    if (matches == null || matches.isEmpty) return const TaggerApplySkipped();
    final scraped = matches[selectedMatchIndex(scene.id, matches)];
    if (_savingSceneIds.contains(scene.id)) return const TaggerApplySkipped();
    _update(() => _savingSceneIds.add(scene.id));

    String? pendingPerformer;
    try {
      final performerIds = _storedIds(
        scraped.performers.map((p) => p.storedId),
      );
      if (result!.createPerformers) {
        for (final performer in unmatchedPerformers(scraped).toSet()) {
          pendingPerformer = performerLabel(performer);
          final id = await performers.resolveOrCreateScrapedPerformer(
            performer,
            endpoint: result.endpoint!,
          );
          performerIds.add(id);
          pendingPerformer = null;
        }
        if (!_disposed) onPerformersCreated();
      }
      await scrapeRepository.saveScrapedScene(
        sceneId: scene.id,
        scraped: scraped,
        mergeValues: true,
        tagIds: _storedIds(scraped.tags.map((t) => t.storedId))
            .toList(growable: false),
        performerIds: performerIds.toList(growable: false),
      );
      if (_disposed || !identical(_results[scene.id], result)) {
        return const TaggerApplySkipped();
      }
      return const TaggerApplySaved();
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'applySelectedScrapedScene',
        error,
        stackTrace,
        source: 'scene_tagger_controller',
      );
      if (_disposed || !identical(_results[scene.id], result)) {
        return const TaggerApplySkipped();
      }
      return TaggerApplyFailed(error, pendingPerformer);
    } finally {
      _update(() => _savingSceneIds.remove(scene.id));
    }
  }

  static Set<String> _storedIds(Iterable<String?> ids) => {
    for (final id in ids)
      if (id != null && id.trim().isNotEmpty) id.trim(),
  };
}
