import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_activity_tracker.dart';

void main() {
  group('PlaybackActivityTracker', () {
    test('increments play count after 5 seconds', () {
      fakeAsync((async) {
        final now = DateTime(2026, 1, 1, 0, 0, 0);
        var incrementCalls = 0;

        final tracker = PlaybackActivityTracker(
          now: () => now,
          isMounted: () => true,
          incrementPlayCount: (_) async {
            incrementCalls++;
          },
          saveSceneActivity: (sceneId, resumeTime, playDuration) async {},
          log: (_) {},
        );

        tracker.start(
          sceneId: 'scene-1',
          resumePositionProvider: () => Duration.zero,
        );

        async.elapse(const Duration(seconds: 5));
        async.flushMicrotasks();

        expect(incrementCalls, 1);

        tracker.dispose();
      });
    });

    test(
      'saves accumulated duration and resume position when stopped',
      () async {
        var now = DateTime(2026, 1, 1, 0, 0, 0);
        String? savedSceneId;
        double? savedResume;
        double? savedDuration;

        final tracker = PlaybackActivityTracker(
          now: () => now,
          isMounted: () => true,
          incrementPlayCount: (_) async {},
          saveSceneActivity: (sceneId, resumeTime, playDuration) async {
            savedSceneId = sceneId;
            savedResume = resumeTime;
            savedDuration = playDuration;
          },
          log: (_) {},
        );

        tracker.start(
          sceneId: 'scene-2',
          resumePositionProvider: () => const Duration(seconds: 42),
        );

        now = now.add(const Duration(seconds: 10));
        await tracker.stop();

        expect(savedSceneId, 'scene-2');
        expect(savedResume, 42.0);
        expect(savedDuration, 10.0);

        tracker.dispose();
      },
    );

    test(
      'loading time at zero does not overwrite the saved position',
      () async {
        var now = DateTime(2026);
        final saved = <double>[];
        var position = Duration.zero;
        final tracker = PlaybackActivityTracker(
          now: () => now,
          isMounted: () => true,
          incrementPlayCount: (_) async {},
          saveSceneActivity: (_, resume, _) async => saved.add(resume),
          log: (_) {},
        );
        addTearDown(tracker.dispose);
        void start() => tracker.start(
          sceneId: 'scene',
          resumePositionProvider: () => position,
        );

        start();
        now = now.add(const Duration(seconds: 3));
        await tracker.stop();
        expect(saved, isEmpty);

        // A seek back to zero after playing is still saved.
        start();
        now = now.add(const Duration(seconds: 3));
        position = const Duration(seconds: 20);
        await tracker.stop();
        position = Duration.zero;
        await tracker.stop();
        expect(saved, [20, 0]);
      },
    );
  });
}
