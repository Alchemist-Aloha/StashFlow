/// Library reads, media, scraping, editing and playback activity with API key auth.
///
/// End-to-end checks against a real Stash server seeded by
/// https://github.com/Alchemist-Aloha/stash-test-server.
///
/// Skipped unless `STASH_URL` is set, so the regular `flutter test` run is
/// unaffected. CI provides `STASH_URL`, `STASH_API_KEY`, `STASH_USERNAME`,
/// `STASH_PASSWORD` and `STASH_FIXTURE` (path to the profile JSON). Locally,
/// run the server's `scripts/up.sh`, then:
///
/// ```bash
/// set -a; source ../stash-test-server/stash-test-server.env; set +a
/// flutter test test/e2e
/// ```
///
/// The tests deliberately use plain `test()` (no widget binding) so requests
/// reach the real network; see `test/flutter_test_config.dart`.
@Tags(['e2e'])
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/core/domain/entities/criterion.dart';
import 'package:stash_app_flutter/features/galleries/data/repositories/graphql_gallery_repository.dart';
import 'package:stash_app_flutter/features/groups/data/repositories/graphql_group_repository.dart';
import 'package:stash_app_flutter/features/images/data/repositories/graphql_image_repository.dart';
import 'package:stash_app_flutter/features/performers/data/repositories/graphql_performer_repository.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_marker_repository.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene_marker.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_details_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_playback_adapter.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_activity_tracker.dart';
import 'package:stash_app_flutter/features/setup/data/graphql/config.graphql.dart';
import 'package:stash_app_flutter/core/domain/entities/server_profile.dart';
import 'package:stash_app_flutter/features/studios/data/repositories/graphql_studio_repository.dart';
import 'package:stash_app_flutter/features/tags/data/repositories/graphql_tag_repository.dart';

import 'package:stash_app_flutter/features/tools/data/library_tasks_repository.dart';
import 'package:stash_app_flutter/features/tools/domain/library_task.dart';

import 'package:stash_app_flutter/core/data/repositories/graphql_saved_filter_repository.dart';

import 'support/stash_e2e.dart';

