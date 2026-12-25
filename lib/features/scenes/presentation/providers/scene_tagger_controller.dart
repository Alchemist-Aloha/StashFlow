import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/domain/entities/filter_options.dart';
import '../../../../core/domain/entities/scraped/scraped_performer.dart';
import '../../../../core/domain/entities/scraped/scraped_scene.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../performers/data/repositories/graphql_performer_repository.dart';
import '../../data/repositories/graphql_scene_repository.dart';
import '../../domain/entities/scene.dart';
import '../../domain/entities/scene_filter.dart';
import '../../domain/entities/scene_saved_filter_config.dart';

/// One scene's review state, retained even when its card scrolls offscreen.
/// The scraper identity belongs to the match, not the current dropdown value.
class TaggerResult {
  TaggerResult._matches(this.matches, this._endpoint) : error = null;
  TaggerResult._error(this.error, this._endpoint) : matches = const [];

  final String _endpoint;
  final List<ScrapedScene> matches;
  final String? error;
  int _selectedIndex = 0;
  bool _createPerformers = false;
  bool _expanded = false;

  int get selectedIndex => _selectedIndex;
  bool get expanded => _expanded;
  bool get createPerformers => _createPerformers;
  ScrapedScene? get selected =>
      matches.isEmpty ? null : matches[_selectedIndex];

  String get unmatchedNames {
    final match = selected;
    if (match == null) return '';
    return _unmatchedPerformers(match).map(_performerLabel).toSet().join(', ');
  }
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

/// The source of scenes to review. Only the current page loads automatically.
enum TaggerMode { currentPage, randomUnorganized }

/// A save completion that still belongs to the active review.
sealed class TaggerApplyOutcome {
  const TaggerApplyOutcome();
}

/// The saved scene has been removed from the review.
final class TaggerApplySaved extends TaggerApplyOutcome {
  const TaggerApplySaved();
}

/// The match remains selected for retry. [pendingPerformer] identifies a
/// performer whose creation failed before the scene could be saved.
final class TaggerApplyFailed extends TaggerApplyOutcome {
  const TaggerApplyFailed(this.error, this.pendingPerformer);
  final Exception error;
  final String? pendingPerformer;
}

/// Page-scoped tagging workflow. The owning page disposes this controller and
/// handles focus, navigation and localization. Repository readers are evaluated
/// once per operation so an in-flight run keeps its original server client.
class SceneTaggerController extends ChangeNotifier {
  SceneTaggerController({
    required this._readScenes,
    required this._readPerformers,
    required this._onPerformersCreated,
    required this._readQuery,
    required this._preferences,
    required String? profileId,
  }) : _settingsKey = 'scene_tagger_settings_${profileId ?? 'default'}' {
    _restoreSettings();
    _loadingScenes = _mode == TaggerMode.currentPage;
    if (_loadingScenes) unawaited(Future.microtask(_loadScenes));
  }

  static const pageSizeOptions = [10, 25, 50, 100];

  final GraphQLSceneRepository Function() _readScenes;
  final GraphQLPerformerRepository Function() _readPerformers;
  final VoidCallback _onPerformersCreated;
  final String Function() _readQuery;
  final SharedPreferencesWithCache _preferences;
  final String _settingsKey;

  TaggerMode _mode = TaggerMode.currentPage;
  bool _hideUnmatched = true;
  bool _configExpanded = true;
  int _pageSize = 25;
  String? _sort = 'date';
  bool _descending = true;
  SceneFilter _filter = SceneFilter.empty();
  OrganizedFilter _organized = OrganizedFilter.all;
  String? _endpoint;

  bool _disposed = false;
  int _generation = 0;
  int _page = 1;
  int _totalSceneCount = 0;
  late bool _loadingScenes;
  bool _scraping = false;
  bool _stopRequested = false;
  int _scrapedCount = 0;
  ({Exception error, Future<void> Function() retry})? _loadError;
  List<Scene> _scenes = [];
  // Index matches as they arrive rather than refiltering each time.
  final List<Scene> _randomMatches = [];
  final Map<String, TaggerResult> _results = {};
  final _savingSceneIds = <String>{};
  String? _activePreviewSceneId;
  String? _nextSceneId;

  TaggerMode get mode => _mode;
  bool get hideUnmatched => _hideUnmatched;
  bool get configExpanded => _configExpanded;
  int get pageSize => _pageSize;
  String? get sort => _sort;
  bool get descending => _descending;
  SceneFilter get filter => _filter;
  OrganizedFilter get organized => _organized;
  String? get endpoint => _endpoint;
  int get page => _page;
  int get totalPages => _totalSceneCount <= 0
      ? 1
      : (_totalSceneCount + _pageSize - 1) ~/ _pageSize;
  bool get loadingScenes => _loadingScenes;
  bool get scraping => _scraping;
  int get sceneCount => _scenes.length;
  int get scrapedCount => _scrapedCount;
  ({Exception error, Future<void> Function() retry})? get loadError =>
      _loadError;
  String? get activePreviewSceneId => _activePreviewSceneId;
  String? get nextSceneId => _nextSceneId;
  TaggerResult? resultFor(String sceneId) => _results[sceneId];
  bool isSaving(String sceneId) => _savingSceneIds.contains(sceneId);

