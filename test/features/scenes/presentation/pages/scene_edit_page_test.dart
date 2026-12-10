import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scene_edit_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/studios/domain/entities/studio.dart';
import 'package:stash_app_flutter/features/studios/presentation/providers/studio_list_provider.dart';
import 'package:stash_app_flutter/features/tags/domain/entities/tag.dart';
import 'package:stash_app_flutter/features/tags/presentation/providers/tag_list_provider.dart';

import '../../../../helpers/test_helpers.dart';

class _SceneUpdateClient extends GraphQLClient {
  _SceneUpdateClient()
    : super(cache: GraphQLCache(), link: HttpLink('http://localhost/graphql'));

  Map<String, dynamic>? input;

  @override
  Future<QueryResult<TParsed>> mutate<TParsed>(
    MutationOptions<TParsed> options,
  ) async {
    input = options.variables['input'] as Map<String, dynamic>;
    return QueryResult<TParsed>(
      options: options,
      source: QueryResultSource.network,
      data: {
        '__typename': 'Mutation',
        'sceneUpdate': {'__typename': 'Scene', 'id': input!['id']},
      },
    );
  }
}

void main() {
  final testScene = Scene(
    id: 'scene-1',
    title: 'Original Title',
    details: 'Original Details',
    date: DateTime(2024, 1, 1),
    rating100: 0,
    oCounter: 0,
    organized: true,
    interactive: false,
    resumeTime: null,
    playCount: 0,
    playDuration: 0,
    files: [],
    paths: const ScenePaths(screenshot: null, preview: null, stream: null),
    urls: ['http://example.com'],
    studioId: null,
    studioName: null,
    studioImagePath: null,
    performerIds: [],
    performerNames: [],
    performerImagePaths: [],
    tagIds: [],
    tagNames: [],
  );

  testWidgets('saving an undated scene omits the date from the mutation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final client = _SceneUpdateClient();
    await pumpTestWidget(
      tester,
      overrides: [
        sceneRepositoryProvider.overrideWithValue(
          GraphQLSceneRepository(client),
        ),
      ],
      child: SceneEditPage(scene: testScene.copyWith(date: null)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'New Title',
    );
    await tester.tap(find.byIcon(Icons.save));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(client.input, isNotNull);
    expect(client.input!['title'], 'New Title');
    expect(client.input!.containsKey('date'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SceneEditPage updates fields and saves', (tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final client = _SceneUpdateClient();

    await pumpTestWidget(
      tester,
      overrides: [
        sceneRepositoryProvider.overrideWithValue(
          GraphQLSceneRepository(client),
        ),
      ],
      child: SceneEditPage(scene: testScene),
    );
    await tester.pumpAndSettle();

    // Verify initial values
    expect(find.text('Original Title'), findsOneWidget);
    expect(find.text('Original Details'), findsOneWidget);
    expect(find.text('http://example.com'), findsOneWidget);

    // Update Title
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'New Title',
    );

    // Update Details
    await tester.enterText(
      find.widgetWithText(TextField, 'Details'),
      'New Details',
    );

    // Tap Save (it's an IconButton in the AppBar now)
    await tester.tap(find.byIcon(Icons.save));
    await tester.pump(); // Start saving
    await tester.pump(
      const Duration(seconds: 1),
    ); // Finish saving and show snackbar

    expect(client.input?['title'], 'New Title');
    expect(client.input?['details'], 'New Details');
  });

  testWidgets('clearing scene editor fields is saved', (tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final client = _SceneUpdateClient();

    await pumpTestWidget(
      tester,
      overrides: [
        sceneRepositoryProvider.overrideWithValue(
          GraphQLSceneRepository(client),
        ),
      ],
      child: SceneEditPage(
        scene: testScene.copyWith(
          organized: false,
          studioId: 'studio-1',
          studioName: 'Studio One',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Title'), '');
    await tester.enterText(find.widgetWithText(TextField, 'Details'), '');
    await tester.tap(find.byTooltip('Clear'));
    await tester.tap(find.byTooltip('Remove URL'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.save));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Scene updated successfully'), findsOneWidget);
    expect(client.input, containsPair('title', ''));
    expect(client.input, containsPair('details', ''));
    expect(client.input, containsPair('studio_id', null));
    expect(client.input, containsPair('urls', isEmpty));
    expect(client.input, isNot(contains('organized')));
  });

  testWidgets('SceneEditPage adds and removes URLs', (tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final client = _SceneUpdateClient();

    await pumpTestWidget(
      tester,
      overrides: [
        sceneRepositoryProvider.overrideWithValue(
          GraphQLSceneRepository(client),
        ),
      ],
      child: SceneEditPage(scene: testScene),
    );
    await tester.pumpAndSettle();

    // Add URL
    await tester.tap(find.byTooltip('Add URL'));
    await tester.pumpAndSettle();

    final urlFields = find.widgetWithText(TextField, 'URL');
    expect(urlFields, findsNWidgets(2));

    await tester.enterText(urlFields.at(1), 'http://newurl.com');
    await tester.pumpAndSettle();

    // Remove first URL (example.com)
    await tester.tap(find.byTooltip('Remove URL').first);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'URL'), findsNWidgets(1));
    expect(find.text('http://newurl.com'), findsOneWidget);
    expect(find.text('http://example.com'), findsNothing);

    // Tap Save
    await tester.tap(find.byIcon(Icons.save));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(client.input?['urls'], ['http://newurl.com']);
  });

  testWidgets('SceneEditPage keeps existing tags when adding a tag', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final sceneWithTag = testScene.copyWith(
      tagIds: ['tag-old'],
      tagNames: ['Old Tag'],
    );
    final client = _SceneUpdateClient();
    final tagRepo = MockGraphQLTagRepository()
      ..setData([
        const Tag(
          id: 'tag-old',
          name: 'Old Tag',
          sceneCount: 1,
          imageCount: 0,
          galleryCount: 0,
          performerCount: 0,
          favorite: false,
        ),
        const Tag(
          id: 'tag-new',
          name: 'New Tag',
          sceneCount: 0,
          imageCount: 0,
          galleryCount: 0,
          performerCount: 0,
          favorite: false,
        ),
      ]);

    await pumpTestWidget(
      tester,
      overrides: [
        sceneRepositoryProvider.overrideWithValue(
          GraphQLSceneRepository(client),
        ),
        tagRepositoryProvider.overrideWithValue(tagRepo),
      ],
      child: SceneEditPage(scene: sceneWithTag),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add Tag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Tag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.save));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(client.input?['tag_ids'], ['tag-old', 'tag-new']);
  });

  testWidgets(
    'SceneEditPage updates studio after confirming picker selection',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final client = _SceneUpdateClient();
      final studioRepo = MockGraphQLStudioRepository()
        ..setData([
          const Studio(
            id: 'studio-1',
            name: 'Studio One',
            sceneCount: 1,
            imageCount: 0,
            galleryCount: 0,
            performerCount: 0,
            favorite: false,
          ),
        ]);

      await pumpTestWidget(
        tester,
        overrides: [
          sceneRepositoryProvider.overrideWithValue(
            GraphQLSceneRepository(client),
          ),
          studioRepositoryProvider.overrideWithValue(studioRepo),
        ],
        child: SceneEditPage(scene: testScene),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('None'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Studio One'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.save));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(client.input?['studio_id'], 'studio-1');
    },
  );
}
