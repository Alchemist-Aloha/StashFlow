import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:dart_cast/dart_cast.dart' as dc;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show UncontrolledProviderScope;
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../domain/entities/scene.dart';
import '../../domain/entities/scene_title_utils.dart';
import 'playback_queue_provider.dart';
import 'queue_playback_coordinator.dart';
import 'scene_details_provider.dart';
import 'scene_playback_position_provider.dart';
import 'scene_list_provider.dart';
import '../../data/repositories/graphql_scene_repository.dart';
import '../../data/repositories/stream_resolver.dart';
import '../../data/repositories/playback_media.dart';
import '../../data/repositories/stash_player.dart';
import '../../data/repositories/stream_prewarmer.dart';
import 'playback_activity_tracker.dart';
import 'playback_session_controller.dart';
import 'playback_audio_focus.dart';
import 'player_view_mode.dart';
import 'player_settings.dart';
import '../widgets/local_caption_overlay.dart';
import '../widgets/desktop_pip_window_stub.dart'
    if (dart.library.io) '../widgets/desktop_pip_window.dart';
import '../../../../core/utils/pip_mode.dart';
import '../../../../main.dart'; // To access mediaHandler
import '../../../../core/data/graphql/graphql_client.dart';
import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/data/graphql/url_resolver.dart';
import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/data/services/cast_service.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/presentation/providers/desktop_settings_provider.dart';
import '../../../../core/presentation/providers/keybinds_provider.dart';

import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

part 'video_player_provider.g.dart';

enum VideoEndBehavior { stop, loop, next }

/// Builds the authenticated external subtitle URL for a scene caption.
String? resolveSceneSubtitleUrl({
  required ScenePaths paths,
  required String languageCode,
  String? captionType,
  String apiKey = '',
}) {
  if (languageCode == 'none') return null;

  final captionPath = paths.caption?.trim() ?? '';
  final vttPath = paths.vtt?.trim() ?? '';
  if (captionPath.isEmpty) {
    return vttPath.isEmpty ? null : appendApiKey(vttPath, apiKey);
  }

  final uri = Uri.parse(captionPath);
  final query = Map<String, String>.from(uri.queryParameters);
  if (languageCode.isNotEmpty) query['lang'] = languageCode;
  if (captionType?.isNotEmpty ?? false) query['type'] = captionType!;
  return appendApiKey(uri.replace(queryParameters: query).toString(), apiKey);
}

/// Represents the global state of the video player.
///
/// This state is shared across the entire application, allowing the mini-player,
/// full-screen player, and scene detail views to stay in sync.
class GlobalPlayerState {
  /// The scene that is currently loaded or playing.
  final Scene? activeScene;

  /// The underlying Player.
  final Player? player;

  /// The underlying VideoController.
  final VideoController? videoController;

  /// Whether the video is currently playing.
  final bool isPlaying;

  /// Whether the player is currently in full-screen mode.
  final bool isFullScreen;

  /// Whether the player is currently in Picture-in-Picture mode.
  final bool isInPipMode;

  /// MIME type of the current stream.
  final String? streamMimeType;

  /// Display label for the current stream (e.g., "Direct", "Transcoded").
  final String? streamLabel;

  /// Source identifier for the current stream.
  final String? streamSource;

  /// Whether the player is currently buffering.
  final bool isBuffering;

  /// The width of the video track.
  final int? videoWidth;

  /// The height of the video track.
  final int? videoHeight;

  /// Latency in milliseconds from initialization start to first frame.
  final int? startupLatencyMs;

  /// Whether a network prewarm was attempted for this scene.
  final bool? prewarmAttempted;

  /// Whether the prewarm attempt was successful.
  final bool? prewarmSucceeded;

  /// Latency of the prewarm attempt in milliseconds.
  final int? prewarmLatencyMs;

  /// User preference: how to behave when current playback ends.
  final VideoEndBehavior playEndBehavior;

  /// User preference: whether to show technical overlays on the video.
  final bool showVideoDebugInfo;

  /// User preference: whether to allow double-tap to seek 10s.
  final bool useDoubleTapSeek;

  /// Seconds that visible controls remain on screen during playback.
  final int controlsAutoHideSeconds;

  /// User preference: whether to keep audio playing when the app is backgrounded.
  final bool enableBackgroundPlayback;

  /// Android preference: pause local playback when another app takes focus.
  final bool respectAudioFocus;

  /// Currently selected subtitle language code. null if disabled.
  final String? selectedSubtitleLanguage;

  /// Currently selected subtitle type (e.g., 'vtt', 'srt').
  final String? selectedSubtitleType;

  /// User preference: default subtitle language code. 'none' if disabled.
  final String defaultSubtitleLanguage;

  /// User preference: subtitle font size.
  final double subtitleFontSize;

  /// User preference: subtitle vertical position (0.0 to 1.0 from bottom).
  final double subtitlePositionBottomRatio;

  /// User preference: subtitle text alignment ('left', 'center', 'right').
  final String subtitleTextAlignment;

  /// User preference: whether to allow gravity-controlled orientation rotation in fullscreen.
  final bool videoGravityOrientation;

  /// User preference: whether the miniplayer thumbnail should show the live video surface.
  final bool useActualSceneVideoInMiniPlayer;

  /// User preference: whether to start feed playback from a random position.
  final bool feedStartRandom;

  /// User preference: whether to resume playback from the last saved position.
  final bool resumePlayPosition;

  /// Current UI context where the video is being viewed.
  final PlayerViewMode viewMode;
  final FullscreenPhase fullscreenPhase;

  /// Replacement route requested by a player-driven scene transition.
  final String? navigationReplacementPath;

  GlobalPlayerState({
    this.activeScene,
    this.player,
    this.videoController,
    this.isPlaying = false,
    this.isFullScreen = false,
    this.isInPipMode = false,
    this.streamMimeType,
    this.streamLabel,
    this.streamSource,
    this.isBuffering = false,
    this.videoWidth,
    this.videoHeight,
    this.startupLatencyMs,
    this.prewarmAttempted,
    this.prewarmSucceeded,
    this.prewarmLatencyMs,
    this.playEndBehavior = VideoEndBehavior.stop,
    this.showVideoDebugInfo = false,
    this.useDoubleTapSeek = false,
    this.controlsAutoHideSeconds = 2,
    this.enableBackgroundPlayback = true,
    this.respectAudioFocus = true,
    this.videoGravityOrientation = true,
    this.useActualSceneVideoInMiniPlayer = true,
    this.feedStartRandom = false,
    this.resumePlayPosition = true,
    this.selectedSubtitleLanguage,
    this.selectedSubtitleType,
    this.defaultSubtitleLanguage = 'none',
    this.subtitleFontSize = 18.0,
    this.subtitlePositionBottomRatio = 0.15,
    this.subtitleTextAlignment = 'center',
    this.viewMode = PlayerViewMode.inline,
    this.fullscreenPhase = FullscreenPhase.inline,
    this.navigationReplacementPath,
  });

