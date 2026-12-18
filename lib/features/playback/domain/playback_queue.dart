import 'playback_item.dart';

/// A retained queue and its committed selection. During a transition, the
/// actual playing item may already differ from [currentIndex].
final class PlaybackQueueSnapshot<T extends PlaybackItem> {
  const PlaybackQueueSnapshot({
    this.sequence = const [],
    this.currentIndex = -1,
  });

  final List<T> sequence;
  final int currentIndex;

  PlaybackQueueSnapshot<T> copyWith({List<T>? sequence, int? currentIndex}) =>
      PlaybackQueueSnapshot<T>(
        sequence: sequence ?? this.sequence,
        currentIndex: currentIndex ?? this.currentIndex,
      );

  /// Drop deleted items without accidentally committing their successor.
  /// If the selection was deleted, keep the nearest previous survivor selected
  /// until the next playable item has actually started.
  PlaybackQueueSnapshot<T> without(Set<String> ids) {
    if (ids.isEmpty || !sequence.any((item) => ids.contains(item.id))) {
      return this;
    }
    final remaining = sequence
        .where((item) => !ids.contains(item.id))
        .toList(growable: false);
    if (remaining.isEmpty || currentIndex < 0) {
      return PlaybackQueueSnapshot<T>(sequence: remaining);
    }
    final removedSelection =
        currentIndex < sequence.length &&
        ids.contains(sequence[currentIndex].id);
    final before = sequence
        .take(currentIndex)
        .where((item) => !ids.contains(item.id))
        .length;
    return PlaybackQueueSnapshot<T>(
      sequence: remaining,
      currentIndex: (removedSelection ? before - 1 : before).clamp(
        0,
        remaining.length - 1,
      ),
    );
  }

  /// Finds the next surviving item from the actual playback position, not a
  /// stale committed index. Absence from this queue never implies item zero.
  T? successor(String? activeId, {Set<String> excluding = const {}}) {
    if (activeId == null) return null;
    var index = currentIndex;
    if (index < 0 ||
        index >= sequence.length ||
        sequence[index].id != activeId) {
      index = sequence.indexWhere((item) => item.id == activeId);
    }
    if (index < 0) return null;
    for (var i = index + 1; i < sequence.length; i++) {
      final item = sequence[i];
      if (!excluding.contains(item.id)) return item;
    }
    return null;
  }
}
