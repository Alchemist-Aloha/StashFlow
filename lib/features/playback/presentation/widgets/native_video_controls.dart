import 'dart:async';
import 'dart:math' as math;
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/l10n_extensions.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/gestures.dart';
import 'package:vector_math/vector_math_64.dart' show Vector3;
import 'package:go_router/go_router.dart';
import 'package:screen_brightness/screen_brightness.dart';

import 'video_controls/video_progress_bar.dart';
import 'video_controls/video_debug_overlay.dart';
import '../providers/player_controls_layout.dart';
import '../providers/player_settings.dart';
import '../../../../core/data/preferences/shared_preferences_provider.dart';
import 'video_controls/video_playback_controls.dart';
import 'video_controls/player_gesture_feedback.dart';
import '../../../../core/presentation/providers/desktop_capabilities_provider.dart';
import '../../../../core/presentation/providers/desktop_settings_provider.dart';
import '../../../../core/presentation/providers/keybinds_provider.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/frosted_surface.dart';
import '../../../../core/tv/android_tv_provider.dart';
import '../../../../core/tv/tv_focus_widgets.dart';
import '../../../../core/tv/tv_key_handler.dart';
import '../../../../core/tv/tv_quick_menu.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../scenes/domain/entities/scene.dart';
import '../../../scenes/domain/entities/scene_title_utils.dart';
import '../providers/video_player_provider.dart';
import '../providers/playback_queue_provider.dart';
import '../../../../core/utils/pip_mode.dart';
import '../../../../core/utils/system_media_volume.dart';
import 'playlist_floating_panel.dart';
import 'scrubbing_preview.dart';
import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/data/services/cast_service.dart';

import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/utils/format_duration.dart';

part 'native_tv_controls.dart';
part 'native_seek_gestures.dart';
part 'native_control_overlays.dart';

class NativeVideoControls extends ConsumerStatefulWidget {
  const NativeVideoControls({
    required this.controller,
    this.onFullScreenToggle,
    this.onInlineBack,
    this.onRandomScene,
    this.onTheaterToggle,
    required this.scene,
    this.onScaleStart,
    this.onScaleUpdate,
    this.onScaleEnd,
    this.onTransformationDelta,
    this.onInlineVerticalDrag,
    this.showControls = true,
    this.isFullscreenSurface = false,
    super.key,
  });

  final VideoController controller;
  final VoidCallback? onFullScreenToggle;
  final VoidCallback? onInlineBack;
  final VoidCallback? onRandomScene;
  final VoidCallback? onTheaterToggle;
  final Scene scene;
  final GestureScaleStartCallback? onScaleStart;
  final GestureScaleUpdateCallback? onScaleUpdate;
  final GestureScaleEndCallback? onScaleEnd;
  final void Function(Matrix4 delta, Offset focalPoint)? onTransformationDelta;

  /// Receives one-finger vertical drag deltas while inline; brightness and
  /// volume drags apply only in fullscreen.
  final ValueChanged<double>? onInlineVerticalDrag;
  final bool showControls;

  /// Only the fullscreen surface owns TV playback focus and Back handlers.
  final bool isFullscreenSurface;

  @override
  ConsumerState<NativeVideoControls> createState() =>
      _NativeVideoControlsState();
}

enum _DragMode { none, determining, horizontal, vertical }

class _NativeVideoControlsState extends ConsumerState<NativeVideoControls> {
  void _updateControls(VoidCallback change) => setState(change);
  static const _gestureSeekSeconds = 10;

  /// Height of the top strip on Android/iOS where touches are ignored.
  /// Not UI-scaled: it tracks the system status bar gesture, not app content.
  static const _topTouchDeadZone = 32.0;

  /// Minimum distance from the screen's side edges where Android/iOS touches
  /// cannot start a seek drag, which would compete with the system Back swipe.
  static const _sideSeekDeadZone = 32.0;

  /// How long after a tap seek further taps keep seeking without a double tap.
  static const _tapSeekStreakWindow = Duration(milliseconds: 700);
  static const _dragSeekSensitivity = 0.30;
  static const _dragSeekCurveExponent = 1.6;

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  bool _isScrubbing = false;
  double _scrubMs = 0;
  bool _controlsVisible = false;
  bool _wasPlaying = false;
  bool _wasPlayingBeforeScrub = false;
  bool _showVolumeSlider = false;
  bool _showSpeedSlider = false;
  Timer? _hideControlsTimer;
  Duration? _dragSeekStartPosition;
  Duration? _dragSeekTarget;
  double _dragSeekAccumulatedDx = 0;
  int _dragSeekMultiplier = 1;
  bool _dragSeekShouldResumePlayback = false;
  int? _seekFeedbackSeconds;
  Timer? _seekFeedbackTimer;
  ProviderSubscription<DesktopSettings>? _desktopSettingsSubscription;

  // Advanced gestures state
  double _originalSpeed = 1.0;
  double _currentSpeed = 1.0;
  IconData? _feedbackIcon;
  String _feedbackLabel = '';
  bool _feedbackVisible = false;
  Timer? _feedbackTimer;

  _DragMode _currentDragMode = _DragMode.none;

  // Taps are resolved from raw pointers instead of tap recognizers, so they
  // never compete with drag seeking or long-press in the gesture arena.
  PointerDeviceKind _pointerKind = PointerDeviceKind.touch;
  bool _startedAtSideEdge = false;
  int _activePointers = 0;
  Offset? _tapDownPosition;
  Duration _tapDownTime = Duration.zero;
  Offset? _lastTapPosition;
  Timer? _singleTapTimer;
  Timer? _tapSeekStreakTimer;
  Duration _tapSeekBase = Duration.zero;
  int _tapSeekTotalSeconds = 0;
  bool _tapSeekResume = false;
  double _dragStartValue = 0.0;
  bool _dragIsLeft = false;

  Map<ShortcutActivator, VoidCallback>? _cachedBindings;
  Keybinds? _lastKeybinds;
  late Stream<int> _positionSecondsStream;
  late Stream<Duration> _throttledPositionStream;
  final TvKeyPressTracker _tvKeyTracker = TvKeyPressTracker();
  final FocusNode _tvPlayerFocusNode = FocusNode(debugLabel: 'tv_video_player');

