import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/features/playback/domain/playback_item.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_playback_adapter.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';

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
    urls: [],
    paths: const ScenePaths(screenshot: '', preview: '', stream: ''),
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

void main() {
  group('resolveSceneSubtitleUrl', () {
    final server = Uri.parse('https://stash.test/graphql');

    test('keeps the API key off captions from another origin', () {
      final result = resolveSceneSubtitleUrl(
        paths: const ScenePaths(
          screenshot: null,
          preview: null,
          stream: null,
          caption: 'https://other.test/caption',
        ),
        languageCode: 'en',
        apiKey: 'secret',
        server: server,
      );
      expect(Uri.parse(result!).queryParameters.containsKey('apikey'), false);
    });

    test('builds the selected authenticated caption URL', () {
      final result = resolveSceneSubtitleUrl(
        paths: const ScenePaths(
          screenshot: null,
          preview: null,
          stream: null,
          caption: 'https://stash.test/caption?token=keep',
        ),
        languageCode: 'en',
        captionType: 'srt',
        apiKey: 'secret',
        server: server,
      );

      expect(Uri.parse(result!).queryParameters, {
        'token': 'keep',
        'lang': 'en',
        'type': 'srt',
        'apikey': 'secret',
      });
    });

    test('never offers the sprite sheet VTT as a subtitle', () {
      expect(
        resolveSceneSubtitleUrl(
          paths: const ScenePaths(
            screenshot: null,
            preview: null,
            stream: null,
            vtt: 'https://stash.test/scene/1_thumbs.vtt',
          ),
          languageCode: 'en',
          server: server,
        ),
        isNull,
      );
    });

    test('returns null when subtitles are disabled or unavailable', () {
      const paths = ScenePaths(screenshot: null, preview: null, stream: null);
      expect(
        resolveSceneSubtitleUrl(
          paths: paths,
          languageCode: 'none',
          server: server,
        ),
        isNull,
      );
      expect(
        resolveSceneSubtitleUrl(
          paths: paths,
          languageCode: 'en',
          server: server,
        ),
        isNull,
      );
    });
  });

  test('ambiguous automatic subtitles stay off and manual choices survive a restart', () {
    final item = mockScene(id: '1', title: 'Scene').copyWith(
      captions: const [
        VideoCaption(languageCode: 'EN', captionType: 'srt'),
        VideoCaption(languageCode: 'de', captionType: 'vtt'),
      ],
    );
    (String?, String?) select(
      String preferred, {
      String? selected,
      String? type,
      bool force = false,
    }) => item.selectPlaybackSubtitle(
      preferredLanguage: preferred,
      selectedLanguage: selected,
      selectedType: type,
      force: force,
    );

    expect(select('auto'), (null, null));
    expect(select('en'), ('EN', 'srt'));
    expect(select('en', selected: 'none', force: true), ('none', null));
    // A manual choice moves to the format this scene offers, and is kept for
    // later scenes when this one lacks the language.
    expect(select('auto', selected: 'en', type: 'vtt'), ('EN', 'srt'));
    expect(select('en', selected: 'fr', type: 'vtt'), ('fr', 'vtt'));
    expect(item.findSubtitle('fr', 'vtt'), isNull);
  });

  group('GlobalPlayerState', () {
    test('initializes with default values', () {
      final state = GlobalPlayerState();

      expect(state.activeScene, isNull);
      expect(state.videoController, isNull);
      expect(state.player, isNull);
      expect(state.isPlaying, isFalse);
      expect(state.isFullScreen, isFalse);
      expect(state.isInPipMode, isFalse);
      expect(state.streamMimeType, isNull);
      expect(state.streamLabel, isNull);
      expect(state.streamSource, isNull);
      expect(state.startupLatencyMs, isNull);
      expect(state.prewarmAttempted, isNull);
      expect(state.prewarmSucceeded, isNull);
      expect(state.prewarmLatencyMs, isNull);
      expect(state.playEndBehavior, VideoEndBehavior.stop);
      expect(state.showVideoDebugInfo, isFalse);
      expect(state.enableBackgroundPlayback, isTrue);
      expect(state.respectAudioFocus, isTrue);
      final optOut = state.copyWith(respectAudioFocus: false);
      expect(optOut.respectAudioFocus, isFalse);
      expect(optOut.copyWith().respectAudioFocus, isFalse);
      expect(state.videoGravityOrientation, isTrue);
      expect(state.subtitleTextAlignment, equals('center'));
    });

    test('initializes with provided values', () {
      final scene = mockScene(id: '1', title: 'Scene 1');
      final state = GlobalPlayerState(
        activeScene: scene,
        isPlaying: true,
        isFullScreen: true,
        isInPipMode: true,
        streamMimeType: 'video/mp4',
        streamLabel: 'Direct',
        streamSource: 'source1',
        startupLatencyMs: 100,
        prewarmAttempted: true,
        prewarmSucceeded: true,
        prewarmLatencyMs: 50,
        playEndBehavior: VideoEndBehavior.next,
        showVideoDebugInfo: true,
        enableBackgroundPlayback: true,
        videoGravityOrientation: false,
      );

      expect(state.activeScene, equals(scene));
      expect(state.isPlaying, isTrue);
      expect(state.isFullScreen, isTrue);
      expect(state.isInPipMode, isTrue);
      expect(state.streamMimeType, equals('video/mp4'));
      expect(state.streamLabel, equals('Direct'));
      expect(state.streamSource, equals('source1'));
      expect(state.startupLatencyMs, equals(100));
      expect(state.prewarmAttempted, isTrue);
      expect(state.prewarmSucceeded, isTrue);
      expect(state.prewarmLatencyMs, equals(50));
      expect(state.playEndBehavior, VideoEndBehavior.next);
      expect(state.showVideoDebugInfo, isTrue);
      expect(state.enableBackgroundPlayback, isTrue);
      expect(state.videoGravityOrientation, isFalse);
    });

    group('copyWith', () {
      test('returns same values when called without arguments', () {
        final scene = mockScene(id: '1', title: 'Scene 1');
        final state = GlobalPlayerState(
          activeScene: scene,
          isPlaying: true,
          streamMimeType: 'video/mp4',
          playEndBehavior: VideoEndBehavior.next,
        );

        final newState = state.copyWith();

        expect(newState.activeScene, equals(scene));
        expect(newState.isPlaying, isTrue);
        expect(newState.streamMimeType, equals('video/mp4'));
        expect(newState.playEndBehavior, VideoEndBehavior.next);
      });

      test('updates specified values', () {
        final state = GlobalPlayerState(isPlaying: false, isFullScreen: false);

        final newState = state.copyWith(
          isPlaying: true,
          isFullScreen: true,
          streamMimeType: 'video/webm',
          subtitleTextAlignment: 'left',
        );

        expect(newState.isPlaying, isTrue);
        expect(newState.isFullScreen, isTrue);
        expect(newState.streamMimeType, equals('video/webm'));
        expect(newState.subtitleTextAlignment, equals('left'));
      });

      test('clears active values when clearActive is true', () {
        final scene = mockScene(id: '1', title: 'Scene 1');
        final state = GlobalPlayerState(
          activeScene: scene,
          isPlaying: true,
          streamMimeType: 'video/mp4',
          streamLabel: 'Direct',
          streamSource: 'source1',
          startupLatencyMs: 100,
          prewarmAttempted: true,
          prewarmSucceeded: true,
          prewarmLatencyMs: 50,
          playEndBehavior: VideoEndBehavior.next, // Should remain next
        );

        final newState = state.copyWith(clearActive: true);

        // Cleared fields
        expect(newState.activeScene, isNull);
        expect(newState.videoController, isNull);
        expect(newState.player, isNull);
        expect(newState.streamMimeType, isNull);
        expect(newState.streamLabel, isNull);
        expect(newState.streamSource, isNull);
        expect(newState.startupLatencyMs, isNull);
        expect(newState.prewarmAttempted, isNull);
        expect(newState.prewarmSucceeded, isNull);
        expect(newState.prewarmLatencyMs, isNull);

        // Retained fields
        expect(newState.isPlaying, isTrue);
        expect(newState.playEndBehavior, VideoEndBehavior.next);
      });
    });
  });
}
