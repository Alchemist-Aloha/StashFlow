import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data/services/cast_service.dart';
import '../../../../core/utils/pip_mode.dart';
import 'global_player_state.dart';
import 'player_view_mode.dart';

/// Owns PiP transitions; the player remains the source of presentation state.
///
/// [readState]/[writeState] proxy the owning notifier's state. The owner must
/// forward [onPipModeChanged], call [syncAutoPip] on state changes, and report
/// fullscreen-exit outcomes through [completeFullscreenExit].
final class PlayerPipController {
  PlayerPipController(
    this.ref,
    this.readState,
    this.writeState,
    this.lifecycle,
    this.enterFullscreen,
    this.exitFullscreen,
    this.onCompleted,
  );
  final Ref ref;
  final GlobalPlayerState Function() readState;
  final void Function(GlobalPlayerState) writeState;
  final AppLifecycleState Function() lifecycle;
  final void Function() enterFullscreen, exitFullscreen;
  final Future<void> Function(String) onCompleted;
  GlobalPlayerState get state => readState();
  set state(GlobalPlayerState value) => writeState(value);
  bool? _fullscreenBeforePip;
  PlayerViewMode? _viewModeBeforePip;
  bool _pipRequestInFlight = false;
  Completer<bool>? _pipFullscreenExit;
  double? _lastAndroidPipRatio;

  /// Whether leaving the app moves a playing scene to Android PiP.
  bool autoPip = false;

  /// Whether a PiP entry request is being prepared.
  bool get isRequestInFlight => _pipRequestInFlight;

  /// Resolves a pending windowed-PiP fullscreen exit, if any.
  void completeFullscreenExit(bool exited) {
    final exit = _pipFullscreenExit;
    if (exit != null && !exit.isCompleted) exit.complete(exited);
  }

  // NaN = never sent, null = disarmed.
  double? _armedAutoPipRatio = double.nan;
  DateTime? _lastPipRequestAt;
  static const Duration _pipRequestCooldown = Duration(milliseconds: 700);

  /// Keeps Android's auto-PiP armed exactly while a scene plays locally.
  void syncAutoPip(GlobalPlayerState next) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final player = next.player;
    final armed =
        autoPip &&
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

  void onPipModeChanged() {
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
      updateAndroidPipAspectRatio();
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
      if (sceneId != null) unawaited(onCompleted(sceneId));
    }
  }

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
            exitFullscreen();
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
        enterFullscreen();
      } else {
        // Rebuild controls so they disappear before Android captures the surface.
        state = state.copyWith();
      }
      if (lifecycle() == AppLifecycleState.resumed ||
          lifecycle() == AppLifecycleState.inactive) {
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

  void updateAndroidPipAspectRatio() {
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
}