  /// Root node off Android TV; distinguishes focus on a control from focus on
  /// the player surface itself.
  final FocusNode _playerFocusNode = FocusNode(debugLabel: 'video_player');
  final FocusNode _tvPlayPauseFocusNode = FocusNode(
    debugLabel: 'tv_video_play_pause',
  );
  final FocusNode _tvProgressFocusNode = FocusNode(
    debugLabel: 'tv_video_progress',
  );
  bool _tvProgressFocused = false;

  /// HUD control that held focus when the HUD auto-hid; revealing the HUD
  /// returns there (e.g. the progress bar after seeking) instead of Play.
  FocusNode? _tvHudFocusToRestore;
  bool _tvFastForwardActive = false;
  Duration? _tvPendingSeekTarget;
  int _tvAccumulatedSeekSeconds = 0;
  Timer? _tvPendingSeekResetTimer;
  VoidCallback? _unregisterTvLongBack;
  VoidCallback? _unregisterTvBackInterceptor;

  static Stream<Duration> _createThrottledPositionStream(
    Stream<Duration> source,
  ) {
    Duration? lastEmitted;
    return source.where((pos) {
      if (lastEmitted == null ||
          (pos - lastEmitted!).abs() >= const Duration(milliseconds: 200)) {
        lastEmitted = pos;
        return true;
      }
      return false;
    });
  }

  void _initPlayerStreams() {
    final stream = widget.controller.player.stream;
    _subscriptions.add(stream.playing.listen((_) => _onVideoTick()));
    // A failed start, such as a browser blocking autoplay, never plays, so
    // show the controls to offer Play.
    _subscriptions.add(
      stream.error.listen((_) {
        if (!mounted || widget.controller.player.state.playing) return;
        _cancelAutoHide();
        setState(() => _controlsVisible = true);
      }),
    );
    // Hidden controls skip position ticks; the next tick refreshes them on show.
    final visiblePosition = stream.position.where(
      (_) => _controlsVisible || _isScrubbing,
    );
    _positionSecondsStream = visiblePosition.map((d) => d.inSeconds).distinct();
    _throttledPositionStream = _createThrottledPositionStream(visiblePosition);
  }

