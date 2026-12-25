import 'dart:async';

import '../../../../core/utils/app_log_store.dart';
import '../../domain/playback_item.dart';
import '../../domain/playback_source.dart';
import 'playback_session_controller.dart';

/// A paused player that already opened an item's stream.
final class PreloadedPlayback {
  PreloadedPlayback._(this.session, this.opened, this.loadMs);

  final PlaybackSession session;

  /// Completes once the open command finished; fails if it did not.
  final Future<void> opened;

  /// How long the stream took to load, or null while it is still loading.
  final int? loadMs;
}

/// Owns one paused player for a neighbour in the queue, either opened ahead or
/// kept from when that item played.
///
/// Whoever [take]s it owns its player. Until then this class disposes it when
/// the target changes, the stream fails or playback stops.
final class PlaybackPreloader<T extends PlaybackItem> {
  PlaybackPreloader(
    this._sources, {
    required this.createSession,
    required this.open,
    required this.startOf,
    required this.settings,
  });

  final PlaybackSources<T> _sources;
  final PlaybackSession Function() createSession;
  final Future<void> Function(
    PlaybackSession session,
    T item,
    PlaybackSource source,
    Duration? start,
  )
  open;
  final Duration? Function(T item) startOf;

  /// Fingerprint of the player settings that only apply to a new player.
  final String Function() settings;

  _Preload? _current;

  /// The item already attempted. A failed one keeps its place, so it is not
  /// retried on every playback tick.
  String? get itemId => _current?.itemId;

  /// Whether a lookup or a stream is still on its way.
  bool get isLoading => _current?.loading ?? false;

  /// Opens [item] unless its stream is a transcode: that would run on the
  /// server alongside the current one.
  Future<void> start(T item) async {
    cancel();
    final preload = _current = _Preload(item.id);
    try {
      final source = await _sources.resolve(item);
      if (!identical(_current, preload) ||
          source == null ||
          streamSourceKind(source.url) != 'direct') {
        preload.loading = false;
        return;
      }
      final start = startOf(item);
      final session = createSession();
      preload
        ..session = session
        ..url = source.url
        ..start = start
        ..settings = settings();
      preload.subscriptions.add(
        session.player.stream.duration.listen((duration) {
          if (duration > Duration.zero) {
            preload
              ..loading = false
              ..loadMs ??= preload.clock.elapsedMilliseconds;
          }
        }),
      );
      await _watch(preload, open(session, item, source, start));
    } on Object catch (error) {
      // Playback recovery must also handle non-Exception plugin failures.
      _fail(preload, error.runtimeType);
    }
  }

  /// Takes over [session], which just played [itemId] from [url]. [park] pauses
  /// it at [start], where the item resumes.
  Future<void> keep(
    String itemId,
    PlaybackSession session, {
    required String url,
    required String settings,
    required Duration? start,
    required Future<void> Function(PlaybackSession session, Duration? start)
    park,
  }) async {
    cancel();
    final preload = _current = _Preload(itemId)
      ..session = session
      ..url = url
      ..start = start
      ..settings = settings
      ..loading = false
      ..loadMs = 0;
    try {
      await _watch(preload, park(session, start));
    } on Object catch (error) {
      // Playback recovery must also handle non-Exception plugin failures.
      _fail(preload, error.runtimeType);
    }
  }

  Future<void> _watch(_Preload preload, Future<void> opened) {
    preload.subscriptions.add(
      preload.session!.player.stream.error.listen(
        (_) => _fail(preload, 'stream'),
      ),
    );
    return preload.opened = opened;
  }

  /// Hands over the preload if it matches this start exactly. Anything else is
  /// dropped, so it cannot compete with the stream that opens instead.
  PreloadedPlayback? take(
    String itemId, {
    required String url,
    required Duration? start,
  }) {
    final preload = _current;
    final session = preload?.session;
    if (preload == null ||
        session == null ||
        preload.opened == null ||
        preload.itemId != itemId ||
        preload.url != url ||
        preload.start != start ||
        preload.settings != settings()) {
      cancel();
      return null;
    }
    _current = null;
    preload.stopListening();
    return PreloadedPlayback._(session, preload.opened!, preload.loadMs);
  }

  /// Drops the preload; the next eligible tick may start another.
  void cancel() {
    final preload = _current;
    _current = null;
    preload?.release();
  }

  /// Frees the player without trying this item again.
  void giveUp() => _current?.release();

  void _fail(_Preload preload, Object reason) {
    // A taken preload belongs to the player, which has its own recovery.
    if (!identical(_current, preload)) return;
    AppLogStore.instance.add(
      'preload failed item=${preload.itemId} reason=$reason',
      source: 'playback_preloader',
    );
    preload.release();
  }
}

class _Preload {
  _Preload(this.itemId);

  final String itemId;
  final clock = Stopwatch()..start();
  final subscriptions = <StreamSubscription<Object?>>[];
  PlaybackSession? session;
  Future<void>? opened;
  String? url;
  Duration? start;
  String? settings;
  int? loadMs;
  bool loading = true;

  void stopListening() {
    for (final subscription in subscriptions) {
      unawaited(subscription.cancel());
    }
    subscriptions.clear();
  }

  void release() {
    loading = false;
    stopListening();
    final player = session?.player;
    session = null;
    if (player != null) {
      unawaited(
        player.dispose().catchError(
          (Object error, StackTrace stackTrace) =>
              AppLogStore.instance.addError(
                'releasePreload',
                error,
                stackTrace,
                source: 'playback_preloader',
              ),
        ),
      );
    }
  }
}
