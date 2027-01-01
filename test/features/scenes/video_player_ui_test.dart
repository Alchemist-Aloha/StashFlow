import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/core/presentation/widgets/middle_ellipsis_text.dart';
import 'package:stash_app_flutter/features/related_entities/presentation/widgets/related_entities.dart';
import 'package:stash_app_flutter/core/data/preferences/one_time_tips.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart' as mk;
import 'package:mockito/mockito.dart';

import '../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/features/scenes/data/repositories/stream_resolver.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/presentation/providers/desktop_capabilities_provider.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/presentation/widgets/bottom_sheet_panel_chrome.dart';
import 'package:stash_app_flutter/core/presentation/widgets/detail_page_scroll_view.dart';
import 'package:stash_app_flutter/core/presentation/widgets/section_panel.dart';
import 'package:stash_app_flutter/core/presentation/widgets/rating_control.dart';
import 'package:stash_app_flutter/features/galleries/domain/entities/gallery.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/gallery_details_provider.dart';
import 'package:stash_app_flutter/features/galleries/presentation/widgets/gallery_strip.dart';
import 'package:stash_app_flutter/features/navigation/presentation/router.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scene_details_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_video_player.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_card.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_strip.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/entity_media_filter_scope.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_queue_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_controls_layout.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/widgets/video_controls/player_gesture_feedback.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../helpers/test_helpers.dart';

