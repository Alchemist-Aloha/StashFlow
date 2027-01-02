import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:dart_cast/dart_cast.dart' as dc;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show UncontrolledProviderScope;
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/data/graphql/url_resolver.dart';
import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/data/services/cast_service.dart';
import '../../../../core/presentation/providers/desktop_settings_provider.dart';
import '../../../../core/presentation/providers/keybinds_provider.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/utils/environment.dart';
import '../../../../core/utils/media_handler.dart';
import '../../../../core/utils/pip_mode.dart';
import '../../../scenes/domain/entities/scene.dart';
import '../../../scenes/presentation/providers/scene_playback_adapter.dart';
import '../../../scenes/presentation/scene_navigation.dart';
import '../../application/audio_focus_controller.dart';
import '../../application/playback_lifecycle.dart';
import '../../data/repositories/playback_media.dart';
import '../../data/repositories/stash_player.dart';
import '../../domain/playback_activity.dart';
import '../../domain/playback_item.dart';
import '../../domain/playback_source.dart';
import '../widgets/desktop_pip_window_stub.dart'
    if (dart.library.io) '../widgets/desktop_pip_window.dart';
import '../widgets/local_caption_overlay.dart';
import 'global_player_state.dart';
import 'notification_artwork_controller.dart';
import 'playback_activity_tracker.dart';
import 'playback_audio_focus.dart';
import 'playback_preloader.dart';
import 'playback_queue_provider.dart';
import 'player_playlist_paging.dart';
import 'playback_session_controller.dart';
import 'player_pip_controller.dart';
import 'player_settings.dart';
import 'player_visibility_provider.dart';
import 'player_view_mode.dart';

export 'global_player_state.dart';

part 'video_player_provider.g.dart';

/// A centralized notifier managing the global video player lifecycle.
///
/// This class handles:
/// - Controller initialization and disposal.
/// - Synchronization with system media controls (MediaSession).
/// - Handling transitions between scenes (Play Next).
/// - Managing UI-related playback settings (PiP, Fullscreen).
@riverpod
class PlayerState extends _$PlayerState with WidgetsBindingObserver {
  PlayerSettingsStore get _settingsStore =>
      PlayerSettingsStore(ref.read(sharedPreferencesProvider));

  /// Internal reference used during disposal to ensure we clean up the right scene activity.
  Scene? _activeSceneRef;

  /// Tracking ID to avoid redundant logging of the first frame for the same scene.
  String? _firstFrameLoggedSceneId;

  /// The scene whose playback has moved past zero since it was opened.
  String? _progressedSceneId;

  /// The start being timed until its first moving frame.
  _StartupTiming? _startup;

  /// Runs since playback last stalled or a scene started.
  final _sinceBuffering = Stopwatch();

  /// Identity of the in-flight queue transition. Deletion can supersede it.
  Object? _queueTransition;

  /// The in-flight load of the page after the last loaded scene.
  Future<void>? _queuePaging;

  /// Whether the mini player is the surface currently hosting playback.
  /// Kept out of [GlobalPlayerState] because it changes during widget build and
  /// only affects transition routing, never rendering.
  bool _isMiniPlayerVisible = false;

  /// Internal flag to track playback state changes across listener fires.
  bool? _lastIsPlaying;

  /// Internal flag to track the last position reported to the media handler.
  Duration? _lastMediaHandlerPosition;

  /// Whether the viewer picked the current subtitle selection. Only then does
  /// it carry over to later scenes instead of the default language.
  bool _subtitleChosen = false;

  /// Internal flag to track the last speed reported to the media handler.
  double? _lastSpeed;

  late final _artwork = NotificationArtworkController(
    ref,
    () => state.activeScene?.id,
  );
  late final _pip = PlayerPipController(
    ref,
    () => state,
    (next) => state = next,
    () => _lifecycle.appState,
    requestEnterFullscreen,
    requestExitFullscreen,
    _applyVideoEndBehavior,
  );

  late final PlaybackActivityTracker _activityTracker;
  late final PlaybackSessionController _sessionController;
  final PlaybackStartupRecovery _startupRecovery =
      const PlaybackStartupRecovery();

  late final PlaybackLifecycle _lifecycle;
  late final AudioFocusController _focus;
  late final PlaybackActivity _activity;
  late final PlaybackSources<Scene> _sources = ScenePlaybackSources(ref);
  late final PlaybackPreloader<Scene> _nextPreloader;
  late final PlaybackPreloader<Scene> _previousPreloader;

  @visibleForTesting
  PlaybackPreloader<Scene> get nextPreloader => _nextPreloader;

  @visibleForTesting
  PlaybackPreloader<Scene> get previousPreloader => _previousPreloader;

  /// What the active player was opened with, if it can be kept for later. Null
  /// for transcodes, feed players and players that reported an error.
  ({String url, String settings})? _reusable;

  int _playSceneGeneration = 0;

  /// Identity of the newest [startScene] request.
  Object? _startRequest;

