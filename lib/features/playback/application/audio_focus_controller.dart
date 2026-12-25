import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:media_kit/media_kit.dart';

import '../../../core/utils/app_log_store.dart';
import '../domain/playback_preferences.dart';
import 'playback_lifecycle.dart';

/// Platform bridge for the one audible local session. Implementations serialize
/// requests and releases, including disposal while a grant is outstanding.
abstract interface class AudioFocusSession {
  bool get supported;
  set onInterruption(void Function(AudioInterruptionEvent)? listener);
  Future<bool> setActive(bool active);
  Future<void> dispose();
}

/// Owns the focus grant, pending play requests and temporary interruption
/// intent. The bridge is never used for preview players or remote casting.
final class AudioFocusController {
  AudioFocusController({
    required this.session,
    required this.lifecycle,
    required this.readState,
    required this.isCasting,
    required this.publishPlaying,
  }) {
    session.onInterruption = _onInterruption;
  }

  final AudioFocusSession session;
  final PlaybackLifecycle lifecycle;
  final LocalPlaybackState Function() readState;
  final bool Function() isCasting;
  final void Function(bool playing) publishPlaying;

  bool _disposed = false;
  bool _hasFocus = false;
  bool _interrupted = false;
  Player? _resumeAfterFocus;
  int _playToken = 0;

  /// Snapshot before an asynchronous seek, loop, or open. A later pause or
  /// focus loss must supersede restoration of the original play intent.
  int get playToken => _playToken;
  bool get interrupted => _interrupted;
  bool get respectsFocus => readState().requiresAudioFocus;

  /// Apply an explicit settings change without restarting a paused session.
  void applyPreference() {
    if (!respectsFocus) {
      release();
      return;
    }
    final player = readState().player;
    if (player != null && player.state.playing) unawaited(play(player));
  }

  /// Only an explicit Play or a newly requested item clears permanent loss.
  void beginPlayback() {
    _interrupted = false;
    _resumeAfterFocus = null;
    lifecycle.onPlay();
  }

  /// Start or restore the active player only after a current grant.
  Future<void> play(Player player) async {
    if (_disposed ||
        readState().player != player ||
        _interrupted ||
        isCasting()) {
      return;
    }
    final token = ++_playToken;
    if (session.supported && respectsFocus && !_hasFocus) {
      bool granted;
      try {
        granted = await session.setActive(true);
      } on Object catch (error) {
        _logError(error);
        granted = false;
      }
      if (token != _playToken || readState().player != player) return;
      _hasFocus = granted;
      if (!granted) {
        AppLogStore.instance.add(
          'PlayerState: audio focus request denied; playback stays paused',
          source: 'player_provider',
        );
        _interrupt(player);
        return;
      }
    }
    if (!player.state.playing) unawaited(player.play());
    publishPlaying(true);
  }

  void _interrupt(Player? player) {
    _interrupted = true;
    _hasFocus = false;
    _playToken++;
    lifecycle.cancelRecovery();
    if (player != null) unawaited(player.pause());
    publishPlaying(false);
  }

  void _onInterruption(AudioInterruptionEvent event) {
    if (_disposed || !respectsFocus || isCasting()) return;
    final state = readState();
    final player = state.player;
    AppLogStore.instance.add(
      'PlayerState: audio interruption ${event.begin ? 'begin' : 'end'} type=${event.type.name} lifecycle=${lifecycle.appState.name}',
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
      _interrupt(player);
    } else if (_interrupted && player != null && _resumeAfterFocus == player) {
      _resumeAfterFocus = null;
      _hasFocus = true;
      if (lifecycle.permitsResume) {
        _interrupted = false;
        unawaited(play(player));
      }
    }
  }

  /// Cancel stale operations without requesting focus again on a locked screen.
  void handoff() {
    _playToken++;
    _resumeAfterFocus = null;
    lifecycle.cancelRecovery();
  }

  /// A pause, stop, or switch to cast ends local ownership.
  void release() {
    if (_disposed) return;
    handoff();
    _hasFocus = false;
    unawaited(
      session.setActive(false).catchError((Object error) {
        _logError(error);
        return false;
      }),
    );
  }

  /// The bridge releases focus after any queued request finishes.
  void dispose() {
    _disposed = true;
    handoff();
    unawaited(session.dispose().catchError(_logError));
  }

  void _logError(Object error) {
    AppLogStore.instance.add(
      'PlayerState: audio focus failed: $error',
      source: 'player_provider',
    );
  }
}