  List<Scene> get visibleScenes =>
      _mode == TaggerMode.randomUnorganized && _hideUnmatched
      ? _randomMatches
      : _scenes;

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }

  void _restoreSettings() {
    final raw = _preferences.getString(_settingsKey);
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

  Future<void> _saveSettings({bool reloadScenes = true}) {
    if (reloadScenes) {
      reload();
    } else {
      notifyListeners();
    }
    final filter = _filter.toJson()
      ..remove('searchQuery')
      ..removeWhere((_, value) => value == null);
    return _preferences.setString(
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

  void setMode(TaggerMode value) {
    _mode = value;
    unawaited(_saveSettings());
  }

  void setPageSize(int value) {
    _pageSize = value;
    unawaited(_saveSettings());
  }

  void setSort(String? value) {
    _sort = value;
    unawaited(_saveSettings());
  }

  void setDescending(bool value) {
    _descending = value;
    unawaited(_saveSettings());
  }

  void setEndpoint(String? value) {
    _endpoint = value;
    unawaited(_saveSettings(reloadScenes: false));
  }

  void toggleConfigExpanded() {
    _configExpanded = !_configExpanded;
    unawaited(_saveSettings(reloadScenes: false));
  }

  void setHideUnmatched(bool hide) {
    _hideUnmatched = hide;
    if (hide && _results[_activePreviewSceneId]?.selected == null) {
      _activePreviewSceneId = null;
    }
    unawaited(_saveSettings(reloadScenes: false));
  }

  /// The search field is transient; the page fills it before applying a preset.
  void applyPreset(SceneSavedFilterConfig preset) {
    _sort = preset.sort ?? _sort;
    _descending = preset.descending;
    _filter = preset.filter;
    if (pageSizeOptions.contains(preset.perPage)) _pageSize = preset.perPage!;
    unawaited(_saveSettings());
  }

  Future<void> applyFilter(SceneFilter filter, OrganizedFilter organized) {
    _filter = filter;
    _organized = organized;
    return _saveSettings();
  }

  void _resetReview() {
    _generation++;
    _nextSceneId = null;
    _loadError = null;
    _results.clear();
    _randomMatches.clear();
    _activePreviewSceneId = null;
    _scrapedCount = 0;
    _scraping = false;
    _stopRequested = false;
  }

  /// Refresh the current search, or clear a random run without restarting it.
  void reload({bool resetPage = true}) {
    if (resetPage) _page = 1;
    if (_mode == TaggerMode.currentPage) {
      unawaited(_loadScenes());
    } else {
      _resetReview();
      _loadingScenes = false;
      _scenes = [];
      _page = 1;
      _totalSceneCount = 0;
      notifyListeners();
    }
  }

  void goToPage(int page) {
    if (_loadingScenes || page < 1 || page > totalPages) return;
    _page = page;
    unawaited(_loadScenes());
  }

  Future<void> _loadScenes() async {
    if (_disposed) return;
    _resetReview();
    final generation = _generation;
    _loadingScenes = true;
    notifyListeners();
    try {
      final query = _readQuery().trim();
      final scenePage = await _readScenes().findScenesPage(
        page: _page,
        perPage: _pageSize,
        filter: query.isEmpty ? null : query,
        sort: _sort,
        descending: _descending,
        organized: _organized.toBool() ?? _filter.organized,
        sceneFilter: _filter,
      );
      if (generation != _generation) return;
      _scenes = scenePage.scenes;
      _totalSceneCount = scenePage.totalCount;
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'loadScenes',
        error,
        stackTrace,
        source: 'scene_tagger_controller',
      );
      if (generation != _generation) return;
      _loadError = (error: error, retry: _loadScenes);
    } finally {
      if (generation == _generation) {
        _loadingScenes = false;
        notifyListeners();
      }
    }
  }

  /// Stop between scenes without discarding an already requested match.
  void requestStop() => _stopRequested = true;

  /// Scrape the current page or successive batches in one stable random order.
  Future<void> startTagging(String endpoint) async {
    final random = _mode == TaggerMode.randomUnorganized;
    if (_scraping || _loadingScenes || (!random && _scenes.isEmpty)) return;
    _resetReview();
    final generation = _generation;
    _scraping = true;
    if (random) _scenes = [];
    notifyListeners();

    final repository = _readScenes();
    final randomSort = random
        ? 'random_${DateTime.now().microsecondsSinceEpoch}'
        : null;
    try {
      for (var page = 1; !_stopRequested; page++) {
        final batch = random
            ? await repository.findScenes(
                page: page,
                perPage: _pageSize,
                sort: randomSort,
                descending: true,
                organized: false,
                sceneFilter: SceneFilter.empty(),
              )
            : _scenes;
        if (generation != _generation || batch.isEmpty) break;
        for (final scene in batch) {
          if (_stopRequested) break;
          final result = await _scrape(repository, scene, endpoint);
          if (generation != _generation) return;
          _results[scene.id] = result;
          _scrapedCount++;
          if (random) {
            _scenes.add(scene);
            if (result.matches.isNotEmpty) _randomMatches.add(scene);
          }
          notifyListeners();
        }
        if (!random) break;
      }
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'startTagging',
        error,
        stackTrace,
        source: 'scene_tagger_controller',
      );
      if (generation != _generation) return;
      _loadError = (error: error, retry: () => startTagging(endpoint));
    } finally {
      if (generation == _generation) {
        _scraping = false;
        _stopRequested = false;
        notifyListeners();
      }
    }
  }

  Future<TaggerResult> _scrape(
    GraphQLSceneRepository repository,
    Scene scene,
    String endpoint,
  ) async {
    try {
      final matches = await repository.scrapeSingleScene(
        stashBoxEndpoint: endpoint,
        sceneId: scene.id,
      );
      return TaggerResult._matches(matches, endpoint);
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'scrapeSingleScene',
        error,
        stackTrace,
        source: 'scene_tagger_controller',
      );
      return TaggerResult._error(error.toString(), endpoint);
    }
  }

