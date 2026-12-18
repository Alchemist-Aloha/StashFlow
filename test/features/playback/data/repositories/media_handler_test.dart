import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/features/playback/data/repositories/media_handler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StashMediaHandler handler;

  setUp(() {
    handler = StashMediaHandler();
  });

  group('updateMetadata', () {
    test(
      'updates mediaItem with default values when only required args provided',
      () async {
        handler.updateMetadata(id: '1', title: 'Test Title');

        final mediaItem = await handler.mediaItem.first;

        expect(mediaItem?.id, '1');
        expect(mediaItem?.title, 'Test Title');
        expect(mediaItem?.album, 'Stash');
        expect(mediaItem?.artist, 'Stash');
        expect(mediaItem?.duration, isNull);
        expect(mediaItem?.artUri, isNull);
      },
    );

    test('updates mediaItem with provided values', () async {
      handler.updateMetadata(
        id: '2',
        title: 'Another Title',
        studio: 'Custom Studio',
        thumbnailUri: 'https://example.com/thumb.jpg',
        duration: const Duration(minutes: 5),
      );

      final mediaItem = await handler.mediaItem.first;

      expect(mediaItem?.id, '2');
      expect(mediaItem?.title, 'Another Title');
      expect(mediaItem?.album, 'Custom Studio');
      expect(mediaItem?.artist, 'Custom Studio');
      expect(mediaItem?.duration, const Duration(minutes: 5));
      expect(mediaItem?.artUri, Uri.parse('https://example.com/thumb.jpg'));
    });

    test('preserves artwork when refreshing metadata for the same item', () {
      handler.updateMetadata(
        id: '3',
        title: 'Scene',
        thumbnailUri: 'file:///tmp/scene.jpg',
      );

      handler.updateMetadata(
        id: '3',
        title: 'Scene',
        duration: const Duration(minutes: 2),
      );

      expect(
        handler.mediaItem.value?.artUri,
        Uri.parse('file:///tmp/scene.jpg'),
      );
      expect(handler.mediaItem.value?.duration, const Duration(minutes: 2));
    });
  });

  group('updatePlaybackState', () {
    test('updates playbackState when playing', () async {
      handler.updatePlaybackState(
        isPlaying: true,
        position: const Duration(seconds: 10),
        bufferedPosition: const Duration(seconds: 20),
        speed: 1.5,
      );

      final state = await handler.playbackState.first;

      expect(state.playing, isTrue);
      expect(state.processingState, AudioProcessingState.ready);
      expect(state.updatePosition, const Duration(seconds: 10));
      expect(state.bufferedPosition, const Duration(seconds: 20));
      expect(state.speed, 1.5);
      expect(state.controls.contains(MediaControl.pause), isTrue);
      expect(state.controls.contains(MediaControl.play), isFalse);
    });

    test('updates playbackState when paused', () async {
      handler.updatePlaybackState(isPlaying: false);

      final state = await handler.playbackState.first;

      expect(state.playing, isFalse);
      expect(state.processingState, AudioProcessingState.ready);
      expect(state.updatePosition, Duration.zero);
      expect(state.bufferedPosition, Duration.zero);
      expect(state.speed, 1.0);
      expect(state.controls.contains(MediaControl.play), isTrue);
      expect(state.controls.contains(MediaControl.pause), isFalse);
    });

    test('does not publish a stop control', () {
      handler.updatePlaybackState(isPlaying: true);

      expect(handler.playbackState.value.controls, [
        MediaControl.skipToPrevious,
        MediaControl.pause,
        MediaControl.skipToNext,
      ]);
      expect(handler.playbackState.value.androidCompactActionIndices, [
        0,
        1,
        2,
      ]);
    });

    test('publishes the supplied processing state', () {
      handler.updatePlaybackState(
        isPlaying: false,
        processingState: AudioProcessingState.buffering,
      );

      expect(
        handler.playbackState.value.processingState,
        AudioProcessingState.buffering,
      );
    });
  });

  group('notification lifecycle', () {
    test('ignores artwork for an inactive media item', () {
      handler.updateMetadata(id: 'current', title: 'Current');

      handler.updateArtwork(id: 'stale', thumbnailUri: 'file:///tmp/stale.jpg');

      expect(handler.mediaItem.value?.id, 'current');
      expect(handler.mediaItem.value?.artUri, isNull);
    });

    test('dismiss pauses, then publishes idle and clears metadata', () async {
      handler.updateMetadata(id: '1', title: 'Scene');
      handler.updatePlaybackState(isPlaying: true);

      handler.dismiss();

      expect(handler.playbackState.value.playing, isFalse);
      expect(
        handler.playbackState.value.processingState,
        AudioProcessingState.ready,
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(
        handler.playbackState.value.processingState,
        AudioProcessingState.idle,
      );
      expect(handler.playbackState.value.controls, isEmpty);
      expect(handler.mediaItem.value, isNull);
    });
  });

  group('callbacks', () {
    test('play callback is invoked', () async {
      bool called = false;
      handler.onPlayCallback = () async {
        called = true;
      };

      await handler.play();
      expect(called, isTrue);
    });

    test('pause callback is invoked', () async {
      bool called = false;
      handler.onPauseCallback = () async {
        called = true;
      };

      await handler.pause();
      expect(called, isTrue);
    });

    test('stop callback is invoked and updates state', () async {
      bool called = false;
      handler.onStopCallback = () async {
        called = true;
      };

      // Set initial playing state
      handler.updatePlaybackState(isPlaying: true);

      await handler.stop();
      expect(called, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 600));

      final state = await handler.playbackState.first;
      expect(state.playing, isFalse);
      expect(state.processingState, AudioProcessingState.idle);
    });

    test('seek callback is invoked with correct duration', () async {
      Duration? seekedTo;
      handler.onSeekCallback = (position) async {
        seekedTo = position;
      };

      await handler.seek(const Duration(seconds: 30));
      expect(seekedTo, const Duration(seconds: 30));
    });

    test('skipToNext callback is invoked', () async {
      bool called = false;
      handler.onSkipToNextCallback = () async {
        called = true;
      };

      await handler.skipToNext();
      expect(called, isTrue);
    });

    test('skipToPrevious callback is invoked', () async {
      bool called = false;
      handler.onSkipToPreviousCallback = () async {
        called = true;
      };

      await handler.skipToPrevious();
      expect(called, isTrue);
    });
  });

  group('onTaskRemoved', () {
    test('calls stop', () async {
      bool stopCalled = false;
      handler.onStopCallback = () async {
        stopCalled = true;
      };

      await handler.onTaskRemoved();

      expect(stopCalled, isTrue);
    });
  });

  test('a new playback state cancels the pending idle', () async {
    handler.updatePlaybackState(isPlaying: true);
    handler.dismiss();
    handler.updatePlaybackState(isPlaying: true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(handler.playbackState.value.playing, isTrue);
    expect(
      handler.playbackState.value.processingState,
      AudioProcessingState.ready,
    );
  });

  test('disabled handler holds updates and republishes when enabled', () {
    handler.updateMetadata(id: '1', title: 'A');
    handler.updatePlaybackState(isPlaying: true);

    handler.enabled = false;
    expect(handler.mediaItem.value, isNull);
    expect(handler.playbackState.value.playing, isFalse);

    handler.updateMetadata(id: '2', title: 'B');
    handler.updatePlaybackState(isPlaying: true);
    expect(handler.mediaItem.value, isNull);
    expect(handler.playbackState.value.playing, isFalse);

    handler.enabled = true;
    expect(handler.mediaItem.value?.id, '2');
    expect(handler.playbackState.value.playing, isTrue);

    handler.enabled = false;
    handler.dismiss();
    handler.enabled = true;
    expect(handler.mediaItem.value, isNull);
  });
}
