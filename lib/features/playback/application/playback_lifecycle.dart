import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';

import '../../../core/utils/app_log_store.dart';
import '../../../core/utils/pip_mode.dart';
import '../domain/playback_preferences.dart';

/// The local session as observed by the focus and background controllers.
/// The owner publishes changes; neither controller maintains a second copy.
abstract interface class LocalPlaybackState implements PlaybackPreferences {
  Player? get player;
  bool get isPlaying;
  bool get isInPipMode;
}

/// Applies background/PiP policy and recovers transient playback interruptions.
/// The owner forwards lifecycle events and paused ticks and calls
/// [cancelRecovery] before releasing the session.
final class PlaybackLifecycle {
  PlaybackLifecycle({
    required this.readState,
    required this.pause,
    required this.resume,
    required this.canRecover,
  });

  final LocalPlaybackState Function() readState;
  final void Function() pause;
  final Future<void> Function(Player) resume;
  final bool Function() canRecover;
  AppLifecycleState _appState = AppLifecycleState.resumed;
  bool _suppressed = false;
  int _generation = 0;
  bool _recovering = false;

  AppLifecycleState get appState => _appState;
  bool get _inPip => readState().isInPipMode || PipMode.isInPipMode.value;

  /// A focus gain may resume a temporarily interrupted foreground, PiP or
  /// background-enabled session, but never undo a user pause.
  bool get permitsResume =>
      !_suppressed &&
      (_appState == AppLifecycleState.resumed ||
          readState().enableBackgroundPlayback ||
          _inPip);

  /// Invalidate a delayed recovery without clearing explicit pause intent.
  void cancelRecovery() {
    _generation++;
    _recovering = false;
  }

  /// An explicit play or a new item clears a previous notification pause.
  void onPlay() => _suppressed = false;

  /// Suppression matters even if the engine was already paused when the
  /// notification or PiP command arrived.
  void onPause() {
    if (_appState != AppLifecycleState.resumed &&
        readState().enableBackgroundPlayback) {
      _suppressed = true;
      cancelRecovery();
    }
  }

  /// Inactive is not background entry, but pauses there still suppress retries.
  void onAppStateChanged(AppLifecycleState next) {
    _appState = next;
    if (next == AppLifecycleState.resumed) {
      cancelRecovery();
      _suppressed = false;
      return;
    }
    if (next == AppLifecycleState.inactive) return;
    final state = readState();
    if (state.player?.state.playing != true || _inPip) return;
    if (!state.enableBackgroundPlayback) pause();
    // A subsequent paused tick starts recovery if the OS stops the engine.
  }

  /// Retry only OS-induced pauses, never focus loss or a remote cast session.
  void onPlaybackPaused() {
    if (_recovering || _appState == AppLifecycleState.resumed || _suppressed) {
      return;
    }
    final state = readState();
    final player = state.player;
    if (player == null || !state.enableBackgroundPlayback || !canRecover()) {
      return;
    }
    _recovering = true;
    unawaited(_recover(player, ++_generation));
  }

  Future<void> _recover(Player player, int generation) async {
    try {
      for (var attempt = 1; attempt <= 20; attempt++) {
        AppLogStore.instance.add(
          'PlayerState: background keepalive resume attempt=$attempt',
          source: 'player_provider',
        );
        await resume(player);
        if (generation != _generation || attempt == 20) return;
        await Future<void>.delayed(const Duration(milliseconds: 250));
        if (generation != _generation) return;
        final state = readState();
        if (state.player != player ||
            !state.enableBackgroundPlayback ||
            !canRecover() ||
            player.state.playing) {
          return;
        }
      }
    } finally {
      if (generation == _generation) _recovering = false;
    }
  }
}
