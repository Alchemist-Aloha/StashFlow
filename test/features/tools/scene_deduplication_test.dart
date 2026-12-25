import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene_deduplication.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scene_deduplication_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/tools/presentation/pages/tools_page.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../helpers/test_helpers.dart';

class _BatchDeleteRepository extends MockGraphQLSceneRepository {
  final requests = <List<String>>[];
  final gone = <String>{};
  final deletedIds = <String>[];
  int duplicateLoads = 0;

  @override
  Future<void> deleteScenes(
    List<String> ids, {
    required bool deleteFile,
    bool deleteGenerated = true,
  }) async {
    requests.add(ids);
    if (gone.any(ids.contains)) throw Exception('scene not found');
    deletedIds.addAll(ids);
  }

  @override
  Future<List<SceneDuplicateGroup>> findDuplicateScenes({
    int distance = 0,
    double durationDiff = 1,
  }) async {
    duplicateLoads++;
    return [
      for (final group in duplicateGroups)
        SceneDuplicateGroup(
          scenes: group.scenes
              .where(
                (scene) =>
                    !deletedIds.contains(scene.id) && !gone.contains(scene.id),
              )
              .toList(),
        ),
    ];
  }
}

void main() {
  late SharedPreferencesWithCache prefs;

  setUp(() async {
    seedPreferences({});
    prefs = await openPreferences();
  });

  test('selects all but largest file using Stash codec safety', () {
    final h264Small = duplicateScene(
      id: 'small',
      fileSize: 100,
      width: 1280,
      height: 720,
      videoCodec: 'h264',
    );
    final h264Large = duplicateScene(
      id: 'large',
      fileSize: 500,
      width: 1280,
      height: 720,
      videoCodec: 'h264',
    );
    final hevc = duplicateScene(
      id: 'hevc',
      fileSize: 50,
      width: 1280,
      height: 720,
      videoCodec: 'hevc',
    );

    final safe = selectDuplicateScenes(
      groups: [
        SceneDuplicateGroup(scenes: [h264Small, h264Large]),
        SceneDuplicateGroup(scenes: [h264Small, hevc]),
      ],
      mode: DuplicateSelectionMode.allButLargestFile,
      safeSelect: true,
    );
    expect(safe, {'small'});

    final unsafe = selectDuplicateScenes(
      groups: [
        SceneDuplicateGroup(scenes: [h264Small, hevc]),
      ],
      mode: DuplicateSelectionMode.allButLargestFile,
      safeSelect: false,
    );
    expect(unsafe, {'hevc'});
  });

  test('selects all but largest resolution and skips identical resolution', () {
    final small = duplicateScene(
      id: 'small',
      fileSize: 500,
      width: 1280,
      height: 720,
      videoCodec: 'h264',
    );
    final large = duplicateScene(
      id: 'large',
      fileSize: 100,
      width: 3840,
      height: 2160,
      videoCodec: 'h264',
    );
    final sameResolution = duplicateScene(
      id: 'same',
      fileSize: 50,
      width: 1280,
      height: 720,
      videoCodec: 'h264',
    );

    final selected = selectDuplicateScenes(
      groups: [
        SceneDuplicateGroup(scenes: [small, large]),
        SceneDuplicateGroup(scenes: [small, sameResolution]),
      ],
      mode: DuplicateSelectionMode.allButLargestResolution,
      safeSelect: true,
    );

    expect(selected, {'small'});
  });

  test('selects all but oldest and youngest by first file mod time', () {
    final old = duplicateScene(
      id: 'old',
      modTime: DateTime(2020),
      videoCodec: 'h264',
    );
    final young = duplicateScene(
      id: 'young',
      modTime: DateTime(2024),
      videoCodec: 'h264',
    );
    final middle = duplicateScene(
      id: 'middle',
      modTime: DateTime(2022),
      videoCodec: 'h264',
    );

    expect(
      selectDuplicateScenes(
        groups: [
          SceneDuplicateGroup(scenes: [old, middle, young]),
        ],
        mode: DuplicateSelectionMode.allButOldest,
        safeSelect: true,
      ),
      {'middle', 'young'},
    );
    expect(
      selectDuplicateScenes(
        groups: [
          SceneDuplicateGroup(scenes: [old, middle, young]),
        ],
        mode: DuplicateSelectionMode.allButYoungest,
        safeSelect: true,
      ),
      {'old', 'middle'},
    );
  });

  testWidgets('ToolsPage links to Scene Deduplication subpage', (tester) async {
    final router = GoRouter(
      initialLocation: '/tools',
      routes: [
        GoRoute(
          path: '/tools',
          builder: (context, state) => const ToolsPage(),
          routes: [
            GoRoute(
              path: 'scene-deduplication',
              builder: (context, state) =>
                  const Scaffold(body: Text('Dedup target')),
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );

    await tester.tap(find.text('Scene Deduplication'));
    await tester.pumpAndSettle();

    expect(find.text('Dedup target'), findsOneWidget);
  });

  testWidgets('SceneDeduplicationPage loads Stash default duplicate query', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..duplicateGroups = [
        SceneDuplicateGroup(
          scenes: [
            duplicateScene(id: 'a', fileSize: 200),
            duplicateScene(id: 'b', fileSize: 100),
          ],
        ),
      ]
      ..missingPhashCount = 3;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sceneRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hans',
          ),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          home: const SceneDeduplicationPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repo.lastDuplicateDistance, 0);
    expect(repo.lastDuplicateDurationDiff, 1);
    expect(repo.duplicateFetchCount, 1);
    expect(find.byIcon(Icons.warning_amber), findsOneWidget);
    expect(find.byKey(const ValueKey('duplicate_group_1')), findsOneWidget);
    expect(find.text('Scene a'), findsOneWidget);
    expect(find.text('Scene b'), findsOneWidget);
  });

  testWidgets(
    'deletes a batch in one request and recovers from a stale scene',
    (tester) async {
      final repo = _BatchDeleteRepository()
        ..duplicateGroups = [
          SceneDuplicateGroup(
            scenes: [
              duplicateScene(id: 'a', fileSize: 300, videoCodec: 'h264'),
              duplicateScene(id: 'b', fileSize: 200, videoCodec: 'h264'),
              duplicateScene(id: 'c', fileSize: 100, videoCodec: 'h264'),
            ],
          ),
        ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            sceneRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            home: const SceneDeduplicationPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('delete_selected_scenes')),
        findsNothing,
      );
      await tester.ensureVisible(find.text('Select'));
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All but largest file'));
      await tester.pumpAndSettle();
      final deleteSelected = find.byKey(
        const ValueKey('delete_selected_scenes'),
      );
      expect(deleteSelected, findsOneWidget);
      await tester.tap(deleteSelected);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Delete 2 scenes?'), findsOneWidget);
      repo.gone.add('c');
      await tester.tap(find.text('Delete metadata'));
      await tester.pumpAndSettle();

      expect(repo.requests, [
        ['b', 'c'],
      ]);
      expect(repo.deletedIds, isEmpty);
      expect(repo.duplicateLoads, 2);
      expect(find.text('Scene b'), findsOneWidget);
      expect(find.text('Scene c'), findsNothing);

      // The scene still on the server stays selected, so a retry works.
      await tester.tap(deleteSelected);
      await tester.pumpAndSettle();
      expect(find.text('Delete 1 scenes?'), findsOneWidget);
      await tester.tap(find.text('Delete metadata'));
      await tester.pumpAndSettle();
      expect(repo.requests.last, ['b']);
      expect(repo.deletedIds, ['b']);
      expect(find.text('Scene b'), findsNothing);
      expect(deleteSelected, findsNothing);
    },
  );

  testWidgets(
    'SceneDeduplicationPage stacks duplicate scene actions on mobile',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);

      final repo = MockGraphQLSceneRepository()
        ..duplicateGroups = [
          SceneDuplicateGroup(
            scenes: [
              duplicateScene(id: 'a', fileSize: 200),
              duplicateScene(id: 'b', fileSize: 100),
            ],
          ),
        ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            sceneRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            home: const SceneDeduplicationPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final openScene = find.byTooltip('Open scene').first;
      final deleteScene = find.byTooltip('Delete').first;
      final openTopLeft = tester.getTopLeft(openScene);
      final deleteTopLeft = tester.getTopLeft(deleteScene);

      expect(deleteTopLeft.dx, openTopLeft.dx);
      expect(deleteTopLeft.dy, greaterThan(openTopLeft.dy));
    },
  );

  testWidgets(
    'SceneDeduplicationPage places duplicate scene actions inline on desktop',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 900);

      final repo = MockGraphQLSceneRepository()
        ..duplicateGroups = [
          SceneDuplicateGroup(
            scenes: [
              duplicateScene(id: 'a', fileSize: 200),
              duplicateScene(id: 'b', fileSize: 100),
            ],
          ),
        ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            sceneRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            home: const SceneDeduplicationPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final openScene = find.byTooltip('Open scene').first;
      final deleteScene = find.byTooltip('Delete').first;
      final openTopLeft = tester.getTopLeft(openScene);
      final deleteTopLeft = tester.getTopLeft(deleteScene);

      expect(deleteTopLeft.dy, openTopLeft.dy);
      expect(deleteTopLeft.dx, greaterThan(openTopLeft.dx));
    },
  );

  testWidgets('opens scene details from the duplicate scene action', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..duplicateGroups = [
        SceneDuplicateGroup(
          scenes: [
            duplicateScene(id: 'a'),
            duplicateScene(id: 'b'),
          ],
        ),
      ];
    final router = GoRouter(
      initialLocation: '/tools/scene-deduplication',
      routes: [
        GoRoute(
          path: '/tools',
          builder: (context, state) => const SizedBox.shrink(),
          routes: [
            GoRoute(
              path: 'scene-deduplication',
              builder: (context, state) => const SceneDeduplicationPage(),
            ),
          ],
        ),
        GoRoute(
          path: '/scene/:id',
          builder: (context, state) =>
              Text('Details ${state.pathParameters['id']}'),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sceneRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final openSceneButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.open_in_new_rounded).first,
    );
    openSceneButton.onPressed!();
    await tester.pumpAndSettle();

    expect(find.text('Details a'), findsOneWidget);
  });
}

SceneDuplicateScene duplicateScene({
  required String id,
  int fileSize = 0,
  int width = 1920,
  int height = 1080,
  int bitRate = 0,
  double duration = 60,
  String? videoCodec,
  DateTime? modTime,
}) {
  return SceneDuplicateScene(
    id: id,
    title: 'Scene $id',
    path: '/media/$id.mp4',
    spritePath: null,
    organized: false,
    oCounter: 0,
    tagCount: 0,
    performerCount: 0,
    groupCount: 0,
    markerCount: 0,
    galleryCount: 0,
    fileCount: 1,
    files: [
      SceneDuplicateFile(
        id: 'file-$id',
        path: '/media/$id.mp4',
        size: fileSize,
        width: width,
        height: height,
        bitRate: bitRate,
        duration: duration,
        videoCodec: videoCodec,
        modTime: modTime,
      ),
    ],
  );
}
