import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/domain/entities/filter_options.dart';
import 'package:stash_app_flutter/core/presentation/providers/saved_list_defaults.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/entity_gallery_filter_scope.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/gallery_list_provider.dart';
import 'package:stash_app_flutter/features/groups/presentation/providers/group_list_provider.dart';
import 'package:stash_app_flutter/features/performers/presentation/providers/performer_list_provider.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene_filter.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/entity_media_filter_scope.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/studios/presentation/providers/studio_list_provider.dart';
import 'package:stash_app_flutter/features/tags/presentation/providers/tag_list_provider.dart';

import '../../../support/preferences_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> containerWith(Map<String, Object> values) async {
    seedPreferences(values);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await openPreferences()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Map<String, ListSort> sorts(ProviderContainer container) => {
    'scene': container.read(sceneSortProvider),
    'gallery': container.read(gallerySortProvider),
    'performer': container.read(performerSortProvider),
    'studio': container.read(studioSortProvider),
    'tag': container.read(tagSortProvider),
    'group': container.read(groupSortProvider),
  };

  test('each list keeps its own default sort', () async {
    expect(sorts(await containerWith({})), {
      'scene': (sort: 'date', descending: true, randomSeed: null),
      'gallery': (sort: 'path', descending: false, randomSeed: null),
      'performer': (sort: 'name', descending: false, randomSeed: null),
      'studio': (sort: 'name', descending: false, randomSeed: null),
      'tag': (sort: 'name', descending: false, randomSeed: null),
      'group': (sort: 'name', descending: false, randomSeed: null),
    });
  });

  test('sorts saved by earlier versions still load', () async {
    const names = ['scene', 'gallery', 'performer', 'studio', 'tag', 'group'];
    final container = await containerWith({
      for (final (index, name) in names.indexed) ...{
        '${name}_sort_field': 'sort_$name',
        '${name}_sort_descending': index.isEven,
      },
    });
    expect(sorts(container), {
      for (final (index, name) in names.indexed)
        name: (sort: 'sort_$name', descending: index.isEven, randomSeed: null),
    });
  });

  test('entity grids keep separate defaults per kind', () async {
    const performer = EntityMediaFilterKind.performer;
    const group = EntityMediaFilterKind.group;
    const studio = EntityGalleryFilterKind.studio;
    final container = await containerWith({
      'entity_media_performer_sort_field': 'date',
      'entity_media_performer_sort_descending': false,
      'entity_media_performer_organized_only_v2': 'organized',
      'entity_galleries_studio_sort_field': 'title',
      'entity_galleries_studio_sort_descending': true,
      'entity_galleries_studio_filter_state': '{"organized":true}',
    });
    final prefs = container.read(sharedPreferencesProvider);
    ListSort media(EntityMediaFilterKind kind) =>
        container.read(entityMediaSortProvider(kind));

    expect(media(performer), (
      sort: 'date',
      descending: false,
      randomSeed: null,
    ));
    expect(
      container.read(entityMediaOrganizedOnlyProvider(performer)),
      OrganizedFilter.organized,
    );
    expect(media(EntityMediaFilterKind.tag).sort, 'random');
    expect(container.read(entityGallerySortProvider(studio)), (
      sort: 'title',
      descending: true,
      randomSeed: null,
    ));
    expect(
      container.read(entityGalleryFilterStateProvider(studio)).organized,
      isTrue,
    );

    final groupSort = container.read(entityMediaSortProvider(group).notifier);
    groupSort.setSort(sort: 'title');
    await groupSort.saveAsDefault();
    expect(prefs.getString('entity_media_group_sort_field'), 'title');
    groupSort.setSort();
    expect(media(group), (
      sort: 'group_scene_number',
      descending: false,
      randomSeed: null,
    ));
  });

  test('a sort becomes the default only when saved', () async {
    final container = await containerWith({});
    final prefs = container.read(sharedPreferencesProvider);
    final sort = container.read(tagSortProvider.notifier);

    sort.setSort(sort: 'random', descending: true);
    expect(
      container.read(tagSortProvider).randomSeed,
      container.read(tagRandomSeedProvider),
    );
    expect(prefs.getString('tag_sort_field'), isNull);

    await sort.saveAsDefault();
    expect(prefs.getString('tag_sort_field'), 'random');
    expect(prefs.getBool('tag_sort_descending'), isTrue);
  });

  test('an unreadable saved filter falls back to no filter', () async {
    final container = await containerWith({
      'scene_filter_state': 'not json',
      'studio_filter_state': '[]',
      'tag_filter_state': '',
      'tag_favorites_only': true,
    });
    expect(container.read(sceneFilterStateProvider), SceneFilter.empty());
    expect(container.read(studioFilterStateProvider).favorite, isNull);
    // Tags still honour the older favorites-only switch.
    expect(container.read(tagListFilterProvider).favorite, isTrue);
  });

  test('the organized filter reads both saved formats', () async {
    final container = await containerWith({
      'scene_organized_only': true,
      'gallery_organized_only': true,
      'gallery_organized_only_v2': 'unorganized',
    });
    final prefs = container.read(sharedPreferencesProvider);
    expect(readSavedOrganized(prefs, 'scene'), OrganizedFilter.organized);
    expect(readSavedOrganized(prefs, 'gallery'), OrganizedFilter.unorganized);
    expect(readSavedOrganized(prefs, 'image'), OrganizedFilter.all);
  });

  test('scenes resume only from the middle of the video', () {
    Scene scene(double? resume, {double? duration = 100}) => Scene(
      id: '1',
      title: '',
      date: null,
      rating100: null,
      oCounter: 0,
      organized: false,
      interactive: false,
      resumeTime: resume,
      playCount: 0,
      playDuration: 0,
      files: [
        SceneFile(
          format: null,
          duration: duration,
          width: null,
          height: null,
          videoCodec: null,
          audioCodec: null,
          bitRate: null,
          frameRate: null,
        ),
      ],
      paths: const ScenePaths(screenshot: '', preview: '', stream: ''),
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

    expect(sceneResumePosition(scene(null)), isNull);
    expect(sceneResumePosition(scene(0)), isNull);
    expect(sceneResumePosition(scene(9)), isNull);
    expect(sceneResumePosition(scene(10)), const Duration(seconds: 10));
    expect(sceneResumePosition(scene(90)), const Duration(seconds: 90));
    expect(sceneResumePosition(scene(91)), isNull);
    expect(
      sceneResumePosition(scene(5.5, duration: null)),
      const Duration(milliseconds: 5500),
    );
  });
}