void main() {
  late SharedPreferencesWithCache prefs;

  setUp(() async {
    seedPreferences({
      'server_base_url': 'http://localhost:9999',
      'show_scene_metadata_section': true,
    });
    prefs = await openPreferences();
  });

  Future<void> openSceneActions(WidgetTester tester) async {
    final more = find.byKey(const Key('scene_action_more'));
    if (more.evaluate().isEmpty) return;
    await tester.ensureVisible(more);
    await tester.tap(more);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> tapSceneMenuAction(WidgetTester tester, String key) async {
    final action = find.byKey(Key(key));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  final testScene = Scene(
    id: 's1',
    title: 'Test Scene',
    date: DateTime(2024, 1, 1),
    rating100: 40,
    oCounter: 5,
    organized: true,
    interactive: false,
    resumeTime: null,
    playCount: 10,
    playDuration: 0,
    files: [],
    paths: const ScenePaths(
      screenshot: null,
      preview: null,
      stream: 'http://test.com/stream.mp4',
    ),
    urls: [],
    studioId: 'st1',
    studioName: 'Test Studio',
    studioImagePath: null,
    performerIds: [],
    performerNames: [],
    performerImagePaths: [],
    tagIds: [],
    tagNames: [],
  );

  Scene sceneWithoutStudio(String id, String title) {
    return Scene(
      id: id,
      title: title,
      date: DateTime(2024, 1, 1),
      rating100: 0,
      oCounter: 0,
      organized: true,
      interactive: false,
      resumeTime: null,
      playCount: 0,
      playDuration: 0,
      files: [],
      paths: ScenePaths(
        screenshot: null,
        preview: null,
        stream: 'http://test.com/$id.mp4',
      ),
      urls: const [],
      studioId: null,
      studioName: null,
      studioImagePath: null,
      performerIds: const [],
      performerNames: const [],
      performerImagePaths: const [],
      tagIds: const [],
      tagNames: const [],
    );
  }

  testWidgets('SceneDetailsPage shows linked galleries', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [
        sceneRepositoryProvider.overrideWithValue(mockRepo),
        sceneGalleriesProvider(testScene.id).overrideWith(
          (ref) => const [Gallery(id: 'g1', title: 'Linked Gallery')],
        ),
      ],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(GalleryStrip), findsOneWidget);
    expect(find.text('Linked Gallery'), findsOneWidget);
  });

  testWidgets('SceneDetailsPage lists groups with the scene number', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final scene = testScene.copyWith(
      groups: const [
        SceneGroupMembership(id: 'g7', name: 'Sample Shorts', sceneIndex: 4),
      ],
    );
    final mockRepo = MockGraphQLSceneRepository()..withData([scene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: scene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    final tile = find.widgetWithText(RelatedEntityTile, 'Sample Shorts');
    await tester.scrollUntilVisible(
      tile,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tile, findsOneWidget);
    expect(
      find.descendant(of: tile, matching: find.text('#4')),
      findsOneWidget,
    );
  });

  testWidgets('SceneDetailsPage shows the gesture tip once', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await prefs.setBool(OneTimeTip.sceneDetails.key, true);
    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Watching a scene'), findsOneWidget);
    expect(find.text('Double-tap left/right to seek 10s'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Watching a scene'), findsNothing);
    expect(OneTimeTip.sceneDetails.isPending(prefs), isFalse);
  });

  for (final (width, twoColumns) in [(692.0, false), (1000.0, true)]) {
    testWidgets('SceneDetailsPage at $width uses two columns: $twoColumns', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
        child: SceneDetailsPage(sceneId: testScene.id),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(
        find.byType(DetailPageScrollView),
        twoColumns ? findsNWidgets(2) : findsOneWidget,
      );
    });
  }

  testWidgets('SceneDetailsPage renders scene info', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Test Scene'), findsOneWidget);
    expect(find.text('Test Studio'), findsOneWidget);
    expect(find.byKey(const Key('scene_header_metadata')), findsNothing);
    expect(find.text('Metadata'), findsOneWidget);
    expect(
      tester.getCenter(find.text('2024')).dx,
      greaterThan(tester.getCenter(find.text('Test Studio')).dx),
    );
  });

  testWidgets('SceneDetailsPage can toggle metadata without a studio or year', (
    tester,
  ) async {
    final scene = testScene.copyWith(studioName: '  ', date: null);
    final mockRepo = MockGraphQLSceneRepository()..withData([scene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    final toggle = find.byKey(const Key('scene_metadata_toggle'));
    expect(
      tester.getTopLeft(toggle).dx,
      tester.getTopLeft(find.text('Test Scene')).dx,
    );
    expect(find.text(' · '), findsNothing);
    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(find.text('Play Count'), findsOneWidget);
    expect(find.byKey(const Key('scene_header_metadata')), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('scene_header_metadata')), findsNothing);
    expect(find.byKey(const Key('scene_rating_controls')), findsOneWidget);
  });

  testWidgets('SceneDetailsPage shows metadata when default hiding is off', (
    tester,
  ) async {
    await prefs.setBool('hide_scene_technical_metadata', false);
    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.byKey(const Key('scene_header_metadata')), findsOneWidget);
  });

  testWidgets(
    'SceneDetailsPage hides unset metadata even with auto-display on',
    (tester) async {
      await prefs.remove('show_scene_metadata_section');
      await prefs.setBool('hide_scene_technical_metadata', false);
      final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
        child: SceneDetailsPage(sceneId: testScene.id),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Test Studio'), findsOneWidget);
      expect(find.text('2024'), findsOneWidget);
      expect(find.byKey(const Key('scene_metadata_toggle')), findsNothing);
      expect(find.byKey(const Key('scene_header_metadata')), findsNothing);
      expect(find.byKey(const Key('scene_action_info')), findsOneWidget);
    },
  );

  testWidgets(
    'SceneDetailsPage renders action controls without a panel backdrop',
    (tester) async {
      tester.view.physicalSize = const Size(400, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final scene = testScene.copyWith(details: 'Scene details');
      final mockRepo = MockGraphQLSceneRepository()..withData([scene]);

      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
        child: SceneDetailsPage(sceneId: scene.id),
      );
      await tester.pump(const Duration(seconds: 1));

      final header = find.byKey(const Key('scene_header_controls'));
      final details = find.byKey(const Key('scene_details_section'));
      expect(
        find.descendant(of: header, matching: find.text('Test Scene')),
        findsNothing,
      );
      expect(
        find.descendant(of: header, matching: find.text('Test Studio')),
        findsNothing,
      );
      expect(
        find.descendant(
          of: header,
          matching: find.byKey(const Key('scene_rating_controls')),
        ),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: header, matching: find.byType(SectionPanel)),
        findsNothing,
      );
      expect(tester.widget<SectionPanel>(details), isA<SectionPanel>());
    },
  );

  testWidgets('SceneDetailsPage refresh action is desktop-only', (
    tester,
  ) async {
    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    Future<void> pump({required bool isDesktop}) => pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [
        sceneRepositoryProvider.overrideWithValue(mockRepo),
        desktopCapabilitiesProvider.overrideWithValue(isDesktop),
      ],
      child: SceneDetailsPage(sceneId: testScene.id),
    );

    await pump(isDesktop: true);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('scene_action_more')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('scene_action_refresh')));
    await tester.tap(find.byKey(const Key('scene_action_refresh')));
    await tester.pump();
    expect(mockRepo.getSceneByIdRefreshValues, contains(true));

    await pump(isDesktop: false);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('scene_action_more')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('scene_action_refresh')), findsNothing);
    Navigator.of(tester.element(find.byKey(const Key('scene_action_edit'))))
        .pop();
    await tester.pumpAndSettle();
  });

  for (final width in [320.0, 600.0, 1100.0, 1600.0]) {
    for (final scale in [0.8, 1.0, 1.5]) {
      testWidgets('scene actions stay on one line at $width / $scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await prefs.setDouble('app_global_scale_factor', scale);
        final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);
        await pumpTestWidget(
          tester,
          prefs: prefs,
          overrides: [
            sceneRepositoryProvider.overrideWithValue(mockRepo),
            desktopCapabilitiesProvider.overrideWithValue(true),
          ],
          child: Theme(
            data: AppTheme.buildTheme(
              Brightness.light,
              const Color(0xFF0F766E),
              fontSizeFactor: scale,
            ),
            child: SceneDetailsPage(sceneId: testScene.id),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(RatingButton), findsOneWidget);
        final actionKeys = [
          'scene_rating_controls',
          'scene_action_add_o',
          'scene_action_info',
          'scene_action_download',
          if (width < 600) 'scene_action_more',
          if (width >= 600) ...[
            'scene_action_add_marker',
            'scene_action_edit',
            'scene_action_refresh',
            'scene_action_delete',
          ],
        ];
        final buttons = [
          for (final key in actionKeys) tester.getRect(find.byKey(Key(key))),
        ];
        final viewport = tester.getRect(
          find.byKey(const Key('scene_header_controls')),
        );
        if (buttons.last.right <= viewport.right) {
          expect(
            buttons.first.left - viewport.left,
            closeTo(viewport.right - buttons.last.right, 0.1),
          );
        }
        final gap = buttons[1].left - buttons[0].right;
        for (var i = 1; i < buttons.length; i++) {
          expect(buttons[i].center.dy, closeTo(buttons.first.center.dy, 0.1));
          expect(buttons[i].left - buttons[i - 1].right, closeTo(gap, 0.1));
        }
        if (width < 600) {
          for (final key in [
            'scene_action_add_marker',
            'scene_action_edit',
            'scene_action_delete',
          ]) {
            expect(find.byKey(Key(key)), findsNothing);
          }
          await openSceneActions(tester);
        } else {
          expect(find.byKey(const Key('scene_action_more')), findsNothing);
        }
        for (final key in [
          'scene_action_add_marker',
          'scene_action_edit',
          'scene_action_delete',
        ]) {
          expect(find.byKey(Key(key)), findsOneWidget);
        }
        await tester.ensureVisible(
          find.byKey(const Key('scene_action_delete')),
        );
        await tester.tap(find.byKey(const Key('scene_action_delete')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('scene_action_edit')),
          width < 600 ? findsNothing : findsOneWidget,
        );
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(mockRepo.deletedSceneId, isNull);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('SceneDetailsPage places metadata between byline and actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    final controls = find.byKey(const Key('scene_header_controls'));
    await tester.tap(find.byKey(const Key('scene_metadata_toggle')));
    await tester.pumpAndSettle();
    final metadata = find.byKey(const Key('scene_header_metadata'));
    final studio = find.text('Test Studio');

    expect(
      tester.getBottomLeft(studio).dy,
      lessThan(tester.getTopLeft(metadata).dy),
    );
    expect(
      tester.getBottomLeft(metadata).dy,
      lessThan(tester.getTopLeft(controls).dy),
    );
  });

  testWidgets(
    'SceneDetailsPage stacks its header without scaled-text overflow',
    (tester) async {
      tester.view.physicalSize = const Size(400, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: SceneDetailsPage(sceneId: testScene.id),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      final identity = find.byKey(const Key('scene_header_identity'));
      final controls = find.byKey(const Key('scene_header_controls'));
      await tester.tap(find.byKey(const Key('scene_metadata_toggle')));
      await tester.pumpAndSettle();
      final metadata = find.byKey(const Key('scene_header_metadata'));
      final rating = find.byKey(const Key('scene_rating_controls'));
      final actions = find.byKey(const Key('scene_action_buttons'));

      expect(
        tester.getBottomLeft(identity).dy,
        lessThan(tester.getTopLeft(controls).dy),
      );
      expect(tester.getTopLeft(metadata).dy, greaterThan(0));
      expect(
        tester.getCenter(actions).dy,
        closeTo(tester.getCenter(rating).dy, 0.1),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('SceneDetailsPage offsets video below top safe area on mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: const MediaQuery(
        data: MediaQueryData(padding: EdgeInsets.only(top: 24)),
        child: SceneDetailsPage(sceneId: 's1'),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(tester.getTopLeft(find.byType(SceneVideoPlayer)).dy, equals(24));
  });

  testWidgets('SceneDetailsPage shows the queue copy while details load', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repo = _SlowDetailsRepository();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sceneRepositoryProvider.overrideWithValue(repo),
        desktopCapabilitiesProvider.overrideWithValue(true),
      ],
    );
    addTearDown(container.dispose);
    container.read(playbackQueueProvider.notifier).setSequence([testScene], 0);
    Object? edited;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => SceneDetailsPage(sceneId: testScene.id),
              ),
              GoRoute(
                path: '/scenes/scene/:id/edit',
                builder: (_, state) {
                  edited = state.extra;
                  return const SizedBox();
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final player = tester.state(find.byType(SceneVideoPlayer));
    expect(find.text('Test Scene'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('scene_action_edit')));
    await tester.tap(find.byKey(const Key('scene_action_edit')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(edited, isNull, reason: 'the copy has no details to edit');

    final loaded = testScene.copyWith(details: 'Loaded details');
    repo.details.complete(loaded);
    await tester.pump();
    expect(find.text('Loaded details', skipOffstage: false), findsOneWidget);
    expect(tester.state(find.byType(SceneVideoPlayer)), same(player));
    await tester.pump(const Duration(seconds: 1));
    expect(edited, loaded);
  });

  testWidgets('SceneDetailsPage two-column panel spans only the left column', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);
    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    final panel = tester.getRect(find.byKey(const Key('scene_details_panel')));
    final divider = tester.getRect(find.byType(VerticalDivider));
    expect(panel.left, 0);
    expect(panel.right, closeTo(divider.left, 0.5));
    expect(
      panel.top,
      closeTo(tester.getRect(find.byType(SceneVideoPlayer)).bottom, 0.5),
    );
  });

  for (final (name, width, height) in [
    ('16:9', 1920, 1080),
    ('4:3', 640, 480),
    ('21:9', 2560, 1080),
    ('square', 1080, 1080),
    ('vertical', 720, 1280),
  ]) {
    testWidgets('theater mode fits a $name video and scrolls its panel', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 700);
      tester.view.devicePixelRatio = 1.0;
      // Enough content to scroll.
      tester.view.padding = const FakeViewPadding(bottom: 120);
      addTearDown(tester.view.reset);

      final mockRepo = MockGraphQLSceneRepository()
        ..withData([
          testScene.copyWith(
            details: List.filled(60, 'Line').join('\n'),
            tagIds: [for (var i = 0; i < 60; i++) 't$i'],
            tagNames: [for (var i = 0; i < 60; i++) 'Tag number $i'],
            files: [
              SceneFile(
                format: null,
                width: width,
                height: height,
                videoCodec: null,
                audioCodec: null,
                bitRate: null,
                duration: null,
                frameRate: null,
              ),
            ],
          ),
        ]);
      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
        child: SceneDetailsPage(sceneId: testScene.id),
      );
      await tester.pump(const Duration(seconds: 1));

      final video = find.byType(SceneVideoPlayer);
      final panel = find.byKey(const Key('scene_details_panel'));
      final handle = find.byKey(const Key('scene_panel_handle'));
      final player = tester.state(video);
      double top() => tester.getTopLeft(panel).dy;
      expect(tester.getSize(video).width, lessThan(800));

      tester.widget<SceneVideoPlayer>(video).onTheaterToggle!();
      await tester.pumpAndSettle();
      expect(prefs.getBool(TheaterModeNotifier.storageKey), isTrue);
      expect(find.byType(VerticalDivider), findsNothing);
      expect(tester.state(video), same(player));
      expect(tester.getSize(video).width, 1200);
      expect(tester.getSize(panel).width, 1200);
      final resting = top();
      expect(resting, closeTo(tester.getSize(video).height, 0.5));
      expect(resting, inInclusiveRange(560, 680));

      final content = find
          .descendant(of: panel, matching: find.byType(Scrollable))
          .first;
      double scrolled() =>
          tester.state<ScrollableState>(content).position.pixels;
      Future<void> wheel(Offset at, double dy) async {
        await tester.sendEventToBinding(
          PointerScrollEvent(position: at, scrollDelta: Offset(0, dy)),
        );
        await tester.pump();
      }

      // Down raises the panel from the video and the panel, then scrolls.
      await wheel(const Offset(600, 200), 100);
      expect(top(), closeTo(resting - 100, 0.5));
      await wheel(Offset(600, top() + 60), 100);
      expect(top(), closeTo(resting - 200, 0.5));
      expect(scrolled(), 0);
      await wheel(const Offset(600, 690), 1000);
      expect(top(), closeTo(84, 0.5));
      await wheel(const Offset(600, 600), 100);
      expect(scrolled(), greaterThan(0));
      expect(top(), closeTo(84, 0.5));

      // Up scrolls back first, then lowers the panel.
      await wheel(const Offset(600, 600), -100);
      expect(scrolled(), 0);
      expect(top(), closeTo(84, 0.5));
      await wheel(const Offset(600, 600), -1000);
      expect(top(), closeTo(resting, 0.5));

      // A trackpad swipe raises the panel without scrolling the content.
      final trackpad = await tester.createGesture(
        kind: PointerDeviceKind.trackpad,
      );
      final start = Offset(600, resting + 10);
      await trackpad.panZoomStart(start);
      for (var i = 1; i <= 10; i++) {
        await trackpad.panZoomUpdate(start, pan: Offset(0, -20.0 * i));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await trackpad.panZoomEnd();
      await tester.pumpAndSettle();
      expect(top(), inExclusiveRange(resting - 220, resting - 100));
      expect(scrolled(), 0);

      // The handle raises and lowers the panel, by click or keyboard.
      await tester.tap(handle);
      await tester.pumpAndSettle();
      expect(top(), closeTo(84, 0.5));
      Focus.of(tester.element(handle)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(top(), closeTo(resting, 0.5));

      // Narrow pages ignore the mode and cannot toggle it.
      tester.view.physicalSize = const Size(700, 700);
      await tester.pumpAndSettle();
      expect(tester.widget<SceneVideoPlayer>(video).onTheaterToggle, isNull);
      tester.view.physicalSize = const Size(1200, 700);
      await tester.pumpAndSettle();
      tester.widget<SceneVideoPlayer>(video).onTheaterToggle!();
      await tester.pumpAndSettle();
      expect(find.byType(VerticalDivider), findsOneWidget);
      expect(tester.state(video), same(player));
    });
  }

  testWidgets('SceneDetailsPage pins the byline close under the title', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 440);
    tester.view.devicePixelRatio = 1.0;
    // Enough content to scroll.
    tester.view.padding = const FakeViewPadding(bottom: 120);
    addTearDown(tester.view.reset);

    final mockRepo = MockGraphQLSceneRepository()
      ..withData([testScene.copyWith(details: 'Some details')]);
    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    final section = find.byKey(const Key('scene_header_title'));
    final studio = find.text('Test Studio');
    final year = find.text('2024');
    final title = tester.getRect(
      find.descendant(of: section, matching: find.text('Test Scene')),
    );
    final studioRect = tester.getRect(studio);
    expect(studioRect.top - title.bottom, inInclusiveRange(0, 8));
    expect(tester.getRect(year).top, closeTo(studioRect.top, 1));
    // The same gap above and below the action row.
    final controls = tester.getRect(
      find.byKey(const Key('scene_header_controls')),
    );
    final details = tester.getRect(
      find
          .ancestor(
            of: find.text('Some details', skipOffstage: false),
            matching: find.byType(Container, skipOffstage: false),
          )
          .first,
    );
    expect(controls.top - studioRect.bottom, closeTo(16, 1));
    // All of it is pinned, so scrolled content keeps that distance too.
    expect(tester.getRect(section).bottom, closeTo(controls.top, 1));
    expect(details.top - controls.bottom, closeTo(16, 1));

    final content = find.descendant(
      of: find.byKey(const Key('scene_details_panel')),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(content.first).position;
    position.jumpTo(30);
    await tester.pump();
    expect(tester.getRect(studio), studioRect);

    // Facts expand at the start of the content, so it scrolls back there.
    await tester.tap(find.byKey(const Key('scene_metadata_toggle')));
    await tester.pump();
    expect(position.pixels, 0);
    expect(find.byKey(const Key('scene_header_metadata')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SceneDetailsPage clips a tall title section in a low panel', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final scene = testScene.copyWith(title: 'A very long scene title ' * 8);
    final mockRepo = MockGraphQLSceneRepository()..withData([scene]);
    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: scene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(
      tester.getSize(find.byKey(const Key('scene_header_title'))).height,
      greaterThan(
        tester.getSize(find.byKey(const Key('scene_details_panel'))).height,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'SceneDetailsPage panel content scrolls before moving the panel',
    (tester) async {
      tester.view.physicalSize = const Size(400, 440);
      tester.view.devicePixelRatio = 1.0;
      // Enough content to scroll.
      tester.view.padding = const FakeViewPadding(bottom: 120);
      addTearDown(tester.view.reset);

      final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);
      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
        child: SceneDetailsPage(sceneId: testScene.id),
      );
      await tester.pump(const Duration(seconds: 1));

      final panel = find.byKey(const Key('scene_details_panel'));
      final content = find
          .descendant(of: panel, matching: find.byType(Scrollable))
          .first;
      ScrollPosition position() =>
          tester.state<ScrollableState>(content).position;
      double panelTop() => tester.getTopLeft(panel).dy;
      final restingTop = panelTop();
      expect(position().maxScrollExtent, greaterThan(30));

      final title = find.byKey(const Key('scene_header_title'));
      final titleRect = tester.getRect(title);
      final grip = titleRect.bottomRight + const Offset(-10, 4);
      await tester.dragFrom(grip, const Offset(0, -25));
      await tester.pump();
      expect(position().pixels, greaterThan(0));
      expect(panelTop(), restingTop);
      expect(tester.getRect(title), titleRect, reason: 'the title is pinned');

      // Back at the top, the panel is already at its lowest position.
      await tester.dragFrom(grip, const Offset(0, 400));
      await tester.pump();
      expect(position().pixels, 0);
      expect(panelTop(), restingTop);

      // Only the drag beyond the content's end raises the panel.
      await tester.dragFrom(grip, const Offset(0, -3000));
      await tester.pump();
      expect(position().extentAfter, 0);
      expect(panelTop(), closeTo(440 * 0.12, 0.5));

      // A vertical swipe on the pinned title moves the panel like the handle.
      await tester.drag(title, const Offset(0, 100));
      await tester.pump();
      expect(panelTop(), greaterThan(440 * 0.12 + 50));
    },
  );

  testWidgets('SceneDetailsPage panel flings to its ends on a fast release', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);
    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    final handle = find.byKey(const Key('scene_panel_handle'));
    final panel = find.byKey(const Key('scene_details_panel'));
    double panelTop() => tester.getTopLeft(panel).dy;
    final restingTop = panelTop();

    // A slow drag stops where the finger lifts.
    final gesture = await tester.startGesture(tester.getCenter(handle));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, -10));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(panelTop(), closeTo(restingTop - 100, 1));

    // A short fast flick springs to the top, then back to the bottom.
    await tester.fling(handle, const Offset(0, -60), 2000);
    await tester.pumpAndSettle();
    expect(panelTop(), closeTo(1000 * 0.12, 0.5));
    await tester.fling(handle, const Offset(0, 60), 2000);
    await tester.pumpAndSettle();
    expect(panelTop(), closeTo(restingTop, 0.5));
  });

  for (final active in [true, false]) {
    testWidgets('pulling the video down enters fullscreen (active: $active)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      final player = _MarkerPlayerState(active ? testScene : null);
      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [
          sceneRepositoryProvider.overrideWithValue(
            MockGraphQLSceneRepository()..withData([testScene]),
          ),
          playerStateProvider.overrideWith(() => player),
        ],
        child: SceneDetailsPage(sceneId: testScene.id),
      );
      await tester.pump(const Duration(seconds: 1));

      final video = tester.getRect(find.byType(SceneVideoPlayer));
      final panel = find.byKey(const Key('scene_details_panel'));
      final grip = video.center + const Offset(120, -40);
      final restingTop = tester.getTopLeft(panel).dy;

      // Too short, taken back, or on the panel's own handle.
      await tester.dragFrom(grip, const Offset(0, 50));
      final undone = await tester.startGesture(grip);
      for (final dy in [30.0, 30.0, 30.0, -30.0, -30.0]) {
        await undone.moveBy(Offset(0, dy));
      }
      await undone.up();
      await tester.drag(
        find.byKey(const Key('scene_panel_handle')),
        const Offset(0, 150),
      );
      await tester.pump();
      expect(player.fullscreen, isFalse);
      expect(tester.getTopLeft(panel).dy, restingTop);

      // A drag that lowers a raised panel stops there.
      await tester.dragFrom(grip, const Offset(0, -60));
      await tester.pump();
      expect(tester.getTopLeft(panel).dy, lessThan(restingTop));
      await tester.dragFrom(grip, const Offset(0, 200));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getTopLeft(panel).dy, closeTo(restingTop, 0.5));
      expect(player.fullscreen, isFalse);

      // The hint names the action once letting go would trigger it.
      bool hinted() => tester
          .widget<PlayerGestureFeedback>(
            find.byKey(const Key('scene_pull_hint')),
          )
          .visible;
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      expect(hinted(), isFalse);
      final pull = await tester.startGesture(grip);
      await pull.moveBy(const Offset(0, 40));
      await pull.moveBy(const Offset(0, 10));
      await tester.pump();
      expect(hinted(), isTrue);
      expect(find.text('Pull for fullscreen'), findsOneWidget);
      expect(haptics, isEmpty);
      await pull.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(find.text('Release for fullscreen'), findsOneWidget);
      expect(haptics, hasLength(1));
      await pull.up();
      await tester.pump();
      expect(hinted(), isFalse);
      expect(player.fullscreen, isTrue);
      expect(player.startedScene?.id, active ? null : testScene.id);
    });

    testWidgets('a quick flick down enters fullscreen (active: $active)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      final player = _MarkerPlayerState(active ? testScene : null);
      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [
          sceneRepositoryProvider.overrideWithValue(
            MockGraphQLSceneRepository()..withData([testScene]),
          ),
          playerStateProvider.overrideWith(() => player),
        ],
        child: SceneDetailsPage(sceneId: testScene.id),
      );
      await tester.pump(const Duration(seconds: 1));
      final grip =
          tester.getRect(find.byType(SceneVideoPlayer)).center +
          const Offset(120, -40);
      final panel = find.byKey(const Key('scene_details_panel'));
      final restingTop = tester.getTopLeft(panel).dy;

      // Lowering a raised panel with a flick is not a pull.
      await tester.tap(find.byKey(const Key('scene_panel_handle')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getTopLeft(panel).dy, closeTo(120, 0.5));
      await tester.flingFrom(const Offset(320, 60), const Offset(0, 50), 1500);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getTopLeft(panel).dy, closeTo(restingTop, 0.5));
      expect(player.fullscreen, isFalse);

      await tester.flingFrom(grip, const Offset(0, 50), 1500);
      await tester.pump();
      expect(player.fullscreen, isTrue);
    });
  }

  testWidgets(
    'SceneDetailsPage panel rises over the fixed video and swaps to info',
    (tester) async {
      tester.view.physicalSize = const Size(400, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);
      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
        child: SceneDetailsPage(sceneId: testScene.id),
      );
      await tester.pump(const Duration(seconds: 1));

      final video = find.byType(SceneVideoPlayer);
      final panel = find.byKey(const Key('scene_details_panel'));
      double panelTop() => tester.getTopLeft(panel).dy;
      final videoRect = tester.getRect(video);
      expect(panelTop(), closeTo(videoRect.bottom, 0.5));

      // A vertical swipe on the inline video moves the panel, not the video.
      await tester.dragFrom(
        videoRect.center + const Offset(120, 0),
        const Offset(0, -100),
      );
      await tester.pump();
      expect(panelTop(), lessThan(videoRect.bottom - 50));
      expect(tester.getRect(video), videoRect);

      // The panel stops at 88% of the page and never drops below the video.
      await tester.dragFrom(
        videoRect.center + const Offset(120, 0),
        const Offset(0, -2000),
      );
      await tester.pump();
      expect(panelTop(), closeTo(1000 * 0.12, 0.5));
      await tester.dragFrom(
        tester.getTopLeft(panel) + const Offset(200, 8),
        const Offset(0, 2000),
      );
      await tester.pumpAndSettle();
      expect(panelTop(), closeTo(videoRect.bottom, 0.5));

      final info = find.byKey(const Key('scene_action_info'));
      await tester.ensureVisible(info);
      await tester.tap(info);
      await tester.pump();
      expect(find.byKey(const Key('scene_info_panel')), findsOneWidget);
      expect(panel, findsNothing);

      // The info panel shares the handle, and its pinned header drags too.
      final infoPanel = find.byKey(const Key('scene_info_panel'));
      final infoTop = tester.getTopLeft(infoPanel).dy;
      await tester.drag(
        find.byKey(const Key('scene_panel_handle')),
        const Offset(0, -100),
      );
      await tester.pump();
      expect(tester.getTopLeft(infoPanel).dy, lessThan(infoTop - 50));
      final header = find.descendant(
        of: infoPanel,
        matching: find.byType(DetailsSheetHeader),
      );
      await tester.drag(header, const Offset(0, 80));
      await tester.pump();
      expect(tester.getTopLeft(infoPanel).dy, greaterThan(infoTop - 50));

      // Back closes the info panel before leaving the page.
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(panel, findsOneWidget);
      expect(find.byType(SceneDetailsPage), findsOneWidget);

      await tester.ensureVisible(info);
      await tester.tap(info);
      await tester.pump();
      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      expect(panel, findsOneWidget);
    },
  );

  testWidgets('SceneDetailsPage updates rating', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    final ratingButton = find.byType(RatingButton);
    expect(ratingButton, findsOneWidget);
    await tester.tap(ratingButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final picker = find.byType(RatingPicker);
    expect(picker, findsOneWidget);
    expect(
      find.descendant(of: picker, matching: find.byIcon(Icons.star)),
      findsNWidgets(2),
    );
    final unselectedStar = find.descendant(
      of: picker,
      matching: find.byIcon(Icons.star_border),
    );
    expect(unselectedStar, findsNWidgets(3));

    await tester.tap(unselectedStar.first);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.byType(RatingPicker), findsNothing);
  });

  testWidgets('SceneDetailsPage increments O count', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('5'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.water_drop_outlined));
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets(
    'SceneDetailsPage hides markers section when scene has no markers',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
        child: SceneDetailsPage(sceneId: testScene.id),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Markers'), findsNothing);
    },
  );

  for (final kind in [
    EntityMediaFilterKind.performer,
    EntityMediaFilterKind.studio,
  ]) {
    testWidgets('SceneDetailsPage preserves $kind preview order', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final currentScene = sceneWithoutStudio('s1', 'Current Scene').copyWith(
        performerIds: kind == EntityMediaFilterKind.performer
            ? const ['p1']
            : const [],
        performerNames: kind == EntityMediaFilterKind.performer
            ? const ['Alex']
            : const [],
        studioId: kind == EntityMediaFilterKind.studio ? 'p1' : null,
        studioName: kind == EntityMediaFilterKind.studio ? 'Studio' : null,
      );
      final relatedScenes = List.generate(
        5,
        (index) => sceneWithoutStudio('related-$index', 'Related Scene $index'),
      );
      final mockRepo = MockGraphQLSceneRepository()
        ..withData([currentScene, ...relatedScenes]);

      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [
          sceneRepositoryProvider.overrideWithValue(mockRepo),
          entityMediaPreviewProvider(kind, 'p1').overrideWith(
            (ref) async => [
              relatedScenes.first,
              currentScene,
              ...relatedScenes.skip(1),
            ],
          ),
        ],
        child: SceneDetailsPage(sceneId: currentScene.id),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(
        find.text(
          kind == EntityMediaFilterKind.performer
              ? 'More From Alex'
              : 'More From Studio',
        ),
        findsOneWidget,
      );
      final strip = tester.widget<SceneStrip>(find.byType(SceneStrip));
      expect(
        strip.scenes.map((scene) => scene.id),
        relatedScenes.map((scene) => scene.id),
      );
      expect(
        find.descendant(
          of: find.byType(SceneCard),
          matching: find.text('Current Scene'),
        ),
        findsNothing,
      );
    });
  }

  testWidgets('SceneDetailsPage displays existing scene markers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final sceneWithMarker = testScene.copyWith(
      markers: const [
        SceneMarker(
          id: 'm1',
          title: 'Opening beat',
          seconds: 65,
          endSeconds: 95,
          screenshot: null,
          preview: null,
          stream: null,
          primaryTagId: 't1',
          primaryTagName: 'Beat',
          tagIds: ['t1'],
          tagNames: ['Beat'],
        ),
      ],
    );
    final mockRepo = MockGraphQLSceneRepository()..withData([sceneWithMarker]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: sceneWithMarker.id),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Markers'), findsOneWidget);
    expect(find.text('Opening beat'), findsOneWidget);
    expect(find.text('01:05 - 01:35'), findsOneWidget);
  });

  for (final active in [true, false]) {
    testWidgets('marker jumps to fractional time (active: $active)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final scene = testScene.copyWith(
        markers: const [
          SceneMarker(
            id: 'jump',
            title: 'Jump here',
            seconds: 65.25,
            endSeconds: null,
            screenshot: null,
            preview: null,
            stream: null,
            primaryTagId: null,
            primaryTagName: null,
            tagIds: [],
            tagNames: [],
          ),
        ],
      );
      final player = _MarkerPlayerState(active ? scene : null);
      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [
          sceneRepositoryProvider.overrideWithValue(
            MockGraphQLSceneRepository()..withData([scene]),
          ),
          playerStateProvider.overrideWith(() => player),
        ],
        child: SceneDetailsPage(sceneId: scene.id),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.ensureVisible(find.text('Jump here'));
      await tester.tap(find.text('Jump here'));
      await tester.pump();
      expect(player.target, const Duration(milliseconds: 65250));
      expect(player.startedScene?.id, active ? null : scene.id);
      expect(find.text('Delete marker'), findsNothing);

      player.target = null;
      await tester.tap(find.byTooltip('Delete marker Jump here'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Delete marker'), findsOneWidget);
      expect(player.target, isNull);
    });
  }

  testWidgets('SceneDetailsPage creates marker then refreshes scene details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    await openSceneActions(tester);
    await tapSceneMenuAction(tester, 'scene_action_add_marker');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'New marker');
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pumpAndSettle();

    expect(mockRepo.createdSceneMarkers, hasLength(1));
    expect(mockRepo.createdSceneMarkers.single.sceneId, testScene.id);
    expect(mockRepo.createdSceneMarkers.single.title, 'New marker');
    expect(mockRepo.createdSceneMarkers.single.seconds, 0);
    expect(mockRepo.getSceneByIdRefreshValues, contains(true));
  });

  testWidgets(
    'SceneDetailsPage uses current player time and fallback title for unnamed marker',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [
          sceneRepositoryProvider.overrideWithValue(mockRepo),
          playerStateProvider.overrideWith(
            () => _TestPlayerState(
              activeScene: testScene,
              position: const Duration(seconds: 65),
            ),
          ),
        ],
        child: SceneDetailsPage(sceneId: testScene.id),
      );
      await tester.pump(const Duration(seconds: 1));

      await openSceneActions(tester);
      await tapSceneMenuAction(tester, 'scene_action_add_marker');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(mockRepo.createdSceneMarkers, hasLength(1));
      expect(mockRepo.createdSceneMarkers.single.title, 'Test Scene - 01:05');
      expect(mockRepo.createdSceneMarkers.single.seconds, 65);
    },
  );

  testWidgets('SceneDetailsPage deletes marker after confirmation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final sceneWithMarker = testScene.copyWith(
      markers: const [
        SceneMarker(
          id: 'm1',
          title: 'Opening beat',
          seconds: 65,
          endSeconds: null,
          screenshot: null,
          preview: null,
          stream: null,
          primaryTagId: 't1',
          primaryTagName: 'Beat',
          tagIds: ['t1'],
          tagNames: ['Beat'],
        ),
      ],
    );
    final mockRepo = MockGraphQLSceneRepository()..withData([sceneWithMarker]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: sceneWithMarker.id),
    );
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byTooltip('Delete marker Opening beat'));
    await tester.pumpAndSettle();

    expect(find.text('Delete marker'), findsOneWidget);
    expect(find.text('Delete marker "Opening beat"?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(mockRepo.deletedSceneMarkerIds, ['m1']);
    expect(mockRepo.getSceneByIdRefreshValues, contains(true));
  });

  testWidgets('SceneDetailsPage deletes metadata only by default', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    await openSceneActions(tester);
    await tapSceneMenuAction(tester, 'scene_action_delete');
    await tester.pumpAndSettle();

    expect(find.text('Delete scene'), findsOneWidget);
    expect(find.textContaining('Delete metadata only'), findsOneWidget);
    expect(find.text('Files'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(mockRepo.deletedSceneId, testScene.id);
    expect(mockRepo.deletedSceneDeleteFile, isFalse);
    expect(mockRepo.deletedSceneDeleteGenerated, isTrue);
  });

  testWidgets('SceneDetailsPage can delete scene files', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockRepo = MockGraphQLSceneRepository()..withData([testScene]);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: testScene.id),
    );
    await tester.pump(const Duration(seconds: 1));

    await openSceneActions(tester);
    await tapSceneMenuAction(tester, 'scene_action_delete');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Files'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(mockRepo.deletedSceneId, testScene.id);
    expect(mockRepo.deletedSceneDeleteFile, isTrue);
    expect(mockRepo.deletedSceneDeleteGenerated, isTrue);
  });

  testWidgets('SceneDetailsPage cancel leaves scene and queue unchanged', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final deletedScene = sceneWithoutStudio('s1', 'Deleted Scene');
    final nextScene = sceneWithoutStudio('s2', 'Next Scene');
    final mockRepo = MockGraphQLSceneRepository()
      ..withData([deletedScene, nextScene]);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sceneRepositoryProvider.overrideWithValue(mockRepo),
        sceneGalleriesProvider.overrideWith((ref, arg) => const []),
        sceneStreamsProvider.overrideWith((ref, arg) => const []),
      ],
    );
    addTearDown(container.dispose);
    container.read(playbackQueueProvider.notifier).setSequence([
      deletedScene,
      nextScene,
    ], 0);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) =>
                    SceneDetailsPage(sceneId: deletedScene.id),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    await openSceneActions(tester);
    await tapSceneMenuAction(tester, 'scene_action_delete');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    final queueState = container.read(playbackQueueProvider);
    expect(mockRepo.deletedSceneId, isNull);
    expect(queueState.sequence.map((scene) => scene.id), ['s1', 's2']);
    expect(queueState.currentIndex, 0);
    expect(find.text('Deleted Scene'), findsOneWidget);
  });

  testWidgets('SceneDetailsPage failed deletion preserves queue and route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final deletedScene = sceneWithoutStudio('s1', 'Deleted Scene');
    final nextScene = sceneWithoutStudio('s2', 'Next Scene');
    final mockRepo = MockGraphQLSceneRepository()
      ..withData([deletedScene, nextScene]);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sceneRepositoryProvider.overrideWithValue(mockRepo),
        sceneGalleriesProvider.overrideWith((ref, arg) => const []),
        sceneStreamsProvider.overrideWith((ref, arg) => const []),
      ],
    );
    addTearDown(container.dispose);
    container.read(playbackQueueProvider.notifier).setSequence([
      deletedScene,
      nextScene,
    ], 0);
    final router = GoRouter(
      initialLocation: '/scenes/scene/${deletedScene.id}',
      routes: [
        GoRoute(
          path: '/scenes',
          builder: (context, state) => const Scaffold(body: Text('Scene list')),
          routes: [
            GoRoute(
              path: 'scene/:id',
              builder: (context, state) =>
                  SceneDetailsPage(sceneId: state.pathParameters['id']!),
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    mockRepo.withError('server refused deletion');
    await openSceneActions(tester);
    await tapSceneMenuAction(tester, 'scene_action_delete');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    final queueState = container.read(playbackQueueProvider);
    expect(router.routeInformationProvider.value.uri.path, '/scenes/scene/s1');
    expect(queueState.sequence.map((scene) => scene.id), ['s1', 's2']);
    expect(queueState.currentIndex, 0);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    )!;
    expect(find.text(l10n.request_failed), findsOneWidget);
  });

  testWidgets('SceneDetailsPage removes deleted scene from playback queue', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final previousScene = sceneWithoutStudio('s0', 'Previous Scene');
    final deletedScene = sceneWithoutStudio('s1', 'Deleted Scene');
    final nextScene = sceneWithoutStudio('s2', 'Next Scene');
    final mockRepo = MockGraphQLSceneRepository()
      ..withData([previousScene, deletedScene, nextScene]);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sceneRepositoryProvider.overrideWithValue(mockRepo),
        sceneGalleriesProvider.overrideWith((ref, arg) => const []),
        sceneStreamsProvider.overrideWith((ref, arg) => const []),
      ],
    );
    addTearDown(container.dispose);
    container.read(playbackQueueProvider.notifier).setSequence([
      previousScene,
      deletedScene,
      nextScene,
    ], 1);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) =>
                    SceneDetailsPage(sceneId: deletedScene.id),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    await openSceneActions(tester);
    await tapSceneMenuAction(tester, 'scene_action_delete');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    final queueState = container.read(playbackQueueProvider);
    expect(queueState.sequence.map((scene) => scene.id), ['s0', 's2']);
    expect(queueState.currentIndex, 0);
  });

  testWidgets(
    'SceneDetailsPage deletion redirects direct details to scene list',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final deletedScene = sceneWithoutStudio('s1', 'Deleted Scene');
      final mockRepo = MockGraphQLSceneRepository()..withData([deletedScene]);
      final router = GoRouter(
        initialLocation: '/scenes/scene/${deletedScene.id}',
        routes: [
          GoRoute(
            path: '/scenes',
            builder: (context, state) =>
                const Scaffold(body: Text('Scene list')),
            routes: [
              GoRoute(
                path: 'scene/:id',
                builder: (context, state) =>
                    SceneDetailsPage(sceneId: state.pathParameters['id']!),
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            sceneRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: MaterialApp.router(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      await openSceneActions(tester);
      await tapSceneMenuAction(tester, 'scene_action_delete');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/scenes');
      expect(find.text('Scene list'), findsOneWidget);
    },
  );

  testWidgets('SceneDetailsPage deletion pops to previous scene details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final previousScene = sceneWithoutStudio('s0', 'Previous Scene');
    final deletedScene = sceneWithoutStudio('s1', 'Deleted Scene');
    final mockRepo = MockGraphQLSceneRepository()
      ..withData([previousScene, deletedScene]);
    final router = GoRouter(
      initialLocation: '/scenes/scene/${previousScene.id}',
      routes: [
        GoRoute(
          path: '/scenes',
          builder: (context, state) => const Scaffold(body: Text('Scene list')),
          routes: [
            GoRoute(
              path: 'scene/:id',
              builder: (context, state) =>
                  SceneDetailsPage(sceneId: state.pathParameters['id']!),
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sceneRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    unawaited(router.push('/scenes/scene/${deletedScene.id}'));
    await tester.pumpAndSettle();

    await openSceneActions(tester);
    await tapSceneMenuAction(tester, 'scene_action_delete');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      '/scenes/scene/${previousScene.id}',
    );
    expect(find.text('Previous Scene'), findsOneWidget);
  });

  testWidgets('SceneDetailsPage keeps tall two-column video above the panel', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final portrait = testScene.copyWith(
      files: [
        SceneFile(
          format: 'mp4',
          width: 1080,
          height: 1920,
          videoCodec: null,
          audioCodec: null,
          bitRate: null,
          duration: 60,
          frameRate: null,
        ),
      ],
    );
    final mockRepo = MockGraphQLSceneRepository()..withData([portrait]);
    await pumpTestWidget(
      tester,
      prefs: prefs,
      overrides: [sceneRepositoryProvider.overrideWithValue(mockRepo)],
      child: SceneDetailsPage(sceneId: portrait.id),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(); // The panel re-measures the video after layout.

    // The video shrinks so the panel's handle strip stays below it, while the
    // player box keeps the column width so controls are not squeezed.
    final video = tester.getRect(find.byType(SceneVideoPlayer));
    expect(video.width, greaterThan(video.height));
    final panel = tester.getRect(find.byKey(const Key('scene_details_panel')));
    expect(video.height, lessThan(900));
    expect(panel.top, closeTo(video.bottom, 0.5));
    expect(panel.top, lessThan(900));
  });

  testWidgets('SceneCard long press opens scene info media section', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final sceneWithMedia = sceneWithoutStudio('s1', 'Test Scene').copyWith(
      paths: testScene.paths.copyWith(
        screenshot: 'http://test.com/cover.jpg',
        preview: 'http://test.com/preview.mp4',
      ),
    );

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: Scaffold(body: SceneCard(scene: sceneWithMedia)),
    );

    await tester.pump(const Duration(milliseconds: 500));

    await tester.longPress(
      find.descendant(
        of: find.byType(SceneCard),
        matching: find.byWidgetPredicate(
          (widget) => widget is InkWell && widget.onLongPress != null,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final l10n = AppLocalizations.of(tester.element(find.byType(SceneCard)))!;
    expect(find.text(l10n.details_scene), findsOneWidget);
    final panel = tester.getRect(find.byType(FrostedPanel));
    expect(panel.width, 640);
    expect(panel.center.dx, 600);
    final mediaSection = find.byKey(const Key('scene_info_media_section'));
    expect(mediaSection, findsOneWidget);
    expect(
      tester.getTopLeft(mediaSection).dy,
      lessThan(tester.getTopLeft(find.text('Release Date')).dy),
    );
  });

  testWidgets(
    'Scene details sheets align with Sort beside the navigation rail',
    (tester) async {
      tester.view.physicalSize = const Size(650, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const secureStorage = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        secureStorage,
        (_) async => null,
      );
      final scene = sceneWithoutStudio('s1', 'Rail layout scene');
      final mockRepo = MockGraphQLSceneRepository()..withData([scene]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            sceneRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: Consumer(
            builder: (context, ref, _) => MaterialApp.router(
              routerConfig: ref.watch(routerProvider),
              theme: AppTheme.lightTheme,
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final rail = tester.getRect(find.byType(NavigationRail));
      final panel = find.byType(FrostedPanel);
      await tester.tap(find.byIcon(Icons.sort));
      await tester.pumpAndSettle();
      final sortBounds = tester.getRect(panel);
      expect(sortBounds.left, greaterThanOrEqualTo(rail.right));
      Navigator.of(tester.element(panel)).pop();
      await tester.pumpAndSettle();

      Future<void> checkAndCloseSceneSheet() async {
        await tester.pumpAndSettle();
        final bounds = tester.getRect(panel);
        expect(bounds.left, sortBounds.left);
        expect(bounds.right, sortBounds.right);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
      }

      // Card titles may be middle-elided, so match the source title.
      final sceneTitle = find.byWidgetPredicate(
        (w) => w is MiddleEllipsisText && w.text == scene.title,
      );
      await tester.longPress(sceneTitle);
      await checkAndCloseSceneSheet();

      await tester.tap(sceneTitle);
      await tester.pumpAndSettle();
      final info = find.byKey(const Key('scene_action_info'));
      await tester.ensureVisible(info);
      await tester.tap(info);
      await checkAndCloseSceneSheet();
    },
  );
}

class _MarkerPlayerState extends PlayerState {
  bool get fullscreen => state.isFullScreen;

  _MarkerPlayerState(this.activeScene);

  final Scene? activeScene;
  Duration? target;
  Scene? startedScene;

  @override
  GlobalPlayerState build() => GlobalPlayerState(activeScene: activeScene);

  @override
  Future<void> seek(Duration position) async => target = position;

  @override
  Future<void> playScene(
    Scene scene,
    String streamUrl, {
    String? mimeType,
    String? streamLabel,
    String? streamSource,
    Map<String, String>? httpHeaders,
    bool? prewarmAttempted,
    bool? prewarmSucceeded,
    int? prewarmLatencyMs,
    Duration? initialPosition,
    bool force = false,
  }) async {
    startedScene = scene;
    target = initialPosition;
    state = state.copyWith(activeScene: scene);
  }
}

class _TestPlayerState extends PlayerState {
  _TestPlayerState({required this.activeScene, required this.position});

  final Scene activeScene;
  final Duration position;

  @override
  GlobalPlayerState build() {
    return GlobalPlayerState(
      activeScene: activeScene,
      player: _TestPlayer(position),
    );
  }
}

class _TestPlayer extends Mock implements mk.Player {
  _TestPlayer(this.position);

  final Duration position;

  @override
  mk.PlayerState get state => _TestMediaPlayerState(position: position);

  @override
  Future<void> play() async {}
}

class _TestMediaPlayerState extends Mock implements mk.PlayerState {
  _TestMediaPlayerState({required this.position});

  @override
  final Duration position;

  @override
  bool get playing => true;
}

class _SlowDetailsRepository extends MockGraphQLSceneRepository {
  final details = Completer<Scene>();

  @override
  Future<Scene> getSceneById(String id, {bool refresh = false}) =>
      details.future;
}
