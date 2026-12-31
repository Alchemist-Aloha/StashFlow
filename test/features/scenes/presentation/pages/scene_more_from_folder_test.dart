import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/domain/entities/criterion.dart';
import 'package:stash_app_flutter/core/presentation/providers/detail_strip_order.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/presentation/widgets/detail_page_scroll_view.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/gallery_details_provider.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene_filter.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/entity_media_grid_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scene_details_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/entity_media_filter_scope.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_details_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_strip.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../../../helpers/test_helpers.dart';
import '../../../../support/preferences_fixture.dart';

Scene _scene(String id) => Scene(
  id: id,
  title: 'Scene $id',
  path: '/media/a (1)/$id.mp4',
  // Long enough to push the related sections far below the viewport.
  details: List.filled(40, 'Line').join('\n'),
  date: DateTime(2024),
  rating100: null,
  oCounter: 0,
  organized: false,
  interactive: false,
  resumeTime: 0,
  playCount: 0,
  playDuration: 0,
  files: const [],
  paths: const ScenePaths(screenshot: null, preview: null, stream: null),
  urls: const [],
  studioId: null,
  studioName: null,
  studioImagePath: null,
  performerIds: const [],
  performerNames: const [],
  performerImagePaths: const [],
  tagIds: [for (var i = 0; i < 30; i++) 't$i'],
  tagNames: [for (var i = 0; i < 30; i++) 'Tag number $i'],
);

void main() {
  test('parent folder handles both separators', () {
    expect(sceneParentFolder('/media/a/1.mp4'), '/media/a');
    expect(sceneParentFolder(r'C:\media\1.mp4'), r'C:\media');
    expect(sceneParentFolder('1.mp4'), isNull);
    expect(sceneParentFolder(null), isNull);
  });

  test('folder query matches only direct children', () {
    RegExp patternFor(String folder) {
      final path = sceneFilterForEntityMedia(
        filter: SceneFilter.empty(),
        kind: EntityMediaFilterKind.folder,
        entityId: folder,
      ).path!;
      expect(path.modifier, CriterionModifier.matchesRegex);
      return RegExp(path.value);
    }

    final unix = patternFor('/media/a (1)');
    expect(unix.hasMatch('/media/a (1)/x.mp4'), isTrue);
    expect(unix.hasMatch('/media/a (1)/sub/x.mp4'), isFalse);
    expect(unix.hasMatch('/media/a (1)b/x.mp4'), isFalse);
    expect(unix.hasMatch('/other/media/a (1)/x.mp4'), isFalse);

    final windows = patternFor(r'C:\media');
    expect(windows.hasMatch(r'C:\media\x.mp4'), isTrue);
    expect(windows.hasMatch(r'C:\media\sub\x.mp4'), isFalse);
  });

  testWidgets('the folder strip is last and loads only once scrolled near', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Skips the first-run tip, which would cover the page.
    seedPreferences({'tip_scene_details_pending': false});
    final prefs = await openPreferences();
    final repo = MockGraphQLSceneRepository()
      ..withData([_scene('1'), _scene('2'), _scene('3')]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sceneRepositoryProvider.overrideWithValue(repo),
          sceneGalleriesProvider.overrideWith((ref, arg) => const []),
        ],
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.buildTheme(Brightness.dark, Colors.teal),
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const SceneDetailsPage(sceneId: '1'),
              ),
              GoRoute(
                path: '/scenes/folder/media',
                builder: (_, state) => EntityMediaGridPage(
                  entityId: state.uri.queryParameters['path']!,
                  filterKind: EntityMediaFilterKind.folder,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    bool requested() =>
        repo.findSceneCalls.any((call) => call.sceneFilter?.path != null);
    expect(requested(), isFalse);

    final list = find.byType(DetailPageScrollView);
    for (var i = 0; i < 10; i++) {
      await tester.drag(list, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    expect(requested(), isTrue);
    expect(find.text('More From This Folder'), findsOneWidget);
    final strip = tester.widget<SceneStrip>(find.byType(SceneStrip));
    expect(strip.scenes.map((scene) => scene.id), ['2', '3']);
    expect(
      tester.widget<DetailPageScrollView>(list).children.last.key,
      const ValueKey('scene_more_from_folder'),
    );

    // The user's order applies to the open page.
    await ProviderScope.containerOf(tester.element(list))
        .read(detailStripOrderProvider(DetailStripPage.scene).notifier)
        .reorder(3, 0);
    await tester.pumpAndSettle();
    final sections = tester.widget<DetailPageScrollView>(list).children;
    // Then studio and galleries; the scene has no performers.
    expect(
      sections[sections.length - 3].key,
      const ValueKey('scene_more_from_folder'),
    );

    final stripFilter = repo.lastFindScenesSceneFilter;
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();
    final page = tester.widget<EntityMediaGridPage>(
      find.byType(EntityMediaGridPage),
    );
    expect(page.entityId, '/media/a (1)');
    expect(repo.lastFindScenesPerPage, 30);
    expect(repo.lastFindScenesSort, 'path');
    expect(repo.lastFindScenesDescending, isFalse);
    expect(repo.lastFindScenesSceneFilter, stripFilter);
  });
}
