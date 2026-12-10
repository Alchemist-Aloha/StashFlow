import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene_deduplication.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene_filter.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';
import 'package:stash_app_flutter/features/scenes/domain/models/scraper.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scenes_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import 'helpers/test_helpers.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/one_time_tips.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_onboarding_dialogs.dart';
import 'package:stash_app_flutter/core/domain/entities/scraped/scraped_scene.dart';

class FakeGraphQLSceneRepository extends Fake
    implements GraphQLSceneRepository {
  final List<Scene> _scenes;

  FakeGraphQLSceneRepository(this._scenes);

  @override
  Future<({List<Scene> scenes, int totalCount})> findScenesPage({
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
  }) async {
    final result = await findScenes(
      page: page,
      perPage: perPage,
      filter: filter,
      sort: sort,
      descending: descending,
      organized: organized,
      performerFavorite: performerFavorite,
      performerId: performerId,
      studioId: studioId,
      tagId: tagId,
      sceneFilter: sceneFilter,
    );
    return (scenes: result, totalCount: result.length);
  }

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
  }) async {
    if (filter == null || filter.isEmpty) return _scenes;
    return _scenes
        .where(
          (scene) => scene.title.toLowerCase().contains(filter.toLowerCase()),
        )
        .toList();
  }

  @override
  Future<Scene> getSceneById(String id, {bool refresh = false}) async {
    return _scenes.firstWhere((scene) => scene.id == id);
  }

  @override
  Future<void> updateSceneRating(String id, int rating100) async {}

  @override
  Future<void> incrementSceneOCounter(String id) async {}

  @override
  Future<void> incrementScenePlayCount(String id) async {}

  @override
  Future<void> saveSceneActivity(
    String id, {
    double? resumeTime,
    double? playDuration,
  }) async {}

  @override
  Future<SceneMarker> createSceneMarker({
    required String sceneId,
    required String title,
    double seconds = 0,
    double? endSeconds,
    String? primaryTagId,
    List<String> tagIds = const [],
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteSceneMarker(String markerId) async {}

  @override
  Future<List<Scraper>> listScrapers({required List<String> types}) async => [];

  @override
  Future<List<ScrapedScene>> scrapeSingleScene({
    String? scraperId,
    String? stashBoxEndpoint,
    String? sceneId,
    String? query,
  }) async => [];

  @override
  Future<ScrapedScene?> scrapeSceneURL(String url) async => null;

  @override
  Future<void> generatePhash(String sceneId) async {}

  @override
  Future<void> saveScrapedScene({
    required String sceneId,
    required ScrapedScene scraped,
    bool mergeValues = false,
    List<String>? performerIds,
    List<String>? tagIds,
    String? studioId,
  }) async {}

  @override
  Future<Map<String, List<Map<String, dynamic>>>> findPerformerCandidates(
    List<String> queries,
  ) async => {};

  @override
  Future<Map<String, List<Map<String, dynamic>>>> findTagCandidates(
    List<String> tags,
  ) async => {};

  @override
  Future<void> deleteScene(
    String id, {
    required bool deleteFile,
    bool deleteGenerated = true,
  }) async {}

  @override
  Future<List<SceneDuplicateGroup>> findDuplicateScenes({
    int distance = 0,
    double durationDiff = 1,
  }) async => [];

  @override
  Future<int> countScenesMissingPhash() async => 0;
}

FakeGraphQLSceneRepository _alphaRepo() => FakeGraphQLSceneRepository([
  Scene(
    id: 'scene-1',
    title: 'Alpha Scene',
    details: 'details',
    path: null,
    date: DateTime(2024, 1, 1),
    rating100: 80,
    oCounter: 0,
    organized: true,
    interactive: false,
    resumeTime: null,
    playCount: 1,
    playDuration: 0,
    files: const [],
    paths: const ScenePaths(screenshot: null, preview: null, stream: null),
    urls: const [],
    studioId: 'studio-1',
    studioName: 'Studio',
    studioImagePath: null,
    performerIds: const ['p1'],
    performerNames: const ['Performer'],
    performerImagePaths: const [null],
    tagIds: const ['t1'],
    tagNames: const ['Tag'],
  ),
]);

void main() {
  testWidgets('ScenesPage renders and filters with mock repository', (
    tester,
  ) async {
    final repo = _alphaRepo();

    await pumpTestWidget(
      tester,
      overrides: [sceneRepositoryProvider.overrideWithValue(repo)],
      child: const ScenesPage(),
    );

    await tester.pumpAndSettle();
    expect(find.text('Alpha Scene'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ScenesPage)))!;
    expect(find.text(l10n.common_no_items), findsOneWidget);
  });

  testWidgets('ScenesPage asks once for the view mode after first setup', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      OneTimeTip.sceneViewMode.key: true,
    });
    final prefs = await SharedPreferences.getInstance();

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(_alphaRepo())],
      child: const ScenesPage(),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SceneViewModeDialog), findsOneWidget);
    expect(prefs.getBool(OneTimeTip.sceneViewMode.key), isFalse);

    await tester.tap(find.byKey(const Key('scene-view-mode-feed')));
    // The feed keeps animating, so pump past the dialog exit instead of settling.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(SceneViewModeDialog), findsNothing);
    expect(prefs.getBool('scene_tiktok_layout'), isTrue);
  });

  testWidgets('ScenesPage shows the grid tip after the user keeps Grid', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      OneTimeTip.sceneViewMode.key: true,
      OneTimeTip.sceneGrid.key: true,
    });
    final prefs = await SharedPreferences.getInstance();

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(_alphaRepo())],
      child: const ScenesPage(),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('scene-view-mode-grid')));
    await tester.pumpAndSettle();

    expect(find.text('Browsing scenes'), findsOneWidget);
    expect(OneTimeTip.sceneGrid.isPending(prefs), isFalse);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(prefs.getBool('scene_tiktok_layout'), isNot(isTrue));
  });

  testWidgets('feed shows its gesture tip once', (tester) async {
    SharedPreferences.setMockInitialValues({
      'scene_tiktok_layout': true,
      OneTimeTip.sceneFeed.key: true,
    });
    final prefs = await SharedPreferences.getInstance();

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(_alphaRepo())],
      child: const ScenesPage(),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Using the feed'), findsOneWidget);
    expect(OneTimeTip.sceneFeed.isPending(prefs), isFalse);
  });

  testWidgets('ScenesPage does not prompt without the pending flag', (
    tester,
  ) async {
    await pumpTestWidget(
      tester,
      overrides: [sceneRepositoryProvider.overrideWithValue(_alphaRepo())],
      child: const ScenesPage(),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alpha Scene'), findsOneWidget);
    expect(find.byType(SceneViewModeDialog), findsNothing);
  });
}
