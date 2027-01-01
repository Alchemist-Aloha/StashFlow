part of 'native_video_controls.dart';

extension _SeekGestures on _NativeVideoControlsState {
  void _onSurfacePointerDown(PointerDownEvent event) {
    _activePointers++;
    final isMouse = event.kind == PointerDeviceKind.mouse;
    if (_activePointers > 1 || (isMouse && event.buttons != kPrimaryButton)) {
      _tapDownPosition = null;
      return;
    }
    _pointerKind = event.kind;
    _startedAtSideEdge = !isMouse && _isAtSideEdge(event.position.dx);
    _tapDownPosition = event.localPosition;
    _tapDownTime = event.timeStamp;
  }

  /// Whether global [x] lies where the system Back swipe starts.
  bool _isAtSideEdge(double x) {
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    const zone = _NativeVideoControlsState._sideSeekDeadZone;
    final insets = MediaQuery.systemGestureInsetsOf(context);
    return x < math.max(zone, insets.left) ||
        x > MediaQuery.sizeOf(context).width - math.max(zone, insets.right);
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
    _tapSeekStreakTimer = Timer(
      _NativeVideoControlsState._tapSeekStreakWindow,
      () {},
    );
    _tapSeekTotalSeconds +=
        direction * _NativeVideoControlsState._gestureSeekSeconds;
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
    _dragSeekMultiplier = PlayerSettingsStore(
      ref.read(sharedPreferencesProvider),
    ).swipeSeekSensitivity;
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
        .pow(
          linearDragRatio.abs(),
          _NativeVideoControlsState._dragSeekCurveExponent,
        )
        .toDouble();
    final curvedDragRatio = linearDragRatio.isNegative
        ? -curvedMagnitude
        : curvedMagnitude;

    final deltaMs =
        curvedDragRatio *
        duration.inMilliseconds *
        _NativeVideoControlsState._dragSeekSensitivity *
        _dragSeekMultiplier;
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
    _updateControls(() {});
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
      _updateControls(() => _seekFeedbackSeconds = null);
    });

    _dragSeekStartPosition = null;
    _dragSeekTarget = null;
    _dragSeekAccumulatedDx = 0;
    _dragSeekShouldResumePlayback = false;
  }
}
