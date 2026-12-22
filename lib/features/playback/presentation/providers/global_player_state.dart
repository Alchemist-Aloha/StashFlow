import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../scenes/domain/entities/scene.dart';
import '../../application/playback_lifecycle.dart';
import 'player_view_mode.dart';

enum VideoEndBehavior { stop, loop, next }

/// Represents the global state of the video player.
///
/// This state is shared across the entire application, allowing the mini-player,
/// full-screen player, and scene detail views to stay in sync.
class GlobalPlayerState implements LocalPlaybackState {
  /// The scene that is currently loaded or playing.
  final Scene? activeScene;

  /// The underlying Player.
  @override
  final Player? player;

  /// The underlying VideoController.
  final VideoController? videoController;

  /// Whether the video is currently playing.
  @override
  final bool isPlaying;

  /// Whether the player is currently in full-screen mode.
  final bool isFullScreen;

  /// Whether the player is currently in Picture-in-Picture mode.
  @override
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

  /// Time from the request, such as pressing Next, to the first moving frame.
  final int? firstFrameLatencyMs;

  /// Whether a player was opened ahead for this scene.
  final bool? prewarmAttempted;

  /// Whether this scene started from that player.
  final bool? prewarmSucceeded;

  /// How long that player took to load, ahead of time.
  final int? prewarmLatencyMs;

  /// User preference: how to behave when current playback ends.
  final VideoEndBehavior playEndBehavior;

  /// User preference: whether to show technical overlays on the video.
  final bool showVideoDebugInfo;

  /// Seconds that visible controls remain on screen during playback.
  final int controlsAutoHideSeconds;

  /// User preference: whether to keep audio playing when the app is backgrounded.
  @override
  final bool enableBackgroundPlayback;

  /// Android preference: pause local playback when another app takes focus.
  @override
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
    this.firstFrameLatencyMs,
    this.prewarmAttempted,
    this.prewarmSucceeded,
    this.prewarmLatencyMs,
    this.playEndBehavior = VideoEndBehavior.stop,
    this.showVideoDebugInfo = false,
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
    int? firstFrameLatencyMs,
    bool? prewarmAttempted,
    bool? prewarmSucceeded,
    int? prewarmLatencyMs,
    VideoEndBehavior? playEndBehavior,
    bool? showVideoDebugInfo,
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
      firstFrameLatencyMs: clearActive
          ? null
          : (firstFrameLatencyMs ?? this.firstFrameLatencyMs),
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
