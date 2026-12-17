part of 'native_video_controls.dart';

extension _TvControls on _NativeVideoControlsState {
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
      _updateControls(() => _showSpeedSlider = false);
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
      _updateControls(() => _controlsVisible = true);
    }
    _scheduleAutoHide();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusTvHudPrimaryControl();
    });
  }

  void _hideTvHud() {
    if (!mounted || !_controlsVisible) return;
    _cancelAutoHide();
    _updateControls(() {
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
      _updateControls(() => _feedbackVisible = false);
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
    _updateControls(() {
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
    _updateControls(() => _scrubMs = nextMs);
    _showSeekFeedback(direction * stepSeconds);
  }

  void _commitTvScrub() {
    if (!_isScrubbing) return;
    final target = Duration(milliseconds: _scrubMs.round());
    final resume = _wasPlayingBeforeScrub;
    _updateControls(() {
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
}
