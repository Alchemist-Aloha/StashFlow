import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/playback/domain/playback_queue.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_queue_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';

import '../../support/preferences_fixture.dart';

import 'dart:async';

Scene mockScene({required String id, required String title}) {
  return Scene(
    id: id,
    title: title,
    details: '',
    date: DateTime(2023),
    rating100: 0,
    oCounter: 0,
    organized: false,
    interactive: false,
    resumeTime: 0.0,
    playCount: 0,
    playDuration: 0,
    files: [],
    paths: const ScenePaths(screenshot: '', preview: '', stream: ''),
    urls: [],
    studioId: 's1',
    studioName: 'Studio 1',
    studioImagePath: '',
    performerIds: [],
    performerNames: [],
    performerImagePaths: [],
    tagIds: [],
    tagNames: [],
  );
}

class MockPlayerState extends PlayerState {
  @override
  GlobalPlayerState build() => GlobalPlayerState();
}

class MockSceneList extends SceneList {
  final List<Scene> initialScenes;
  MockSceneList(this.initialScenes);

  @override
  FutureOr<List<Scene>> build() => initialScenes;

  @override
  Future<void> fetchNextPage() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  seedPreferences({});

  group('PlaybackQueue', () {
    late SharedPreferencesWithCache prefs;

    setUp(() async {
      prefs = await openPreferences();
    });

    ProviderContainer createContainer({List<Scene> initialScenes = const []}) {
      return ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sceneListProvider.overrideWith(() => MockSceneList(initialScenes)),
          playerStateProvider.overrideWith(MockPlayerState.new),
        ],
      );
    }

    test('initial state is empty', () {
      final container = createContainer();
      final state = container.read(playbackQueueProvider);
      expect(state.sequence, isEmpty);
      expect(state.currentIndex, -1);
    });

    test('setSequence updates sequence and index', () {
      final container = createContainer();
      final scene = mockScene(id: '1', title: 'Scene 1');

      container.read(playbackQueueProvider.notifier).setSequence([scene], 0);
      final state = container.read(playbackQueueProvider);
      expect(state.sequence, [scene]);
      expect(state.currentIndex, 0);
    });

    test('setSequence preserves index if same list and index is -1', () {
      final container = createContainer();
      final scene1 = mockScene(id: '1', title: 'S1');

      // Set initial sequence and index
      container.read(playbackQueueProvider.notifier).setSequence([scene1], 0);
      expect(container.read(playbackQueueProvider).currentIndex, 0);

      // Re-set same sequence with -1 (like SceneList build does)
      container.read(playbackQueueProvider.notifier).setSequence([scene1], -1);

      // Should STILL be 0
      expect(container.read(playbackQueueProvider).currentIndex, 0);
    });

    test(
      'refresh keeps the selected scene when a new page shifts its index',
      () {
        final container = createContainer();
        addTearDown(container.dispose);
        final previous = mockScene(id: 'previous', title: 'Previous');
        final current = mockScene(id: 'current', title: 'Current');
        final next = mockScene(id: 'next', title: 'Next');
        final queue = container.read(playbackQueueProvider.notifier);
        queue.setSequence([current, next], 0);

        queue.setSequence([previous, current, next], -1);

        expect(queue.state.activeQueue.adjacent('current', -1), previous);
        expect(queue.state.activeQueue.adjacent('current', 1), next);

        queue.setSequence([next, previous], -1);

        expect(queue.state.activeQueue.adjacent('current', -1), isNull);
        expect(queue.state.activeQueue.adjacent('current', 1), isNull);
      },
    );

    group('adjacent', () {
      final scenes = [
        for (var i = 1; i <= 4; i++) mockScene(id: '$i', title: 'S$i'),
      ];

      test('steps from the playing scene, not a stale selection', () {
        final queue = PlaybackQueueSnapshot(sequence: scenes, currentIndex: 0);
        expect(queue.adjacent('3', 1)?.id, '4');
        expect(queue.adjacent('3', -1)?.id, '2');
      });

      test('continues from the selection for a scene outside the queue', () {
        final queue = PlaybackQueueSnapshot(sequence: scenes, currentIndex: 1);
        expect(queue.adjacent('random', 1)?.id, '3');
        expect(queue.adjacent(null, -1)?.id, '1');
      });

      test('returns null at the boundaries and without a position', () {
        final queue = PlaybackQueueSnapshot(sequence: scenes);
        expect(queue.adjacent('1', -1), isNull);
        expect(queue.adjacent('4', 1), isNull);
        expect(queue.adjacent('missing', 1), isNull);
      });
    });

    test(
      'picking from a changed list replaces a queue with the same first scene',
      () {
        final container = createContainer();
        addTearDown(container.dispose);
        final [a, b, c] = [
          for (final id in ['a', 'b', 'c']) mockScene(id: id, title: id),
        ];
        final queue = container.read(playbackQueueProvider.notifier);
        queue.setSequence([a, b, c], 0);

        queue.setSequenceForScene(PlaybackQueueIds.main, [a, c], 'c');

        expect(queue.state.sequence, [a, c]);
        expect(queue.state.currentIndex, 1);
      },
    );

