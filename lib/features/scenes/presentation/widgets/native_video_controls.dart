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
import '../../domain/entities/scene.dart';
import '../../domain/entities/scene_title_utils.dart';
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

class NativeVideoControls extends ConsumerStatefulWidget {
  const NativeVideoControls({
    required this.controller,
    this.onFullScreenToggle,
    this.onInlineBack,
    this.onRandomScene,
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
  static const _gestureSeekSeconds = 10;

  /// Height of the top strip on Android/iOS where touches are ignored.
  /// Not UI-scaled: it tracks the system status bar gesture, not app content.
  static const _topTouchDeadZone = 32.0;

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

  bool _handleTvLongBack() {
    if (!mounted || !ref.read(playerStateProvider).isFullScreen) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    // Exit fullscreen and pop straight back to the scene grid.
    widget.onFullScreenToggle?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.canPop()) {
        context.pop();
      }
    });
    return true;
  }

  void _focusTvHudPrimaryControl() {
    if (!mounted || !_controlsVisible) return;
    final restore = _tvHudFocusToRestore;
    _tvHudFocusToRestore = null;
    if (restore != null && restore.context != null && restore.canRequestFocus) {
      restore.requestFocus();
    } else if (_tvPlayPauseFocusNode.canRequestFocus) {
      _tvPlayPauseFocusNode.requestFocus();
    } else if (_tvProgressFocusNode.canRequestFocus) {
      _tvProgressFocusNode.requestFocus();
    }
  }

  bool _handleTvShortBack() {
    if (!mounted || !ref.read(playerStateProvider).isFullScreen) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    if (_showSpeedSlider) {
      setState(() => _showSpeedSlider = false);
      _scheduleAutoHide();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusTvHudPrimaryControl();
      });
      return true;
    }
    if (_controlsVisible) {
      _hideTvHud();
      return true;
    }
    return false;
  }

  void _showTvHud() {
    if (!mounted) return;
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    _scheduleAutoHide();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusTvHudPrimaryControl();
    });
  }

  void _hideTvHud() {
    if (!mounted || !_controlsVisible) return;
    _cancelAutoHide();
    setState(() {
      _controlsVisible = false;
      _showSpeedSlider = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _tvPlayerFocusNode.canRequestFocus) {
        _tvPlayerFocusNode.requestFocus();
      }
    });
  }

  void _tvSeekRelativeSeconds(int deltaSeconds, {required bool keepHudHidden}) {
    final castState = ref.read(castServiceProvider);
    final duration = widget.controller.player.state.duration;
    if (duration <= Duration.zero) return;

    final livePosition = castState.isCasting
        ? castState.remotePosition
        : widget.controller.player.state.position;
    final basePosition = _tvPendingSeekTarget ?? livePosition;
    final wasPlaying = castState.isCasting
        ? castState.remoteIsPlaying
        : widget.controller.player.state.playing;

    var target = basePosition + Duration(seconds: deltaSeconds);
    if (target < Duration.zero) target = Duration.zero;
    if (target > duration) target = duration;

    // Accumulate rapid presses in the same direction so sequential Left/Right
    // clicks advance smoothly before async player seeks settle.
    if ((_tvAccumulatedSeekSeconds > 0 && deltaSeconds < 0) ||
        (_tvAccumulatedSeekSeconds < 0 && deltaSeconds > 0)) {
      _tvAccumulatedSeekSeconds = deltaSeconds;
    } else {
      _tvAccumulatedSeekSeconds += deltaSeconds;
    }
    _tvPendingSeekTarget = target;
    _tvPendingSeekResetTimer?.cancel();
    _tvPendingSeekResetTimer = Timer(const Duration(milliseconds: 800), () {
      _tvPendingSeekTarget = null;
      _tvAccumulatedSeekSeconds = 0;
    });

    unawaited(_seekToKeepingPlayback(target, keepPlayingAfterSeek: wasPlaying));
    _showSeekFeedback(_tvAccumulatedSeekSeconds, transient: true);
    if (!keepHudHidden && _controlsVisible) {
      _scheduleAutoHide();
    }
  }

  void _startTvFastForward() {
    if (_tvFastForwardActive) return;
    _tvFastForwardActive = true;
    _originalSpeed = widget.controller.player.state.rate;
    _currentSpeed = 2.0;
    unawaited(widget.controller.player.setRate(_currentSpeed));
    _showFeedback(Icons.fast_forward, '2.0x');
  }

  void _endTvFastForward() {
    if (!_tvFastForwardActive) return;
    _tvFastForwardActive = false;
    unawaited(widget.controller.player.setRate(_originalSpeed));
    if (mounted) {
      setState(() => _feedbackVisible = false);
    }
  }

  void _startTvScrub(int direction) {
    final durationMs = widget.controller.player.state.duration.inMilliseconds;
    if (durationMs <= 0) return;
    final castState = ref.read(castServiceProvider);
    final currentPos = castState.isCasting
        ? castState.remotePosition
        : widget.controller.player.state.position;
    _wasPlayingBeforeScrub = castState.isCasting
        ? castState.remoteIsPlaying
        : widget.controller.player.state.playing;
    _cancelAutoHide();
    final stepMs = direction * 10000;
    final nextMs = (currentPos.inMilliseconds + stepMs)
        .clamp(0, durationMs)
        .toDouble();
    setState(() {
      _isScrubbing = true;
      _scrubMs = nextMs;
      _controlsVisible = true;
    });
    _showSeekFeedback(direction * 10);
  }

  void _tickTvScrub(int direction, int tickCount) {
    if (!_isScrubbing) return;
    final durationMs = widget.controller.player.state.duration.inMilliseconds;
    if (durationMs <= 0) return;
    final stepSeconds = tickCount <= 4
        ? 10
        : tickCount <= 10
        ? 30
        : 60;
    final nextMs = (_scrubMs + direction * stepSeconds * 1000)
        .clamp(0, durationMs.toDouble())
        .toDouble();
    setState(() => _scrubMs = nextMs);
    _showSeekFeedback(direction * stepSeconds);
  }

  void _commitTvScrub() {
    if (!_isScrubbing) return;
    final target = Duration(milliseconds: _scrubMs.round());
    final resume = _wasPlayingBeforeScrub;
    setState(() {
      _isScrubbing = false;
      _scrubMs = 0;
      _seekFeedbackSeconds = null;
    });
    _wasPlayingBeforeScrub = false;
    unawaited(_seekToKeepingPlayback(target, keepPlayingAfterSeek: resume));
    _scheduleAutoHide();
  }

  void _openTvPlayerQuickSettings() {
    final castState = ref.read(castServiceProvider);
    final isPlaying = castState.isCasting
        ? castState.remoteIsPlaying
        : widget.controller.player.state.playing;
    final currentRate = widget.controller.player.state.rate;
    final queueState = ref.read(playbackQueueProvider);
    final hasPrev =
        queueState.currentIndex > 0 &&
        queueState.currentIndex < queueState.sequence.length;
    final hasNext =
        queueState.currentIndex >= 0 &&
        queueState.currentIndex < queueState.sequence.length - 1;

    unawaited(
      showTvQuickMenu(
        context,
        title: context.l10n.tv_player_quick_settings,
        actions: [
          TvQuickAction(
            icon: isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            label: isPlaying
                ? context.l10n.common_pause
                : context.l10n.common_play,
            highlighted: true,
            onSelected: _togglePlay,
          ),
          if (hasNext)
            TvQuickAction(
              icon: Icons.skip_next_rounded,
              label: context.l10n.common_skip_next,
              onSelected: () =>
                  unawaited(ref.read(playerStateProvider.notifier).playNext()),
            ),
          if (hasPrev)
            TvQuickAction(
              icon: Icons.skip_previous_rounded,
              label: context.l10n.common_skip_previous,
              onSelected: () => unawaited(
                ref.read(playerStateProvider.notifier).playPrevious(),
              ),
            ),
          TvQuickAction(
            icon: Icons.queue_music_rounded,
            label: context.l10n.player_control_playlist,
            onSelected: _openPlaylist,
          ),
          TvQuickAction(
            icon: Icons.speed_rounded,
            label:
                '${context.l10n.common_playback_speed} (${currentRate.toStringAsFixed(2)}x)',
            onSelected: () {
              final nextRate = currentRate < 1.25
                  ? 1.25
                  : currentRate < 1.5
                  ? 1.5
                  : currentRate < 2.0
                  ? 2.0
                  : 1.0;
              unawaited(widget.controller.player.setRate(nextRate));
              _showFeedback(Icons.speed_rounded, '${nextRate}x');
            },
          ),
          if (widget.onRandomScene != null)
            TvQuickAction(
              icon: Icons.casino_outlined,
              label: context.l10n.random_scene,
              onSelected: widget.onRandomScene!,
            ),
          if (widget.onFullScreenToggle != null)
            TvQuickAction(
              icon: Icons.fullscreen_exit_rounded,
              label: context.l10n.common_exit_fullscreen,
              onSelected: widget.onFullScreenToggle!,
            ),
        ],
      ),
    );
  }

  KeyEventResult _handleTvKeyEvent(FocusNode node, KeyEvent event) {
    if (!ref.read(playerStateProvider).isFullScreen) {
      return KeyEventResult.ignored;
    }
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      return KeyEventResult.ignored;
    }
    final button = classifyTvRemoteKey(event.logicalKey);
    if (button == null) {
      return KeyEventResult.ignored;
    }
    if (button == TvRemoteButton.back) {
      if (event is KeyDownEvent && _handleTvShortBack()) {
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if (_controlsVisible && !_isScrubbing) {
      if (event is KeyDownEvent) {
        _scheduleAutoHide();
        // If the overlay container itself holds focus instead of a child
        // control, move focus onto the primary HUD button so D-pad works
        // immediately.
        if (_tvPlayerFocusNode.hasPrimaryFocus) {
          _focusTvHudPrimaryControl();
          return KeyEventResult.handled;
        }
      }
      return KeyEventResult.ignored;
    }

    return _tvKeyTracker.handleKeyEvent(event, {
      TvRemoteButton.confirm: TvButtonBinding(
        onShortPress: _showTvHud,
        onLongPress: _startTvFastForward,
        onLongPressEnd: _endTvFastForward,
      ),
      TvRemoteButton.left: TvButtonBinding(
        onShortPress: () => _tvSeekRelativeSeconds(-10, keepHudHidden: true),
        onLongPress: () => _startTvScrub(-1),
        onLongPressTick: (tick) => _tickTvScrub(-1, tick),
        onLongPressEnd: _commitTvScrub,
      ),
      TvRemoteButton.right: TvButtonBinding(
        onShortPress: () => _tvSeekRelativeSeconds(10, keepHudHidden: true),
        onLongPress: () => _startTvScrub(1),
        onLongPressTick: (tick) => _tickTvScrub(1, tick),
        onLongPressEnd: _commitTvScrub,
      ),
      TvRemoteButton.up: TvButtonBinding(
        onShortPress: _showTvHud,
        onLongPress: _openPlaylist,
      ),
      TvRemoteButton.down: TvButtonBinding(
        onShortPress: _showTvHud,
        onLongPress: _openTvPlayerQuickSettings,
      ),
    });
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

  void _onSurfacePointerDown(PointerDownEvent event) {
    _activePointers++;
    final isMouse = event.kind == PointerDeviceKind.mouse;
    if (_activePointers > 1 || (isMouse && event.buttons != kPrimaryButton)) {
      _tapDownPosition = null;
      return;
    }
    _pointerKind = event.kind;
    _tapDownPosition = event.localPosition;
    _tapDownTime = event.timeStamp;
  }

  void _onSurfacePointerMove(PointerMoveEvent event) {
    final down = _tapDownPosition;
    if (down != null &&
        (event.localPosition - down).distance >
            computeHitSlop(event.kind, null)) {
      _tapDownPosition = null;
    }
  }

  void _onSurfacePointerUp(PointerUpEvent event, double width) {
    _activePointers = math.max(0, _activePointers - 1);
    final down = _tapDownPosition;
    _tapDownPosition = null;
    // Holds become long-press fast-forward, not taps.
    if (down == null || event.timeStamp - _tapDownTime >= kLongPressTimeout) {
      return;
    }
    _handleSurfaceTap(event.localPosition, width);
  }

  void _onSurfacePointerCancel(PointerCancelEvent event) {
    _activePointers = math.max(0, _activePointers - 1);
    _tapDownPosition = null;
  }

  /// Mouse: click toggles controls, double-click toggles fullscreen.
  /// Touch: tap toggles controls, double-tap seeks by side, and further taps
  /// inside the streak window keep seeking.
  void _handleSurfaceTap(Offset position, double width) {
    final isMouse = _pointerKind == PointerDeviceKind.mouse;
    final direction = position.dx < width / 2 ? -1 : 1;
    if (!isMouse && (_tapSeekStreakTimer?.isActive ?? false)) {
      _tapSeek(direction);
      return;
    }
    final last = _lastTapPosition;
    final isSecondTap =
        (_singleTapTimer?.isActive ?? false) &&
        last != null &&
        (position - last).distance <= kDoubleTapSlop;
    _singleTapTimer?.cancel();
    _lastTapPosition = null;
    if (isSecondTap) {
      if (isMouse) {
        widget.onFullScreenToggle?.call();
      } else {
        _tapSeek(direction);
      }
      return;
    }
    _lastTapPosition = position;
    _singleTapTimer = Timer(kDoubleTapTimeout, () {
      if (mounted) _toggleControls();
    });
  }

  /// Seeks from the streak's start position, so rapid taps accumulate even
  /// before the player reports the previous seek's position.
  void _tapSeek(int direction) {
    if (widget.controller.player.state.width == null) return;
    final castState = ref.read(castServiceProvider);
    if (!(_tapSeekStreakTimer?.isActive ?? false)) {
      _tapSeekBase = castState.isCasting
          ? castState.remotePosition
          : widget.controller.player.state.position;
      _tapSeekResume = castState.isCasting
          ? castState.remoteIsPlaying
          : widget.controller.player.state.playing;
      _tapSeekTotalSeconds = 0;
    }
    _tapSeekStreakTimer?.cancel();
    _tapSeekStreakTimer = Timer(_tapSeekStreakWindow, () {});
    _tapSeekTotalSeconds += direction * _gestureSeekSeconds;
    final durationMs = widget.controller.player.state.duration.inMilliseconds;
    final targetMs = (_tapSeekBase.inMilliseconds + _tapSeekTotalSeconds * 1000)
        .clamp(0, math.max(0, durationMs));
    unawaited(
      _seekToKeepingPlayback(
        Duration(milliseconds: targetMs.toInt()),
        keepPlayingAfterSeek: _tapSeekResume,
      ),
    );
    _showSeekFeedback(_tapSeekTotalSeconds, transient: true);
  }

  void _beginDragSeek() {
    _singleTapTimer?.cancel();
    final isActive =
        ref.read(playerStateProvider).activeScene?.id == widget.scene.id;
    if (!isActive) return;

    if (widget.controller.player.state.width == null) return;
    final castState = ref.read(castServiceProvider);
    _dragSeekStartPosition = castState.isCasting
        ? castState.remotePosition
        : widget.controller.player.state.position;
    _dragSeekTarget = null;
    _dragSeekAccumulatedDx = 0;
    _dragSeekShouldResumePlayback = castState.isCasting
        ? castState.remoteIsPlaying
        : widget.controller.player.state.playing;
    _seekFeedbackTimer?.cancel();

    AppLogStore.instance.add(
      'NativeVideoControls beginDragSeek scene=${widget.scene.id}',
      source: 'NativeVideoControls',
    );
  }

  void _updateDragSeek(ScaleUpdateDetails details, double dragAreaWidth) {
    final isActive =
        ref.read(playerStateProvider).activeScene?.id == widget.scene.id;
    if (!isActive) return;

    final startPosition = _dragSeekStartPosition;
    if (widget.controller.player.state.width == null || startPosition == null) {
      return;
    }
    if (dragAreaWidth <= 0) return;

    final duration = widget.controller.player.state.duration;
    if (duration <= Duration.zero) return;

    _dragSeekAccumulatedDx += details.focalPointDelta.dx;
    final linearDragRatio = _dragSeekAccumulatedDx / dragAreaWidth;
    final curvedMagnitude = math
        .pow(linearDragRatio.abs(), _dragSeekCurveExponent)
        .toDouble();
    final curvedDragRatio = linearDragRatio.isNegative
        ? -curvedMagnitude
        : curvedMagnitude;

    final deltaMs =
        curvedDragRatio * duration.inMilliseconds * _dragSeekSensitivity;
    final unclampedTargetMs = startPosition.inMilliseconds + deltaMs;
    final targetMs = unclampedTargetMs.clamp(
      0,
      duration.inMilliseconds.toDouble(),
    );

    _dragSeekTarget = Duration(milliseconds: targetMs.round());

    final signedDeltaSeconds =
        ((_dragSeekTarget!.inMilliseconds - startPosition.inMilliseconds) /
                1000)
            .round();
    _showSeekFeedback(signedDeltaSeconds);
    setState(() {});
  }

  void _endDragSeek() {
    if (_dragSeekTarget != null) {
      unawaited(
        _seekToKeepingPlayback(
          _dragSeekTarget!,
          keepPlayingAfterSeek: _dragSeekShouldResumePlayback,
        ),
      );
    } else if (_dragSeekShouldResumePlayback) {
      final castState = ref.read(castServiceProvider);
      final isPlaying = castState.isCasting
          ? castState.remoteIsPlaying
          : widget.controller.player.state.playing;
      if (!isPlaying) {
        unawaited(_play());
      }
    }

    _seekFeedbackTimer?.cancel();
    _seekFeedbackTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() => _seekFeedbackSeconds = null);
    });

    _dragSeekStartPosition = null;
    _dragSeekTarget = null;
    _dragSeekAccumulatedDx = 0;
    _dragSeekShouldResumePlayback = false;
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

  Widget _buildEdgeGradientOverlay({
    required bool isFullScreen,
    required bool atBottom,
  }) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: _controlsVisible ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        child: Container(
          key: Key(
            '${isFullScreen ? 'fullscreen' : 'inline'}_video_${atBottom ? 'bottom' : 'top'}_gradient',
          ),
          height: isFullScreen ? 124 : 88,
          decoration: BoxDecoration(
            gradient: playerEdgeGradient(atBottom: atBottom),
          ),
        ),
      ),
    );
  }

  Widget _buildSeekFeedbackOverlay(ColorScheme colorScheme) {
    final dimensions = context.dimensions;
    final scale = dimensions.fontSizeFactor;
    final seconds = _seekFeedbackSeconds;
    final isVisible = seconds != null;
    final effectiveSeconds = seconds ?? 0;
    final isForward = effectiveSeconds > 0;
    final isBackward = effectiveSeconds < 0;

    final icon = isForward
        ? Icons.fast_forward_rounded
        : isBackward
        ? Icons.fast_rewind_rounded
        : Icons.drag_indicator_rounded;
    final label = isForward
        ? '+${effectiveSeconds}s'
        : isBackward
        ? '${effectiveSeconds}s'
        : '0s';

    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: AnimatedScale(
          scale: isVisible ? 1.0 : 0.96,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: FrostedSurface(
            key: const Key('video_seek_feedback'),
            blurSigma: isVisible ? AppTheme.frostedBlurSigma : 0,
            constraints: BoxConstraints(minHeight: dimensions.buttonHeight),
            padding: EdgeInsets.symmetric(
              horizontal: dimensions.spacingMedium,
              vertical: dimensions.spacingSmall,
            ),
            borderRadius: BorderRadius.circular(dimensions.spacingMedium),
            // Media chrome keeps the player's dark tint rather than the theme
            // surface: it must hold white type over any frame of the video.
            tint: Colors.black.withValues(alpha: 0.55),
            border: Border.all(color: Colors.white.withAlpha(36)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: colorScheme.primary, size: 20 * scale),
                SizedBox(width: dimensions.spacingSmall),
                Text(
                  label,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopVolumeControl(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    final desktopSettings = ref.watch(desktopSettingsProvider);
    final isMuted = desktopSettings.isMuted;
    final volume = desktopSettings.volume;

    IconData iconData = Icons.volume_up_rounded;
    if (isMuted || volume == 0) {
      iconData = Icons.volume_off_rounded;
    } else if (volume < 0.5) {
      iconData = Icons.volume_down_rounded;
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _showVolumeSlider = true),
      onExit: (_) => setState(() => _showVolumeSlider = false),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: isMuted
                ? context.l10n.common_unmute
                : context.l10n.common_mute,
            style: playerOverlayButtonStyle(context),
            icon: Icon(iconData),
            onPressed: () {
              unawaited(ref.read(playerStateProvider.notifier).toggleMute());
              _showControlsTemporarily();
            },
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _showVolumeSlider ? 100 : 0,
            curve: Curves.easeInOut,
            child: Visibility(
              visible: _showVolumeSlider,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 12,
                  ),
                  activeTrackColor: colorScheme.primary,
                  inactiveTrackColor: colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.25,
                  ),
                  thumbColor: colorScheme.primary,
                ),
                child: Slider(
                  value: volume,
                  onChanged: (v) {
                    unawaited(
                      ref.read(playerStateProvider.notifier).setVolume(v),
                    );
                    _showControlsTemporarily();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showVolumeOverlay() {
    if (!mounted) return;
    final desktopSettings = ref.read(desktopSettingsProvider);
    final volume = desktopSettings.volume;
    final isMuted = desktopSettings.isMuted;

    IconData iconData = Icons.volume_up_rounded;
    if (isMuted || volume == 0) {
      iconData = Icons.volume_off_rounded;
    } else if (volume < 0.5) {
      iconData = Icons.volume_down_rounded;
    }

    _showFeedback(
      iconData,
      isMuted ? context.l10n.common_mute : '${(volume * 100).round()}%',
    );
  }

  Widget _buildSpeedSliderPanel(ColorScheme colorScheme, double playbackSpeed) {
    if (!_showSpeedSlider) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: context.l10n.common_reset_to_1x,
            style: playerOverlayButtonStyle(context),
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              unawaited(widget.controller.player.setRate(1.0));
              _showControlsTemporarily();
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TvSliderWrapper(
              value: playbackSpeed.clamp(0.25, 3.0),
              min: 0.25,
              max: 3.0,
              step: 0.25,
              onChanged: (v) {
                unawaited(widget.controller.player.setRate(v));
                _showControlsTemporarily();
              },
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 12,
                  ),
                  activeTrackColor: colorScheme.primary,
                  inactiveTrackColor: colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.25,
                  ),
                  thumbColor: colorScheme.primary,
                ),
                child: Slider(
                  value: playbackSpeed.clamp(0.25, 3.0),
                  min: 0.25,
                  max: 3.0,
                  divisions: 11,
                  onChanged: (v) {
                    unawaited(widget.controller.player.setRate(v));
                    _showControlsTemporarily();
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: context.l10n.common_close,
            style: playerOverlayButtonStyle(context),
            icon: const Icon(Icons.close_rounded),
            onPressed: () {
              setState(() => _showSpeedSlider = false);
              _showControlsTemporarily();
            },
          ),
        ],
      ),
    );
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
    final queueState = ref.watch(playbackQueueProvider);
    final nextScene =
        (queueState.currentIndex >= 0 &&
            queueState.currentIndex < queueState.sequence.length - 1)
        ? queueState.sequence[queueState.currentIndex + 1]
        : null;
    final previousScene =
        (queueState.currentIndex > 0 &&
            queueState.currentIndex < queueState.sequence.length)
        ? queueState.sequence[queueState.currentIndex - 1]
        : null;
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
                                    _currentDragMode = _DragMode.horizontal;
                                    _beginDragSeek();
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
                                headers: ref.read(mediaPlaybackHeadersProvider),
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
                                    headers: ref.read(
                                      mediaPlaybackHeadersProvider,
                                    ),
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
