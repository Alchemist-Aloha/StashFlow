import 'dart:async';

import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/data/graphql/url_resolver.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../data/repositories/stash_player.dart';

/// Reports each completion edge once, shared by global and feed sessions.
StreamSubscription<bool> listenToPlaybackCompletion(
  Stream<bool> stream,
  void Function() onCompleted,
) {
  var handled = false;
  return stream.listen((completed) {
    if (!completed) {
      handled = false;
    } else if (!handled) {
      handled = true;
      onCompleted();
    }
  });
}

class PlaybackSession {
  final Player player;
  final VideoController controller;

  const PlaybackSession({required this.player, required this.controller});
}

class PlaybackSessionController {
  PlaybackSessionController({
    Player Function()? createPlayer,
    VideoController Function(Player)? createVideoController,
  }) : _createPlayer = createPlayer ?? StashPlayer.new,
       _createVideoController = createVideoController ?? VideoController.new;

  final Player Function() _createPlayer;
  final VideoController Function(Player) _createVideoController;

  final List<StreamSubscription<dynamic>> _subscriptions = [];
  Player? _playerRef;
  VideoController? _videoControllerRef;
  bool _isUsingBorrowedController = false;

  Player? get player => _playerRef;
  VideoController? get controller => _videoControllerRef;

  PlaybackSession createOwnedSession() {
    final session = createSession();
    adoptOwnedSession(session);
    return session;
  }

  /// Creates a player that the caller owns until it is adopted.
  PlaybackSession createSession() {
    final player = _createPlayer();
    return PlaybackSession(
      player: player,
      controller: _createVideoController(player),
    );
  }

  void adoptOwnedSession(PlaybackSession session) {
    _playerRef = session.player;
    _videoControllerRef = session.controller;
    _isUsingBorrowedController = false;
  }

  void adoptBorrowedSession(Player player, VideoController controller) {
    _playerRef = player;
    _videoControllerRef = controller;
    _isUsingBorrowedController = true;
  }

  /// Takes lifetime ownership when the pool that lent this controller unmounts.
  /// A stale pool cannot change ownership of a replacement session.
  void takeOwnership(VideoController controller) {
    if (identical(_videoControllerRef, controller)) {
      _isUsingBorrowedController = false;
    }
  }

  Future<void> bindPlayerStreams(
    Player player, {
    required void Function() onTick,
    required void Function() onCompleted,
    required void Function(Object error) onError,
  }) async {
    await _cancelSubscriptions();

    _subscriptions.add(player.stream.playing.listen((_) => onTick()));
    _subscriptions.add(player.stream.position.listen((_) => onTick()));
    _subscriptions.add(player.stream.duration.listen((_) => onTick()));
    _subscriptions.add(
      listenToPlaybackCompletion(player.stream.completed, onCompleted),
    );
    _subscriptions.add(player.stream.buffering.listen((_) => onTick()));
    _subscriptions.add(player.stream.width.listen((_) => onTick()));
    _subscriptions.add(player.stream.height.listen((_) => onTick()));
    _subscriptions.add(player.stream.videoParams.listen((_) => onTick()));
    _subscriptions.add(
      player.stream.error.listen((error) {
        // mpv names the failing URL, which can carry the API key.
        onError(redactUrls(error));
      }),
    );
  }

  /// Releases the current playback session after [beforePlayerDispose] has
  /// detached any widgets that still render its video controller.
  ///
  /// With [inBackground], completes before the player itself is gone, so a
  /// prepared session can take over at once. [retain] receives an owned session
  /// instead, once it is detached, and becomes responsible for disposing it.
  Future<void> disposeSession({
    required bool isTestMode,
    Player? fallbackPlayer,
    bool inBackground = false,
    Future<void> Function()? beforePlayerDispose,
    void Function(PlaybackSession session)? retain,
    required void Function(String message) log,
  }) async {
    await _cancelSubscriptions();

    final prevPlayer = _playerRef ?? fallbackPlayer;
    final owned = _playerRef;
    final ownedController = _videoControllerRef;
    if (retain != null &&
        owned != null &&
        ownedController != null &&
        !_isUsingBorrowedController) {
      _playerRef = null;
      _videoControllerRef = null;
      await beforePlayerDispose?.call();
      retain(PlaybackSession(player: owned, controller: ownedController));
      return;
    }
    _playerRef = null;
    _videoControllerRef = null;

    if (isTestMode) {
      _isUsingBorrowedController = false;
      return;
    }

    if (prevPlayer != null) {
      await beforePlayerDispose?.call();
      if (_isUsingBorrowedController) {
        await prevPlayer.pause();
        log('provider paused borrowed controller instead of disposing it');
        _isUsingBorrowedController = false;
      } else {
        final disposal = prevPlayer.dispose();
        if (inBackground) {
          unawaited(
            disposal.catchError(
              (Object error) => log('provider dispose failed: $error'),
            ),
          );
        } else {
          await disposal;
        }
      }
    }
  }

  Future<void> _cancelSubscriptions() async {
    // Take them first: a stop and a disposal can overlap.
    final subscriptions = [..._subscriptions];
    _subscriptions.clear();
    for (final sub in subscriptions) {
      await sub.cancel();
    }
  }
}

class PlaybackStartupRecovery {
  const PlaybackStartupRecovery();

  Future<T> run<T>({
    required Future<T> Function(int attempt) start,
    required Future<void> Function(int attempt, Object error) onRetry,
    required bool Function() isCurrent,
    Duration retryTimeout = const Duration(seconds: 20),
    int maxAttempts = 2,
  }) async {
    Object? lastError;

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        return await start(attempt).timeout(retryTimeout);
      } catch (error, stackTrace) {
        AppLogStore.instance.addError(
          'run',
          error,
          stackTrace,
          source: 'playback_session_controller',
        );
        lastError = error;
        if (attempt >= maxAttempts - 1 || !isCurrent()) {
          rethrow;
        }
        await onRetry(attempt, error);
      }
    }

    Error.throwWithStackTrace(lastError!, StackTrace.current);
  }
}