    test('refresh replaces a reordered queue with the same first scene', () {
      final container = createContainer();
      addTearDown(container.dispose);
      final [a, b, c] = [
        for (final id in ['a', 'b', 'c']) mockScene(id: id, title: id),
      ];
      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence([a, b, c], 1);

      queue.setSequence([a, c, b], -1);

      expect(queue.state.sequence, [a, c, b]);
      expect(queue.state.currentIndex, 2);
    });

    test('reloading the first page keeps the pages behind the selection', () {
      final container = createContainer();
      addTearDown(container.dispose);
      final scenes = [
        for (var i = 0; i < 6; i++) mockScene(id: '$i', title: '$i'),
      ];
      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence(scenes, 4);

      queue.setSequence(scenes.take(2).toList(), -1);
      expect(queue.state.sequence, scenes);
      expect(queue.state.currentIndex, 4);

      // Loading page two again must not append its scenes twice.
      queue.setSequence(scenes.take(4).toList(), -1);
      expect(queue.state.sequence, scenes);

      queue.setSequence(const [], -1);
      expect(queue.state.sequence, isEmpty);
    });

    test('replaying a scene returns to the queue that supplied it', () {
      final container = createContainer();
      addTearDown(container.dispose);
      final main = mockScene(id: 'main', title: 'Main');
      final related = mockScene(id: 'related', title: 'Related');
      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence([main], 0);
      queue.setSequence([related], 0, queueId: 'scene:main:strip');

      queue.activateQueueForScene('random');
      expect(queue.state.activeQueueId, 'scene:main:strip');
      queue.activateQueueForScene('main');
      expect(queue.state.activeQueueId, PlaybackQueueIds.main);
    });

    test('setIndex ignores negative and out-of-range indexes', () {
      final container = createContainer();
      final scene1 = mockScene(id: '1', title: 'S1');
      final scene2 = mockScene(id: '2', title: 'S2');
      container.read(playbackQueueProvider.notifier).setSequence([
        scene1,
        scene2,
      ], 0);

      container.read(playbackQueueProvider.notifier).setIndex(-1);
      expect(container.read(playbackQueueProvider).currentIndex, 0);

      container.read(playbackQueueProvider.notifier).setIndex(99);
      expect(container.read(playbackQueueProvider).currentIndex, 0);
    });

    test('findAndSetIndex updates index only when scene id exists', () {
      final container = createContainer();
      final scene1 = mockScene(id: '1', title: 'S1');
      final scene2 = mockScene(id: '2', title: 'S2');
      container.read(playbackQueueProvider.notifier).setSequence([
        scene1,
        scene2,
      ], 0);

      container.read(playbackQueueProvider.notifier).findAndSetIndex('2');
      expect(container.read(playbackQueueProvider).currentIndex, 1);

      container.read(playbackQueueProvider.notifier).findAndSetIndex('missing');
      expect(container.read(playbackQueueProvider).currentIndex, 1);
    });

    test('local queue activation preserves the main scene queue', () {
      final container = createContainer();
      final main1 = mockScene(id: 'main-1', title: 'Main 1');
      final main2 = mockScene(id: 'main-2', title: 'Main 2');
      final studio1 = mockScene(id: 'studio-1', title: 'Studio 1');
      final studio2 = mockScene(id: 'studio-2', title: 'Studio 2');

      final queue = container.read(playbackQueueProvider.notifier);

      queue.setSequence([main1, main2], 1, queueId: PlaybackQueueIds.main);
      expect(container.read(playbackQueueProvider).sequence, [main1, main2]);
      expect(container.read(playbackQueueProvider).currentIndex, 1);

      queue.setSequence(
        [studio1, studio2],
        0,
        queueId: 'scene:main-2:more-from-studio:s1',
      );

      var state = container.read(playbackQueueProvider);
      expect(state.sequence, [studio1, studio2]);
      expect(state.currentIndex, 0);
      expect(queue.state.activeQueue.adjacent('studio-1', 1), studio2);

      queue.setIndex(1, queueId: PlaybackQueueIds.main);

      state = container.read(playbackQueueProvider);
      expect(state.sequence, [main1, main2]);
      expect(state.currentIndex, 1);
    });

    test(
      'inactive main sequence refresh does not replace active local queue',
      () {
        final container = createContainer();
        final main1 = mockScene(id: 'main-1', title: 'Main 1');
        final main2 = mockScene(id: 'main-2', title: 'Main 2');
        final main3 = mockScene(id: 'main-3', title: 'Main 3');
        final studio1 = mockScene(id: 'studio-1', title: 'Studio 1');
        final studio2 = mockScene(id: 'studio-2', title: 'Studio 2');

        final queue = container.read(playbackQueueProvider.notifier);
        queue.setSequence([main1, main2], 0, queueId: PlaybackQueueIds.main);
        queue.setSequence([studio1, studio2], 1, queueId: 'studio:s1:strip');

        queue.setSequence(
          [main1, main2],
          -1,
          queueId: PlaybackQueueIds.main,
          activate: false,
        );
        queue.setSequence(
          [main1, main2, main3],
          -1,
          queueId: PlaybackQueueIds.main,
          activate: false,
        );

        var state = container.read(playbackQueueProvider);
        expect(state.sequence, [studio1, studio2]);
        expect(state.currentIndex, 1);

        queue.setIndex(0, queueId: PlaybackQueueIds.main);

        state = container.read(playbackQueueProvider);
        expect(state.sequence, [main1, main2, main3]);
        expect(state.currentIndex, 0);
      },
    );