  /// The feed owns completion only while its promoted session is shown there.
  /// Inline, fullscreen, and PiP completion belongs to the global player.
  bool get completionHandledByFeed =>
      streamSource == 'tiktok-promotion' &&
      viewMode == PlayerViewMode.tiktok &&
      !isInPipMode;

  /// Creates a copy of the state with updated fields.
  /// Use [clearActive] to explicitly reset the active scene and controller.
  GlobalPlayerState copyWith({
    Scene? activeScene,
    Player? player,
    VideoController? videoController,
    bool? isPlaying,
    bool? isFullScreen,
    bool? isInPipMode,
    String? streamMimeType,
    String? streamLabel,
    String? streamSource,
    bool? isBuffering,
    int? videoWidth,
    int? videoHeight,
    int? startupLatencyMs,
    bool? prewarmAttempted,
    bool? prewarmSucceeded,
    int? prewarmLatencyMs,
    VideoEndBehavior? playEndBehavior,
    bool? showVideoDebugInfo,
    bool? useDoubleTapSeek,
    int? controlsAutoHideSeconds,
    bool? enableBackgroundPlayback,
    bool? respectAudioFocus,
    bool? videoGravityOrientation,
    bool? useActualSceneVideoInMiniPlayer,
    bool? feedStartRandom,
    bool? resumePlayPosition,
    String? selectedSubtitleLanguage,
    String? selectedSubtitleType,
    String? defaultSubtitleLanguage,
    double? subtitleFontSize,
    double? subtitlePositionBottomRatio,
    String? subtitleTextAlignment,
    PlayerViewMode? viewMode,
    FullscreenPhase? fullscreenPhase,
    String? navigationReplacementPath,
    bool clearActive = false,
    bool clearSubtitle = false,
    bool clearNavigationReplacement = false,
  }) {
    return GlobalPlayerState(
      activeScene: clearActive ? null : (activeScene ?? this.activeScene),
      player: clearActive ? null : (player ?? this.player),
      videoController: clearActive
          ? null
          : (videoController ?? this.videoController),
      isPlaying: isPlaying ?? this.isPlaying,
      isFullScreen: isFullScreen ?? this.isFullScreen,
      isInPipMode: isInPipMode ?? this.isInPipMode,
      streamMimeType: clearActive
          ? null
          : (streamMimeType ?? this.streamMimeType),
      streamLabel: clearActive ? null : (streamLabel ?? this.streamLabel),
      streamSource: clearActive ? null : (streamSource ?? this.streamSource),
      isBuffering: isBuffering ?? this.isBuffering,
      videoWidth: clearActive ? null : (videoWidth ?? this.videoWidth),
      videoHeight: clearActive ? null : (videoHeight ?? this.videoHeight),
      startupLatencyMs: clearActive
          ? null
          : (startupLatencyMs ?? this.startupLatencyMs),
      prewarmAttempted: clearActive
          ? null
          : (prewarmAttempted ?? this.prewarmAttempted),
      prewarmSucceeded: clearActive
          ? null
          : (prewarmSucceeded ?? this.prewarmSucceeded),
      prewarmLatencyMs: clearActive
          ? null
          : (prewarmLatencyMs ?? this.prewarmLatencyMs),
      playEndBehavior: playEndBehavior ?? this.playEndBehavior,
      showVideoDebugInfo: showVideoDebugInfo ?? this.showVideoDebugInfo,
      useDoubleTapSeek: useDoubleTapSeek ?? this.useDoubleTapSeek,
      controlsAutoHideSeconds:
          controlsAutoHideSeconds ?? this.controlsAutoHideSeconds,
      enableBackgroundPlayback:
          enableBackgroundPlayback ?? this.enableBackgroundPlayback,
      respectAudioFocus: respectAudioFocus ?? this.respectAudioFocus,
      videoGravityOrientation:
          videoGravityOrientation ?? this.videoGravityOrientation,
      useActualSceneVideoInMiniPlayer:
          useActualSceneVideoInMiniPlayer ??
          this.useActualSceneVideoInMiniPlayer,
      feedStartRandom: feedStartRandom ?? this.feedStartRandom,
      resumePlayPosition: resumePlayPosition ?? this.resumePlayPosition,
      selectedSubtitleLanguage: clearSubtitle
          ? null
          : (selectedSubtitleLanguage ?? this.selectedSubtitleLanguage),
      selectedSubtitleType: clearSubtitle
          ? null
          : (selectedSubtitleType ?? this.selectedSubtitleType),
      defaultSubtitleLanguage:
          defaultSubtitleLanguage ?? this.defaultSubtitleLanguage,
      subtitleFontSize: subtitleFontSize ?? this.subtitleFontSize,
      subtitlePositionBottomRatio:
          subtitlePositionBottomRatio ?? this.subtitlePositionBottomRatio,
      subtitleTextAlignment:
          subtitleTextAlignment ?? this.subtitleTextAlignment,
      viewMode: viewMode ?? this.viewMode,
      fullscreenPhase: fullscreenPhase ?? this.fullscreenPhase,
      navigationReplacementPath: clearNavigationReplacement
          ? null
          : (navigationReplacementPath ?? this.navigationReplacementPath),
    );
  }
}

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

  /// Identity of the in-flight queue transition. Deletion can supersede it.
  Object? _queueTransition;

  /// Whether the mini player is the surface currently hosting playback.
  /// Kept out of [GlobalPlayerState] because it changes during widget build and
  /// only affects transition routing, never rendering.
  bool _isMiniPlayerVisible = false;

  /// Internal flag to track playback state changes across listener fires.
  bool? _lastIsPlaying;

  /// Internal flag to track the last position reported to the media handler.
  Duration? _lastMediaHandlerPosition;

  /// Internal flag to track the last speed reported to the media handler.
  double? _lastSpeed;

  /// Published cover files stay available until the media session ends.
  ///
  /// audio_service does not expose an artwork-load acknowledgement, so
  /// deleting a previous file during a scene transition can race the native
  /// read.
  // ponytail: session-scoped temp retention; use a native load acknowledgement
  // if long sessions make temporary storage measurable.
  final Set<String> _notificationArtTempPaths = <String>{};
  int _notificationArtGeneration = 0;

  late final PlaybackActivityTracker _activityTracker;
  late final PlaybackSessionController _sessionController;
  final PlaybackStartupRecovery _startupRecovery =
      const PlaybackStartupRecovery();
  bool? _fullscreenBeforePip;
  PlayerViewMode? _viewModeBeforePip;
  bool _pipRequestInFlight = false;
  Completer<bool>? _pipFullscreenExit;
  double? _lastAndroidPipRatio;
  bool _autoPip = false;
  // NaN = never sent, null = disarmed.
  double? _armedAutoPipRatio = double.nan;
  DateTime? _lastPipRequestAt;
  static const Duration _pipRequestCooldown = Duration(milliseconds: 700);
  AppLifecycleState _appLifecycleState = AppLifecycleState.resumed;
  int _backgroundRecoveryToken = 0;
  bool _backgroundRecoverySuppressed = false;
  bool _backgroundRecoveryInFlight = false;
  late final PlaybackAudioFocus _audioFocus;
  bool _hasAudioFocus = false;
  bool _focusInterrupted = false;
  Player? _resumeAfterFocus;
  int _localPlayToken = 0;
  int _playSceneGeneration = 0;
  int _queuePrewarmGeneration = 0;

  @override
  GlobalPlayerState build() {
    // Keep player state alive across route transitions to avoid restarting media.
    ref.keepAlive();

    // Ensure MediaKit is initialized before any Player instances are created.
    // This is called here instead of main() to improve initial app startup performance.
    MediaKit.ensureInitialized();
    WidgetsBinding.instance.addObserver(this);
    _audioFocus = ref.watch(playbackAudioFocusProvider);
    _audioFocus.onInterruption = _onAudioInterruption;
    _sessionController = PlaybackSessionController(
      createPlayer: () =>
          StashPlayer(prepareRequest: ref.read(preparePlaybackRequestProvider)),
      createVideoController: (player) => VideoController(
        player,
        configuration: PlayerSettingsStore(ref.read(sharedPreferencesProvider))
            .loadVideoConfiguration(),
      ),
    );

    // The final activity save runs from onDispose, where ref.read is invalid;
    // a listened copy still follows profile switches. Without a configured
    // server the provider errors, and there is nowhere to save to.
    GraphQLSceneRepository? sceneRepository;
    ref.listen(
      sceneRepositoryProvider,
      (_, next) => sceneRepository = next,
      onError: (_, _) => sceneRepository = null,
      fireImmediately: true,
    );
    _activityTracker = PlaybackActivityTracker(
      now: DateTime.now,
      isMounted: () => ref.mounted,
      incrementPlayCount: (sceneId) async =>
          sceneRepository?.incrementScenePlayCount(sceneId),
      saveSceneActivity: (sceneId, resumeTime, playDuration) async =>
          sceneRepository?.saveSceneActivity(
            sceneId,
            resumeTime: resumeTime,
            playDuration: playDuration,
          ),
      refreshSceneDetails: (sceneId) {
        if (!ref.mounted) return;
        unawaited(ref.read(sceneDetailsProvider(sceneId).notifier).refresh());
      },
      log: (message) {
        AppLogStore.instance.add(message, source: 'player_provider');
      },
    );
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
      _localPlayToken++;
      unawaited(_audioFocus.dispose().catchError(_logAudioFocusError));
      PipMode.isInPipMode.removeListener(_onPipModeChanged);
      PipMode.clearWindowedHandlers();
      final pipFullscreenExit = _pipFullscreenExit;
      if (pipFullscreenExit != null && !pipFullscreenExit.isCompleted) {
        pipFullscreenExit.complete(false);
      }
      unawaited(DesktopPipWindowSession.close());
      _cleanupNotificationArt();
      _activityTracker.dispose();

      unawaited(
        _disposeControllers(
          scene: _activeSceneRef,
          controller: _sessionController.controller,
        ),
      );
    });

    PipMode.isInPipMode.addListener(_onPipModeChanged);
    _autoPip =
        ref
            .read(sharedPreferencesProvider)
            .getBool(PlayerSettingsStore.autoPipKey) ??
        false;
    listenSelf((_, next) {
      _syncAutoPip(next);
      _syncSystemMediaControls(next);
    });
    ref.listen(castServiceProvider, (previous, next) {
      if (previous?.isCasting != next.isCasting) _syncAutoPip(state);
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
      if (previous?.isCasting != true) _releaseAudioFocus();
      final sceneId = state.activeScene?.id;
      if (sceneId != null) {
        ref
            .read(scenePlaybackPositionProvider(sceneId).notifier)
            .update(next.remotePosition);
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
      useDoubleTapSeek: loadedSettings.useDoubleTapSeek,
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
  bool get autoPip => _autoPip;

  void setAutoPip(bool value) {
    _autoPip = value;
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setBool(PlayerSettingsStore.autoPipKey, value),
    );
    _syncAutoPip(state);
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

  // Without background playback, focus opt-out is ignored: pause like default.
  bool get _respectsAudioFocus =>
      state.respectAudioFocus || !state.enableBackgroundPlayback;

  /// Keeps Android's auto-PiP armed exactly while a scene plays locally.
  void _syncAutoPip(GlobalPlayerState next) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final player = next.player;
    final armed =
        _autoPip &&
        next.enableBackgroundPlayback &&
        player != null &&
        next.activeScene != null &&
        next.isPlaying &&
        !ref.read(castServiceProvider).isCasting;
    final ratio = armed
        ? pipDisplayAspectRatio(player.state.videoParams) ?? 16 / 9
        : null;
    if (ratio == _armedAutoPipRatio) return;
    _armedAutoPipRatio = ratio;
    unawaited(PipMode.setAutoPip(ratio));
  }

  void _onPipModeChanged() {
    final nextInPip = PipMode.isInPipMode.value;
    final wasInPip = state.isInPipMode;
    if (nextInPip &&
        !wasInPip &&
        !PipMode.isWindowed &&
        !_pipRequestInFlight &&
        _fullscreenBeforePip == null) {
      // Android entered PiP by itself; show the video-only surface and
      // restore this presentation when the user returns.
      _fullscreenBeforePip = state.isFullScreen;
      _viewModeBeforePip = state.viewMode;
      state = !state.isFullScreen || state.viewMode == PlayerViewMode.tiktok
          ? state.copyWith(
              isInPipMode: true,
              isFullScreen: true,
              viewMode: PlayerViewMode.fullscreen,
              fullscreenPhase: FullscreenPhase.entering,
            )
          : state.copyWith(isInPipMode: true);
    }
    if (!nextInPip) {
      _lastAndroidPipRatio = null;
    } else {
      _updateAndroidPipAspectRatio();
    }

    if (wasInPip && !nextInPip) {
      final restoreFullscreen = _fullscreenBeforePip;
      final restoreViewMode = _viewModeBeforePip;
      _fullscreenBeforePip = null;
      _viewModeBeforePip = null;

      if (restoreFullscreen != null && restoreViewMode != null) {
        state = state.copyWith(
          isInPipMode: false,
          isFullScreen: restoreFullscreen,
          viewMode: restoreViewMode,
          fullscreenPhase: restoreViewMode == PlayerViewMode.tiktok
              ? FullscreenPhase.tiktok
              : restoreFullscreen
              ? FullscreenPhase.fullscreen
              : FullscreenPhase.inline,
        );
        return;
      }
    }

    state = state.copyWith(isInPipMode: nextInPip);
    // A feed auto-scroll may still be animating when PiP takes ownership.
    // Resume its pending end action instead of freezing the completed frame.
    if (nextInPip &&
        !wasInPip &&
        state.playEndBehavior == VideoEndBehavior.next &&
        state.player?.state.completed == true) {
      final sceneId = state.activeScene?.id;
      if (sceneId != null) unawaited(_applyVideoEndBehavior(sceneId));
    }
  }

  /// Fetches the scene cover image with proper auth headers and updates
  /// the system media notification via a local temp file.
  ///
  /// Android's MediaSession does not support `data:` URIs for album art,
  /// and the system notification image loader cannot supply custom HTTP
  /// headers for auth modes like Basic, Cookie, or Bearer. We work around
  /// both limitations by fetching the image in-app (with auth headers),
  /// writing it to a temp file, and passing a `file://` URI to audio_service.
  void _updateMediaNotification(Scene scene, Duration? duration) {
    final generation = ++_notificationArtGeneration;
    final screenshotUrl = scene.paths.screenshot?.trim();
    if (screenshotUrl == null || screenshotUrl.isEmpty || isTestMode) {
      mediaHandler?.updateMetadata(
        id: scene.id,
        title: scene.displayTitle,
        studio: scene.studioName,
        duration: duration,
      );
      return;
    }

    // Publish one complete item after the image is ready. This avoids sending
    // a metadata-only item that can race and clear native artwork.
    unawaited(_fetchAndUpdateArt(scene, screenshotUrl, duration, generation));
  }

  /// Deletes published temp notification art files when the session ends.
  void _cleanupNotificationArt() {
    for (final path in _notificationArtTempPaths) {
      try {
        File(path).deleteSync();
      } on FileSystemException catch (error, stackTrace) {
        AppLogStore.instance.addError(
          'cleanupNotificationArt',
          error,
          stackTrace,
          source: 'video_player_provider',
        );
        // Best-effort cleanup; ignore failures.
      }
    }
    _notificationArtTempPaths.clear();
  }

  bool _isCurrentNotificationRequest(Scene scene, int generation) {
    return ref.mounted &&
        generation == _notificationArtGeneration &&
        state.activeScene?.id == scene.id;
  }

  void _publishNotificationMetadata(
    Scene scene,
    Duration? duration,
    int generation, {
    String? thumbnailUri,
  }) {
    if (!_isCurrentNotificationRequest(scene, generation)) return;
    mediaHandler?.updateMetadata(
      id: scene.id,
      title: scene.displayTitle,
      studio: scene.studioName,
      duration: duration,
      thumbnailUri: thumbnailUri,
    );
  }

  Future<void> _fetchAndUpdateArt(
    Scene scene,
    String url,
    Duration? duration,
    int generation,
  ) async {
    File? tempFile;
    try {
      final headers = ref.read(mediaHeadersProvider);
      final apiKey = ref.read(serverApiKeyProvider);

      final effectiveUrl = appendApiKey(url, apiKey.trim());

      final dio = Dio(
        BaseOptions(
          headers: headers,
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 10),
          connectTimeout: const Duration(seconds: 5),
        ),
      );

      final response = await dio.getUri<List<int>>(Uri.parse(effectiveUrl));
      if (response.statusCode != 200 || response.data is! List<int>) {
        AppLogStore.instance.add(
          'Failed to fetch scene cover for notification: '
          'status=${response.statusCode}',
          source: 'player_provider',
        );
        _publishNotificationMetadata(scene, duration, generation);
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final downloadedFile = File(
        '${tempDir.path}/stash_notification_art_${scene.id}_'
        '${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      tempFile = downloadedFile;

      await downloadedFile.writeAsBytes(response.data as List<int>);
      if (!_isCurrentNotificationRequest(scene, generation)) {
        try {
          await downloadedFile.delete();
        } on FileSystemException catch (error, stackTrace) {
          AppLogStore.instance.addError(
            'fetchAndUpdateArt',
            error,
            stackTrace,
            source: 'video_player_provider',
          );
          // Best-effort cleanup for stale downloads.
        }
        return;
      }

      _notificationArtTempPaths.add(downloadedFile.path);
      _publishNotificationMetadata(
        scene,
        duration,
        generation,
        thumbnailUri: Uri.file(downloadedFile.path).toString(),
      );
      return;
    } on Object catch (e) {
      // Playback recovery must also handle non-Exception plugin failures.
      if (tempFile != null) {
        try {
          await tempFile.delete();
        } on FileSystemException catch (error, stackTrace) {
          AppLogStore.instance.addError(
            'fetchAndUpdateArt',
            error,
            stackTrace,
            source: 'video_player_provider',
          );
          // Best-effort cleanup; ignore failures.
        }
      }
      AppLogStore.instance.add(
        'Failed to fetch scene cover for notification: $e',
        source: 'player_provider',
      );
      _publishNotificationMetadata(scene, duration, generation);
    }
  }

  void setPlayEndBehavior(VideoEndBehavior behavior) {
    state = state.copyWith(playEndBehavior: behavior);
    unawaited(_settingsStore.savePlayEndBehaviorName(behavior.name));
  }

  void setShowVideoDebugInfo(bool value) {
    state = state.copyWith(showVideoDebugInfo: value);
    unawaited(_settingsStore.saveShowVideoDebugInfo(value));
  }

  void setUseDoubleTapSeek(bool value) {
    state = state.copyWith(useDoubleTapSeek: value);
    unawaited(_settingsStore.saveUseDoubleTapSeek(value));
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
    if (!_respectsAudioFocus) {
      _releaseAudioFocus();
    } else {
      final player = state.player;
      if (player != null && player.state.playing) unawaited(_playLocal(player));
    }
  }

  void setEnableBackgroundPlayback(bool value) {
    if (!PlayerSettingsStore.backgroundPlaybackConfigurable) return;
    final respected = _respectsAudioFocus;
    state = state.copyWith(enableBackgroundPlayback: value);
    unawaited(_settingsStore.saveEnableBackgroundPlayback(value));
    if (respected && !_respectsAudioFocus) _releaseAudioFocus();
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
  void setActiveStream(StreamChoice choice) {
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
  bool get isPreparingPip => _pipRequestInFlight;

  Future<bool> requestEnterPip({double? aspectRatio}) async {
    final now = DateTime.now();
    final elapsedSinceLast = _lastPipRequestAt == null
        ? null
        : now.difference(_lastPipRequestAt!);
    if (_pipRequestInFlight ||
        state.isInPipMode ||
        (elapsedSinceLast != null && elapsedSinceLast < _pipRequestCooldown)) {
      return false;
    }

    final previousPresentation = state;
    var entered = false;
    _pipRequestInFlight = true;
    _lastPipRequestAt = now;
    try {
      _fullscreenBeforePip = state.isFullScreen;
      _viewModeBeforePip = state.viewMode;
      if (PipMode.isWindowed) {
        if (state.fullscreenPhase == FullscreenPhase.entering ||
            state.fullscreenPhase == FullscreenPhase.fullscreen ||
            state.fullscreenPhase == FullscreenPhase.exiting) {
          final exit = _pipFullscreenExit = Completer<bool>();
          if (state.fullscreenPhase != FullscreenPhase.exiting) {
            requestExitFullscreen();
          }
          // The overlay owns both native restoration and its exit animation.
          // Do not create/focus a second window until that handoff completes.
          final exited = await exit.future.timeout(
            const Duration(seconds: 12),
            onTimeout: () => false,
          );
          if (!exited || !ref.mounted) return false;
        }
        entered = await PipMode.enterIfAvailable(aspectRatio: aspectRatio);
        return entered;
      }
      // TikTok also needs the global video-only surface for Android's transition.
      if (!state.isFullScreen || state.viewMode == PlayerViewMode.tiktok) {
        requestEnterFullscreen();
      } else {
        // Rebuild controls so they disappear before Android captures the surface.
        state = state.copyWith();
      }
      if (_appLifecycleState == AppLifecycleState.resumed ||
          _appLifecycleState == AppLifecycleState.inactive) {
        // One prepared frame is enough. A lifecycle change can suspend frames,
        // so never let background PiP wait indefinitely for the renderer.
        await WidgetsBinding.instance.endOfFrame.timeout(
          const Duration(milliseconds: 100),
          onTimeout: () {},
        );
      }
      if (!ref.mounted) return false;
      final player = state.player;
      final displayRatio = player == null
          ? null
          : pipDisplayAspectRatio(player.state.videoParams);
      // Entry already supplies this ratio; don't resend it during the animation.
      _lastAndroidPipRatio = displayRatio;
      entered = await PipMode.enterIfAvailable(
        aspectRatio: displayRatio ?? aspectRatio,
      );
      return entered;
    } finally {
      _pipRequestInFlight = false;
      _pipFullscreenExit = null;
      if (!entered && ref.mounted) {
        _lastAndroidPipRatio = null;
        _fullscreenBeforePip = null;
        _viewModeBeforePip = null;
        state = state.copyWith(
          isFullScreen: previousPresentation.isFullScreen,
          viewMode: previousPresentation.viewMode,
          fullscreenPhase: previousPresentation.fullscreenPhase,
        );
      }
    }
  }

  void _updateAndroidPipAspectRatio() {
    if (PipMode.isWindowed || !PipMode.isInPipMode.value) return;
    final player = state.player;
    if (player == null) return;
    final ratio = pipDisplayAspectRatio(player.state.videoParams);
    if (ratio == null || ratio == _lastAndroidPipRatio) return;
    _lastAndroidPipRatio = ratio;
    unawaited(
      PipMode.updateAspectRatio(ratio).then((updated) {
        if (ref.mounted &&
            state.player == player &&
            !updated &&
            _lastAndroidPipRatio == ratio) {
          _lastAndroidPipRatio = null;
        }
      }),
    );
  }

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
    final queueState = ref.read(playbackQueueProvider);
    final activeSceneId = state.activeScene?.id;
    return DesktopPipPlaybackSource(
      controller: controller,
      keybinds: ref.read(keybindsProvider),
      subtitleOverlay: UncontrolledProviderScope(
        container: ref.container,
        child: GeneratedCaptionOverlay(player: controller.player),
      ),
      canPlayPrevious:
          findQueuePlaybackTarget(
            queueState: queueState,
            delta: -1,
            activeSceneId: activeSceneId,
          ) !=
          null,
      canPlayNext:
          findQueuePlaybackTarget(
            queueState: queueState,
            delta: 1,
            activeSceneId: activeSceneId,
          ) !=
          null,
    );
  }

  /// Leaves the windowed PiP mode. No-op on platforms where the system owns the
  /// PiP window (Android).
  Future<void> requestExitPip() async {
    if (!PipMode.canExit || !ref.mounted) return;
    await PipMode.exitIfAvailable();
  }

  /// Enters PiP, or leaves it when the platform allows that.
  Future<void> togglePip({double? aspectRatio}) async {
    if (PipMode.canExit && PipMode.isInPipMode.value) {
      await requestExitPip();
      return;
    }
    await requestEnterPip(aspectRatio: aspectRatio);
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
    state = state.copyWith(
      selectedSubtitleLanguage: isNone ? 'none' : languageCode,
      selectedSubtitleType: captionType,
    );

    // 2. Switch the track dynamically
    final player = state.player!;

    if (isNone) {
      // Disable subtitles
      await player.setSubtitleTrack(SubtitleTrack.no());
    } else {
      try {
        final subtitleUrl = resolveSceneSubtitleUrl(
          paths: scene.paths,
          languageCode: languageCode,
          captionType: captionType,
          apiKey: ref.read(serverApiKeyProvider),
        );
        if (subtitleUrl != null) {
          await player.setSubtitleTrack(SubtitleTrack.uri(subtitleUrl));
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
      viewMode: !_pipRequestInFlight && state.viewMode == PlayerViewMode.tiktok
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
    final pipFullscreenExit = _pipFullscreenExit;
    if (pipFullscreenExit != null && !pipFullscreenExit.isCompleted) {
      pipFullscreenExit.complete(true);
    }
  }

  void markFullscreenExitFailed() {
    state = state.copyWith(
      isFullScreen: true,
      viewMode: PlayerViewMode.fullscreen,
      fullscreenPhase: FullscreenPhase.fullscreen,
    );
    final pipFullscreenExit = _pipFullscreenExit;
    if (pipFullscreenExit != null && !pipFullscreenExit.isCompleted) {
      pipFullscreenExit.complete(false);
    }
  }

  /// Synchronizes the background navigation to match the currently active scene.
  /// This is called when exiting fullscreen to ensure the user lands on the
  /// correct details page.
  void syncBackgroundToActiveScene(BuildContext context) {
    final activeSceneId = state.activeScene?.id;
    if (activeSceneId == null) return;

    final router = GoRouter.of(context);
    // Pushed pages keep the reported URL at the tab root; state sees them.
    final currentPath = router.state.uri.path;
    final segments = Uri.parse(currentPath).pathSegments;
    final isActiveSceneDetails =
        (segments.length >= 3 &&
            segments[0] == 'scenes' &&
            segments[1] == 'scene' &&
            segments[2] == activeSceneId) ||
        (segments.length >= 2 &&
            segments[0] == 'scene' &&
            segments[1] == activeSceneId);

    if (!isActiveSceneDetails) {
      AppLogStore.instance.add(
        'PlayerState: syncing background to scene $activeSceneId',
        source: 'player_provider',
      );
      router.go('/scenes/scene/$activeSceneId');
    }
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

  /// Best-effort network warmup for the scene after the active video.
  /// This does not prepare a decoder or cache bytes for playback.
  void _prewarmQueue() {
    final generation = ++_queuePrewarmGeneration;
    final queue = ref.read(playbackQueueProvider);
    final sequence = queue.sequence;
    // Navigation commits the queue index after playback starts. Warm from the
    // active scene, not the still-uncommitted index of the previous scene.
    final currentIndex = sequence.indexWhere(
      (s) => s.id == state.activeScene?.id,
    );
    final prewarmer = ref.read(streamPrewarmerProvider.notifier);
    if (currentIndex == -1 || state.completionHandledByFeed) {
      prewarmer.cancelAllExcept({});
      return;
    }

    // Keep prewarming conservative: one next-scene probe preserves quick
    // sequential navigation without competing heavily with active playback.
    const windowSize = 1;
    final startIndex = currentIndex + 1;
    final endIndex = (currentIndex + 1 + windowSize).clamp(0, sequence.length);

    final nextScenes = <Scene>[];
    for (int i = startIndex; i < endIndex; i++) {
      nextScenes.add(sequence[i]);
    }

    final resolver = ref.read(streamResolverProvider);
    final mediaHeaders = ref.read(mediaPlaybackHeadersProvider);

    // Cancel any active prewarms for scenes that are no longer in our current "next N" window.
    final nextSceneIds = nextScenes.map((s) => s.id).toSet();
    prewarmer.cancelAllExcept(nextSceneIds);

    for (final scene in nextScenes) {
      unawaited(() async {
        // Resolve URL (hits cache if already resolved)
        final choice = await resolver(scene);
        if (choice != null &&
            ref.mounted &&
            generation == _queuePrewarmGeneration) {
          // Perform network-level prewarming
          await prewarmer.prewarm(scene, choice.url, headers: mediaHeaders);
        }
      }());
    }
  }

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
    _focusInterrupted = false;
    _resumeAfterFocus = null;
    _backgroundRecoverySuppressed = false;

    // Automatic caption loading logic
    String? autoLang;
    String? autoType;

    // If we haven't manually selected a subtitle for this session yet
    if (!force && state.selectedSubtitleLanguage == null) {
      final defaultLang = state.defaultSubtitleLanguage;
      if (defaultLang == 'auto') {
        // 'auto' mode: select if and only if exactly one subtitle is available
        if (scene.captions.length == 1) {
          autoLang = scene.captions.first.languageCode;
          autoType = scene.captions.first.captionType;
        }
      } else if (defaultLang != 'none') {
        // 1. Try matching default language
        final matches = scene.captions.where(
          (c) => c.languageCode.toLowerCase() == defaultLang.toLowerCase(),
        );
        if (matches.isNotEmpty) {
          autoLang = matches.first.languageCode;
          autoType = matches.first.captionType;
        }
      }
    }

    // Represent "subtitles disabled" explicitly as 'none' for consistent UI
    // selection state in subtitle menus.
    if (!force &&
        state.selectedSubtitleLanguage == null &&
        state.defaultSubtitleLanguage == 'none') {
      autoLang = 'none';
      autoType = null;
    }

    final effectiveSubtitleLanguage =
        autoLang ?? state.selectedSubtitleLanguage;
    final effectiveSubtitleType = autoType ?? state.selectedSubtitleType;

    // Reset activity tracking state for the new scene
    if (!force && state.activeScene?.id != scene.id) {
      await _activityTracker.stop(
        sceneId: state.activeScene?.id,
        resumePositionProvider: () =>
            state.player?.state.position ?? Duration.zero,
      );
      _activityTracker.resetForSceneChange();
    }

    // ...
    // Later in playScene, when creating the controller:
    final subtitleUrl = effectiveSubtitleLanguage == null
        ? null
        : resolveSceneSubtitleUrl(
            paths: scene.paths,
            languageCode: effectiveSubtitleLanguage,
            captionType: effectiveSubtitleType,
            apiKey: ref.read(serverApiKeyProvider),
          );
    if (subtitleUrl != null) {
      AppLogStore.instance.add(
        'provider playScene: subtitle url=${redactUrl(subtitleUrl)} lang=$effectiveSubtitleLanguage type=$effectiveSubtitleType',
        source: 'player_provider',
      );
    } else if (effectiveSubtitleLanguage != null) {
      AppLogStore.instance.add(
        'provider playScene: language selected but no subtitle source path is available',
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

    final stopwatch = Stopwatch()..start();
    final startupToken = ++_playSceneGeneration;
    late Player player;
    late VideoController videoController;
    var startupSessionCreated = false;
    var startupPlayToken = _localPlayToken;

    Future<void> openStartupAttempt(int attempt) async {
      if (!ref.mounted || startupToken != _playSceneGeneration) {
        throw StateError('stale playback startup');
      }

      // The new session plays right away, so keep audio focus: re-requesting
      // it from a locked screen can be refused and strand the next scene.
      if (attempt == 0 && state.player != null) {
        await _disposeControllers(keepAudioFocus: true);
      } else if (attempt > 0) {
        await _disposeControllers(
          scene: scene,
          player: player,
          controller: videoController,
          keepAudioFocus: true,
        );
      }

      final session = _sessionController.createOwnedSession();
      player = session.player;
      videoController = session.controller;
      startupSessionCreated = true;
      startupPlayToken = _localPlayToken;
      _activeSceneRef = scene;
      _firstFrameLoggedSceneId = null;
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
        prewarmAttempted: prewarmAttempted,
        prewarmSucceeded: prewarmSucceeded,
        prewarmLatencyMs: prewarmLatencyMs,
        playEndBehavior: state.playEndBehavior,
        showVideoDebugInfo: state.showVideoDebugInfo,
        useDoubleTapSeek: state.useDoubleTapSeek,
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

      await PlayerSettingsStore(ref.read(sharedPreferencesProvider))
          .applyMpvProperties(player);
      await player.open(
        createPlaybackMedia(
          effectiveStreamUrl,
          httpHeaders: httpHeaders ?? const <String, String>{},
          start: initialPosition,
          duration: sceneFileDuration(scene),
        ),
        play: false,
      );

      if (!ref.mounted ||
          startupToken != _playSceneGeneration ||
          state.player != player) {
        throw StateError('stale playback startup');
      }

      if (subtitleUrl != null && subtitleUrl.isNotEmpty) {
        await player.setSubtitleTrack(SubtitleTrack.uri(subtitleUrl));
      } else {
        await player.setSubtitleTrack(SubtitleTrack.no());
      }
    }

    try {
      await _startupRecovery.run<void>(
        start: openStartupAttempt,
        onSlowStartup: (attempt) async {
          AppLogStore.instance.add(
            'provider slow startup scene=${scene.id} attempt=${attempt + 1}; prewarming current stream',
            source: 'player_provider',
          );
          await ref
              .read(streamPrewarmerProvider.notifier)
              .prewarm(scene, effectiveStreamUrl, headers: httpHeaders);
        },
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

      stopwatch.stop();
      final initializeElapsedMs = stopwatch.elapsedMilliseconds;
      AppLogStore.instance.add(
        'provider initialize done scene=${scene.id} elapsed=${initializeElapsedMs}ms duration=${player.state.duration.inMilliseconds}ms size=${player.state.width ?? 0}x${player.state.height ?? 0}',
        source: 'player_provider',
      );

      state = state.copyWith(
        isPlaying: isTestMode && !switchActiveCast,
        startupLatencyMs: initializeElapsedMs,
      );

      if (!isTestMode) {
        _updateMediaNotification(scene, player.state.duration);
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
            AppLogStore.instance.add(
              'provider player error scene=${scene.id} error=$error',
              source: 'player_provider',
            );
          },
        );
        if (!switchActiveCast && startupPlayToken == _localPlayToken) {
          unawaited(_playLocal(player));
        }
      }

      if (switchActiveCast) {
        final media = dc.CastMedia(
          url: streamUrl,
          type: detectCastMediaType(streamUrl),
          title: scene.title,
          startPosition: initialPosition,
          httpHeaders: httpHeaders ?? const <String, String>{},
        );
        try {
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
          if (!isTestMode && startupPlayToken == _localPlayToken) {
            unawaited(_playLocal(player));
          }
        }
      }

      // Prepare for the next scene in the queue
      _prewarmQueue();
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
      _prewarmQueue();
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
    _firstFrameLoggedSceneId = null;
    _lastIsPlaying = null;
    _sessionController.adoptBorrowedSession(player, controller);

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

    _updateMediaNotification(scene, player.state.duration);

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

    if (player.state.playing) await _playLocal(player);
    _videoListener();

    if (player.state.playing) {
      _activityTracker.start(
        sceneId: scene.id,
        resumePositionProvider: () => player.state.position,
      );
    }

    // Prepare for the next scene in the queue
    _prewarmQueue();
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
    _backgroundRecoverySuppressed = false;
    _focusInterrupted = false;
    _resumeAfterFocus = null;
    unawaited(_playLocal(player));
  }

  /// Restores playback after seeks/handoffs without overriding an interruption.
  Future<void> resumePlayer(Player player) => _playLocal(player);

  Future<void> _playLocal(Player player) async {
    if (!ref.mounted ||
        state.player != player ||
        _focusInterrupted ||
        ref.read(castServiceProvider).isCasting) {
      return;
    }
    final token = ++_localPlayToken;
    if (_audioFocus.supported && _respectsAudioFocus && !_hasAudioFocus) {
      bool granted;
      try {
        granted = await _audioFocus.setActive(true);
      } on Object catch (error) {
        _logAudioFocusError(error);
        granted = false;
      }
      if (!ref.mounted || token != _localPlayToken || state.player != player) {
        return;
      }
      _hasAudioFocus = granted;
      if (!granted) {
        AppLogStore.instance.add(
          'PlayerState: audio focus request denied; playback stays paused',
          source: 'player_provider',
        );
        _focusInterrupted = true;
        _backgroundRecoveryToken++;
        unawaited(player.pause());
        state = state.copyWith(isPlaying: false);
        return;
      }
    }
    if (!player.state.playing) unawaited(player.play());
    state = state.copyWith(isPlaying: true);
    if (!isTestMode) unawaited(WakelockPlus.enable());
  }

  void _onAudioInterruption(AudioInterruptionEvent event) {
    if (!ref.mounted ||
        !_respectsAudioFocus ||
        ref.read(castServiceProvider).isCasting) {
      return;
    }
    final player = state.player;
    AppLogStore.instance.add(
      'PlayerState: audio interruption ${event.begin ? 'begin' : 'end'} type=${event.type.name} lifecycle=${_appLifecycleState.name}',
      source: 'player_provider',
    );
    if (event.begin) {
      final wasPlaying =
          player != null && (player.state.playing || state.isPlaying);
      _resumeAfterFocus =
          event.type != AudioInterruptionType.unknown &&
              (wasPlaying || _resumeAfterFocus == player)
          ? player
          : null;
      _focusInterrupted = true;
      _hasAudioFocus = false;
      _localPlayToken++;
      _backgroundRecoveryToken++;
      if (player != null) unawaited(player.pause());
      state = state.copyWith(isPlaying: false);
    } else if (_focusInterrupted &&
        player != null &&
        _resumeAfterFocus == player) {
      _resumeAfterFocus = null;
      _hasAudioFocus = true;
      final canPlayInBackground =
          _appLifecycleState == AppLifecycleState.resumed ||
          state.enableBackgroundPlayback ||
          state.isInPipMode ||
          PipMode.isInPipMode.value;
      if (canPlayInBackground && !_backgroundRecoverySuppressed) {
        _focusInterrupted = false;
        unawaited(_playLocal(player));
      }
    }
  }

  void _releaseAudioFocus() {
    _localPlayToken++;
    _resumeAfterFocus = null;
    _hasAudioFocus = false;
    unawaited(
      _audioFocus.setActive(false).catchError((Object error) {
        _logAudioFocusError(error);
        return false;
      }),
    );
  }

  void _logAudioFocusError(Object error) {
    AppLogStore.instance.add(
      'PlayerState: audio focus failed: $error',
      source: 'player_provider',
    );
  }

  void pause({bool suppressBackgroundRecovery = true}) {
    _releaseAudioFocus();
    final player = state.player;
    if (player == null) return;
    if (_appLifecycleState != AppLifecycleState.resumed &&
        state.enableBackgroundPlayback &&
        suppressBackgroundRecovery) {
      _backgroundRecoverySuppressed = true;
    }
    if (!player.state.playing) return;
    unawaited(player.pause());
    state = state.copyWith(isPlaying: false);
    if (!isTestMode) {
      unawaited(WakelockPlus.disable());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appLifecycleState = state;
    if (state == AppLifecycleState.resumed) {
      _backgroundRecoveryToken++;
      _backgroundRecoverySuppressed = false;
      return;
    }

    final isBackgroundState =
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached;
    if (!isBackgroundState) return;

    final player = this.state.player;
    if (player == null || !player.state.playing) return;

    _applyBackgroundPlaybackPolicy(player);
  }

  void _scheduleBackgroundPlaybackRecovery() {
    if (_backgroundRecoveryInFlight) return;
    _backgroundRecoveryInFlight = true;
    final token = ++_backgroundRecoveryToken;
    unawaited(_enforceBackgroundPlayback(token));
  }

  Future<void> _enforceBackgroundPlayback(int token) async {
    try {
      // Retry lifecycle glitches, never an intentional audio-focus interruption.
      for (var attempt = 0; attempt < 20; attempt++) {
        if (!ref.mounted || token != _backgroundRecoveryToken) return;
        if (_appLifecycleState == AppLifecycleState.resumed) return;

        final player = state.player;
        if (player == null) return;
        if (!state.enableBackgroundPlayback) return;
        if (_backgroundRecoverySuppressed || _focusInterrupted) return;

        if (!player.state.playing) {
          AppLogStore.instance.add(
            'PlayerState: background keepalive resume attempt=${attempt + 1}',
            source: 'player_provider',
          );
          await _playLocal(player);
        } else {
          return;
        }

        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
    } finally {
      _backgroundRecoveryInFlight = false;
    }
  }

  void _applyBackgroundPlaybackPolicy(Player player) {
    if (!ref.mounted || state.player != player || !player.state.playing) return;
    if (state.isInPipMode || PipMode.isInPipMode.value) return;

    if (state.enableBackgroundPlayback) {
      _scheduleBackgroundPlaybackRecovery();
    } else {
      pause(suppressBackgroundRecovery: true);
    }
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

    final playToken = _localPlayToken;
    await player.seek(target);
    if (!ref.mounted ||
        state.player != player ||
        playToken != _localPlayToken) {
      return;
    }

    if (beforeSeek.playing != player.state.playing) {
      if (beforeSeek.playing) {
        await _playLocal(player);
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
    _queuePrewarmGeneration++;
    if (ref.mounted) {
      ref.read(streamPrewarmerProvider.notifier).cancelAllExcept({});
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
    _notificationArtGeneration++;
    _cleanupNotificationArt();
    if (!ref.mounted) return disposal;

    state = GlobalPlayerState(
      playEndBehavior: state.playEndBehavior,
      showVideoDebugInfo: state.showVideoDebugInfo,
      useDoubleTapSeek: state.useDoubleTapSeek,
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
  }) async {
    if (keepAudioFocus) {
      _localPlayToken++;
      _resumeAfterFocus = null;
    } else {
      _releaseAudioFocus();
    }
    final effectiveSceneId =
        scene?.id ??
        _activeSceneRef?.id ??
        (ref.mounted ? state.activeScene?.id : null);
    final effectivePlayer =
        player ??
        _sessionController.player ??
        (ref.mounted ? state.player : null);

    await _activityTracker.stop(
      sceneId: effectiveSceneId,
      resumePositionProvider: () =>
          effectivePlayer?.state.position ?? Duration.zero,
    );

    await _sessionController.disposeSession(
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

    if (!isTestMode) {
      await WakelockPlus.disable();
    }
  }

  void _videoListener() {
    if (!ref.mounted) return;

    final player = state.player;
    if (player != null) {
      _updateAndroidPipAspectRatio();
      final activeSceneId = state.activeScene?.id;
      final isInitialized = player.state.width != null;
      if (activeSceneId != null &&
          _firstFrameLoggedSceneId != activeSceneId &&
          isInitialized &&
          player.state.position > Duration.zero) {
        _firstFrameLoggedSceneId = activeSceneId;
        AppLogStore.instance.add(
          'provider first-frame scene=$activeSceneId position=${player.state.position.inMilliseconds}ms buffered=${player.state.buffer.inMilliseconds}ms',
          source: 'player_provider',
        );
      }

      final isPlayingNow = player.state.playing;
      final isBufferingNow = player.state.buffering;
      final currentWidth = player.state.width;
      final currentHeight = player.state.height;
      final currentPosition = player.state.position;
      final currentDuration = player.state.duration;
      final currentSpeed = player.state.rate;
      final currentBuffered = player.state.buffer;

      if (activeSceneId != null &&
          currentDuration > Duration.zero &&
          !ref.read(castServiceProvider).isCasting) {
        ref
            .read(scenePlaybackPositionProvider(activeSceneId).notifier)
            .update(currentPosition);
      }

      final activeScene = state.activeScene;
      final currentMediaItem = mediaHandler?.mediaItem.value;
      if (activeScene != null &&
          currentMediaItem?.id == activeScene.id &&
          currentMediaItem?.duration != currentDuration) {
        mediaHandler?.updateMetadata(
          id: activeScene.id,
          title: activeScene.displayTitle,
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

      final shouldRecoverBackgroundPlayback =
          _appLifecycleState != AppLifecycleState.resumed &&
          state.enableBackgroundPlayback &&
          !_backgroundRecoverySuppressed &&
          !_focusInterrupted &&
          !player.state.playing;
      if (shouldRecoverBackgroundPlayback) {
        _scheduleBackgroundPlaybackRecovery();
      }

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
        final playToken = _localPlayToken;
        await completedPlayer?.seek(Duration.zero);
        if (completedPlayer != null &&
            state.player == completedPlayer &&
            playToken == _localPlayToken) {
          await _playLocal(completedPlayer);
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

  Future<void> playPrevious() async {
    await _stepInQueue(-1);
  }

  Future<bool> _stepInQueue(int delta) async {
    if (!ref.mounted || _queueTransition != null) return false;
    final queue = ref.read(playbackQueueProvider);
    final target = findQueuePlaybackTarget(
      queueState: queue,
      delta: delta,
      activeSceneId: state.activeScene?.id,
    );
    if (target == null) return false;

    // Capture the surface before startup can briefly mount the mini player.
    return _playQueuedScene(
      target.scene,
      queue.activeQueueId,
      source: delta > 0 ? 'autoplay-next' : 'autoplay-prev',
      replaceDetails: !_isMiniPlayerVisible,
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
    Scene? successor;
    if (activeDeleted) {
      final sequence = snapshot.sequence;
      var index = snapshot.currentIndex;
      if (index < 0 ||
          index >= sequence.length ||
          sequence[index].id != activeId) {
        index = sequence.indexWhere((scene) => scene.id == activeId);
      }
      if (index >= 0) {
        for (var i = index + 1; i < sequence.length; i++) {
          if (!sceneIds.contains(sequence[i].id)) {
            successor = sequence[i];
            break;
          }
        }
      }
    }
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
        if (ref.read(sceneListProvider.exists)) {
          ref.read(sceneListProvider.notifier).removeDeletedScenes(sceneIds);
        }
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
  }) async {
    final transition = _queueTransition = Object();
    final startingSceneId = state.activeScene?.id;
    final startingGeneration = _playSceneGeneration;
    bool ownsTransition() => ref.mounted && _queueTransition == transition;
    try {
      if (pauseDeletedScene) await _handleMediaPauseCommand();
      if (!ownsTransition()) return false;
      final choice = await ref.read(streamResolverProvider)(scene);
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
      await playScene(
        scene,
        choice.url,
        mimeType: choice.mimeType,
        streamLabel: choice.label,
        streamSource: source,
        httpHeaders: ref.read(mediaPlaybackHeadersProvider),
      );
      if (!ownsTransition() || state.activeScene?.id != scene.id) return false;

      queue.findAndSetIndex(scene.id, queueId: queueId);
      if (replaceDetails && state.viewMode != PlayerViewMode.tiktok) {
        _replaceRoute('/scenes/scene/${scene.id}');
      }
      return true;
    } finally {
      if (_queueTransition == transition) _queueTransition = null;
    }
  }
}
