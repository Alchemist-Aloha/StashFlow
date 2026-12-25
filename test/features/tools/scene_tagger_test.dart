import 'dart:async';

import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:graphql/client.dart' as gql;
import 'package:stash_app_flutter/features/performers/data/repositories/graphql_performer_repository.dart';
import 'package:stash_app_flutter/features/performers/presentation/providers/performer_list_provider.dart';

import '../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/domain/entities/scraped/scraped_performer.dart';
import 'package:stash_app_flutter/core/domain/entities/scraped/scraped_scene.dart';
import 'package:stash_app_flutter/core/domain/entities/scraped/scraped_studio.dart';
import 'package:stash_app_flutter/core/domain/entities/scraped/scraped_tag.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/presentation/widgets/stash_image.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scene_tagger_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/stashbox_provider.dart';
import 'package:stash_app_flutter/features/tools/presentation/pages/tools_page.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../helpers/test_helpers.dart';

class _SlowSaveRepository extends MockGraphQLSceneRepository {
  final pending = Completer<void>();
  int calls = 0;

  @override
  Future<void> saveScrapedScene({
    required String sceneId,
    required ScrapedScene scraped,
    bool mergeValues = false,
    List<String>? performerIds,
    List<String>? tagIds,
    String? studioId,
  }) async {
    if (++calls == 1) await pending.future;
    await super.saveScrapedScene(
      sceneId: sceneId,
      scraped: scraped,
      mergeValues: mergeValues,
      performerIds: performerIds,
      tagIds: tagIds,
      studioId: studioId,
    );
  }
}

