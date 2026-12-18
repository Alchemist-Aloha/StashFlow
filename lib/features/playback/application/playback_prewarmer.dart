import 'dart:async';

import '../domain/playback_item.dart';
import '../domain/playback_queue.dart';
import '../domain/playback_source.dart';

/// Owns the single look-ahead probe. A slow URL resolution must not restart
/// a request after a new selection, a feed handoff or a stop.
final class PlaybackPrewarmer<T extends PlaybackItem> {
  PlaybackPrewarmer(this._sources, {required this.headers});

  final PlaybackSources<T> _sources;
  final Map<String, String> Function() headers;
  int _generation = 0;

  /// Pass no active ID when a feed already owns decoder preloading.
  void schedule(PlaybackQueueSnapshot<T> queue, {required String? activeId}) {
    final next = queue.successor(activeId);
    if (next == null) {
      cancel();
      return;
    }
    final generation = ++_generation;
    _sources.cancelPrewarmsExcept({next.id});
    unawaited(_probe(next, generation));
  }

  Future<void> _probe(T item, int generation) async {
    final requestHeaders = headers();
    final source = await _sources.resolve(item);
    if (generation != _generation || source == null) return;
    await _sources.prewarm(item, source.url, headers: requestHeaders);
  }

  /// Invalidate pending lookups without accessing a disposed provider scope.
  void invalidate() => _generation++;

  /// Stop both pending lookups and active network requests.
  void cancel() {
    invalidate();
    _sources.cancelPrewarmsExcept(const {});
  }
}