    test('removes deleted scenes from every retained queue', () {
      final container = createContainer();
      final deleted = mockScene(id: 'deleted', title: 'Deleted');
      final main1 = mockScene(id: 'main-1', title: 'Main 1');
      final main3 = mockScene(id: 'main-3', title: 'Main 3');
      final local2 = mockScene(id: 'local-2', title: 'Local 2');

      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence(
        [main1, deleted, main3],
        1,
        queueId: PlaybackQueueIds.main,
      );
      queue.setSequence([deleted, local2], 0, queueId: 'studio:s1:strip');
      queue.activateQueueForScene('main-1');
      expect(queue.state.activeQueueId, 'studio:s1:strip');
      queue.setIndex(1, queueId: PlaybackQueueIds.main);

      queue.removeScenes({'deleted'});

      final state = container.read(playbackQueueProvider);
      expect(state.sequence.map((scene) => scene.id), ['main-1', 'main-3']);
      expect(state.currentIndex, 0);

      final localQueue = state.queues['studio:s1:strip']!;
      expect(localQueue.sequence.map((scene) => scene.id), ['local-2']);
      expect(localQueue.currentIndex, 0);
    });

    test('clears current index when deletion empties the queue', () {
      final container = createContainer();
      final deleted = mockScene(id: 'deleted', title: 'Deleted');

      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence([deleted], 0);

      queue.removeScenes({'deleted'});

      final state = container.read(playbackQueueProvider);
      expect(state.sequence, isEmpty);
      expect(state.currentIndex, -1);
    });

    test('ignores deletions of unqueued scenes', () {
      final container = createContainer();
      final scene1 = mockScene(id: '1', title: 'S1');
      final scene2 = mockScene(id: '2', title: 'S2');

      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence([scene1, scene2], 1);

      queue.removeScenes({'missing'});

      final state = container.read(playbackQueueProvider);
      expect(state.sequence.map((scene) => scene.id), ['1', '2']);
      expect(state.currentIndex, 1);
    });

    test('shifts current index when deleting before current', () {
      final container = createContainer();
      final scene1 = mockScene(id: '1', title: 'S1');
      final scene2 = mockScene(id: '2', title: 'S2');
      final scene3 = mockScene(id: '3', title: 'S3');

      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence([scene1, scene2, scene3], 2);

      queue.removeScenes({'1'});

      final state = container.read(playbackQueueProvider);
      expect(state.sequence.map((scene) => scene.id), ['2', '3']);
      expect(state.currentIndex, 1);
    });

    test('preserves current index when deleting after current', () {
      final container = createContainer();
      final scene1 = mockScene(id: '1', title: 'S1');
      final scene2 = mockScene(id: '2', title: 'S2');
      final scene3 = mockScene(id: '3', title: 'S3');

      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence([scene1, scene2, scene3], 0);

      queue.removeScenes({'3'});

      final state = container.read(playbackQueueProvider);
      expect(state.sequence.map((scene) => scene.id), ['1', '2']);
      expect(state.currentIndex, 0);
    });

    test('selects the first survivor when deleting the first current item', () {
      final container = createContainer();
      final scene1 = mockScene(id: '1', title: 'S1');
      final scene2 = mockScene(id: '2', title: 'S2');
      final scene3 = mockScene(id: '3', title: 'S3');

      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence([scene1, scene2, scene3], 0);

      queue.removeScenes({'1'});

      final state = container.read(playbackQueueProvider);
      expect(state.sequence.map((scene) => scene.id), ['2', '3']);
      expect(state.currentIndex, 0);
    });

    test('keeps index valid when duplicate ids are removed', () {
      final container = createContainer();
      final duplicate1 = mockScene(id: 'duplicate', title: 'Duplicate 1');
      final other = mockScene(id: 'other', title: 'Other');
      final duplicate2 = mockScene(id: 'duplicate', title: 'Duplicate 2');

      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence([duplicate1, other, duplicate2], 2);

      queue.removeScenes({'duplicate'});

      final state = container.read(playbackQueueProvider);
      expect(state.sequence.map((scene) => scene.id), ['other']);
      expect(state.currentIndex, 0);
    });

    test('preserves invalid current index for a non-empty queue', () {
      final container = createContainer();
      final deleted = mockScene(id: 'deleted', title: 'Deleted');
      final remaining = mockScene(id: 'remaining', title: 'Remaining');

      final queue = container.read(playbackQueueProvider.notifier);
      queue.setSequence([deleted, remaining], -1);

      queue.removeScenes({'deleted'});

      final state = container.read(playbackQueueProvider);
      expect(state.sequence.map((scene) => scene.id), ['remaining']);
      expect(state.currentIndex, -1);
    });
  });
}