  @override
  void initState() {
    super.initState();
    AppLogStore.instance.add(
      'NativeVideoControls init scene=${widget.scene.id}',
      source: 'NativeVideoControls',
    );
    _initPlayerStreams();
    // The scene details inline player opens with its UI hidden; fullscreen
    // controls start visible.
    _controlsVisible = ref.read(playerStateProvider).isFullScreen;

    _wasPlaying = widget.controller.player.state.playing;
    if (_wasPlaying) {
      _scheduleAutoHide();
    }

    if (ref.read(desktopCapabilitiesProvider)) {
      _desktopSettingsSubscription = ref.listenManual<DesktopSettings>(
        desktopSettingsProvider,
        (previous, next) {
          if (previous?.volume != next.volume ||
              previous?.isMuted != next.isMuted) {
            _showVolumeOverlay();
          }
        },
      );
    }

    if (widget.isFullscreenSurface && ref.read(androidTvModeProvider)) {
      _unregisterTvLongBack = AndroidTvPlatform.registerLongBackHandler(
        _handleTvLongBack,
      );
      _unregisterTvBackInterceptor = AndroidTvPlatform.registerBackInterceptor(
        _handleTvShortBack,
      );
      if (ref.read(playerStateProvider).isFullScreen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_controlsVisible) {
            _focusTvHudPrimaryControl();
          } else if (_tvPlayerFocusNode.canRequestFocus) {
            _tvPlayerFocusNode.requestFocus();
          }
        });
      }
    }
  }

  @override
  void didUpdateWidget(covariant NativeVideoControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      AppLogStore.instance.add(
        'NativeVideoControls didUpdateWidget controllerChange scene=${widget.scene.id}',
        source: 'NativeVideoControls',
      );
      for (final sub in _subscriptions) {
        unawaited(sub.cancel());
      }
      _subscriptions.clear();
      _initPlayerStreams();
    }
  }

  @override
  void dispose() {
    AppLogStore.instance.add(
      'NativeVideoControls dispose scene=${widget.scene.id}',
      source: 'NativeVideoControls',
    );
    _cancelAutoHide();
    _seekFeedbackTimer?.cancel();
    _singleTapTimer?.cancel();
    _tapSeekStreakTimer?.cancel();
    _feedbackTimer?.cancel();
    _tvPendingSeekResetTimer?.cancel();
    _desktopSettingsSubscription?.close();
    _unregisterTvLongBack?.call();
    _unregisterTvBackInterceptor?.call();
    _tvKeyTracker.dispose();
    _tvPlayerFocusNode.dispose();
    _playerFocusNode.dispose();
    _tvPlayPauseFocusNode.dispose();
    _tvProgressFocusNode.dispose();
    for (final sub in _subscriptions) {
      unawaited(sub.cancel());
    }
    super.dispose();
  }

  void _onVideoTick() {
    if (!mounted) return;

    final isActive =
        ref.read(playerStateProvider).activeScene?.id == widget.scene.id;
    if (!isActive) return;

    final isPlaying = widget.controller.player.state.playing;
    final playingChanged = isPlaying != _wasPlaying;

    if (playingChanged) {
      _wasPlaying = isPlaying;
      if (isPlaying) {
        _scheduleAutoHide();
      } else {
        _cancelAutoHide();
        setState(() => _controlsVisible = true);
      }
    }

    // Note: Redundant setState for position updates removed.
    // Progress bar and time labels use StreamBuilders for efficient local updates.
  }

  void _cancelAutoHide() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = null;
  }

  void _scheduleAutoHide() {
    _cancelAutoHide();
    final isPlaying = widget.controller.player.state.playing;
    if (!isPlaying || _isScrubbing) return;

    final configuredSeconds = ref
        .read(playerStateProvider)
        .controlsAutoHideSeconds;
    final delay = Duration(
      seconds: ref.read(androidTvModeProvider)
          ? math.max(5, configuredSeconds)
          : configuredSeconds,
    );
    _hideControlsTimer = Timer(delay, () {
      if (!mounted) return;
      final stillPlaying = widget.controller.player.state.playing;
      if (!stillPlaying || _isScrubbing || !_controlsVisible) return;
      final focused = FocusManager.instance.primaryFocus;
      if (!ref.read(androidTvModeProvider) &&
          FocusManager.instance.highlightMode ==
              FocusHighlightMode.traditional &&
          focused != null &&
          focused.ancestors.contains(_playerFocusNode)) {
        // Hiding would drop keyboard focus from the control in use.
        _scheduleAutoHide();
        return;
      }
      if (focused != null && focused.ancestors.contains(_tvPlayerFocusNode)) {
        _tvHudFocusToRestore = focused;
      }
      setState(() => _controlsVisible = false);
      if (widget.isFullscreenSurface &&
          ref.read(androidTvModeProvider) &&
          ref.read(playerStateProvider).isFullScreen) {
        // After the frame that excludes the hidden controls; requested earlier,
        // that exclusion drops focus to the overlay scope and keys go dead.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _tvPlayerFocusNode.canRequestFocus) {
            _tvPlayerFocusNode.requestFocus();
          }
        });
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _controlsVisible = !_controlsVisible;
    });
    if (_controlsVisible) {
      _scheduleAutoHide();
    } else {
      _cancelAutoHide();
    }
  }

  void _openPlaylist() {
    PlaylistFloatingPanel.show(context);
    _showControlsTemporarily();
  }

  /// Any key reveals hidden controls so keyboard users can reach them; the
  /// event still continues to shortcuts and focus traversal.
  KeyEventResult _revealControlsOnKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent && !_controlsVisible) _showControlsTemporarily();
    return KeyEventResult.ignored;
  }

  void _showControlsTemporarily() {
    if (!mounted) return;
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    _scheduleAutoHide();
  }

  void _seekRelativeSeconds(int seconds) {
    if (widget.controller.player.state.width == null) return;
    final castState = ref.read(castServiceProvider);
    final current = castState.isCasting
        ? castState.remotePosition
        : widget.controller.player.state.position;
    final duration = widget.controller.player.state.duration;
    final wasPlaying = castState.isCasting
        ? castState.remoteIsPlaying
        : widget.controller.player.state.playing;
    var target = current + Duration(seconds: seconds);
    if (target < Duration.zero) target = Duration.zero;
    if (target > duration) target = duration;
    unawaited(_seekToKeepingPlayback(target, keepPlayingAfterSeek: wasPlaying));
    _showSeekFeedback(seconds, transient: true);
  }

  Future<void> _seekToKeepingPlayback(
    Duration target, {
    required bool keepPlayingAfterSeek,
  }) async {
    final castState = ref.read(castServiceProvider);
    if (castState.isCasting) {
      await ref.read(castServiceProvider.notifier).seek(target);
      if (keepPlayingAfterSeek &&
          !ref.read(castServiceProvider).remoteIsPlaying) {
        await ref.read(castServiceProvider.notifier).play();
      }
      return;
    }

    final notifier = ref.read(playerStateProvider.notifier);
    if (ref.read(playerStateProvider).player == widget.controller.player) {
      await notifier.seek(target);
      return;
    }
    await widget.controller.player.seek(target);
    if (!mounted || !keepPlayingAfterSeek) return;
    if (!widget.controller.player.state.playing) {
      await _play();
    }
  }

  Future<void> _stopCast() async {
    final castState = ref.read(castServiceProvider);
    if (!castState.isCasting) return;

    final messenger = ScaffoldMessenger.of(context);

    final remotePosition = castState.remotePosition;
    final localResumePosition = castState.localResumePosition;
    final resumePosition = remotePosition > Duration.zero
        ? remotePosition
        : (localResumePosition ?? widget.controller.player.state.position);
    final shouldResume = castState.localWasPlaying;

    await ref.read(castServiceProvider.notifier).stopCasting();

    if (mounted) {
      final message = context.l10n.cast_stopped_resuming_locally;
      await widget.controller.player.seek(resumePosition);
      if (shouldResume) {
        await _play();
      }

      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _showSeekFeedback(int seconds, {bool transient = false}) {
    if (!mounted) return;
    _seekFeedbackTimer?.cancel();

    if (_seekFeedbackSeconds != seconds) {
      setState(() => _seekFeedbackSeconds = seconds);
    } else if (_seekFeedbackSeconds == null) {
      setState(() => _seekFeedbackSeconds = seconds);
    }

    if (transient) {
      _seekFeedbackTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() => _seekFeedbackSeconds = null);
      });
    }
  }

  Future<void> _play() async {
    final castState = ref.read(castServiceProvider);
    if (castState.isCasting) {
      await ref.read(castServiceProvider.notifier).play();
      return;
    }
    if (ref.read(playerStateProvider).player == widget.controller.player) {
      ref.read(playerStateProvider.notifier).play();
    } else {
      await widget.controller.player.play();
    }
  }

  Future<void> _pause() async {
    final castState = ref.read(castServiceProvider);
    if (castState.isCasting) {
      await ref.read(castServiceProvider.notifier).pause();
      return;
    }
    if (ref.read(playerStateProvider).player == widget.controller.player) {
      ref.read(playerStateProvider.notifier).pause();
    } else {
      await widget.controller.player.pause();
    }
  }

  void _togglePlay() {
    final castState = ref.read(castServiceProvider);
    final isPlaying = castState.isCasting
        ? castState.remoteIsPlaying
        : widget.controller.player.state.playing;
    if (isPlaying) {
      unawaited(_pause());
    } else {
      unawaited(_play());
    }
    _showControlsTemporarily();
  }

  void _showFeedback(IconData icon, String label) {
    if (!mounted) return;
    _feedbackTimer?.cancel();
    setState(() {
      _feedbackIcon = icon;
      _feedbackLabel = label;
      _feedbackVisible = true;
    });
    _feedbackTimer = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() => _feedbackVisible = false);
      }
    });
  }

  Map<ShortcutActivator, VoidCallback> _getBindings(Keybinds keybinds) {
    if (_cachedBindings != null && _lastKeybinds == keybinds) {
      return _cachedBindings!;
    }

    _lastKeybinds = keybinds;
    _cachedBindings = {};

    for (var entry in keybinds.binds.entries) {
      final action = entry.key;
      final bind = entry.value;

      VoidCallback? callback;
      switch (action) {
        case KeybindAction.playPause:
          callback = _togglePlay;
          break;
        case KeybindAction.seekForward:
          callback = () => _seekRelativeSeconds(5);
          break;
        case KeybindAction.seekBackward:
          callback = () => _seekRelativeSeconds(-5);
          break;
        case KeybindAction.seekForwardLarge:
          callback = () => _seekRelativeSeconds(10);
          break;
        case KeybindAction.seekBackwardLarge:
          callback = () => _seekRelativeSeconds(-10);
          break;
        case KeybindAction.volumeUp:
          callback = () {
            final currentVol = ref.read(desktopSettingsProvider).volume;
            unawaited(
              ref
                  .read(playerStateProvider.notifier)
                  .setVolume(currentVol + 0.05),
            );
          };
          break;
        case KeybindAction.volumeDown:
          callback = () {
            final currentVol = ref.read(desktopSettingsProvider).volume;
            unawaited(
              ref
                  .read(playerStateProvider.notifier)
                  .setVolume(currentVol - 0.05),
            );
          };
          break;
        case KeybindAction.toggleMute:
          callback = () => ref.read(playerStateProvider.notifier).toggleMute();
          break;
        case KeybindAction.toggleFullscreen:
          callback = () => widget.onFullScreenToggle?.call();
          break;
        case KeybindAction.togglePip:
          callback = () {
            if (!PipMode.isSupported) return;
            final w = widget.controller.player.state.width;
            final h = widget.controller.player.state.height;
            final r = (w != null && h != null && h > 0) ? w / h : 16 / 9;
            unawaited(
              ref.read(playerStateProvider.notifier).togglePip(aspectRatio: r),
            );
          };
          break;
        case KeybindAction.nextScene:
          callback = () => ref.read(playerStateProvider.notifier).playNext();
          break;
        case KeybindAction.previousScene:
          callback = () =>
              ref.read(playerStateProvider.notifier).playPrevious();
          break;
        case KeybindAction.speedUp:
          callback = () {
            final currentSpeed = widget.controller.player.state.rate;
            unawaited(widget.controller.player.setRate(currentSpeed + 0.25));
          };
          break;
        case KeybindAction.speedDown:
          callback = () {
            final currentSpeed = widget.controller.player.state.rate;
            unawaited(widget.controller.player.setRate(currentSpeed - 0.25));
          };
          break;
        case KeybindAction.resetSpeed:
          callback = () => widget.controller.player.setRate(1.0);
          break;
        case KeybindAction.closePlayer:
          callback = () => ref.read(playerStateProvider.notifier).stop();
          break;
        case KeybindAction.back:
          callback = () {
            ref.read(playerStateProvider.notifier).stop();
            if (context.canPop()) {
              context.pop();
            }
          };
          break;
        default:
          break;
      }

      if (callback != null) {
        _cachedBindings![bind.toActivator()] = callback;
      }
    }

    return _cachedBindings!;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(
      playerStateProvider.select((state) => state.controlsAutoHideSeconds),
      (previous, next) {
        if (_controlsVisible) _scheduleAutoHide();
      },
    );
    if (!widget.showControls) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final playerState = ref.watch(playerStateProvider);
    if (playerState.isInPipMode ||
        ref.read(playerStateProvider.notifier).isPreparingPip) {
      return const SizedBox.shrink();
    }
    final castState = ref.watch(castServiceProvider);

    final value = widget.controller.player.state;
    final duration = value.duration;
    final durationMs = math.max(1, duration.inMilliseconds);
    final effectivePosition = castState.isCasting
        ? castState.remotePosition
        : value.position;
    final effectivePlaying = castState.isCasting
        ? castState.remoteIsPlaying
        : value.playing;
    final playbackSpeed = value.rate;
    final isFullScreen = playerState.isFullScreen;
    final compact = !isFullScreen;
    final queue = ref.watch(playbackQueueProvider).activeQueue;
    final nextScene = queue.adjacent(playerState.activeScene?.id, 1);
    final previousScene = queue.adjacent(playerState.activeScene?.id, -1);
    final isDesktop = ref.watch(desktopCapabilitiesProvider);
    final isAndroidTv = ref.watch(androidTvModeProvider);
    final ownsTvInput = isAndroidTv && widget.isFullscreenSurface;
    final showTransportControls = isAndroidTv
        ? _controlsVisible && !_isScrubbing
        : _controlsVisible &&
              !_isScrubbing &&
              _dragSeekTarget == null &&
              _seekFeedbackSeconds == null &&
              !_feedbackVisible;
    final useBottomTransport = isDesktop || isAndroidTv;
    final transportControls = IgnorePointer(
      ignoring: !showTransportControls,
      child: ExcludeFocus(
        excluding: !showTransportControls,
        child: AnimatedOpacity(
          opacity: showTransportControls ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: VideoTransportControls(
            playPauseFocusNode: isAndroidTv ? _tvPlayPauseFocusNode : null,
            isPlaying: effectivePlaying,
            isFullScreen: isFullScreen,
            previousScene: previousScene,
            nextScene: nextScene,
            onPlayPause: () {
              if (effectivePlaying) {
                unawaited(_pause());
              } else {
                unawaited(_play());
              }
            },
            onSkipPrevious: () {
              unawaited(ref.read(playerStateProvider.notifier).playPrevious());
            },
            onSkipNext: () {
              unawaited(ref.read(playerStateProvider.notifier).playNext());
            },
            onInteract: _showControlsTemporarily,
          ),
        ),
      ),
    );
    Widget utilityControls(PlayerControlPlacement placement) =>
        VideoPlaybackControls(
          transportControls:
              useBottomTransport && placement == PlayerControlPlacement.bottom
              ? transportControls
              : null,
          placement: placement,
          onPlaylist: _openPlaylist,
          onRandomScene: widget.onRandomScene == null
              ? null
              : () {
                  widget.onRandomScene?.call();
                  _showControlsTemporarily();
                },
          controller: widget.controller,
          scene: widget.scene,
          playbackSpeed: playbackSpeed,
          isFullScreen: isFullScreen,
          onStopCast: _stopCast,
          onSubtitleSelected: (val) async {
            if (val == null || val == 'none') {
              await ref.read(playerStateProvider.notifier).setSubtitle('none');
            } else {
              final parts = val.split(':');
              final lang = parts[0];
              final type = parts.length > 1 ? parts[1] : '';
              await ref
                  .read(playerStateProvider.notifier)
                  .setSubtitle(lang, captionType: type.isEmpty ? null : type);
            }
          },
          onSpeedSelected: (speed) async {
            await widget.controller.player.setRate(speed);
          },
          onFullScreenToggle: widget.onFullScreenToggle,
          onTheaterToggle: widget.onTheaterToggle,
          onInteract: _showControlsTemporarily,
          desktopVolumeControl: ref.watch(desktopCapabilitiesProvider)
              ? _buildDesktopVolumeControl(context, colorScheme)
              : null,
          onSpeedTap: () {
            setState(() => _showSpeedSlider = !_showSpeedSlider);
            _showControlsTemporarily();
          },
          isSpeedSliderVisible: _showSpeedSlider,
        );
    final keybinds = ref.watch(keybindsProvider);

    final bindings = _getBindings(keybinds);

    return PopScope(
      canPop: !_isScrubbing,
      child: CallbackShortcuts(
        bindings: isAndroidTv ? const {} : bindings,
        child: Focus(
          focusNode: isAndroidTv ? _tvPlayerFocusNode : _playerFocusNode,
          autofocus: !isAndroidTv || !_controlsVisible,
          canRequestFocus: !isAndroidTv || !_controlsVisible,
          skipTraversal: isAndroidTv && _controlsVisible,
          onKeyEvent: ownsTvInput
              ? _handleTvKeyEvent
              : isAndroidTv
              ? null
              : _revealControlsOnKey,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Top-right buttons scroll within 60% of the player so a full
              // custom layout at large UI scale never pushes past the title
              // and Back, matching the scrollable bottom row.
              final topRightControls = ConstrainedBox(
                key: const Key('video_top_right_controls'),
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.6,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: utilityControls(PlayerControlPlacement.topRight),
                ),
              );
              return BackdropGroup(
                child: Stack(
                  children: [
                    // Layer 0: Background Gesture Area (Handles toggle and seek)
                    Positioned.fill(
                      child: MouseRegion(
                        onHover: (_) => _showControlsTemporarily(),
                        onEnter: (_) => _showControlsTemporarily(),
                        child: Listener(
                          onPointerSignal: (pointerSignal) {
                            if (pointerSignal is PointerScrollEvent) {
                              final isCtrlPressed =
                                  HardwareKeyboard.instance.isControlPressed;
                              final isAltPressed =
                                  HardwareKeyboard.instance.isAltPressed;

                              // The theater page scrolls instead.
                              if (!isCtrlPressed &&
                                  !isAltPressed &&
                                  !isFullScreen &&
                                  pointerSignal.scrollDelta.dy != 0 &&
                                  widget.onTheaterToggle != null &&
                                  ref.read(theaterModeProvider)) {
                                return;
                              }

                              if (isCtrlPressed) {
                                // Zoom logic: Scroll up (dy < 0) zooms in
                                final double scaleDelta =
                                    pointerSignal.scrollDelta.dy < 0
                                    ? 1.1
                                    : 0.9;
                                final matrix = Matrix4.identity()
                                  ..translateByVector3(
                                    Vector3(
                                      pointerSignal.localPosition.dx,
                                      pointerSignal.localPosition.dy,
                                      0,
                                    ),
                                  )
                                  ..scaleByVector3(
                                    Vector3(scaleDelta, scaleDelta, 1.0),
                                  )
                                  ..translateByVector3(
                                    Vector3(
                                      -pointerSignal.localPosition.dx,
                                      -pointerSignal.localPosition.dy,
                                      0,
                                    ),
                                  );
                                widget.onTransformationDelta?.call(
                                  matrix,
                                  pointerSignal.localPosition,
                                );
                                return;
                              }

                              if (isAltPressed) {
                                // Rotate logic: Scroll dy determines direction
                                final double rotationDelta =
                                    pointerSignal.scrollDelta.dy < 0
                                    ? 0.1
                                    : -0.1;
                                final matrix = Matrix4.identity()
                                  ..translateByVector3(
                                    Vector3(
                                      pointerSignal.localPosition.dx,
                                      pointerSignal.localPosition.dy,
                                      0,
                                    ),
                                  )
                                  ..rotateZ(rotationDelta)
                                  ..translateByVector3(
                                    Vector3(
                                      -pointerSignal.localPosition.dx,
                                      -pointerSignal.localPosition.dy,
                                      0,
                                    ),
                                  );
                                widget.onTransformationDelta?.call(
                                  matrix,
                                  pointerSignal.localPosition,
                                );
                                return;
                              }

                              if (pointerSignal.scrollDelta.dy != 0) {
                                // Vertical scroll -> Volume
                                final currentVol = ref
                                    .read(desktopSettingsProvider)
                                    .volume;
                                if (pointerSignal.scrollDelta.dy < 0) {
                                  unawaited(
                                    ref
                                        .read(playerStateProvider.notifier)
                                        .setVolume(currentVol + 0.05),
                                  );
                                } else {
                                  unawaited(
                                    ref
                                        .read(playerStateProvider.notifier)
                                        .setVolume(currentVol - 0.05),
                                  );
                                }
                              } else if (pointerSignal.scrollDelta.dx != 0) {
                                // Horizontal scroll -> Seek
                                if (pointerSignal.scrollDelta.dx > 0) {
                                  _seekRelativeSeconds(5);
                                } else {
                                  _seekRelativeSeconds(-5);
                                }
                              }
                            }
                          },
                          onPointerDown: _onSurfacePointerDown,
                          onPointerMove: _onSurfacePointerMove,
                          onPointerUp: (event) =>
                              _onSurfacePointerUp(event, constraints.maxWidth),
                          onPointerCancel: _onSurfacePointerCancel,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onLongPressStart: (_) {
                              _originalSpeed =
                                  widget.controller.player.state.rate;
                              _currentSpeed = 2.0;
                              unawaited(
                                widget.controller.player.setRate(_currentSpeed),
                              );
                              _showFeedback(Icons.fast_forward, '2.0x');
                            },
                            onLongPressMoveUpdate: (details) {
                              final dy = details.localOffsetFromOrigin.dy;
                              if (dy < 0) {
                                // Increase speed from 2.0x up to 10.0x
                                final extraSpeed = (-dy / 20).clamp(0, 8);
                                final newSpeed = 2.0 + extraSpeed;
                                if (newSpeed != _currentSpeed) {
                                  setState(() => _currentSpeed = newSpeed);
                                  unawaited(
                                    widget.controller.player.setRate(
                                      _currentSpeed,
                                    ),
                                  );
                                  _showFeedback(
                                    Icons.fast_forward,
                                    '${_currentSpeed.toStringAsFixed(1)}x',
                                  );
                                }
                              }
                            },
                            onLongPressEnd: (_) {
                              unawaited(
                                widget.controller.player.setRate(
                                  _originalSpeed,
                                ),
                              );
                              setState(() {
                                _feedbackVisible = false;
                              });
                            },
                            onScaleStart: (details) {
                              if (details.pointerCount == 1) {
                                _currentDragMode = _DragMode.determining;
                                _dragStartValue = 0.0;
                                _dragIsLeft = false;
                              } else if (details.pointerCount >= 2) {
                                widget.onScaleStart?.call(details);
                              }
                            },
                            onScaleUpdate: (details) {
                              if (details.pointerCount == 1) {
                                if (_currentDragMode == _DragMode.determining) {
                                  // Mouse drags only seek; touch picks an axis.
                                  if (_pointerKind == PointerDeviceKind.mouse) {
                                    _currentDragMode = _DragMode.horizontal;
                                    _beginDragSeek();
                                  } else if (details.focalPointDelta.dy.abs() >
                                      details.focalPointDelta.dx.abs() * 1.5) {
                                    _currentDragMode = _DragMode.vertical;
                                    _dragIsLeft =
                                        details.focalPoint.dx <
                                        constraints.maxWidth / 2;
                                    if (!isFullScreen) {
                                      // Inline drags move the host instead.
                                    } else if (_dragIsLeft) {
                                      unawaited(
                                        ScreenBrightness().application.then((
                                          val,
                                        ) {
                                          if (mounted &&
                                              _currentDragMode ==
                                                  _DragMode.vertical) {
                                            _dragStartValue = val;
                                          }
                                        }),
                                      );
                                    } else if (kIsWeb || !Platform.isAndroid) {
                                      _dragStartValue = ref
                                          .read(desktopSettingsProvider)
                                          .volume;
                                    }
                                  } else if (details.focalPointDelta.dx.abs() >
                                      details.focalPointDelta.dy.abs() * 1.5) {
                                    if (_startedAtSideEdge) {
                                      _currentDragMode = _DragMode.none;
                                    } else {
                                      _currentDragMode = _DragMode.horizontal;
                                      _beginDragSeek();
                                    }
                                  }
                                }

                                if (_currentDragMode == _DragMode.vertical &&
                                    !isFullScreen) {
                                  widget.onInlineVerticalDrag?.call(
                                    details.focalPointDelta.dy,
                                  );
                                } else if (_currentDragMode ==
                                    _DragMode.vertical) {
                                  final delta =
                                      -details.focalPointDelta.dy /
                                      constraints.maxHeight;
                                  _dragStartValue = (_dragStartValue + delta)
                                      .clamp(0.0, 1.0);

                                  if (_dragIsLeft) {
                                    // Brightness
                                    unawaited(
                                      ScreenBrightness()
                                          .setApplicationScreenBrightness(
                                            _dragStartValue,
                                          ),
                                    );
                                    _showFeedback(
                                      Icons.brightness_6,
                                      '${(_dragStartValue * 100).round()}%',
                                    );
                                  } else if (!kIsWeb && Platform.isAndroid) {
                                    unawaited(
                                      SystemMediaVolume.adjustMediaVolume(delta)
                                          .then((volume) {
                                            if (!mounted || volume == null) {
                                              return;
                                            }
                                            _showFeedback(
                                              Icons.volume_up,
                                              '${(volume * 100).round()}%',
                                            );
                                          }),
                                    );
                                  } else {
                                    // Volume
                                    unawaited(
                                      ref
                                          .read(playerStateProvider.notifier)
                                          .setVolume(_dragStartValue),
                                    );
                                    _showFeedback(
                                      Icons.volume_up,
                                      '${(_dragStartValue * 100).round()}%',
                                    );
                                  }
                                } else if (_currentDragMode ==
                                    _DragMode.horizontal) {
                                  _updateDragSeek(
                                    details,
                                    constraints.maxWidth,
                                  );
                                }
                              } else if (details.pointerCount >= 2) {
                                widget.onScaleUpdate?.call(details);
                              }
                            },
                            onScaleEnd: (details) {
                              if (_currentDragMode == _DragMode.horizontal &&
                                  _dragSeekStartPosition != null) {
                                _endDragSeek();
                              }
                              _currentDragMode = _DragMode.none;
                              widget.onScaleEnd?.call(details);
                            },
                            child: const ColoredBox(color: Colors.transparent),
                          ),
                        ),
                      ),
                    ),
                    // Swallows touches that start at the top edge so pulling
                    // down the system status bar never seeks, toggles controls,
                    // or changes brightness. Controls above still get taps.
                    if (!kIsWeb &&
                        (defaultTargetPlatform == TargetPlatform.android ||
                            defaultTargetPlatform == TargetPlatform.iOS))
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: _topTouchDeadZone,
                        child: const Listener(
                          key: Key('video_top_touch_dead_zone'),
                          behavior: HitTestBehavior.opaque,
                        ),
                      ),

                    Positioned.fill(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_dragSeekTarget != null &&
                              (widget.scene.paths.vtt?.isNotEmpty ?? false))
                            Transform.translate(
                              offset: Offset(
                                0,
                                -(45 * context.dimensions.fontSizeFactor +
                                    context.dimensions.buttonHeight / 2 +
                                    context.dimensions.spacingMedium),
                              ),
                              child: ScrubbingPreview(
                                vttUrl: widget.scene.paths.vtt!,
                                timeInSeconds:
                                    _dragSeekTarget!.inMilliseconds / 1000,
                                headers: ref.read(mediaHeadersProvider),
                                width: 160 * context.dimensions.fontSizeFactor,
                                height: 90 * context.dimensions.fontSizeFactor,
                              ),
                            ),
                          _buildSeekFeedbackOverlay(colorScheme),
                        ],
                      ),
                    ),

                    Positioned.fill(
                      child: PlayerGestureFeedback(
                        icon: _feedbackIcon ?? Icons.info,
                        label: _feedbackLabel,
                        visible: _feedbackVisible,
                      ),
                    ),

                    // Layer: Scrubbing Preview (Floating above the slider)
                    if (_isScrubbing &&
                        (widget.scene.paths.vtt?.isNotEmpty ?? false))
                      Positioned(
                        bottom: 84, // Positioned above the slider
                        left: 0,
                        right: 0,
                        height: 100, // Enough height for 160x90 preview
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final double ratio = _scrubMs / durationMs;
                            const double previewWidth = 160;

                            // Track is inset slightly from edges
                            final double trackWidth = constraints.maxWidth - 32;
                            final double thumbX = 16 + (ratio * trackWidth);

                            double leftOffset = thumbX - (previewWidth / 2);

                            // Edge protection
                            if (leftOffset < 8) {
                              leftOffset = 8;
                            } else if (leftOffset + previewWidth >
                                constraints.maxWidth - 8) {
                              leftOffset =
                                  constraints.maxWidth - previewWidth - 8;
                            }

                            return Stack(
                              children: [
                                Positioned(
                                  left: leftOffset,
                                  top: 0,
                                  child: ScrubbingPreview(
                                    vttUrl: widget.scene.paths.vtt!,
                                    timeInSeconds: _scrubMs / 1000,
                                    headers: ref.read(mediaHeadersProvider),
                                    width: 160,
                                    height: 90,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),

                    // Layer 1: UI Overlays
                    if (playerState.showVideoDebugInfo && _controlsVisible)
                      Positioned(
                        top:
                            56 * context.dimensions.fontSizeFactor +
                            MediaQuery.paddingOf(context).top,
                        left: context.dimensions.spacingSmall,
                        right: context.dimensions.spacingSmall,
                        child: Align(
                          alignment: AlignmentDirectional.topStart,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: 400 * context.dimensions.fontSizeFactor,
                              maxHeight: math.max(
                                0,
                                constraints.maxHeight * 0.5 -
                                    MediaQuery.paddingOf(context).top,
                              ),
                            ),
                            child: VideoDebugOverlay(
                              player: widget.controller.player,
                              session: playerState,
                            ),
                          ),
                        ),
                      ),

                    if (!isFullScreen ||
                        (isFullScreen && widget.onFullScreenToggle != null))
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: _buildEdgeGradientOverlay(
                          isFullScreen: isFullScreen,
                          atBottom: false,
                        ),
                      ),

                    if (!isFullScreen && widget.onInlineBack != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: SafeArea(
                          child: ExcludeFocus(
                            excluding: !_controlsVisible,
                            child: IgnorePointer(
                              ignoring: !_controlsVisible,
                              child: AnimatedOpacity(
                                opacity: _controlsVisible ? 1 : 0,
                                duration: const Duration(milliseconds: 180),
                                child: IconButton(
                                  key: const Key('inline_video_back_button'),
                                  tooltip: context.l10n.common_back,
                                  style: playerOverlayButtonStyle(context),
                                  icon: const Icon(Icons.arrow_back_rounded),
                                  onPressed: widget.onInlineBack,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    if (!isFullScreen)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: SafeArea(
                          child: ExcludeFocus(
                            excluding: !_controlsVisible,
                            child: IgnorePointer(
                              ignoring: !_controlsVisible,
                              child: AnimatedOpacity(
                                opacity: _controlsVisible ? 1 : 0,
                                duration: const Duration(milliseconds: 180),
                                child: topRightControls,
                              ),
                            ),
                          ),
                        ),
                      ),

                    if (isFullScreen && widget.onFullScreenToggle != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        right: 8,
                        child: ExcludeFocus(
                          excluding: !_controlsVisible,
                          child: IgnorePointer(
                            ignoring: !_controlsVisible,
                            child: SafeArea(
                              child: AnimatedOpacity(
                                opacity: _controlsVisible ? 1 : 0,
                                duration: const Duration(milliseconds: 180),
                                child: Row(
                                  children: [
                                    IconButton(
                                      tooltip:
                                          context.l10n.common_exit_fullscreen,
                                      style: playerOverlayButtonStyle(context),
                                      icon: const Icon(
                                        Icons.arrow_back_rounded,
                                      ),
                                      onPressed: () {
                                        widget.onFullScreenToggle?.call();
                                        _showControlsTemporarily();
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        widget.scene.displayTitle,
                                        style: context.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontSize: context.fontSizes.body,
                                              fontWeight: FontWeight.bold,
                                              shadows: [
                                                const Shadow(
                                                  blurRadius: 4,
                                                  color: Colors.black54,
                                                  offset: Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    topRightControls,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _buildEdgeGradientOverlay(
                        isFullScreen: isFullScreen,
                        atBottom: true,
                      ),
                    ),

                    if (!useBottomTransport)
                      Positioned.fill(child: Center(child: transportControls)),

                    // Bottom Control Bar
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: ExcludeFocus(
                        excluding: !_controlsVisible,
                        child: IgnorePointer(
                          ignoring: !_controlsVisible,
                          child: AnimatedSlide(
                            offset: _controlsVisible
                                ? Offset.zero
                                : const Offset(0, 0.08),
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            child: AnimatedOpacity(
                              opacity: _controlsVisible ? 1 : 0,
                              duration: const Duration(milliseconds: 180),
                              child: RepaintBoundary(
                                child: GestureDetector(
                                  onTap: () {},
                                  behavior: HitTestBehavior.opaque,
                                  child: Container(
                                    margin: EdgeInsets.fromLTRB(
                                      compact ? 3 : 6,
                                      0,
                                      compact ? 3 : 6,
                                      compact ? 3 : 6,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: compact ? 4 : 6,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildSpeedSliderPanel(
                                          colorScheme,
                                          playbackSpeed,
                                        ),
                                        StreamBuilder<int>(
                                          stream: _positionSecondsStream,
                                          builder: (context, snapshot) {
                                            final streamedSeconds =
                                                castState.isCasting
                                                ? castState
                                                      .remotePosition
                                                      .inSeconds
                                                : (snapshot.data ??
                                                      widget
                                                          .controller
                                                          .player
                                                          .state
                                                          .position
                                                          .inSeconds);
                                            final positionSeconds = _isScrubbing
                                                ? (_scrubMs / 1000).round()
                                                : streamedSeconds;
                                            final durationSeconds = widget
                                                .controller
                                                .player
                                                .state
                                                .duration
                                                .inSeconds;

                                            return Row(
                                              children: [
                                                PlayerCounterPill(
                                                  formatClockDuration(
                                                    positionSeconds,
                                                  ),
                                                  compact: compact,
                                                  blur: _controlsVisible,
                                                ),
                                                const Spacer(),
                                                PlayerCounterPill(
                                                  formatClockDuration(
                                                    durationSeconds,
                                                  ),
                                                  compact: compact,
                                                  blur: _controlsVisible,
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                        SizedBox(height: compact ? 2 : 4),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: compact ? 1 : 2,
                                          ),
                                          child: () {
                                            final progressBar = VideoProgressBar(
                                              durationMs: durationMs,
                                              positionStream:
                                                  castState.isCasting
                                                  ? Stream<Duration>.value(
                                                      castState.remotePosition,
                                                    )
                                                  : _throttledPositionStream,
                                              initialPositionMs:
                                                  effectivePosition
                                                      .inMilliseconds
                                                      .toDouble(),
                                              isScrubbing: _isScrubbing,
                                              currentScrubValue: _scrubMs,
                                              onChangeStart: (v) {
                                                _wasPlayingBeforeScrub =
                                                    effectivePlaying;
                                                _cancelAutoHide();
                                                setState(() {
                                                  _isScrubbing = true;
                                                  _scrubMs = v;
                                                  _controlsVisible = true;
                                                });
                                              },
                                              onChanged: (v) {
                                                setState(() => _scrubMs = v);
                                              },
                                              onChangeEnd: (v) {
                                                final target = Duration(
                                                  milliseconds: v.round(),
                                                );
                                                unawaited(() async {
                                                  await _seekToKeepingPlayback(
                                                    target,
                                                    keepPlayingAfterSeek:
                                                        _wasPlayingBeforeScrub,
                                                  );
                                                }());
                                                setState(() {
                                                  _isScrubbing = false;
                                                  _scrubMs = 0;
                                                });
                                                _wasPlayingBeforeScrub = false;
                                                _scheduleAutoHide();
                                              },
                                            );
                                            if (!isAndroidTv) {
                                              return progressBar;
                                            }
                                            return Focus(
                                              key: const Key(
                                                'tv_video_progress_bar',
                                              ),
                                              focusNode: _tvProgressFocusNode,
                                              onFocusChange: (focused) {
                                                if (_tvProgressFocused !=
                                                    focused) {
                                                  setState(
                                                    () => _tvProgressFocused =
                                                        focused,
                                                  );
                                                }
                                              },
                                              onKeyEvent: (node, event) {
                                                if (event is! KeyDownEvent &&
                                                    event is! KeyRepeatEvent) {
                                                  return KeyEventResult.ignored;
                                                }
                                                final button =
                                                    classifyTvRemoteKey(
                                                      event.logicalKey,
                                                    );
                                                if (button ==
                                                    TvRemoteButton.left) {
                                                  _tvSeekRelativeSeconds(
                                                    -10,
                                                    keepHudHidden: false,
                                                  );
                                                  return KeyEventResult.handled;
                                                }
                                                if (button ==
                                                    TvRemoteButton.right) {
                                                  _tvSeekRelativeSeconds(
                                                    10,
                                                    keepHudHidden: false,
                                                  );
                                                  return KeyEventResult.handled;
                                                }
                                                if (button ==
                                                        TvRemoteButton
                                                            .confirm &&
                                                    event is KeyDownEvent) {
                                                  _togglePlay();
                                                  return KeyEventResult.handled;
                                                }
                                                return KeyEventResult.ignored;
                                              },
                                              child: AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 120,
                                                ),
                                                curve: Curves.easeOutCubic,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        AppTheme.radiusSmall,
                                                      ),
                                                  color: _tvProgressFocused
                                                      ? colorScheme.primary
                                                            .withValues(
                                                              alpha: 0.16,
                                                            )
                                                      : null,
                                                  border: _tvProgressFocused
                                                      ? Border.all(
                                                          color: colorScheme
                                                              .primary,
                                                          width: 2.5,
                                                        )
                                                      : null,
                                                ),
                                                child: ExcludeFocus(
                                                  child: progressBar,
                                                ),
                                              ),
                                            );
                                          }(),
                                        ),
                                        SizedBox(height: compact ? 1 : 2),
                                        utilityControls(
                                          PlayerControlPlacement.bottom,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