void main() {
  late SharedPreferencesWithCache prefs;

  setUp(() async {
    seedPreferences({});
    prefs = await openPreferences();
  });

  testWidgets('ToolsPage links to Scene Tagger subpage', (tester) async {
    final router = GoRouter(
      initialLocation: '/tools',
      routes: [
        GoRoute(
          path: '/tools',
          builder: (context, state) => const ToolsPage(),
          routes: [
            GoRoute(
              path: 'scene-tagger',
              builder: (context, state) =>
                  const Scaffold(body: Text('Tagger target')),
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
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scene Tagger'));
    await tester.pumpAndSettle();

    expect(find.text('Tagger target'), findsOneWidget);
  });

  testWidgets('ToolsPage falls back to scenes when opened as root', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/tools',
      routes: [
        GoRoute(
          path: '/scenes',
          builder: (context, state) =>
              const Scaffold(body: Text('Scenes target')),
        ),
        GoRoute(path: '/tools', builder: (context, state) => const ToolsPage()),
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
    await tester.pumpAndSettle();

    expect(find.byTooltip('Back'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/scenes');
    expect(find.text('Scenes target'), findsOneWidget);
  });

  testWidgets('SceneTaggerPage scrapes current page and reviews results', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..setData([
        toolTaggerScene(id: 'scene-a', title: 'Local A'),
        toolTaggerScene(id: 'scene-b', title: 'Local B'),
      ])
      ..scrapedScenesBySceneId['scene-a'] = [
        const ScrapedScene(
          title: 'Scraped A',
          details: 'Remote details A',
          studio: ScrapedStudio(name: 'Remote Studio', storedId: 'studio-1'),
          performers: [ScrapedPerformer(name: 'Remote Performer')],
          tags: [ScrapedTag(name: 'Remote Tag', storedId: 'tag-1')],
        ),
      ];

    await _pumpSceneTagger(
      tester,
      prefs: prefs,
      repo: repo,
      stashBoxes: [
        StashBoxEndpoint(
          name: 'Primary Box',
          endpoint: 'https://box.test/graphql',
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Scene Tagger'), findsOneWidget);
    expect(repo.lastFindScenesPage, 1);
    expect(repo.lastFindScenesPerPage, 25);

    await tester.tap(find.text('Start tagging'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Configuration'));
    await tester.pumpAndSettle();

    expect(find.text('Local A'), findsWidgets);

    expect(repo.scrapeSceneCalls.map((call) => call.sceneId), [
      'scene-a',
      'scene-b',
    ]);
    expect(repo.scrapeSceneCalls.map((call) => call.stashBoxEndpoint).toSet(), {
      'https://box.test/graphql',
    });
    expect(find.text('Scraped A'), findsOneWidget);
    expect(find.text('Remote details A'), findsOneWidget);
    expect(find.text('Remote Studio'), findsOneWidget);
    expect(find.text('Remote Performer'), findsOneWidget);
    expect(find.text('Remote Tag'), findsOneWidget);

    final applyButton = find.widgetWithText(FilledButton, 'Apply').first;
    await tester.ensureVisible(applyButton);
    await tester.tap(applyButton);
    await tester.pumpAndSettle();

    expect(repo.savedScrapedScenes, hasLength(1));
    expect(repo.savedScrapedScenes.single.sceneId, 'scene-a');
    expect(repo.savedScrapedScenes.single.scraped.title, 'Scraped A');
    expect(repo.savedScrapedScenes.single.mergeValues, isTrue);
    expect(repo.savedScrapedScenes.single.performerIds, isEmpty);
    expect(repo.savedScrapedScenes.single.tagIds, ['tag-1']);
  });

  testWidgets(
    'creation is opt-in per match and retries reuse the original scraper identity',
    (tester) async {
      const endpoint = 'https://box.test/graphql';
      const newcomer = ScrapedPerformer(
        name: 'Alex',
        disambiguation: 'UK',
        remoteSiteId: 'remote-1',
        urls: ['https://box.test/alex'],
      );
      final repo = _SlowSaveRepository()
        ..setData([toolTaggerScene(id: 'a', title: 'Local')])
        ..scrapedScenesBySceneId['a'] = [
          const ScrapedScene(
            title: 'First',
            performers: [ScrapedPerformer(name: 'Other')],
          ),
          const ScrapedScene(
            title: 'Second',
            performers: [
              ScrapedPerformer(name: 'Known', storedId: '2'),
              newcomer,
              newcomer,
              ScrapedPerformer(name: ' '),
            ],
            tags: [ScrapedTag(name: 'No match')],
          ),
        ];
      final creates = <Map<String, dynamic>>[];
      final lookups = <Map<String, dynamic>>[];
      final client = gql.GraphQLClient(
        cache: gql.GraphQLCache(),
        link: gql.Link.function((request, [forward]) async* {
          if (request.variables['criteria']
              case final Map<String, dynamic> criteria) {
            lookups.add(criteria);
            yield gql.Response(
              response: const {},
              data: {
                '__typename': 'Query',
                'findPerformers': {
                  '__typename': 'FindPerformersResultType',
                  'performers': [
                    if (creates.length == 2)
                      {'__typename': 'Performer', 'id': '9'},
                  ],
                },
              },
            );
          } else {
            creates.add(request.variables['input'] as Map<String, dynamic>);
            if (creates.length == 1) {
              yield const gql.Response(
                response: {},
                errors: [gql.GraphQLError(message: 'Creation rejected')],
              );
              return;
            }
            yield const gql.Response(
              response: {},
              data: {
                '__typename': 'Mutation',
                'performerCreate': {'__typename': 'Performer', 'id': '9'},
              },
            );
          }
        }),
      );
      await _pumpSceneTagger(
        tester,
        prefs: prefs,
        repo: repo,
        performers: GraphQLPerformerRepository(client),
        stashBoxes: [
          StashBoxEndpoint(name: 'Original', endpoint: endpoint),
          StashBoxEndpoint(
            name: 'Another',
            endpoint: 'https://another.test/graphql',
          ),
        ],
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Start tagging'));
      await tap(find.text('Original').last);
      await tap(find.text('Another').last);
      final check = find.byType(CheckboxListTile);
      expect(tester.widget<CheckboxListTile>(check).value, isFalse);
      await tap(check);
      await tap(find.text('Show 1 more result'));
      await tap(find.byKey(const ValueKey('select_scraped_a_1')));
      expect(tester.widget<CheckboxListTile>(check).value, isFalse);
      expect(
        find.text('Create unmatched performers when applying: Alex (UK)'),
        findsOneWidget,
      );
      await tap(check);
      expect(creates, isEmpty);
      await tap(find.text('Apply'));
      expect(repo.calls, 0);
      expect(find.textContaining('Creation rejected'), findsOneWidget);
      expect(creates.single, {
        'name': 'Alex',
        'disambiguation': 'UK',
        'urls': ['https://box.test/alex'],
        'stash_ids': [
          {'endpoint': endpoint, 'stash_id': 'remote-1'},
        ],
      });

      await tester.tap(find.text('Apply'));
      await tester.pump();
      expect(repo.calls, 1);
      repo.pending.completeError(
        const GraphQLConnectionFailure(GraphQLFailureKind.timeout),
      );
      await tester.pumpAndSettle();
      await tap(find.text('Apply'));
      expect(creates, hasLength(2));
      expect(lookups, hasLength(3));
      expect(lookups.last['stash_ids_endpoint'], {
        'endpoint': endpoint,
        'stash_ids': ['remote-1'],
        'modifier': 'EQUALS',
      });
      expect(repo.savedScrapedScenes.single.performerIds, ['2', '9']);
      expect(repo.savedScrapedScenes.single.tagIds, isEmpty);
      expect(repo.savedScrapedScenes.single.scraped.title, 'Second');
    },
  );

  test(
    'concurrent requests without a remote ID share one performer creation',
    () async {
      final creates = <Map<String, dynamic>>[];
      final client = gql.GraphQLClient(
        cache: gql.GraphQLCache(),
        link: gql.Link.function((request, [forward]) async* {
          if (request.variables.containsKey('criteria')) {
            expect(request.variables['criteria'], {
              'name': {'value': 'Alex', 'modifier': 'EQUALS'},
              'disambiguation': {'value': 'UK', 'modifier': 'EQUALS'},
            });
            yield const gql.Response(
              response: {},
              data: {
                '__typename': 'Query',
                'findPerformers': {
                  '__typename': 'FindPerformersResultType',
                  'performers': <Map<String, dynamic>>[],
                },
              },
            );
          } else {
            creates.add(request.variables['input'] as Map<String, dynamic>);
            yield const gql.Response(
              response: {},
              data: {
                '__typename': 'Mutation',
                'performerCreate': {'__typename': 'Performer', 'id': '9'},
              },
            );
          }
        }),
      );
      final repo = GraphQLPerformerRepository(client);
      Future<String> create() => repo.resolveOrCreateScrapedPerformer(
        const ScrapedPerformer(name: ' Alex ', disambiguation: ' UK '),
        endpoint: 'https://box.test/graphql',
      );
      expect(await Future.wait([create(), create()]), ['9', '9']);
      expect(creates.single['name'], 'Alex');
      expect(creates.single, isNot(contains('stash_ids')));
    },
  );

  testWidgets('SceneTaggerPage opens scene details from tools route', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..setData([toolTaggerScene(id: 'scene-a', title: 'Local A')]);

    final router = GoRouter(
      initialLocation: '/tools/scene-tagger',
      routes: [
        GoRoute(
          path: '/tools',
          builder: (context, state) => const ToolsPage(),
          routes: [
            GoRoute(
              path: 'scene-tagger',
              builder: (context, state) => const SceneTaggerPage(),
            ),
          ],
        ),
        GoRoute(
          path: '/scenes',
          builder: (context, state) =>
              const Scaffold(body: Text('Scene list target')),
        ),
        GoRoute(
          path: '/scene/:id',
          builder: (context, state) => Scaffold(
            body: Text('Scene details ${state.pathParameters['id']}'),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sceneRepositoryProvider.overrideWithValue(repo),
          stashBoxEndpointsProvider.overrideWith(
            (ref) async => [
              StashBoxEndpoint(
                name: 'Primary Box',
                endpoint: 'https://box.test/graphql',
              ),
            ],
          ),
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

    await tester.tap(find.text('Configuration'));
    await tester.pumpAndSettle();

    final openButton = find.byIcon(Icons.open_in_new);
    await tester.ensureVisible(openButton);
    final iconButton = tester.widget<IconButton>(
      find.ancestor(of: openButton, matching: find.byType(IconButton)),
    );
    iconButton.onPressed!();
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/scene/scene-a');
    expect(find.text('Scene details scene-a'), findsOneWidget);
    expect(find.text('Scene list target'), findsNothing);

    // Back returns to the same page, which keeps its scraped results.
    final finds = repo.lastFindScenesPage;
    final page = tester.state(
      find.byType(SceneTaggerPage, skipOffstage: false),
    );
    router.pop();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(SceneTaggerPage)), same(page));
    expect(repo.lastFindScenesPage, finds);
  });

  testWidgets(
    'random mode can reveal unmatched scenes without repeating the scan',
    (tester) async {
      final repo = MockGraphQLSceneRepository()
        ..findScenesResponses.addAll([
          <Scene>[],
          [
            toolTaggerScene(id: 'random-miss', title: 'Random Miss'),
            toolTaggerScene(id: 'random-hit', title: 'Random Hit'),
          ],
          [toolTaggerScene(id: 'random-hit-2', title: 'Random Hit 2')],
          <Scene>[],
        ])
        ..scrapedScenesBySceneId['random-hit'] = [
          const ScrapedScene(
            title: 'Matched Random Scene',
            studio: ScrapedStudio(name: 'Matched Studio', storedId: 'studio-1'),
          ),
        ]
        ..scrapedScenesBySceneId['random-hit-2'] = [
          const ScrapedScene(
            title: 'Matched Random Scene 2',
            studio: ScrapedStudio(
              name: 'Matched Studio 2',
              storedId: 'studio-2',
            ),
          ),
        ];

      await _pumpSceneTagger(
        tester,
        prefs: prefs,
        repo: repo,
        stashBoxes: [
          StashBoxEndpoint(
            name: 'Primary Box',
            endpoint: 'https://box.test/graphql',
          ),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Current page').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Random unorganized').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start tagging'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Configuration'));
      await tester.pumpAndSettle();

      expect(repo.scrapeSceneCalls.map((call) => call.sceneId), [
        'random-miss',
        'random-hit',
        'random-hit-2',
      ]);
      expect(repo.findSceneCalls.skip(1).map((call) => call.page), [1, 2, 3]);
      expect(repo.findSceneCalls.skip(1).map((call) => call.perPage).toSet(), {
        25,
      });
      expect(
        repo.findSceneCalls.skip(1).map((call) => call.organized).toSet(),
        {false},
      );
      expect(
        repo.findSceneCalls
            .skip(1)
            .every((call) => call.sort?.startsWith('random_') ?? false),
        isTrue,
      );
      expect(
        repo.findSceneCalls.skip(1).map((call) => call.sort).toSet(),
        hasLength(1),
      );
      expect(find.text('Random Miss'), findsNothing);
      expect(find.text('Random Hit'), findsWidgets);
      expect(find.text('Matched Random Scene'), findsOneWidget);

      final toggle = find.text('Hide unmatched scenes');
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.text('Random Miss'), findsWidgets);
      expect(find.text('No match found'), findsOneWidget);
      expect(find.text('Matched Random Scene'), findsOneWidget);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.text('Random Miss'), findsNothing);
      expect(repo.scrapeSceneCalls, hasLength(3));
      expect(repo.findSceneCalls, hasLength(4));
      await tester.drag(
        find.byKey(const ValueKey('scene_tagger_results_randomUnorganized')),
        const Offset(0, -1200),
      );
      await tester.pumpAndSettle();
      expect(find.text('Random Hit 2'), findsWidgets);
      expect(find.text('Matched Random Scene 2'), findsOneWidget);
      expect(find.text('No match found'), findsNothing);
    },
  );

  testWidgets('a random scan with no matches can be reviewed and skipped', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..findScenesResponses.addAll([
        <Scene>[],
        [toolTaggerScene(id: 'miss', title: 'Miss')],
        <Scene>[],
      ]);
    await _pumpSceneTagger(
      tester,
      prefs: prefs,
      repo: repo,
      stashBoxes: [
        StashBoxEndpoint(name: 'Box', endpoint: 'https://box.test/graphql'),
      ],
    );
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await tap('Current page');
    await tap('Random unorganized');
    repo.shouldThrow = true;
    await tap('Start tagging');
    repo.shouldThrow = false;
    await tap('Retry');
    expect(repo.findSceneCalls.last.organized, isFalse);
    expect(find.text('No matched scenes yet.'), findsOneWidget);
    await tap('Hide unmatched scenes');
    expect(find.text('No match found'), findsOneWidget);
    await tap('Skip');
    await tap('Hide unmatched scenes');
    await tap('Hide unmatched scenes');
    expect(find.text('Miss'), findsNothing);
    expect(repo.scrapeSceneCalls, hasLength(1));
  });

  testWidgets(
    'tagger restores configuration but never the search or an active scan',
    (tester) async {
      final boxes = [
        StashBoxEndpoint(
          name: 'First box',
          endpoint: 'https://first.test/graphql',
        ),
        StashBoxEndpoint(
          name: 'Second box',
          endpoint: 'https://second.test/graphql',
        ),
      ];
      final repo = MockGraphQLSceneRepository();
      Future<void> reopen(List<StashBoxEndpoint> available) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await _pumpSceneTagger(
          tester,
          prefs: prefs,
          repo: repo,
          stashBoxes: available,
        );
        await tester.pumpAndSettle();
      }

      Future<void> tap(String label) async {
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      await reopen(boxes);
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) =>
              widget is TextField &&
              widget.textInputAction == TextInputAction.search,
        ),
        'temporary query',
      );
      await tap('25');
      await tap('50');
      await tap('Date');
      await tap('Title');
      await tap('Asc');
      await tap('First box');
      await tap('Second box');
      expect(repo.lastFindScenesFilter, 'temporary query');
      await tap('Current page');
      await tap('Random unorganized');
      await tap('Hide unmatched scenes');
      repo.findSceneCalls.clear();

      await reopen(boxes);
      expect(repo.findSceneCalls, isEmpty);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
      expect(find.text('Second box'), findsWidgets);
      await tap('Random unorganized');
      await tap('Current page');
      expect(repo.lastFindScenesFilter, isNull);
      expect(repo.lastFindScenesPerPage, 50);
      expect(repo.lastFindScenesSort, 'title');
      expect(repo.lastFindScenesDescending, isFalse);
      expect(find.text('temporary query'), findsNothing);

      await reopen([boxes.first]);
      expect(find.text('First box'), findsWidgets);
      expect(repo.lastFindScenesFilter, isNull);
      expect(repo.lastFindScenesPerPage, 50);
      expect(repo.lastFindScenesSort, 'title');
      expect(repo.lastFindScenesDescending, isFalse);
    },
  );

  testWidgets('random order is locked and leaves current-page sorting intact', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository();
    await _pumpSceneTagger(tester, prefs: prefs, repo: repo, stashBoxes: []);
    await tester.pumpAndSettle();

    Future<void> tap(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await tap('Date');
    await tap('Title');
    await tap('Asc');
    expect(repo.lastFindScenesSort, 'title');
    expect(repo.lastFindScenesDescending, isFalse);
    await tap('Current page');
    await tap('Random unorganized');

    final pageSize = find.byType(DropdownMenu<int>);
    expect(tester.widget<DropdownMenu<int>>(pageSize).enabled, isFalse);
    final sort = find.widgetWithText(DropdownMenu<String>, 'Sort');
    expect(tester.widget<DropdownMenu<String>>(sort).enabled, isFalse);
    expect(
      find.descendant(of: sort, matching: find.text('Random')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<SegmentedButton<bool>>(find.byType(SegmentedButton<bool>))
          .onSelectionChanged,
      isNull,
    );
    await tap('Random unorganized');
    await tap('Current page');
    expect(tester.widget<DropdownMenu<String>>(sort).enabled, isTrue);
    expect(tester.widget<DropdownMenu<int>>(pageSize).enabled, isTrue);
    expect(find.text('Hide unmatched scenes'), findsNothing);
    expect(repo.lastFindScenesSort, 'title');
    expect(repo.lastFindScenesDescending, isFalse);
  });

  testWidgets(
    'compact controls reveal the scraper while the heading stays pinned',
    (tester) async {
      await _pumpSceneTagger(
        tester,
        prefs: prefs,
        repo: MockGraphQLSceneRepository(),
        stashBoxes: [
          StashBoxEndpoint(name: 'Box', endpoint: 'https://box.test/graphql'),
        ],
      );
      tester.view.physicalSize = const Size(390, 780);
      await tester.pumpAndSettle();
      final hint = find.text('Scroll for more settings');
      final heading = find.text('Configuration');
      final headingPosition = tester.getTopLeft(heading);
      final start = find.text('Start tagging').hitTestable();
      expect(hint, findsOneWidget);
      expect(start, findsNothing);
      await tester.dragFrom(tester.getCenter(hint), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(hint, findsNothing);
      expect(start, findsOneWidget);
      expect(tester.getTopLeft(heading), headingPosition);
      await tester.tap(heading);
      await tester.pumpAndSettle();
      expect(start, findsNothing);
    },
  );

  testWidgets(
    'tagger pairs thumbnails and expands each description independently',
    (tester) async {
      const details = 'One\nTwo\nThree\nFour\nFive';
      final repo = MockGraphQLSceneRepository()
        ..setData([toolTaggerScene(id: 'a', title: 'Local', details: details)])
        ..scrapedScenesBySceneId['a'] = [
          const ScrapedScene(
            title: 'Remote',
            details: 'A short description',
            image: 'https://images.test/a.jpg',
          ),
        ];
      await _pumpSceneTagger(
        tester,
        prefs: prefs,
        repo: repo,
        stashBoxes: [
          StashBoxEndpoint(name: 'Box', endpoint: 'https://box.test/graphql'),
        ],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start tagging'));
      await tester.pumpAndSettle();
      expect(find.text('Details'), findsOneWidget);
      expect(find.text('Show more'), findsOneWidget);
      expect(tester.widget<Text>(find.text(details)).maxLines, 4);
      await tester.tap(find.text('Show more'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.text(details)).height,
        greaterThan(
          tester.getSize(find.text('A short description')).height * 4,
        ),
      );
      await tester.tap(find.text('Show less'));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.text(details)).maxLines, 4);
      tester.view.physicalSize = const Size(390, 820);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Configuration'));
      await tester.pumpAndSettle();
      final local = find.byKey(const ValueKey('scene_preview_player_a'));
      final remote = find.byKey(const ValueKey('selected_scraped_image_a'));
      expect(
        tester.getRect(local).bottom,
        lessThan(tester.getRect(remote).top),
      );
      expect(
        tester.getRect(find.text('Local')).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Remote')).top),
      );
      expect(find.text('-'), findsWidgets);
      expect(find.text('+'), findsWidgets);
      tester.view.physicalSize = const Size(820, 390);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(local).right,
        lessThan(tester.getRect(remote).left),
      );
      expect(tester.getRect(local).top, tester.getRect(remote).top);
    },
  );

  testWidgets(
    'Skip and Apply advance focus to the next scene on a short viewport',
    (tester) async {
      final repo = MockGraphQLSceneRepository();
      for (final id in ['a', 'b', 'c', 'd']) {
        repo.data.add(
          toolTaggerScene(
            id: id,
            title: 'Scene $id',
            details: 'Long details\n' * 60,
          ),
        );
        repo.scrapedScenesBySceneId[id] = [ScrapedScene(title: 'Match $id')];
      }
      await _pumpSceneTagger(
        tester,
        prefs: prefs,
        repo: repo,
        stashBoxes: [
          StashBoxEndpoint(name: 'Box', endpoint: 'https://box.test/graphql'),
        ],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start tagging'));
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(390, 820);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Configuration'));
      await tester.pumpAndSettle();
      Finder card(String id) => find.byKey(ValueKey('tagger_scene_$id'));
      for (final (id, action, next) in [
        ('a', 'Skip', 'b'),
        ('b', 'Apply', 'c'),
      ]) {
        for (final label in ['Show more', action]) {
          final button = find.descendant(
            of: card(id),
            matching: find.text(label),
          );
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          await tester.tap(button);
          await tester.pumpAndSettle();
        }
        final open = find.descendant(
          of: card(next),
          matching: find.byIcon(Icons.open_in_new),
        );
        expect(open.hitTestable(), findsOneWidget);
        expect(Focus.of(tester.element(open)).hasFocus, isTrue);
        expect(tester.getRect(card(next)).top, lessThan(180));
      }
      expect(repo.savedScrapedScenes.single.sceneId, 'b');
    },
  );

  testWidgets('SceneTaggerPage lazily renders long scene lists', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..setData(
        List.generate(
          60,
          (index) =>
              toolTaggerScene(id: 'scene-$index', title: 'Local Scene $index'),
        ),
      );

    await _pumpSceneTagger(
      tester,
      prefs: prefs,
      repo: repo,
      stashBoxes: [
        StashBoxEndpoint(
          name: 'Primary Box',
          endpoint: 'https://box.test/graphql',
        ),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Configuration'));
    await tester.pumpAndSettle();

    expect(find.text('Local Scene 0'), findsWidgets);
    expect(find.text('Local Scene 59'), findsNothing);
  });

  testWidgets(
    'SceneTaggerPage applies the selected scraped result, shows cover image, and removes the item',
    (tester) async {
      final repo = MockGraphQLSceneRepository()
        ..setData([toolTaggerScene(id: 'scene-a', title: 'Local A')])
        ..scrapedScenesBySceneId['scene-a'] = [
          const ScrapedScene(
            title: 'Scraped A',
            details: 'Remote details A',
            duration: 75,
            image: 'https://images.test/a.jpg',
            studio: ScrapedStudio(
              name: 'Remote Studio A',
              storedId: 'studio-a',
            ),
          ),
          const ScrapedScene(
            title: 'Scraped B',
            details: 'Remote details B',
            image: 'https://images.test/b.jpg',
            studio: ScrapedStudio(
              name: 'Remote Studio B',
              storedId: 'studio-b',
            ),
          ),
        ];

      await _pumpSceneTagger(
        tester,
        prefs: prefs,
        repo: repo,
        stashBoxes: [
          StashBoxEndpoint(
            name: 'Primary Box',
            endpoint: 'https://box.test/graphql',
          ),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start tagging'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Configuration'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      for (final (label, value) in [
        ('Files', '1920×1080'),
        ('Path', '/media/scene-a.mp4'),
      ]) {
        expect(
          tester.getTopLeft(find.text(value)).dx,
          tester.getTopLeft(find.text(label)).dx,
        );
      }
      expect(
        find.byKey(const ValueKey('selected_scraped_image_scene-a')),
        findsOneWidget,
      );
      expect(
        tester.getBottomLeft(find.text('/media/scene-a.mp4')).dy,
        lessThan(tester.getTopLeft(find.text('Title')).dy),
      );
      expect(find.text('Duration'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('01:00')).dy,
        lessThan(tester.getTopLeft(find.text('01:15')).dy),
      );
      expect(find.text('Show 1 more result'), findsOneWidget);

      final showMoreButton = find.widgetWithText(
        TextButton,
        'Show 1 more result',
      );
      await tester.ensureVisible(showMoreButton);
      await tester.tap(showMoreButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Scraped B'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('expanded_scraped_image_scene-a_1')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('select_scraped_scene-a_1')));
      await tester.pump();

      await tester.tap(find.text('Apply'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(repo.savedScrapedScenes, hasLength(1));
      expect(repo.savedScrapedScenes.single.scraped.title, 'Scraped B');
      expect(repo.savedScrapedScenes.single.organized, isTrue);
      expect(
        repo.data.singleWhere((scene) => scene.id == 'scene-a').organized,
        isTrue,
      );
      expect(find.text('Local A'), findsNothing);
      expect(
        find.byKey(const ValueKey('selected_scraped_image_scene-a')),
        findsNothing,
      );
    },
  );

  testWidgets('SceneTaggerPage shows localized save success text', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..setData([toolTaggerScene(id: 'scene-a', title: 'Local A')])
      ..scrapedScenesBySceneId['scene-a'] = [
        const ScrapedScene(
          title: 'Scraped A',
          details: 'Remote details A',
          studio: ScrapedStudio(name: 'Remote Studio', storedId: 'studio-1'),
          performers: [ScrapedPerformer(name: 'Remote Performer')],
          tags: [ScrapedTag(name: 'Remote Tag', storedId: 'tag-1')],
        ),
      ];

    await _pumpSceneTagger(
      tester,
      prefs: prefs,
      repo: repo,
      stashBoxes: [
        StashBoxEndpoint(
          name: 'Primary Box',
          endpoint: 'https://box.test/graphql',
        ),
      ],
      locale: const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('开始标注'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('配置'));
    await tester.pumpAndSettle();

    final applyButton = find.widgetWithText(FilledButton, '应用').first;
    await tester.ensureVisible(applyButton);
    await tester.tap(applyButton);
    await tester.pumpAndSettle();

    expect(find.textContaining('Local A'), findsOneWidget);
  });

  testWidgets(
    'pending Apply locks the scene and a timeout allows manual retry',
    (tester) async {
      final repo = _SlowSaveRepository()
        ..setData([toolTaggerScene(id: 'a', title: 'Local')])
        ..scrapedScenesBySceneId['a'] = [const ScrapedScene(title: 'Match')];
      await _pumpSceneTagger(
        tester,
        prefs: prefs,
        repo: repo,
        stashBoxes: [
          StashBoxEndpoint(name: 'Box', endpoint: 'https://box.test/graphql'),
        ],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start tagging'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.tap(find.text('Skip'));
      await tester.pump();
      expect(repo.calls, 1);
      expect(find.text('Match'), findsOneWidget);
      repo.pending.completeError(
        const GraphQLConnectionFailure(GraphQLFailureKind.timeout),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('The request timed out.'), findsOneWidget);
      expect(repo.calls, 1);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(repo.savedScrapedScenes.single.scraped.title, 'Match');
      expect(find.text('Match'), findsNothing);
    },
  );

  testWidgets('a late save cannot remove a new match for the same scene', (
    tester,
  ) async {
    final repo = _SlowSaveRepository()
      ..setData([toolTaggerScene(id: 'a', title: 'Local')])
      ..scrapedScenesBySceneId['a'] = [const ScrapedScene(title: 'First')];
    await _pumpSceneTagger(
      tester,
      prefs: prefs,
      repo: repo,
      stashBoxes: [
        StashBoxEndpoint(name: 'Box', endpoint: 'https://box.test/graphql'),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start tagging'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pump();

    repo.scrapedScenesBySceneId['a'] = [const ScrapedScene(title: 'Second')];
    await tester.tap(find.text('Start tagging'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Second'), findsOneWidget);

    repo.pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(repo.savedScrapedScenes.map((save) => save.scraped.title), [
      'First',
      'Second',
    ]);
  });

  testWidgets('SceneTaggerPage skip removes the item from the list', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..setData([toolTaggerScene(id: 'scene-a', title: 'Local A')])
      ..scrapedScenesBySceneId['scene-a'] = [
        const ScrapedScene(
          title: 'Scraped A',
          image: 'https://images.test/a.jpg',
        ),
      ];

    await _pumpSceneTagger(
      tester,
      prefs: prefs,
      repo: repo,
      stashBoxes: [
        StashBoxEndpoint(
          name: 'Primary Box',
          endpoint: 'https://box.test/graphql',
        ),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start tagging'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Configuration'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Local A'), findsWidgets);
    expect(
      find.byKey(const ValueKey('selected_scraped_image_scene-a')),
      findsOneWidget,
    );

    await tester.tap(find.text('Skip'));
    await tester.pump();

    expect(find.text('Local A'), findsNothing);
    expect(find.text('Page 1 of 1'), findsOneWidget);
    expect(repo.savedScrapedScenes, isEmpty);
  });

  testWidgets('SceneTaggerPage navigates paged results from the top bar', (
    tester,
  ) async {
    final allScenes = List.generate(
      30,
      (index) =>
          toolTaggerScene(id: 'scene-$index', title: 'Local Scene $index'),
    );
    final repo = MockGraphQLSceneRepository()
      ..setData(allScenes)
      ..findScenesResponses.addAll([
        allScenes.take(25).toList(growable: false),
        allScenes.skip(25).toList(growable: false),
      ]);

    await _pumpSceneTagger(
      tester,
      prefs: prefs,
      repo: repo,
      stashBoxes: [
        StashBoxEndpoint(
          name: 'Primary Box',
          endpoint: 'https://box.test/graphql',
        ),
      ],
    );
    await tester.pumpAndSettle();

    final resultsList = find.byKey(
      const ValueKey('scene_tagger_results_currentPage'),
    );
    final bottomPagination = find.byKey(
      const ValueKey('scene_tagger_pagination_bottom'),
    );
    expect(find.text('Page 1 of 2'), findsOneWidget);
    expect(bottomPagination, findsNothing);

    final resultsScrollable = find.descendant(
      of: resultsList,
      matching: find.byType(Scrollable),
    );
    final scrollPosition = tester
        .state<ScrollableState>(resultsScrollable.first)
        .position;
    scrollPosition.jumpTo(scrollPosition.maxScrollExtent);
    await tester.pumpAndSettle();

    expect(bottomPagination, findsOneWidget);
    expect(
      find.byKey(const ValueKey('scene_tagger_pagination_top')),
      findsNothing,
    );

    scrollPosition.jumpTo(scrollPosition.minScrollExtent);
    await tester.pumpAndSettle();

    final topPagination = find.byKey(
      const ValueKey('scene_tagger_pagination_top'),
    );
    expect(topPagination, findsOneWidget);
    expect(bottomPagination, findsNothing);
    await tester.tap(
      find.descendant(of: topPagination, matching: find.byTooltip('Next page')),
    );
    await tester.pumpAndSettle();

    expect(repo.lastFindScenesPage, 2);
    expect(find.text('Page 2 of 2'), findsWidgets);
    expect(find.text('Local Scene 25'), findsWidgets);
  });

  testWidgets('SceneTaggerPage preview starts as a thumbnail-first control', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..setData([
        toolTaggerScene(
          id: 'scene-a',
          title: 'Local A',
          screenshotPath: '/scene/scene-a/screenshot',
          previewPath: '/scene/scene-a/preview',
          streamPath: '/scene/scene-a/stream',
        ),
      ]);

    await _pumpSceneTagger(
      tester,
      prefs: prefs,
      repo: repo,
      stashBoxes: [
        StashBoxEndpoint(
          name: 'Primary Box',
          endpoint: 'https://box.test/graphql',
        ),
      ],
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Configuration'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(
      find.byKey(const ValueKey('scene_preview_thumbnail_scene-a')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('scene_preview_activate_scene-a')),
      findsOneWidget,
    );
    expect(
      tester.getSemantics(
        find.byKey(const ValueKey('scene_preview_play_scene-a')),
      ),
      matchesSemantics(
        label: 'Play',
        isButton: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(find.byTooltip('Pause preview'), findsNothing);
  });

  testWidgets('SceneTaggerPage renders scraped data-url images', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..setData([toolTaggerScene(id: 'scene-a', title: 'Local A')])
      ..scrapedScenesBySceneId['scene-a'] = [
        const ScrapedScene(
          title: 'Scraped A',
          image: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4//8/AwAI/AL+X9n6VQAAAABJRU5ErkJggg==',
        ),
      ];

    await _pumpSceneTagger(
      tester,
      prefs: prefs,
      repo: repo,
      stashBoxes: [
        StashBoxEndpoint(
          name: 'Primary Box',
          endpoint: 'https://box.test/graphql',
        ),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start tagging'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Configuration'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(
      find.byKey(const ValueKey('selected_scraped_image_scene-a')),
      findsOneWidget,
    );
    expect(find.byType(Image), findsWidgets);
  });

  testWidgets('SceneTaggerPage renders raw base64 scraped images', (
    tester,
  ) async {
    final repo = MockGraphQLSceneRepository()
      ..setData([toolTaggerScene(id: 'scene-a', title: 'Local A')])
      ..scrapedScenesBySceneId['scene-a'] = [
        const ScrapedScene(
          title: 'Scraped A',
          image: 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4//8/AwAI/AL+X9n6VQAAAABJRU5ErkJggg==',
        ),
      ];

    await _pumpSceneTagger(
      tester,
      prefs: prefs,
      repo: repo,
      stashBoxes: [
        StashBoxEndpoint(
          name: 'Primary Box',
          endpoint: 'https://box.test/graphql',
        ),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start tagging'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Configuration'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(
      find.byKey(const ValueKey('selected_scraped_image_scene-a')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('selected_scraped_image_scene-a')),
        matching: find.byType(StashImage),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('selected_scraped_image_scene-a')),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
  });
}

Future<void> _pumpSceneTagger(
  WidgetTester tester, {
  required SharedPreferencesWithCache prefs,
  required MockGraphQLSceneRepository repo,
  required List<StashBoxEndpoint> stashBoxes,
  GraphQLPerformerRepository? performers,
  Locale? locale,
}) async {
  tester.view.physicalSize = const Size(1400, 2200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sceneRepositoryProvider.overrideWithValue(repo),
        if (performers != null)
          performerRepositoryProvider.overrideWithValue(performers),
        stashBoxEndpointsProvider.overrideWith((ref) async => stashBoxes),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme,
        home: const SceneTaggerPage(),
      ),
    ),
  );
}

Scene toolTaggerScene({
  required String id,
  required String title,
  String? details,
  String? screenshotPath,
  String? previewPath,
  String? streamPath,
}) {
  return Scene(
    id: id,
    title: title,
    details: details,
    path: '/media/$id.mp4',
    date: DateTime(2024),
    rating100: null,
    oCounter: 0,
    organized: false,
    interactive: false,
    resumeTime: null,
    playCount: 0,
    playDuration: null,
    files: const [
      SceneFile(
        format: 'mp4',
        width: 1920,
        height: 1080,
        videoCodec: 'h264',
        audioCodec: 'aac',
        bitRate: 1200,
        duration: 60,
        frameRate: 30,
        fingerprints: [Fingerprint(type: 'phash', value: 'abcdef')],
      ),
    ],
    paths: ScenePaths(
      screenshot: screenshotPath,
      preview: previewPath,
      stream: streamPath,
      caption: null,
      vtt: null,
      sprite: null,
    ),
    captions: const [],
    urls: const [],
    studioId: null,
    studioName: 'Local Studio',
    studioImagePath: null,
    performerIds: const [],
    performerNames: const ['Local Performer'],
    performerImagePaths: const [],
    tagIds: const [],
    tagNames: const ['Local Tag'],
  );
}