  void stopPreview() {
    if (_activePreviewSceneId == null) return;
    _activePreviewSceneId = null;
    notifyListeners();
  }

  void activatePreview(String sceneId) {
    _activePreviewSceneId = sceneId;
    notifyListeners();
  }

  void toggleExpanded(String sceneId) {
    final result = _results[sceneId]!;
    result._expanded = !result.expanded;
    notifyListeners();
  }

  void selectMatch(String sceneId, int index) {
    if (isSaving(sceneId)) return;
    final result = _results[sceneId]!;
    result._selectedIndex = index;
    result._createPerformers = false;
    notifyListeners();
  }

  void setCreatePerformers(String sceneId, bool create) {
    if (isSaving(sceneId)) return;
    _results[sceneId]!._createPerformers = create;
    notifyListeners();
  }

  void skip(String sceneId) {
    if (isSaving(sceneId)) return;
    _removeScene(sceneId);
    notifyListeners();
  }

  void _removeScene(String sceneId) {
    final visible = visibleScenes;
    final index = visible.indexWhere((scene) => scene.id == sceneId);
    _nextSceneId = index >= 0 && index + 1 < visible.length
        ? visible[index + 1].id
        : null;
    if (_mode == TaggerMode.randomUnorganized) {
      _scenes.removeWhere((scene) => scene.id == sceneId);
      _randomMatches.removeWhere((scene) => scene.id == sceneId);
    } else {
      // A current-page scan can still be iterating the original list.
      _scenes = _scenes.where((scene) => scene.id != sceneId).toList();
    }
    _results.remove(sceneId);
    if (_activePreviewSceneId == sceneId) _activePreviewSceneId = null;
  }

  /// Lock just this scene during save. A null outcome means no action was
  /// possible or the user has already replaced the review that started it.
  Future<TaggerApplyOutcome?> applySelected(String sceneId) async {
    final result = _results[sceneId];
    final scraped = result?.selected;
    if (result == null || scraped == null || !_savingSceneIds.add(sceneId)) {
      return null;
    }
    notifyListeners();

    String? pendingPerformer;
    try {
      final scenes = _readScenes();
      final performerIds = _storedIds(
        scraped.performers.map((p) => p.storedId),
      );
      if (result.createPerformers) {
        final performers = _readPerformers();
        for (final performer in _unmatchedPerformers(scraped).toSet()) {
          pendingPerformer = _performerLabel(performer);
          final id = await performers.resolveOrCreateScrapedPerformer(
            performer,
            endpoint: result._endpoint,
          );
          performerIds.add(id);
          pendingPerformer = null;
        }
        if (!_disposed) _onPerformersCreated();
      }
      await scenes.saveScrapedScene(
        sceneId: sceneId,
        scraped: scraped,
        mergeValues: true,
        tagIds: _storedIds(scraped.tags.map((t) => t.storedId))
            .toList(growable: false),
        performerIds: performerIds.toList(growable: false),
      );
      if (_disposed || !identical(_results[sceneId], result)) return null;
      _removeScene(sceneId);
      return const TaggerApplySaved();
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'applySelectedScrapedScene',
        error,
        stackTrace,
        source: 'scene_tagger_controller',
      );
      if (_disposed || !identical(_results[sceneId], result)) return null;
      return TaggerApplyFailed(error, pendingPerformer);
    } finally {
      _savingSceneIds.remove(sceneId);
      if (!_disposed) notifyListeners();
    }
  }

  static Set<String> _storedIds(Iterable<String?> ids) => {
    for (final id in ids)
      if (id != null && id.trim().isNotEmpty) id.trim(),
  };
}