  @override
  GlobalPlayerState build() {
    // Keep player state alive across route transitions to avoid restarting media.
    ref.keepAlive();

    // Ensure MediaKit is initialized before any Player instances are created.
    // This is called here instead of main() to improve initial app startup performance.
    MediaKit.ensureInitialized();
    WidgetsBinding.instance.addObserver(this);
    _lifecycle = PlaybackLifecycle(
      readState: () => state,
      pause: pause,
      resume: (player) => _focus.play(player),
      canRecover: () =>
          !_focus.interrupted && !ref.read(castServiceProvider).isCasting,
    );
    _focus = AudioFocusController(
      session: ref.watch(playbackAudioFocusProvider),
      lifecycle: _lifecycle,
      readState: () => state,
      isCasting: () => ref.read(castServiceProvider).isCasting,
      publishPlaying: (playing) {
        state = state.copyWith(isPlaying: playing);
        if (playing && !isTestMode) unawaited(WakelockPlus.enable());
      },
    );
    _sessionController = PlaybackSessionController(
      createPlayer: () =>
          StashPlayer(prepareRequest: ref.read(preparePlaybackRequestProvider)),
      createVideoController: (player) => VideoController(
        player,
        configuration: PlayerSettingsStore(ref.read(sharedPreferencesProvider))
            .loadVideoConfiguration(),
      ),
    );

    PlaybackPreloader<Scene> createPreloader() => PlaybackPreloader(
      _sources,
      createSession: _sessionController.createSession,
      startOf: savedPositionOf,
      settings: _playerSettings,
      open: (session, scene, source, start) => _openMedia(
        session.player,
        scene,
        source.url,
        httpHeaders: ref.read(mediaHeadersProvider),
        start: start,
        preload: true,
      ),
    );
    _nextPreloader = createPreloader();
    _previousPreloader = createPreloader();

    _activity = ScenePlaybackActivity(ref);
    _activityTracker = PlaybackActivityTracker(
      now: DateTime.now,
      isMounted: () => ref.mounted,
      incrementPlayCount: _activity.incrementPlayCount,
      saveSceneActivity: _activity.save,
      log: (message) {
        AppLogStore.instance.add(message, source: 'player_provider');
      },
    );
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
      _cancelPreloads();
      _focus.dispose();
      PipMode.isInPipMode.removeListener(_pip.onPipModeChanged);
      PipMode.clearWindowedHandlers();
      _pip.completeFullscreenExit(false);
      unawaited(DesktopPipWindowSession.close());
      _artwork.clear();
      _activityTracker.dispose();

      unawaited(
        _disposeControllers(
          scene: _activeSceneRef,
          controller: _sessionController.controller,
        ),
      );
    });

    PipMode.isInPipMode.addListener(_pip.onPipModeChanged);
    _pip.autoPip =
        ref
            .read(sharedPreferencesProvider)
            .getBool(PlayerSettingsStore.autoPipKey) ??
        false;
    listenSelf((_, next) {
      _pip.syncAutoPip(next);
      _syncSystemMediaControls(next);
    });
    ref.listen(castServiceProvider, (previous, next) {
      if (previous?.isCasting != next.isCasting) _pip.syncAutoPip(state);
    });
    if (PipMode.isWindowed) {
      PipMode.configureWindowedHandlers(
        enter: _openDesktopPipWindow,
        exit: DesktopPipWindowSession.close,
      );
    }

    ref.listen(keybindsProvider, (previous, next) {
      if (!PipMode.isWindowed || !PipMode.isInPipMode.value) return;
      final controller = state.videoController;
      if (controller != null) {
        DesktopPipWindowSession.updateSource(_desktopPipSource(controller));
      }
    });

    ref.listen(playbackQueueProvider, (previous, next) {
      if (!PipMode.isWindowed || !PipMode.isInPipMode.value) return;
      final controller = state.videoController;
      if (controller != null) {
        DesktopPipWindowSession.updateSource(_desktopPipSource(controller));
      }
    });

    ref.listen(castServiceProvider, (previous, next) {
      if (next.completedMediaCount == 0 ||
          next.completedMediaCount == previous?.completedMediaCount) {
        return;
      }
      final completedSceneId = state.activeScene?.id;
      if (completedSceneId != null) {
        unawaited(_applyVideoEndBehavior(completedSceneId));
      }
    });

    // The local player is paused while casting, so the media session has to
    // follow the remote renderer instead of the local player's ticks.
    ref.listen(castServiceProvider, (previous, next) {
      if (!next.isCasting) return;
      _cancelPreloads();
      if (previous?.isCasting != true) _focus.release();
      final sceneId = state.activeScene?.id;
      if (sceneId != null) {
        _activity.updatePosition(sceneId, next.remotePosition);
      }
      _lastMediaHandlerPosition = next.remotePosition;
      mediaHandler?.updatePlaybackState(
        isPlaying: next.remoteIsPlaying,
        position: next.remotePosition,
        bufferedPosition: next.remotePosition,
        speed: 1.0,
        processingState: AudioProcessingState.ready,
      );
    });

    // Link system media controls to our provider. While a cast session owns
    // playback the local player is paused, so transport commands from the
    // notification / lock screen / headset have to be routed to the remote.
    mediaHandler?.onPlayCallback = () async {
      if (ref.read(castServiceProvider).isCasting) {
        await ref.read(castServiceProvider.notifier).play();
        return;
      }
      play();
    };
    mediaHandler?.onPauseCallback = () async => _handleMediaPauseCommand();
    mediaHandler?.onStopCallback = () async => stop(dismissNotification: false);
    mediaHandler?.onSeekCallback = _seekFromMediaNotification;
    mediaHandler?.onSkipToNextCallback = () async {
      AppLogStore.instance.add(
        'PlayerState mediaHandler.onSkipToNextCallback',
        source: 'player_provider',
      );
      await playNext();
    };
    mediaHandler?.onSkipToPreviousCallback = () async {
      AppLogStore.instance.add(
        'PlayerState mediaHandler.onSkipToPreviousCallback',
        source: 'player_provider',
      );
      await playPrevious();
    };

    final loadedSettings = _settingsStore.load();
    final playEndBehavior = VideoEndBehavior.values.firstWhere(
      (e) => e.name == loadedSettings.playEndBehaviorName,
      orElse: () => VideoEndBehavior.stop,
    );

    return GlobalPlayerState(
      playEndBehavior: playEndBehavior,
      showVideoDebugInfo: loadedSettings.showVideoDebugInfo,
      controlsAutoHideSeconds: loadedSettings.controlsAutoHideSeconds,
      enableBackgroundPlayback: loadedSettings.enableBackgroundPlayback,
      respectAudioFocus: loadedSettings.respectAudioFocus,
      videoGravityOrientation: loadedSettings.videoGravityOrientation,
      useActualSceneVideoInMiniPlayer:
          loadedSettings.useActualSceneVideoInMiniPlayer,
      isInPipMode: PipMode.isInPipMode.value,
      defaultSubtitleLanguage: loadedSettings.defaultSubtitleLanguage,
      subtitleFontSize: loadedSettings.subtitleFontSize,
      subtitlePositionBottomRatio: loadedSettings.subtitlePositionBottomRatio,
      subtitleTextAlignment: loadedSettings.subtitleTextAlignment,
      feedStartRandom: loadedSettings.feedStartRandom,
      resumePlayPosition: loadedSettings.resumePlayPosition,
    );
  }

  /// Whether leaving the app moves a playing scene to Android PiP.
  bool get autoPip => _pip.autoPip;

  void setAutoPip(bool value) {
    _pip.autoPip = value;
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setBool(PlayerSettingsStore.autoPipKey, value),
    );
    _pip.syncAutoPip(state);
  }

  /// Re-reads the Android system media controls preference.
  void syncSystemMediaControls() => _syncSystemMediaControls(state);

  // Android media controls only apply while background playback is on.
  void _syncSystemMediaControls(GlobalPlayerState next) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    mediaHandler?.enabled =
        next.enableBackgroundPlayback &&
        (ref
                .read(sharedPreferencesProvider)
                .getBool(PlayerSettingsStore.systemMediaControlsKey) ??
            true);
  }

  void setPlayEndBehavior(VideoEndBehavior behavior) {
    state = state.copyWith(playEndBehavior: behavior);
    unawaited(_settingsStore.savePlayEndBehaviorName(behavior.name));
  }

  void setShowVideoDebugInfo(bool value) {
    state = state.copyWith(showVideoDebugInfo: value);
    unawaited(_settingsStore.saveShowVideoDebugInfo(value));
  }

  void setControlsAutoHideSeconds(int value) {
    if (!PlayerSettingsStore.isValidControlsAutoHideSeconds(value)) {
      throw ArgumentError.value(value, 'value');
    }
    state = state.copyWith(controlsAutoHideSeconds: value);
    unawaited(_settingsStore.saveControlsAutoHideSeconds(value));
  }

  /// Changes focus policy without restarting an interrupted or manually paused video.
  void setRespectAudioFocus(bool value) {
    if (state.respectAudioFocus == value) return;
    state = state.copyWith(respectAudioFocus: value);
    unawaited(_settingsStore.saveRespectAudioFocus(value));
    _focus.applyPreference();
  }

  void setEnableBackgroundPlayback(bool value) {
    if (!PlayerSettingsStore.backgroundPlaybackConfigurable) return;
    final respected = _focus.respectsFocus;
    state = state.copyWith(enableBackgroundPlayback: value);
    unawaited(_settingsStore.saveEnableBackgroundPlayback(value));
    if (respected && !_focus.respectsFocus) _focus.release();
  }

  void setVideoGravityOrientation(bool value) {
    state = state.copyWith(videoGravityOrientation: value);
    unawaited(_settingsStore.saveVideoGravityOrientation(value));
  }

  void setUseActualSceneVideoInMiniPlayer(bool value) {
    state = state.copyWith(useActualSceneVideoInMiniPlayer: value);
    unawaited(_settingsStore.saveUseActualSceneVideoInMiniPlayer(value));
  }

  void setFeedStartRandom(bool value) {
    state = state.copyWith(feedStartRandom: value);
    unawaited(_settingsStore.saveFeedStartRandom(value));
  }

  void setResumePlayPosition(bool value) {
    state = state.copyWith(resumePlayPosition: value);
    unawaited(_settingsStore.saveResumePlayPosition(value));
  }

  /// Records a source switched in place on the active player.
  void setActiveStream(PlaybackSource choice) {
    state = state.copyWith(
      streamMimeType: choice.mimeType,
      streamLabel: choice.label,
      streamSource: 'manual-switch',
    );
  }

  void setDefaultSubtitleLanguage(String value) {
    state = state.copyWith(defaultSubtitleLanguage: value);
    unawaited(_settingsStore.saveDefaultSubtitleLanguage(value));
  }

  void setSubtitleFontSize(double value) {
    state = state.copyWith(subtitleFontSize: value);
    unawaited(_settingsStore.saveSubtitleFontSize(value));
  }

  void setSubtitlePositionBottomRatio(double value) {
    state = state.copyWith(subtitlePositionBottomRatio: value);
    unawaited(_settingsStore.saveSubtitlePositionBottomRatio(value));
  }

  void setSubtitleTextAlignment(String value) {
    state = state.copyWith(subtitleTextAlignment: value);
    unawaited(_settingsStore.saveSubtitleTextAlignment(value));
  }

  /// Whether the video-only presentation is being prepared for PiP entry.
  /// Mobile fullscreen must defer orientation changes until this request ends.
  bool get isPreparingPip => _pip.isRequestInFlight;

  Future<bool> requestEnterPip({double? aspectRatio}) =>
      _pip.requestEnterPip(aspectRatio: aspectRatio);
  Future<bool> _openDesktopPipWindow(double? aspectRatio) async {
    final controller = state.videoController;
    if (controller == null || !ref.mounted) return false;
    return DesktopPipWindowSession.open(
      source: _desktopPipSource(controller),
      aspectRatio: aspectRatio,
      onTogglePlayback: togglePlayPause,
      onSeek: seek,
      onPrevious: playPrevious,
      onNext: () async {
        await playNext();
      },
    );
  }

  DesktopPipPlaybackSource _desktopPipSource(VideoController controller) {
    final queue = ref.read(playbackQueueProvider).activeQueue;
    final activeSceneId = state.activeScene?.id;
    return DesktopPipPlaybackSource(
      controller: controller,
      keybinds: ref.read(keybindsProvider),
      subtitleOverlay: UncontrolledProviderScope(
        container: ref.container,
        child: SubtitleOverlay(controller: controller),
      ),
      canPlayPrevious: queue.adjacent(activeSceneId, -1) != null,
      canPlayNext: queue.adjacent(activeSceneId, 1) != null,
    );
  }

  Future<void> requestExitPip() => _pip.requestExitPip();
  Future<void> togglePip({double? aspectRatio}) =>
      _pip.togglePip(aspectRatio: aspectRatio);

  (String?, String?) _subtitleSelectionFor(Scene scene, {bool force = false}) =>
      scene.selectPlaybackSubtitle(
        preferredLanguage: state.defaultSubtitleLanguage,
        selectedLanguage: force || _subtitleChosen
            ? state.selectedSubtitleLanguage
            : null,
        selectedType: force || _subtitleChosen
            ? state.selectedSubtitleType
            : null,
        force: force,
      );

  /// The authenticated URL of one of the active scene's subtitles; never log it.
  String? subtitleUrlFor(String languageCode, String? captionType) {
    final scene = state.activeScene;
    return scene == null
        ? null
        : _sources.subtitleUrl(scene, languageCode, captionType);
  }

  void _publishSubtitle(String? language, String? type) {
    state = state
        .copyWith(clearSubtitle: true)
        .copyWith(
          selectedSubtitleLanguage: language,
          selectedSubtitleType: type,
        );
  }

  /// The URL of the selected track, or null when [scene] does not offer it.
  String? _selectedSubtitleUrl(Scene scene, String? language, String? type) {
    final track = language == null ? null : scene.findSubtitle(language, type);
    return track == null
        ? null
        : _sources.subtitleUrl(scene, track.languageCode, track.captionType);
  }

  /// Loads the subtitle at [url]. If that fails, [player] still shows its
  /// former track, so the [previous] selection is published again.
  Future<void> _loadSubtitle(
    Player player,
    String url, {
    (String?, String?) previous = (null, null),
    bool previouslyChosen = false,
  }) async {
    final requested = (
      state.selectedSubtitleLanguage,
      state.selectedSubtitleType,
    );
    try {
      await player.setSubtitleTrack(SubtitleTrack.uri(url));
    } on Object catch (error, stackTrace) {
      // Playback recovery must also handle non-Exception plugin failures.
      AppLogStore.instance.addError(
        'loadSubtitle',
        error,
        stackTrace,
        source: 'player_provider',
      );
      if (!ref.mounted ||
          !identical(state.player, player) ||
          requested !=
              (state.selectedSubtitleLanguage, state.selectedSubtitleType)) {
        return;
      }
      _subtitleChosen = previouslyChosen;
      _publishSubtitle(previous.$1, previous.$2);
    }
  }

  Future<void> setSubtitle(String? languageCode, {String? captionType}) async {
    if (!ref.mounted) return;
    final scene = state.activeScene;
    if (scene == null || state.player == null) return;
    AppLogStore.instance.add(
      'PlayerState setSubtitle: $languageCode (type=$captionType)',
      source: 'player_provider',
    );
    // 1. Update the UI state first
    final isNone = languageCode == null || languageCode == 'none';
    final previous = (
      state.selectedSubtitleLanguage,
      state.selectedSubtitleType,
    );
    final previouslyChosen = _subtitleChosen;
    _subtitleChosen = true;
    _publishSubtitle(isNone ? 'none' : languageCode, captionType);

    // 2. Switch the track dynamically
    final player = state.player!;

    if (isNone) {
      // Disable subtitles
      await player.setSubtitleTrack(SubtitleTrack.no());
    } else {
      try {
        final subtitleUrl = _sources.subtitleUrl(
          scene,
          languageCode,
          captionType,
        );
        if (subtitleUrl != null) {
          await _loadSubtitle(
            player,
            subtitleUrl,
            previous: previous,
            previouslyChosen: previouslyChosen,
          );
        } else {
          final targetTrack = player.state.tracks.subtitle.firstWhere(
            (track) =>
                track.language == languageCode || track.title == languageCode,
            orElse: SubtitleTrack.auto,
          );
          await player.setSubtitleTrack(targetTrack);
        }
      } on Object catch (e) {
        // Playback recovery must also handle non-Exception plugin failures.
        AppLogStore.instance.add('Failed to switch track: $e');
      }
    }
  }

  /// Updates the playing scene's data without touching playback.
  void changeScene(String id, Scene Function(Scene scene) change) {
    final scene = state.activeScene;
    if (scene?.id == id) state = state.copyWith(activeScene: change(scene!));
  }

  void setFullScreen(bool value) {
    AppLogStore.instance.add(
      'PlayerState setFullScreen: $value',
      source: 'player_provider',
    );
    state = state.copyWith(
      isFullScreen: value,
      fullscreenPhase: state.viewMode == PlayerViewMode.tiktok
          ? FullscreenPhase.tiktok
          : value
          ? FullscreenPhase.fullscreen
          : FullscreenPhase.inline,
    );
  }

  /// Reports whether the mini player is mounted and hosting playback. Scene
  /// transitions stay put when playback started there, instead of opening the
  /// details page.
  void setMiniPlayerVisible(bool visible) {
    _isMiniPlayerVisible = visible;
    // Called from mount/unmount, where providers must not change synchronously;
    // the latest value wins when mount and unmount race.
    unawaited(
      Future.microtask(() {
        if (ref.mounted) {
          ref
              .read(playerVisibilityProvider.notifier)
              .setMiniPlayer(_isMiniPlayerVisible);
        }
      }),
    );
  }

  void setViewMode(PlayerViewMode mode) {
    AppLogStore.instance.add(
      'PlayerState setViewMode: $mode',
      source: 'player_provider',
    );
    state = state.copyWith(
      viewMode: mode,
      fullscreenPhase: mode == PlayerViewMode.tiktok
          ? FullscreenPhase.tiktok
          : state.isFullScreen
          ? FullscreenPhase.fullscreen
          : FullscreenPhase.inline,
    );
  }

  void requestEnterFullscreen() {
    state = state.copyWith(
      isFullScreen: true,
      viewMode:
          !_pip.isRequestInFlight && state.viewMode == PlayerViewMode.tiktok
          ? PlayerViewMode.tiktok
          : PlayerViewMode.fullscreen,
      fullscreenPhase: FullscreenPhase.entering,
    );
  }

  void requestExitFullscreen() {
    state = state.copyWith(
      isFullScreen: true,
      viewMode: PlayerViewMode.fullscreen,
      fullscreenPhase: FullscreenPhase.exiting,
    );
  }

  void markFullscreenEntered() {
    // A failed PiP request or an exit can cancel entry before its async work ends.
    if (state.fullscreenPhase != FullscreenPhase.entering) return;
    state = state.copyWith(
      isFullScreen: true,
      fullscreenPhase: state.viewMode == PlayerViewMode.tiktok
          ? FullscreenPhase.tiktok
          : FullscreenPhase.fullscreen,
    );
  }

  void markFullscreenExited() {
    // PiP may already have restored inline/TikTok presentation before UI cleanup.
    if (state.fullscreenPhase != FullscreenPhase.exiting) return;
    state = state.copyWith(
      isFullScreen: false,
      viewMode: PlayerViewMode.inline,
      fullscreenPhase: FullscreenPhase.inline,
    );
    _pip.completeFullscreenExit(true);
  }

  void markFullscreenExitFailed() {
    state = state.copyWith(
      isFullScreen: true,
      viewMode: PlayerViewMode.fullscreen,
      fullscreenPhase: FullscreenPhase.fullscreen,
    );
    _pip.completeFullscreenExit(false);
  }

  /// Synchronizes the background navigation to match the currently active scene.
  /// This is called when exiting fullscreen to ensure the user lands on the
  /// correct details page.
  void syncBackgroundToActiveScene(BuildContext context) {
    final activeSceneId = state.activeScene?.id;
    if (activeSceneId == null) return;

    SceneNavigation.syncBackground(context, activeSceneId);
  }

  void _replaceRoute(String path) {
    state = state.copyWith(navigationReplacementPath: path);
    unawaited(
      Future.microtask(() {
        if (ref.mounted) {
          state = state.copyWith(clearNavigationReplacement: true);
        }
      }),
    );
  }

  Future<void> setVolume(double volume) async {
    await ref.read(desktopSettingsProvider.notifier).setVolume(volume);
    final desktopSettings = ref.read(desktopSettingsProvider);
    final player = state.player;
    if (player != null) {
      await player.setVolume(
        desktopSettings.isMuted ? 0 : desktopSettings.volume * 100.0,
      );
    }
  }

  Future<void> toggleMute() async {
    await ref.read(desktopSettingsProvider.notifier).toggleMute();
    final desktopSettings = ref.read(desktopSettingsProvider);
    final player = state.player;
    if (player != null) {
      await player.setVolume(
        desktopSettings.isMuted ? 0 : desktopSettings.volume * 100.0,
      );
    }
  }

  /// Loads the next page while the last loaded scene plays, so Next stays
  /// available there.
  void _pageAhead() {
    final activeId = state.activeScene?.id;
    if (activeId == null ||
        state.completionHandledByFeed ||
        !_isLastInQueue(activeId)) {
      return;
    }
    unawaited(_loadQueuePast(activeId));
  }

  /// Fingerprint of the settings that only apply to a new player.
  String _playerSettings() {
    final video = _settingsStore.loadVideoConfiguration();
    return '${_settingsStore.loadMpvProperties()} ${video.vo} ${video.hwdec}';
  }

  void _cancelPreloads() {
    _nextPreloader.cancel();
    _previousPreloader.cancel();
  }

  /// The feed opens its own neighbours; browsers limit media connections.
  bool get _keepsNeighbours =>
      !kIsWeb &&
      !state.completionHandledByFeed &&
      !ref.read(castServiceProvider).isCasting;

  bool get _isInBackground => const {
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.detached,
  }.contains(_lifecycle.appState);

  /// Keeps the scenes around the active one in paused players, opening them
  /// once the current one has enough buffered not to compete with it. The next
  /// scene goes first. Runs on every playback tick.
  void _syncPreload(Player player) {
    final activeId = state.activeScene?.id;
    final queue = _keepsNeighbours
        ? ref.read(playbackQueueProvider).activeQueue
        : null;
    final next = queue?.successor(activeId);
    var previous = queue?.adjacent(activeId, -1);
    if (previous?.id == next?.id || previous?.id == activeId) previous = null;
    if (_nextPreloader.itemId != next?.id) _nextPreloader.cancel();
    if (_previousPreloader.itemId != previous?.id) _previousPreloader.cancel();

    final PlaybackPreloader<Scene> preloader;
    final Scene target;
    if (next != null && _nextPreloader.itemId == null) {
      (preloader, target) = (_nextPreloader, next);
    } else if (previous != null &&
        _previousPreloader.itemId == null &&
        !_nextPreloader.isLoading) {
      (preloader, target) = (_previousPreloader, previous);
    } else {
      return;
    }
    if (_queueTransition != null ||
        _firstFrameLoggedSceneId != activeId ||
        _isInBackground) {
      return;
    }
    final media = player.state;
    // High bitrates fill the byte limit before ten seconds; steady playback
    // shows the connection keeps up there too.
    if (media.buffer - media.position >= const Duration(seconds: 10) ||
        (media.duration > Duration.zero &&
            media.buffer >= media.duration - const Duration(seconds: 1)) ||
        (media.playing &&
            _sinceBuffering.elapsed >= const Duration(seconds: 15))) {
      unawaited(preloader.start(target));
    }
  }

  /// Keeps the active player for the way back when its scene is next to
  /// [scene], which is about to replace it. Null when it must be disposed.
  void Function(PlaybackSession session)? _retainFor(Scene scene) {
    final outgoing = state.activeScene;
    final reusable = _reusable;
    if (outgoing == null ||
        reusable == null ||
        outgoing.id == scene.id ||
        _firstFrameLoggedSceneId != outgoing.id ||
        !_keepsNeighbours ||
        _isInBackground) {
      return null;
    }
    final queue = ref.read(playbackQueueProvider).activeQueue;
    final preloader = queue.adjacent(scene.id, -1)?.id == outgoing.id
        ? _previousPreloader
        : queue.adjacent(scene.id, 1)?.id == outgoing.id
        ? _nextPreloader
        : null;
    if (preloader == null) return null;
    return (session) {
      // A stop or cast can begin while the old surface is being detached.
      if (!ref.mounted || _reusable != reusable || !_keepsNeighbours) {
        unawaited(session.player.dispose());
        return;
      }
      unawaited(
        preloader.keep(
          outgoing.id,
          session,
          url: reusable.url,
          settings: reusable.settings,
          start: savedPositionOf(outgoing),
          park: _park,
        ),
      );
    };
  }

  /// Pauses a player that just played, ready to play again from [start].
  Future<void> _park(PlaybackSession session, Duration? start) async {
    final player = session.player;
    final settings = _settingsStore;
    await player.pause();
    if (isTestMode) return;
    await settings.limitPreloadCache(player);
    // A newly opened player has normal speed too.
    await player.setRate(1);
    await player.seek(start ?? Duration.zero);
  }

  Future<void> _openMedia(
    Player player,
    Scene scene,
    String url, {
    required Map<String, String>? httpHeaders,
    required Duration? start,
    bool preload = false,
  }) async {
    if (isTestMode) return;
    final settings = PlayerSettingsStore(ref.read(sharedPreferencesProvider));
    final media = createPlaybackMedia(
      url,
      httpHeaders: httpHeaders ?? const <String, String>{},
      start: start,
      duration: _sources.duration(scene),
    );
    await settings.applyMpvProperties(player);
    if (preload) await settings.limitPreloadCache(player);
    await player.open(media, play: false);
  }

  bool _isLastInQueue(String sceneId) {
    final queue = ref.read(playbackQueueProvider).activeQueue;
    return queue.adjacent(sceneId, 0) != null &&
        queue.adjacent(sceneId, 1) == null;
  }

  /// Pages the list behind the active queue until a scene follows [sceneId] or
  /// the list ends. Failures only leave the queue as it was.
  Future<void> _loadQueuePast(String sceneId) =>
      _queuePaging ??= _pageQueuePast(sceneId)
          .whenComplete(() => _queuePaging = null);

  Future<void> _pageQueuePast(String sceneId) async {
    final queueId = ref.read(playbackQueueProvider).activeQueueId;
    try {
      // A reloaded list restarts at page one below a longer retained queue, so
      // one page may not be enough.
      while (ref.mounted &&
          ref.read(playbackQueueProvider).activeQueueId == queueId &&
          _isLastInQueue(sceneId) &&
          await ref.read(playlistPageLoaderProvider)(queueId)) {}
    } on Object catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'pageQueue',
        error,
        stackTrace,
        source: 'player_provider',
      );
    }
  }

  /// Where [scene] resumes under the current settings; null starts it over.
  Duration? savedPositionOf(Scene scene) =>
      state.resumePlayPosition ? _sources.resumePosition(scene) : null;

  /// Resolves [scene]'s stream and plays it for a page, from [initialPosition]
  /// or else its saved position.
  ///
  /// Only the newest request starts, so a slow resolution cannot replace a
  /// scene picked later. [isWanted] is checked after resolving; return false
  /// once the requesting page is gone or shows another scene.
  ///
  /// Returns whether [scene] became the active scene.
  Future<bool> startScene(
    Scene scene, {
    required String source,
    required bool Function() isWanted,
    Duration? initialPosition,
  }) async {
    final request = _startRequest = Object();
    final timing = _StartupTiming(scene.id);
    final choice = await _sources.resolve(scene);
    if (choice == null ||
        !ref.mounted ||
        _startRequest != request ||
        !isWanted()) {
      return false;
    }
    ref.read(playbackQueueProvider.notifier).activateQueueForScene(scene.id);
    _startup = timing..mark('resolve');
    await playScene(
      scene,
      choice.url,
      mimeType: choice.mimeType,
      streamLabel: choice.label,
      streamSource: source,
      httpHeaders: ref.read(mediaHeadersProvider),
      initialPosition: initialPosition ?? savedPositionOf(scene),
    );
    return ref.mounted && state.activeScene?.id == scene.id;
  }

  Future<void> playScene(
    Scene scene,
    String streamUrl, {
    String? mimeType,
    String? streamLabel,
    String? streamSource,
    Map<String, String>? httpHeaders,
    Duration? initialPosition,
    bool force = false,
  }) async {
    // Callers that resolved the stream started the clock with the request.
    var timing = _startup;
    if (timing == null || timing.sceneId != scene.id || timing.bound) {
      timing = _StartupTiming(scene.id);
    }
    _startup = timing..bound = true;
    final startup = timing;
    final castBeforeStart = ref.read(castServiceProvider);
    final switchActiveCast =
        castBeforeStart.isCasting &&
        castBeforeStart.activeSession != null &&
        state.activeScene?.id != scene.id;
    AppLogStore.instance.add(
      'provider playScene begin scene=${scene.id} source=${streamSource ?? '-'} mime=${mimeType ?? '-'} initialPos=${initialPosition?.inMilliseconds}ms force=$force',
      source: 'player_provider',
    );
    // Starting a scene is a request to play, like Play: an earlier focus loss
    // or notification pause must not leave every new scene paused at its start.
    _focus.beginPlayback();
    final (effectiveSubtitleLanguage, effectiveSubtitleType) =
        _subtitleSelectionFor(scene, force: force);

    // Reset activity tracking state for the new scene
    if (!force && state.activeScene?.id != scene.id) {
      // The position is read now; a slow server must not hold up the switch.
      unawaited(
        _activityTracker.stop(
          sceneId: state.activeScene?.id,
          resumePositionProvider: () =>
              state.player?.state.position ?? Duration.zero,
        ),
      );
      _activityTracker.resetForSceneChange();
    }

    final subtitleUrl = _selectedSubtitleUrl(
      scene,
      effectiveSubtitleLanguage,
      effectiveSubtitleType,
    );
    if (subtitleUrl != null) {
      AppLogStore.instance.add(
        'provider playScene: subtitle url=${redactUrl(subtitleUrl)} lang=$effectiveSubtitleLanguage type=$effectiveSubtitleType',
        source: 'player_provider',
      );
    } else if (effectiveSubtitleLanguage != null) {
      AppLogStore.instance.add(
        'provider playScene: the scene has no $effectiveSubtitleLanguage subtitle',
        source: 'player_provider',
      );
    }

    var effectiveStreamUrl = streamUrl;
    if (kIsWeb) {
      effectiveStreamUrl = ref.read(webMediaUrlProvider)(streamUrl);

      AppLogStore.instance.add(
        'provider playScene: web effective url=${redactUrl(effectiveStreamUrl)}',
        source: 'player_provider',
      );
    }

    final preloader = _previousPreloader.itemId == scene.id
        ? _previousPreloader
        : _nextPreloader;
    final preloadAttempted =
        preloader.itemId == scene.id && streamSourceKind(streamUrl) == 'direct';
    final startupToken = ++_playSceneGeneration;
    late Player player;
    late VideoController videoController;
    var startupSessionCreated = false;
    var startupPlayToken = _focus.playToken;

    Future<void> openStartupAttempt(int attempt) async {
      if (!ref.mounted || startupToken != _playSceneGeneration) {
        throw StateError('stale playback startup');
      }

      final prepared = attempt == 0
          ? preloader.take(
              scene.id,
              url: effectiveStreamUrl,
              start: initialPosition,
            )
          : null;
      // Whatever is left belongs to other neighbours and would only compete.
      if (attempt == 0) _cancelPreloads();
      final previousPlayer = attempt > 0 ? player : null;
      final previousController = attempt > 0 ? videoController : null;
      if (prepared != null) {
        // Owned from here, so a failed start below still disposes it.
        player = prepared.session.player;
        videoController = prepared.session.controller;
        startupSessionCreated = true;
      }

      // The new session plays right away, so keep audio focus: re-requesting
      // it from a locked screen can be refused and strand the next scene.
      if (attempt == 0 && state.player != null) {
        await _disposeControllers(
          keepAudioFocus: true,
          inBackground: prepared != null,
          retain: _retainFor(scene),
        );
      } else if (attempt > 0) {
        await _disposeControllers(
          scene: scene,
          player: previousPlayer,
          controller: previousController,
          keepAudioFocus: true,
        );
      }
      startup.mark('close');
      if (!ref.mounted || startupToken != _playSceneGeneration) {
        throw StateError('stale playback startup');
      }

      if (prepared != null) {
        _sessionController.adoptOwnedSession(prepared.session);
      } else {
        final session = _sessionController.createOwnedSession();
        player = session.player;
        videoController = session.controller;
        startupSessionCreated = true;
      }
      startup.preloadedFrom = prepared == null
          ? null
          : initialPosition ?? Duration.zero;
      _sinceBuffering
        ..reset()
        ..start();
      startupPlayToken = _focus.playToken;
      _activeSceneRef = scene;
      _reusable = streamSourceKind(effectiveStreamUrl) == 'direct'
          ? (url: effectiveStreamUrl, settings: _playerSettings())
          : null;
      _firstFrameLoggedSceneId = null;
      _progressedSceneId = null;
      _lastIsPlaying = null;

      AppLogStore.instance.add(
        'PlayerState playScene: updating state.activeScene to ${scene.id} attempt=${attempt + 1}',
        source: 'player_provider',
      );

      state = GlobalPlayerState(
        activeScene: scene,
        player: player,
        videoController: videoController,
        isPlaying: false,
        isFullScreen:
            state.isFullScreen, // Preserve fullscreen state across scenes
        isInPipMode: state.isInPipMode, // Preserve PiP state across scenes
        viewMode: state.viewMode, // Preserve UI context
        streamMimeType: mimeType,
        streamLabel: streamLabel,
        streamSource: streamSource,
        startupLatencyMs: null,
        prewarmAttempted: preloadAttempted ? true : null,
        prewarmSucceeded: preloadAttempted ? prepared != null : null,
        prewarmLatencyMs: prepared?.loadMs,
        playEndBehavior: state.playEndBehavior,
        showVideoDebugInfo: state.showVideoDebugInfo,
        controlsAutoHideSeconds: state.controlsAutoHideSeconds,
        enableBackgroundPlayback: state.enableBackgroundPlayback,
        respectAudioFocus: state.respectAudioFocus,
        videoGravityOrientation: state.videoGravityOrientation,
        useActualSceneVideoInMiniPlayer: state.useActualSceneVideoInMiniPlayer,
        selectedSubtitleLanguage: effectiveSubtitleLanguage,
        selectedSubtitleType: effectiveSubtitleType,
        defaultSubtitleLanguage: state.defaultSubtitleLanguage,
        subtitleFontSize: state.subtitleFontSize,
        subtitlePositionBottomRatio: state.subtitlePositionBottomRatio,
        subtitleTextAlignment: state.subtitleTextAlignment,
        feedStartRandom: state.feedStartRandom,
        resumePlayPosition: state.resumePlayPosition,
        fullscreenPhase: state.fullscreenPhase,
      );

      if (PipMode.isWindowed && PipMode.isInPipMode.value) {
        DesktopPipWindowSession.updateSource(
          _desktopPipSource(videoController),
        );
      }

      if (isTestMode) {
        return;
      }

      if (prepared != null) {
        await prepared.opened;
        await PlayerSettingsStore(ref.read(sharedPreferencesProvider))
            .liftPreloadCache(player);
      } else {
        await _openMedia(
          player,
          scene,
          effectiveStreamUrl,
          httpHeaders: httpHeaders,
          start: initialPosition,
        );
      }
      startup.mark('open');

      if (!ref.mounted ||
          startupToken != _playSceneGeneration ||
          state.player != player) {
        throw StateError('stale playback startup');
      }

      if (subtitleUrl != null) {
        // The track is added once the media has loaded; do not wait for that.
        unawaited(_loadSubtitle(player, subtitleUrl));
      } else {
        await player.setSubtitleTrack(SubtitleTrack.no());
      }
    }

    try {
      await _startupRecovery.run<void>(
        start: openStartupAttempt,
        onRetry: (attempt, error) async {
          AppLogStore.instance.add(
            'provider startup retry scene=${scene.id} attempt=${attempt + 1} error=$error',
            source: 'player_provider',
          );
        },
        isCurrent: () =>
            ref.mounted &&
            startupToken == _playSceneGeneration &&
            state.activeScene?.id == scene.id,
      );

      if (!ref.mounted) {
        await _disposeControllers();
        return;
      }

      final initializeElapsedMs = startup.clock.elapsedMilliseconds;
      AppLogStore.instance.add(
        'provider initialize done scene=${scene.id} elapsed=${initializeElapsedMs}ms duration=${player.state.duration.inMilliseconds}ms size=${player.state.width ?? 0}x${player.state.height ?? 0}',
        source: 'player_provider',
      );

      state = state.copyWith(
        isPlaying: isTestMode && !switchActiveCast,
        startupLatencyMs: initializeElapsedMs,
      );

      if (!isTestMode) {
        _artwork.update(scene, player.state.duration);
      }

      AppLogStore.instance.add(
        'provider ready scene=${scene.id} startup=${initializeElapsedMs}ms',
        source: 'player_provider',
      );

      if (!isTestMode) {
        unawaited(WakelockPlus.enable());
      }

      if (!isTestMode) {
        final desktopSettings = ref.read(desktopSettingsProvider);
        await player.setVolume(
          desktopSettings.isMuted ? 0 : desktopSettings.volume * 100.0,
        );

        await _sessionController.bindPlayerStreams(
          player,
          onTick: _videoListener,
          onCompleted: _handleVideoFinished,
          onError: (error) {
            _reusable = null;
            AppLogStore.instance.add(
              'provider player error scene=${scene.id} error=$error',
              source: 'player_provider',
            );
          },
        );
        if (!switchActiveCast && startupPlayToken == _focus.playToken) {
          unawaited(_focus.play(player));
        }
      }

      if (switchActiveCast) {
        try {
          final request = await ref.read(preparePlaybackRequestProvider)(
            streamUrl,
            headers: httpHeaders ?? const <String, String>{},
            recovers: true,
          );
          if (!ref.mounted || startupToken != _playSceneGeneration) return;
          final media = dc.CastMedia(
            url: request.url,
            type: detectCastMediaType(streamUrl),
            title: scene.title,
            startPosition: initialPosition,
            httpHeaders: request.headers,
          );
          await ref
              .read(castServiceProvider.notifier)
              .restartActiveSessionWithMedia(
                media,
                localResumePosition: initialPosition ?? Duration.zero,
                localWasPlaying: castBeforeStart.localWasPlaying,
              );
        } on Object catch (e) {
          // Playback recovery must also handle non-Exception plugin failures.
          AppLogStore.instance.add(
            'PlayerState: failed to switch cast to scene ${scene.id}: $e',
            source: 'player_provider',
          );
          if (!isTestMode && startupPlayToken == _focus.playToken) {
            unawaited(_focus.play(player));
          }
        }
      }

      // Test mode has no player ticks and already reports playback as started.
      if (isTestMode) _pageAhead();
    } on Object catch (e) {
      // Playback recovery must also handle non-Exception plugin failures.
      debugPrint('Error initializing video player: $e');
      AppLogStore.instance.add(
        'provider initialize error scene=${scene.id} error=$e',
        source: 'player_provider',
      );
      if (ref.mounted && startupToken == _playSceneGeneration) {
        await _stop();
      } else if (!isTestMode && startupSessionCreated) {
        await player.dispose();
      }
    }
  }

  /// Takes over an existing [AppVideoController] for a given [Scene].
  ///
  /// This is used for seamless handoff from TikTok view to immersive views.
  Future<void> attachController(
    Scene scene,
    Player player,
    VideoController controller, {
    String? streamMimeType,
    String? streamLabel,
    String? streamSource,
  }) async {
    if (!ref.mounted) return;

    AppLogStore.instance.add(
      'provider attachController scene=${scene.id} source=${streamSource ?? '-'}',
      source: 'player_provider',
    );

    final nextViewMode = streamSource == 'tiktok-promotion'
        ? PlayerViewMode.tiktok
        : streamSource == 'tiktok-handoff' &&
              state.viewMode == PlayerViewMode.tiktok
        ? (state.isFullScreen
              ? PlayerViewMode.fullscreen
              : PlayerViewMode.inline)
        : state.viewMode;
    final nextPhase = nextViewMode == PlayerViewMode.tiktok
        ? FullscreenPhase.tiktok
        : state.fullscreenPhase == FullscreenPhase.tiktok
        ? (state.isFullScreen
              ? FullscreenPhase.fullscreen
              : FullscreenPhase.inline)
        : state.fullscreenPhase;

    // Reuse the decoder, but still transfer presentation/completion ownership.
    if (state.activeScene?.id == scene.id &&
        state.player == player &&
        state.videoController == controller) {
      if (streamSource == 'tiktok-promotion') {
        _sessionController.adoptBorrowedSession(player, controller);
      }
      state = state.copyWith(
        streamSource: streamSource,
        streamMimeType: streamMimeType,
        streamLabel: streamLabel,
        viewMode: nextViewMode,
        fullscreenPhase: nextPhase,
      );
      _pageAhead();
      return;
    }

    // Stop current, but don't dispose the one we are about to attach!
    if (state.activeScene != null &&
        (state.player != player || state.videoController != controller)) {
      await _disposeControllers();
    }

    // Reset activity tracking state for the new scene
    if (state.activeScene?.id != scene.id) {
      _activityTracker.resetForSceneChange();
    }

    _activeSceneRef = scene;
    _reusable = null;
    _startup = null;
    _sinceBuffering
      ..reset()
      ..start();
    _firstFrameLoggedSceneId = null;
    _progressedSceneId = null;
    _lastIsPlaying = null;
    _sessionController.adoptBorrowedSession(player, controller);

    final (subtitleLanguage, subtitleType) = _subtitleSelectionFor(scene);
    _publishSubtitle(subtitleLanguage, subtitleType);
    state = state.copyWith(
      activeScene: scene,
      player: player,
      videoController: controller,
      isPlaying: player.state.playing,
      isFullScreen: state.isFullScreen, // Preserve fullscreen
      isInPipMode: state.isInPipMode, // Preserve PiP
      viewMode: nextViewMode,
      fullscreenPhase: nextPhase,
      streamMimeType: streamMimeType,
      streamLabel: streamLabel,
      streamSource: streamSource,
      startupLatencyMs: 0, // Attached, no initialization latency to report
    );

    // A feed player opens without a subtitle, or kept an earlier choice.
    final subtitleUrl = _selectedSubtitleUrl(
      scene,
      subtitleLanguage,
      subtitleType,
    );
    final currentSubtitle = player.state.track.subtitle;
    if (subtitleUrl != null) {
      if (currentSubtitle.id != subtitleUrl) {
        unawaited(_loadSubtitle(player, subtitleUrl));
      }
    } else if (currentSubtitle.uri) {
      unawaited(player.setSubtitleTrack(SubtitleTrack.no()));
    }

    _artwork.update(scene, player.state.duration);

    if (!isTestMode) {
      unawaited(WakelockPlus.enable());
    }

    final desktopSettings = ref.read(desktopSettingsProvider);
    unawaited(
      player.setVolume(
        desktopSettings.isMuted ? 0 : desktopSettings.volume * 100.0,
      ),
    );

    await _sessionController.bindPlayerStreams(
      player,
      onTick: _videoListener,
      onCompleted: _handleVideoFinished,
      onError: (error) {
        AppLogStore.instance.add(
          'provider player error scene=${scene.id} error=$error',
          source: 'player_provider',
        );
      },
    );

    if (player.state.playing) await _focus.play(player);
    _videoListener();

    if (player.state.playing) {
      _activityTracker.start(
        sceneId: scene.id,
        resumePositionProvider: () => player.state.position,
      );
    }

    _pageAhead();
  }

  /// Current session controller for lifetime handoffs; unlike rendered state,
  /// this is current even when disposal happens before the next widget build.
  VideoController? get currentVideoController => _sessionController.controller;

  /// Keeps the active borrowed decoder alive when its feed pool unmounts, and
  /// makes the global session responsible for its eventual disposal.
  void takeControllerOwnership(VideoController controller) {
    _sessionController.takeOwnership(controller);
  }

  void togglePlayPause() {
    final player = state.player;
    if (player == null) return;
    if (player.state.playing) {
      pause();
    } else {
      play();
    }
  }

  void play() {
    final player = state.player;
    if (player == null) return;
    _focus.beginPlayback();
    unawaited(_focus.play(player));
  }

  /// Restores playback after seeks/handoffs without overriding an interruption.
  Future<void> resumePlayer(Player player) => _focus.play(player);

  void pause({bool suppressBackgroundRecovery = true}) {
    _focus.release();
    final player = state.player;
    if (player == null) return;
    if (suppressBackgroundRecovery) _lifecycle.onPause();
    if (!player.state.playing) return;
    unawaited(player.pause());
    state = state.copyWith(isPlaying: false);
    if (!isTestMode) unawaited(WakelockPlus.disable());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Inactive is transient (shade, dialogs, Android PiP entry), not background.
    ref
        .read(playerVisibilityProvider.notifier)
        .setBackground(
          state == AppLifecycleState.hidden ||
              state == AppLifecycleState.paused ||
              state == AppLifecycleState.detached,
        );
    _lifecycle.onAppStateChanged(state);
    // A paused background app has no use for more decoders.
    if (state == AppLifecycleState.paused &&
        !this.state.enableBackgroundPlayback) {
      _cancelPreloads();
    }
  }

  @override
  void didHaveMemoryPressure() {
    _nextPreloader.giveUp();
    _previousPreloader.giveUp();
  }

  Future<void> _handleMediaPauseCommand() async {
    if (ref.read(castServiceProvider).isCasting) {
      await ref.read(castServiceProvider.notifier).pause();
      return;
    }
    pause(suppressBackgroundRecovery: true);
  }

  Future<void> _seekFromMediaNotification(Duration position) async {
    final castState = ref.read(castServiceProvider);
    if (castState.isCasting) {
      var castTarget = position < Duration.zero ? Duration.zero : position;
      final remoteDuration = castState.remoteDuration;
      if (remoteDuration > Duration.zero && castTarget > remoteDuration) {
        castTarget = remoteDuration;
      }
      await ref.read(castServiceProvider.notifier).seek(castTarget);
      return;
    }

    final player = state.player;
    if (player == null) return;

    final beforeSeek = player.state;
    final duration = beforeSeek.duration;
    var target = position < Duration.zero ? Duration.zero : position;
    if (duration > Duration.zero && target > duration) {
      target = duration;
    }

    final playToken = _focus.playToken;
    await player.seek(target);
    if (!ref.mounted ||
        state.player != player ||
        playToken != _focus.playToken) {
      return;
    }

    if (beforeSeek.playing != player.state.playing) {
      if (beforeSeek.playing) {
        await _focus.play(player);
      } else {
        await player.pause();
      }
    }

    final afterSeek = player.state;
    _lastMediaHandlerPosition = target;
    mediaHandler?.updatePlaybackState(
      isPlaying: afterSeek.playing,
      position: target,
      bufferedPosition: afterSeek.buffer,
      speed: afterSeek.rate,
      processingState: afterSeek.buffering
          ? AudioProcessingState.buffering
          : AudioProcessingState.ready,
    );
  }

  /// Seeks the active local or cast playback session without changing whether
  /// it is playing.
  Future<void> seek(Duration position) => _seekFromMediaNotification(position);

  void stop({bool dismissNotification = true}) {
    unawaited(_stop(dismissNotification: dismissNotification));
  }

  Future<void> _stop({bool dismissNotification = true}) async {
    _queueTransition = null;
    _reusable = null;
    if (ref.mounted) {
      _cancelPreloads();
      final castState = ref.read(castServiceProvider);
      if (castState.isCasting) {
        unawaited(ref.read(castServiceProvider.notifier).stopCasting());
      }
    }

    // Stopping resets the player state, which would leave a windowed PiP window
    // behind with nothing to play in it.
    if (PipMode.canExit && PipMode.isInPipMode.value) {
      unawaited(PipMode.exitIfAvailable());
    }

    final disposal = _disposeControllers();
    if (!isTestMode) {
      unawaited(WakelockPlus.disable());
    }
    _activeSceneRef = null;
    _lastIsPlaying = null;
    _subtitleChosen = false;
    _artwork.clear();
    if (!ref.mounted) return disposal;

    state = GlobalPlayerState(
      playEndBehavior: state.playEndBehavior,
      showVideoDebugInfo: state.showVideoDebugInfo,
      controlsAutoHideSeconds: state.controlsAutoHideSeconds,
      enableBackgroundPlayback: state.enableBackgroundPlayback,
      respectAudioFocus: state.respectAudioFocus,
      videoGravityOrientation: state.videoGravityOrientation,
      useActualSceneVideoInMiniPlayer: state.useActualSceneVideoInMiniPlayer,
      defaultSubtitleLanguage: state.defaultSubtitleLanguage,
      subtitleFontSize: state.subtitleFontSize,
      subtitlePositionBottomRatio: state.subtitlePositionBottomRatio,
      subtitleTextAlignment: state.subtitleTextAlignment,
      feedStartRandom: state.feedStartRandom,
      resumePlayPosition: state.resumePlayPosition,
    );
    if (dismissNotification) mediaHandler?.dismiss();
    await disposal;
  }

  /// Disposes the active session. [keepAudioFocus] is for handing off to a new
  /// session that plays at once; it still cancels pending plays of the old one.
  Future<void> _disposeControllers({
    Scene? scene,
    Player? player,
    VideoController? controller,
    bool keepAudioFocus = false,
    bool inBackground = false,
    void Function(PlaybackSession session)? retain,
  }) async {
    if (keepAudioFocus) {
      _focus.handoff();
    } else if (ref.mounted) {
      _focus.release();
    }
    final effectiveSceneId =
        scene?.id ??
        _activeSceneRef?.id ??
        (ref.mounted ? state.activeScene?.id : null);
    final effectivePlayer =
        player ??
        _sessionController.player ??
        (ref.mounted ? state.player : null);

    // The position is read now; a slow server must not hold up the switch.
    unawaited(
      _activityTracker.stop(
        sceneId: effectiveSceneId,
        resumePositionProvider: () =>
            effectivePlayer?.state.position ?? Duration.zero,
      ),
    );

    await _sessionController.disposeSession(
      inBackground: inBackground,
      retain: retain,
      isTestMode: isTestMode,
      fallbackPlayer: player ?? (ref.mounted ? state.player : null),
      beforePlayerDispose: () async {
        // A live video surface (notably the Linux mini-player texture) must be
        // removed from the widget tree before its native media_kit player is
        // disposed. Keeping the controller published while awaiting dispose
        // can deadlock texture teardown and freeze the next details route.
        if (!ref.mounted || state.player != effectivePlayer) return;
        state = state.copyWith(
          clearActive: true,
          isPlaying: false,
          isBuffering: false,
        );
        if (!isTestMode) {
          await WidgetsBinding.instance.endOfFrame.timeout(
            const Duration(milliseconds: 250),
            onTimeout: () {},
          );
        }
      },
      log: (message) {
        AppLogStore.instance.add(message, source: 'player_provider');
      },
    );

    // A handoff plays on at once, or stops and releases it there.
    if (!isTestMode && !keepAudioFocus) {
      await WakelockPlus.disable();
    }
  }

  void _videoListener() {
    if (!ref.mounted) return;

    final player = state.player;
    if (player != null) {
      _pip.updateAndroidPipAspectRatio();
      final activeSceneId = state.activeScene?.id;
      final isInitialized = player.state.width != null;
      if (activeSceneId != null &&
          _firstFrameLoggedSceneId != activeSceneId &&
          isInitialized &&
          // A preloaded player already rests at its start position.
          player.state.position > (_startup?.preloadedFrom ?? Duration.zero)) {
        _firstFrameLoggedSceneId = activeSceneId;
        final startup = _startup?..mark('frame');
        _startup = null;
        if (startup != null) {
          state = state.copyWith(
            firstFrameLatencyMs: startup.clock.elapsedMilliseconds,
          );
        }
        AppLogStore.instance.add(
          'provider first-frame scene=$activeSceneId source=${state.streamSource} position=${player.state.position.inMilliseconds}ms buffered=${player.state.buffer.inMilliseconds}ms ${startup ?? ''}',
          source: 'player_provider',
        );
        _pageAhead();
      }
      if (player.state.buffering) _sinceBuffering.reset();
      _syncPreload(player);

      final isPlayingNow = player.state.playing;
      final isBufferingNow = player.state.buffering;
      final currentWidth = player.state.width;
      final currentHeight = player.state.height;
      final currentPosition = player.state.position;
      final currentDuration = player.state.duration;
      final currentSpeed = player.state.rate;
      final currentBuffered = player.state.buffer;

      if (currentPosition > Duration.zero) _progressedSceneId = activeSceneId;
      // Zero until then is loading, not a restart: keep the saved position in
      // case the viewer skips on.
      if (activeSceneId != null &&
          currentDuration > Duration.zero &&
          _progressedSceneId == activeSceneId &&
          !ref.read(castServiceProvider).isCasting) {
        _activity.updatePosition(activeSceneId, currentPosition);
      }

      final activeScene = state.activeScene;
      final currentMediaItem = mediaHandler?.mediaItem.value;
      if (activeScene != null &&
          currentMediaItem?.id == activeScene.id &&
          currentMediaItem?.duration != currentDuration) {
        mediaHandler?.updateMetadata(
          id: activeScene.id,
          title: _sources.displayTitle(activeScene),
          studio: activeScene.studioName,
          duration: currentDuration,
        );
      }

      final playingChanged = isPlayingNow != _lastIsPlaying;
      final bufferingChanged = isBufferingNow != state.isBuffering;
      final speedChanged = currentSpeed != (_lastSpeed ?? 1.0);

      if (playingChanged ||
          bufferingChanged ||
          speedChanged ||
          currentWidth != state.videoWidth ||
          currentHeight != state.videoHeight) {
        final wasPlaying = _lastIsPlaying ?? false;
        _lastIsPlaying = isPlayingNow;
        _lastSpeed = currentSpeed;

        state = state.copyWith(
          isPlaying: isPlayingNow,
          isBuffering: isBufferingNow,
          videoWidth: currentWidth,
          videoHeight: currentHeight,
        );

        if (isPlayingNow && !wasPlaying) {
          if (state.activeScene != null) {
            _activityTracker.start(
              sceneId: state.activeScene!.id,
              resumePositionProvider: () => player.state.position,
            );
          }
        } else if (!isPlayingNow && wasPlaying) {
          unawaited(
            _activityTracker.stop(
              sceneId: state.activeScene?.id,
              resumePositionProvider: () => player.state.position,
            ),
          );
        }

        if (!isTestMode) {
          unawaited(
            isPlayingNow ? WakelockPlus.enable() : WakelockPlus.disable(),
          );
        }
      }

      if (!isPlayingNow) _lifecycle.onPlaybackPaused();

      // Only update media handler if state changed or if position drifted significantly
      // (audio_service increments position automatically, so we only need to sync periodically).
      // While casting the remote state is published instead.
      final shouldUpdateMediaHandler =
          !ref.read(castServiceProvider).isCasting &&
          (playingChanged ||
              bufferingChanged ||
              speedChanged ||
              _lastMediaHandlerPosition == null ||
              (currentPosition - _lastMediaHandlerPosition!)
                      .abs()
                      .inMilliseconds >
                  1000);

      if (shouldUpdateMediaHandler) {
        _lastMediaHandlerPosition = currentPosition;
        mediaHandler?.updatePlaybackState(
          isPlaying: isPlayingNow,
          position: currentPosition,
          bufferedPosition: currentBuffered,
          speed: currentSpeed,
          processingState: isBufferingNow
              ? AudioProcessingState.buffering
              : AudioProcessingState.ready,
        );
      }
    }
  }

  void _handleVideoFinished() {
    final completedSceneId = state.activeScene?.id;
    AppLogStore.instance.add(
      'PlayerState _handleVideoFinished: active=$completedSceneId behavior=${state.playEndBehavior}',
      source: 'player_provider',
    );

    if (completedSceneId != null) {
      unawaited(_applyVideoEndBehavior(completedSceneId));
    }
  }

  Future<void> _applyVideoEndBehavior(String completedSceneId) async {
    if (state.activeScene?.id != completedSceneId || _queueTransition != null) {
      return;
    }

    switch (state.playEndBehavior) {
      case VideoEndBehavior.stop:
        stop();
        return;
      case VideoEndBehavior.loop:
        final castState = ref.read(castServiceProvider);
        if (castState.isCasting) {
          final cast = ref.read(castServiceProvider.notifier);
          await cast.seek(Duration.zero);
          if (ref.read(castServiceProvider).isCasting) await cast.play();
          return;
        }
        final completedPlayer = state.player;
        final playToken = _focus.playToken;
        await completedPlayer?.seek(Duration.zero);
        if (completedPlayer != null &&
            state.player == completedPlayer &&
            playToken == _focus.playToken) {
          await _focus.play(completedPlayer);
        }
        return;
      case VideoEndBehavior.next:
        if (state.completionHandledByFeed) {
          // TikTok view handles its own "next" behavior by scrolling the PageView.
          // We don't want to call playNext() here because it would create a new player.
          AppLogStore.instance.add(
            'PlayerState _handleVideoFinished: TikTok promotion detected, skipping playNext()',
            source: 'player_provider',
          );
          return;
        }

        // Do NOT exit full screen when moving to the next video,
        // so the next video also starts in full screen.
        if (!await playNext() &&
            _queueTransition == null &&
            state.activeScene?.id == completedSceneId) {
          stop();
        }
    }
  }

  Future<bool> playNext() => _stepInQueue(1);

  /// Plays the scene [delta] steps from [sceneId], the scene a details page
  /// shows, and moves that page along even when another scene is playing.
  Future<bool> playAdjacentTo(String sceneId, int delta) =>
      _stepInQueue(delta, fromSceneId: sceneId);

  Future<void> playPrevious() async {
    await _stepInQueue(-1);
  }

  Future<bool> _stepInQueue(int delta, {String? fromSceneId}) async {
    if (!ref.mounted || _queueTransition != null) return false;
    final clock = Stopwatch()..start();
    final activeId = state.activeScene?.id;
    final fromId = fromSceneId ?? activeId;
    var queue = ref.read(playbackQueueProvider);
    if (delta > 0 && fromId != null && _isLastInQueue(fromId)) {
      final queueId = queue.activeQueueId;
      await _loadQueuePast(fromId);
      // Another pick, step or stop during the request wins.
      if (!ref.mounted ||
          _queueTransition != null ||
          state.activeScene?.id != activeId) {
        return false;
      }
      queue = ref.read(playbackQueueProvider);
      if (queue.activeQueueId != queueId) return false;
    }
    final target = queue.activeQueue.adjacent(fromId, delta);
    if (target == null) return false;

    // Capture the surface before startup can briefly mount the mini player.
    return _playQueuedScene(
      target,
      queue.activeQueueId,
      source: delta > 0 ? 'autoplay-next' : 'autoplay-prev',
      replaceDetails: fromSceneId != null || !_isMiniPlayerVisible,
      clock: clock,
    );
  }

  /// Removes confirmed deletions from playback queues and reloads the scene
  /// list. If the active scene was deleted, plays its first surviving successor.
  ///
  /// Returns true if playback advanced. Only the deleted scene's details page
  /// should request a route replacement; other surfaces stay in place.
  Future<bool> reconcileDeletedScenes(
    Set<String> sceneIds, {
    bool replaceDetails = false,
  }) async {
    if (sceneIds.isEmpty) return false;
    final activeId = state.activeScene?.id;
    final activeDeleted = sceneIds.contains(activeId);
    final queue = ref.read(playbackQueueProvider.notifier);
    final snapshot = queue.state;
    final successor = activeDeleted
        ? snapshot.activeQueue.successor(activeId, excluding: sceneIds)
        : null;
    queue.removeScenes(sceneIds);
    try {
      if (!activeDeleted) return false;
      // The deleted scene can no longer receive playback checkpoints.
      _activityTracker.resetForSceneChange();
      if (successor != null) {
        return await _playQueuedScene(
          successor,
          snapshot.activeQueueId,
          source: 'delete-next',
          replaceDetails: replaceDetails,
          pauseDeletedScene: true,
        );
      }
    } on Object catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'advanceAfterSceneDeletion',
        error,
        stackTrace,
        source: 'player_provider',
      );
    } finally {
      if (ref.mounted) {
        // Replace the list only after the queue has committed the successor.
        _activity.removeDeleted(sceneIds);
        if (activeDeleted && state.activeScene?.id == activeId) await _stop();
      }
    }
    return false;
  }

  Future<bool> _playQueuedScene(
    Scene scene,
    String queueId, {
    required String source,
    required bool replaceDetails,
    bool pauseDeletedScene = false,
    Stopwatch? clock,
  }) async {
    final timing = _StartupTiming(scene.id, clock);
    final transition = _queueTransition = Object();
    final startingSceneId = state.activeScene?.id;
    final startingGeneration = _playSceneGeneration;
    bool ownsTransition() => ref.mounted && _queueTransition == transition;
    try {
      if (pauseDeletedScene) await _handleMediaPauseCommand();
      if (!ownsTransition()) return false;
      final choice = await _sources.resolve(scene);
      if (choice == null ||
          !ownsTransition() ||
          state.activeScene?.id != startingSceneId ||
          _playSceneGeneration != startingGeneration) {
        return false;
      }
      final queue = ref.read(playbackQueueProvider.notifier);
      if (queue.state.queues[queueId]?.sequence.any((s) => s.id == scene.id) !=
          true) {
        return false;
      }
      _startup = timing..mark('resolve');
      await playScene(
        scene,
        choice.url,
        mimeType: choice.mimeType,
        streamLabel: choice.label,
        streamSource: source,
        httpHeaders: ref.read(mediaHeadersProvider),
        initialPosition: savedPositionOf(scene),
      );
      if (!ownsTransition() || state.activeScene?.id != scene.id) return false;

      queue.findAndSetIndex(scene.id, queueId: queueId);
      if (replaceDetails && state.viewMode != PlayerViewMode.tiktok) {
        _replaceRoute(SceneNavigation.detailsPath(scene.id));
      }
      return true;
    } finally {
      if (_queueTransition == transition) _queueTransition = null;
    }
  }
}

/// Times one start from the request to its first moving frame.
class _StartupTiming {
  _StartupTiming(this.sceneId, [Stopwatch? clock])
    : clock = clock ?? (Stopwatch()..start());

  final String sceneId;
  final Stopwatch clock;
  final _steps = StringBuffer();

  /// Set once a start uses this timing, so a later one cannot.
  bool bound = false;

  /// Where a preloaded player waited; null for a fresh one.
  Duration? preloadedFrom;

  /// Records when [step] finished, counted from the request.
  void mark(String step) =>
      _steps.write(' $step=${clock.elapsedMilliseconds}ms');

  @override
  String toString() => 'preloaded=${preloadedFrom != null}$_steps';
}