void main() {
  late Fixture fixture;

  setUpAll(() async {
    if (skipReason != null) return;
    fixture = await loadFixture();
  });

  group('API key profile', skip: skipReason, () {
    late GraphQLClient client;
    late ProviderContainer container;
    late Map<String, Scene> scenesByTitle;

    setUpAll(() async {
      final profile = ServerProfile(
        id: 'e2e-api-key',
        name: 'stash-test-server',
        baseUrl: requireEnv('STASH_URL'),
        authMode: AuthMode.apiKey,
      );
      final built = await clientFor(profile, {
        'api_key': requireEnv('STASH_API_KEY'),
      });
      client = built.client;
      container = built.container;

      final page = await GraphQLSceneRepository(client)
          .findScenesPage(perPage: 100);
      scenesByTitle = {for (final s in page.scenes) s.title: s};
    });

    tearDownAll(() => container.dispose());

    test('lists every fixture scene', () async {
      final page = await GraphQLSceneRepository(client)
          .findScenesPage(perPage: 100);
      expect(page.totalCount, fixture.count('scenes'));
      expect(scenesByTitle.keys, containsAll(fixture.sceneTitles));
    });

    test('filters organized scenes server-side', () async {
      final page = await GraphQLSceneRepository(client)
          .findScenesPage(perPage: 100, organized: true);
      expect(page.totalCount, fixture.count('organized_scenes'));
      expect(page.scenes, hasLength(fixture.count('organized_scenes')));
      expect(
        page.scenes,
        everyElement(
          isA<Scene>().having((s) => s.organized, 'organized', isTrue),
        ),
      );
      expect(
        page.scenes.map((scene) => scene.title),
        containsAll(fixture.organizedSceneTitles),
      );
    });

    test('pages through organized scenes in descending rating order', () async {
      const perPage = 5;
      final total = fixture.count('organized_scenes');
      final scenes = GraphQLSceneRepository(client);
      // One page past the end, which must come back empty.
      final pages = [
        for (var page = 1; page <= total ~/ perPage + 2; page++)
          await scenes.findScenesPage(
            page: page,
            perPage: perPage,
            organized: true,
            sort: 'rating',
          ),
      ];

      expect(pages.map((page) => page.totalCount), everyElement(total));
      expect(pages.last.scenes, isEmpty);
      expect(
        pages.map((page) => page.scenes.length).where((n) => n > 0),
        everyElement(lessThanOrEqualTo(perPage)),
      );
      final paged = pages.expand((page) => page.scenes).toList();
      expect(paged, hasLength(total));
      expect(paged.map((scene) => scene.id).toSet(), hasLength(total));
      // Descending rating; unrated scenes (null) sort last.
      final ratings = [for (final scene in paged) scene.rating100 ?? -1];
      for (var i = 1; i < ratings.length; i++) {
        expect(
          ratings[i],
          lessThanOrEqualTo(ratings[i - 1]),
          reason: 'rating order at index $i: $ratings',
        );
      }
      expect(
        paged.map((scene) => scene.title),
        containsAll(fixture.organizedSceneTitles),
      );
    });

    test(
      'filters the marker library and serves the matching marker media',
      () async {
        final tags = await GraphQLTagRepository(client).findTags(perPage: 100);
        final outdoor = tags.singleWhere((tag) => tag.name == 'Outdoor');
        final markers = await GraphQLSceneMarkerRepository(client)
            .findSceneMarkers(
              filter: SceneMarkerFilter(
                tags: HierarchicalMultiCriterion(value: [outdoor.id]),
              ),
            );

        expect(markers.map((marker) => marker.title), ['Wave sequence']);
        final marker = markers.single;
        expect(marker.sceneId, scenesByTitle['Coastal Drift']!.id);
        expect(marker.primaryTagName, 'Ocean');
        expect((marker.seconds, marker.endSeconds), (12.0, 20.0));
        final headers = {'ApiKey': requireEnv('STASH_API_KEY')};
        expect(await fetchMedia(marker.screenshot!, headers), served());
        expect(await fetchMedia(marker.preview!, headers), served());
      },
    );

    test('loads full scene details', () async {
      final want = fixture.scene('Aurora Pictures/Coastal Drift.mp4');
      final summary = scenesByTitle['Coastal Drift'];
      expect(summary, isNotNull);

      final scene = await GraphQLSceneRepository(client)
          .getSceneById(summary!.id, refresh: true);
      expect(scene.studioName, want['studio']);
      expect(scene.rating100, want['rating100']);
      expect(scene.organized, isTrue);
      expect(scene.oCounter, want['o_count']);
      expect(scene.playCount, want['play_count']);
      expect(
        scene.performerNames,
        unorderedEquals(want['performers'] as List<dynamic>),
      );
      expect(scene.tagNames, unorderedEquals(want['tags'] as List<dynamic>));
      expect(
        scene.captions.map((c) => c.languageCode),
        unorderedEquals(['en', 'de']),
      );
      expect(
        scene.markers.map((m) => m.title),
        unorderedEquals([
          for (final m in want['markers'] as List<dynamic>)
            (m as Map<String, dynamic>)['title'],
        ]),
      );
      expect(scene.groups.map((g) => (g.name, g.sceneIndex)).toList(), [
        ('Tidal Trilogy', 1),
      ]);
      expect(scene.files.first.width, 1920);
      expect(scene.files.first.height, 1080);
    });

    test('serves generated media and streams with API key auth', () async {
      final scene = await GraphQLSceneRepository(client)
          .getSceneById(scenesByTitle['Coastal Drift']!.id);
      final headers = {'ApiKey': requireEnv('STASH_API_KEY')};

      expect(await fetchMedia(scene.paths.screenshot!, headers), served());
      expect(await fetchMedia(scene.paths.preview!, headers), served());
      expect(await fetchMedia(scene.paths.sprite!, headers), served());
      expect(await fetchMedia(scene.paths.vtt!, headers), served());
      expect(
        await fetchMedia(scene.paths.stream!, headers, range: 'bytes=0-1023'),
        served([200, 206]),
      );
    });

    test('lists performers, studios, tags and groups', () async {
      final performers = await GraphQLPerformerRepository(client)
          .findPerformers(perPage: 100);
      expect(performers, hasLength(fixture.count('performers')));
      expect(
        performers.map((p) => p.name),
        containsAll(fixture.names('performers')),
      );
      final mara = performers.singleWhere((p) => p.name == 'Mara Quill');
      expect(mara.favorite, isTrue);
      expect(mara.birthdate, '1990-03-14');
      expect(mara.aliasList, contains('M. Quill'));
      expect(mara.sceneCount, greaterThanOrEqualTo(2));

      final studios = await GraphQLStudioRepository(client)
          .findStudios(perPage: 100);
      expect(studios, hasLength(fixture.count('studios')));
      expect(studios.map((s) => s.name), containsAll(fixture.names('studios')));
      // The list fragment omits parent_studio; only the detail query has it.
      final aurora = await GraphQLStudioRepository(client).getStudioById(
        studios.singleWhere((s) => s.name == 'Aurora Pictures').id,
        refresh: true,
      );
      expect(aurora.parentStudio?.name, 'Meridian Media Group');

      final tags = await GraphQLTagRepository(client).findTags(perPage: 100);
      expect(tags, hasLength(fixture.count('tags')));
      expect(tags.map((t) => t.name), containsAll(fixture.names('tags')));
      // Like studios, the tag list fragment omits the hierarchy.
      final fractal = await GraphQLTagRepository(client).getTagById(
        tags.singleWhere((t) => t.name == 'Fractal').id,
        refresh: true,
      );
      expect(fractal.parents.map((p) => p.name), ['Abstract']);

      final groups = await GraphQLGroupRepository(client)
          .findGroups(perPage: 100);
      expect(groups, hasLength(fixture.count('groups')));
      expect(groups.map((g) => g.name), containsAll(fixture.names('groups')));
    });

    test('lists images and galleries', () async {
      final images = await GraphQLImageRepository(client)
          .findImages(perPage: 100);
      expect(images, hasLength(fixture.count('images')));

      final galleries = await GraphQLGalleryRepository(client)
          .findGalleries(perPage: 100);
      expect(galleries, hasLength(fixture.count('galleries')));
      expect(
        galleries.map((g) => g.title),
        containsAll([
          for (final g in fixture.json['galleries'] as List<dynamic>)
            (g as Map<String, dynamic>)['title'],
        ]),
      );
    });

    test('distinguishes image clips from animated GIFs', () async {
      final images = await GraphQLImageRepository(client)
          .findImages(perPage: 100);
      // Stash stores both as VideoFile; the app plays only real videos as clips.
      expect(images.where((i) => i.isClip).map((i) => i.title), ['Loop Clip']);
      final spinner = images.singleWhere((i) => i.title == 'Spinner');
      expect(spinner.isGif, isTrue);
      expect(spinner.isClip, isFalse);
    });

    test('maps studio, tag, gallery and image fields from Stash', () async {
      Map<String, dynamic> entry(String section, String key, String value) =>
          (fixture.json[section] as List<dynamic>)
              .cast<Map<String, dynamic>>()
              .singleWhere((e) => e[key] == value);

      final studioRepo = GraphQLStudioRepository(client);
      final studios = await studioRepo.findStudios(perPage: 100);
      final auroraWant = entry('studios', 'name', 'Aurora Pictures');
      final auroraItem = studios.singleWhere(
        (s) => s.name == 'Aurora Pictures',
      );
      expect(auroraItem.favorite, auroraWant['favorite']);
      final aurora = await studioRepo.getStudioById(
        auroraItem.id,
        refresh: true,
      );
      expect(aurora.aliases, auroraWant['aliases']);
      expect(aurora.tags.map((t) => t.name), auroraWant['tags']);
      final meridian = await studioRepo.getStudioById(
        studios.singleWhere((s) => s.name == 'Meridian Media Group').id,
        refresh: true,
      );
      expect(meridian.urls, entry('studios', 'name', meridian.name)['urls']);
      expect(
        meridian.childStudios.map((s) => s.name),
        containsAll(['Aurora Pictures', 'Northwind Studio']),
      );

      final tagRepo = GraphQLTagRepository(client);
      final tags = await tagRepo.findTags(perPage: 100);
      final wantedTags = tags.take(3).map((tag) => tag.id).toList();
      expect(
        (await tagRepo.findTags(ids: wantedTags)).map((tag) => tag.id),
        unorderedEquals(wantedTags),
      );
      final performerRepo = GraphQLPerformerRepository(client);
      final wantedPerformers = (await performerRepo.findPerformers(perPage: 2))
          .map((performer) => performer.id)
          .toList();
      expect(
        (await performerRepo.findPerformers(ids: wantedPerformers))
            .map((performer) => performer.id),
        unorderedEquals(wantedPerformers),
      );
      // Every supported server accepts these sort names.
      await tagRepo.findTags(sort: 'scene_count');
      await performerRepo.findPerformers(sort: 'scene_count');
      await GraphQLStudioRepository(client).findStudios(sort: 'scene_count');
      await GraphQLSceneRepository(client).findScenes(sort: 'rating100');
      final abstract = await tagRepo.getTagById(
        tags.singleWhere((t) => t.name == 'Abstract').id,
        refresh: true,
      );
      expect(abstract.favorite, isTrue);
      expect(
        abstract.children.map((t) => t.name),
        containsAll(['Fractal', 'Geometry']),
      );
      final geometry = await tagRepo.getTagById(
        tags.singleWhere((t) => t.name == 'Geometry').id,
        refresh: true,
      );
      expect(geometry.aliases, entry('tags', 'name', 'Geometry')['aliases']);

      final galleryRepo = GraphQLGalleryRepository(client);
      final oceanWant = entry('galleries', 'title', 'Ocean Studies');
      final oceanItem = (await galleryRepo.findGalleries(perPage: 100))
          .singleWhere((g) => g.title == 'Ocean Studies');
      expect(oceanItem.imageCount, greaterThan(0));
      expect(oceanItem.studioName, oceanWant['studio']);
      expect(oceanItem.performerNames, oceanWant['performers']);
      final ocean = await galleryRepo.getGalleryById(
        oceanItem.id,
        refresh: true,
      );
      expect(ocean.code, oceanWant['code']);

      final imageRepo = GraphQLImageRepository(client);
      final images = await imageRepo.findImages(perPage: 100);
      final sunrise = images.singleWhere((i) => i.title == 'Sunrise Gradient');
      expect(sunrise.files.single.size, greaterThan(0));
      expect(sunrise.files.single.format, isNotEmpty);
      expect(sunrise.isClip, isFalse);
      expect(sunrise.paths.thumbnail, contains('/image/${sunrise.id}/'));
      expect(sunrise.performerNames, ['Mara Quill']);
      expect(
        images.singleWhere((i) => i.title == 'Rings').studioName,
        'Northwind Studio',
      );
      final detail = await imageRepo.getImageById(sunrise.id, refresh: true);
      expect(detail.title, sunrise.title);
      expect(detail.performerNames, sunrise.performerNames);
    });

    test(
      'loads gallery chapters, group hierarchy and performer fields',
      () async {
        final galleries = await GraphQLGalleryRepository(client)
            .findGalleries(perPage: 100);
        final ocean = await GraphQLGalleryRepository(client).getGalleryById(
          galleries.singleWhere((g) => g.title == 'Ocean Studies').id,
          refresh: true,
        );
        expect(ocean.chapters.map((c) => (c.title, c.imageIndex)), [
          ('Calm', 1),
          ('Storm', 5),
        ]);

        final groups = await GraphQLGroupRepository(client)
            .findGroups(perPage: 100);
        final collection = await GraphQLGroupRepository(client).getGroupById(
          groups.singleWhere((g) => g.name == 'Patterns Collection').id,
          refresh: true,
        );
        expect(collection.subGroups.map((g) => g.name), ['Patterns Vol. 1']);

        final want = (fixture.json['performers'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .singleWhere((p) => p['name'] == 'Mara Quill');
        final performers = await GraphQLPerformerRepository(client)
            .findPerformers(perPage: 100);
        final mara = await GraphQLPerformerRepository(client).getPerformerById(
          performers.singleWhere((p) => p.name == 'Mara Quill').id,
          refresh: true,
        );
        expect(mara.tattoos, want['tattoos']);
        expect(mara.customFields, want['custom_fields']);
        expect(mara.stashIds.map((s) => s.stashId), [
          for (final s in want['stash_ids'] as List<dynamic>)
            (s as Map<String, dynamic>)['stash_id'],
        ]);
      },
    );

    test('loads scene custom fields and stash IDs', () async {
      final want = fixture.scene('Aurora Pictures/Coastal Drift.mp4');
      final scene = await GraphQLSceneRepository(client)
          .getSceneById(scenesByTitle['Coastal Drift']!.id, refresh: true);
      expect(scene.customFields, want['custom_fields']);
      expect(scene.stashIds, hasLength(1));
    });

    test('reads library task configuration, directories and jobs', () async {
      final tasks = LibraryTasksRepository(client);
      final settings = await tasks.loadSettings();
      expect(settings.scan.keys, unorderedEquals(scanOptionKeys));
      expect(settings.generate.keys, unorderedEquals(generateOptionKeys));
      expect(settings.libraryPaths, isNotEmpty);
      final path = settings.libraryPaths.first;
      expect((await tasks.directory(path)).path, path);
      await tasks.jobs();
    });

    test('reads saved filters for each requested mode', () async {
      final filters = GraphQLSavedFilterRepository(client);
      for (final want
          in (fixture.json['saved_filters'] as List<dynamic>)
              .cast<Map<String, dynamic>>()) {
        final found = await filters.findAll<Map<String, dynamic>>(
          mode: want['mode'] as String,
          fromRaw: (raw) => raw,
        );
        expect(found.map((f) => f['mode']).toSet(), {want['mode']});
        expect(found.map((f) => f['name']), contains(want['name']));
      }
    });

    test('finds the phash duplicate pair', () async {
      final groups = await GraphQLSceneRepository(client)
          .findDuplicateScenes(distance: 8);
      expect(
        groups.map(
          (group) => group.scenes.map(
            (scene) => scene.path?.split(RegExp(r'[/\\]')).last,
          ),
        ),
        contains(
          unorderedEquals(['Harbor Lights.mp4', 'Harbor Lights (480p).mp4']),
        ),
      );
    });

    test('lists and runs the fixture scraper', () async {
      final scenes = GraphQLSceneRepository(client);
      final scrapers = await scenes.listScrapers(types: ['SCENE']);
      expect(scrapers.map((s) => s.id), contains('fixture_scraper'));

      final byUrl = await scenes.scrapeSceneURL(
        'https://example.com/scenes/coastal-drift',
      );
      expect(byUrl?.title, 'Coastal Drift');
      expect(byUrl?.details, startsWith('Scraped: '));

      final byName = await scenes.scrapeSingleScene(
        scraperId: 'fixture_scraper',
        query: 'Harbor',
      );
      expect(byName.map((s) => s.title), ['Harbor Lights']);

      final performers = await GraphQLPerformerRepository(client)
          .scrapePerformer(scraperId: 'fixture_scraper', query: 'Mara');
      expect(performers.map((p) => p.name), ['Mara Quill']);
    });

    test('reads configured stash-box endpoints', () async {
      final result = await client.query$GetStashBoxes();
      expect(result.hasException, isFalse, reason: '${result.exception}');
      final boxes = result.parsedData!.configuration.general.stashBoxes;
      expect(boxes.map((b) => b.name), [
        for (final b in fixture.json['stash_boxes'] as List<dynamic>)
          (b as Map<String, dynamic>)['name'],
      ]);
    });

    test(
      'writes ratings, favourites and markers, then restores them',
      () async {
        final scenes = GraphQLSceneRepository(client);
        final drift = scenesByTitle['Coastal Drift']!;
        final original = await scenes.getSceneById(drift.id, refresh: true);
        final originalRating = original.rating100!;
        addTearDown(() => scenes.updateSceneRating(drift.id, originalRating));
        await scenes.updateSceneRating(drift.id, 20);
        expect(
          (await scenes.getSceneById(drift.id, refresh: true)).rating100,
          20,
        );

        // An explicit primary tag stops the app creating one named after the marker.
        final intro = (await GraphQLTagRepository(
          client,
        ).findTags(perPage: 100)).singleWhere((t) => t.name == 'Intro');
        final marker = await scenes.createSceneMarker(
          sceneId: drift.id,
          title: 'e2e marker',
          seconds: 3,
          primaryTagId: intro.id,
        );
        try {
          final persisted = await scenes.getSceneById(drift.id, refresh: true);
          final saved = persisted.markers.singleWhere(
            (entry) => entry.id == marker.id,
          );
          expect(saved.title, 'e2e marker');
          expect(saved.seconds, 3);
          expect(saved.primaryTagId, intro.id);
        } finally {
          await scenes.deleteSceneMarker(marker.id);
        }
        final cleaned = await scenes.getSceneById(drift.id, refresh: true);
        expect(
          cleaned.markers.map((entry) => entry.id),
          isNot(contains(marker.id)),
        );

        final performers = GraphQLPerformerRepository(client);
        final theo = (await performers.findPerformers(perPage: 100))
            .singleWhere((p) => p.name == 'Theo Vance');
        addTearDown(() => performers.setPerformerFavorite(theo.id, false));
        await performers.setPerformerFavorite(theo.id, true);
        expect(
          (await performers.getPerformerById(theo.id, refresh: true)).favorite,
          isTrue,
        );
      },
    );

    test('scene editor clears fields without organizing the scene', () async {
      final scenes = GraphQLSceneRepository(client);
      final original = await scenes.getSceneById(
        scenesByTitle['Ember Field']!.id,
      );
      expect(original.organized, isFalse);
      expect(original.studioId, isNotNull);
      addTearDown(
        () => updateFixtureScene(client, {
          'id': original.id,
          'title': original.title,
          'details': original.details,
          'urls': original.urls,
          'studio_id': original.studioId,
          'organized': original.organized,
        }),
      );
      await updateFixtureScene(client, {
        'id': original.id,
        'details': 'Description to clear',
        'urls': ['https://example.com/scene-to-edit'],
      });

      await scenes.saveSceneEdits(
        sceneId: original.id,
        title: '',
        details: '',
        date: original.date,
        urls: const [],
        performerIds: original.performerIds,
        tagIds: original.tagIds,
        studioId: null,
      );

      final saved = await scenes.getSceneById(original.id, refresh: true);
      expect(
        {
          'title': saved.title,
          'details': saved.details ?? '',
          'urls': saved.urls,
          'studio': saved.studioId,
          'organized': saved.organized,
        },
        {
          'title': '',
          'details': '',
          'urls': <String>[],
          'studio': null,
          'organized': false,
        },
      );
      expect(saved.date, original.date);
      expect(saved.rating100, original.rating100);
    });

    test('closing after a paused seek to zero saves that position', () async {
      final scenes = GraphQLSceneRepository(client);
      final original = await scenes.getSceneById(
        scenesByTitle['Coastal Drift']!.id,
      );
      restoreSceneActivity(client, scenes, original);

      var now = DateTime.utc(2026);
      var position = const Duration(seconds: 20);
      final tracker = PlaybackActivityTracker(
        now: () => now,
        isMounted: () => true,
        incrementPlayCount: scenes.incrementScenePlayCount,
        saveSceneActivity: (id, resume, elapsed) => scenes.saveSceneActivity(
          id,
          resumeTime: resume,
          playDuration: elapsed,
        ),
        log: (_) {},
      );
      addTearDown(tracker.dispose);
      tracker.start(
        sceneId: original.id,
        resumePositionProvider: () => position,
      );
      now = now.add(const Duration(seconds: 1));
      await tracker.stop();
      expect((await scenes.getSceneById(original.id)).resumeTime, 20);

      position = Duration.zero;
      await tracker.stop();
      final saved = await scenes.getSceneById(original.id, refresh: true);
      expect(saved.resumeTime, 0);
      expect(saved.playDuration, original.playDuration! + 1);
    });

    test('a delayed checkpoint cannot overwrite a newer pause', () async {
      final scenes = GraphQLSceneRepository(client);
      final original = await scenes.getSceneById(
        scenesByTitle['Coastal Drift']!.id,
      );
      restoreSceneActivity(client, scenes, original);
      final firstAtProxy = Completer<void>();
      final releaseFirst = Completer<void>();
      final proxy = await stashProxy(
        beforeForward: (_) async {
          if (firstAtProxy.isCompleted) return;
          firstAtProxy.complete();
          await releaseFirst.future;
        },
      );
      final viaProxy = await clientFor(
        ServerProfile(
          id: 'delayed-checkpoint',
          baseUrl: 'http://127.0.0.1:${proxy.port}',
          authMode: AuthMode.apiKey,
        ),
        {'api_key': requireEnv('STASH_API_KEY')},
      );
      addTearDown(viaProxy.container.dispose);
      final delayedScenes = GraphQLSceneRepository(viaProxy.client);
      var now = DateTime.utc(2026);
      var position = const Duration(seconds: 4);
      final tracker = PlaybackActivityTracker(
        now: () => now,
        isMounted: () => true,
        incrementPlayCount: delayedScenes.incrementScenePlayCount,
        saveSceneActivity: (id, resume, elapsed) => delayedScenes
            .saveSceneActivity(id, resumeTime: resume, playDuration: elapsed),
        log: (_) {},
      );
      addTearDown(tracker.dispose);
      void playBriefly() {
        tracker.start(
          sceneId: original.id,
          resumePositionProvider: () => position,
        );
        now = now.add(const Duration(seconds: 1));
      }

      playBriefly();
      final first = tracker.stop();
      Future<void>? second;
      try {
        await firstAtProxy.future.timeout(const Duration(seconds: 3));
        position = const Duration(seconds: 13);
        playBriefly();
        second = tracker.stop();
        // If the newer save can overtake the first, let it reach Stash first.
        await Future.any([
          second,
          Future<void>.delayed(const Duration(seconds: 2)),
        ]);
      } finally {
        releaseFirst.complete();
        await Future.wait([first, ?second]);
      }

      final saved = await scenes.getSceneById(original.id, refresh: true);
      expect(saved.resumeTime, 13);
      expect(saved.playDuration, original.playDuration! + 2);
    });

    test('local scene changes match what the server saved', () async {
      final scenes = GraphQLSceneRepository(client);
      final local = ProviderContainer(
        overrides: [sceneRepositoryProvider.overrideWithValue(scenes)],
      );
      addTearDown(local.dispose);
      final id = scenesByTitle['Coastal Drift']!.id;
      final details = sceneDetailsProvider(id);
      final original = await local.read(details.future);
      restoreSceneActivity(client, scenes, original);
      addTearDown(
        () => updateFixtureScene(client, {
          'id': id,
          'rating100': original.rating100,
        }),
      );

      await scenes.updateSceneRating(id, 60);
      local.read(applySceneChangeProvider)(
        id,
        (scene) => scene.copyWith(rating100: 60),
      );
      final activityProvider = Provider(ScenePlaybackActivity.new);
      final activity = local.read(activityProvider);
      await activity.incrementPlayCount(id);
      addTearDown(() async {
        final undone = await client.mutate(
          MutationOptions(
            document: gql(
              r'mutation($id: ID!) { sceneDeletePlay(id: $id) { count } }',
            ),
            variables: {'id': id},
          ),
        );
        validateGraphQLResult(undone);
      });
      await activity.save(id, 7, 3);

      final shown = local.read(details).requireValue;
      final saved = await scenes.getSceneById(id);
      expect(shown.rating100, saved.rating100);
      expect(shown.playCount, saved.playCount);
      expect(shown.resumeTime, saved.resumeTime);
      expect(shown.playDuration, saved.playDuration);
      expect(
        DateTime.parse(shown.lastPlayedAt!)
            .difference(DateTime.parse(saved.lastPlayedAt!))
            .abs(),
        lessThan(const Duration(seconds: 10)),
      );
    });

    test('deletes scenes in one all-or-nothing request', () async {
      final scenes = GraphQLSceneRepository(client);
      final ids = <String>[];
      for (final title in ['Disposable one', 'Disposable two']) {
        final created = await client.mutate(
          MutationOptions(
            document: gql(
              r'mutation($title: String!) '
              r'{ sceneCreate(input: {title: $title}) { id } }',
            ),
            variables: {'title': title},
          ),
        );
        validateGraphQLResult(created);
        final scene = created.data!['sceneCreate'] as Map<String, dynamic>;
        ids.add(scene['id'] as String);
      }

      await expectLater(
        scenes.deleteScenes([...ids, '99999999'], deleteFile: false),
        throwsA(isA<AppGraphQLException>()),
      );
      expect((await scenes.getSceneById(ids.first)).id, ids.first);

      await scenes.deleteScenes(ids, deleteFile: false);
      for (final id in ids) {
        await expectLater(
          scenes.getSceneById(id, refresh: true),
          throwsA(anything),
        );
      }
    });

    test('rejects an invalid API key', () async {
      final built = await clientFor(
        ServerProfile(
          id: 'e2e-bad-key',
          baseUrl: requireEnv('STASH_URL'),
          authMode: AuthMode.apiKey,
        ),
        {'api_key': 'not-a-valid-key'},
      );
      addTearDown(built.container.dispose);
      await expectLater(
        GraphQLSceneRepository(built.client).findScenesPage(perPage: 1),
        throwsA(
          isA<AppGraphQLException>().having(
            (error) => error.kind,
            'kind',
            GraphQLFailureKind.unauthorized,
          ),
        ),
      );
    });
  });
}
