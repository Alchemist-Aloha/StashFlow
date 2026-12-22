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

  /// The position of [id], preferring the selection when an item is repeated.
  int indexOf(String? id) {
    if (id == null) return -1;
    if (currentIndex >= 0 &&
        currentIndex < sequence.length &&
        sequence[currentIndex].id == id) {
      return currentIndex;
    }
    return sequence.indexWhere((item) => item.id == id);
  }

  /// The item [delta] steps from the one playing. An item played from outside
  /// this queue, such as a random scene, continues from the selection.
  T? adjacent(String? activeId, int delta) {
    var index = indexOf(activeId);
    if (index < 0) index = currentIndex;
    if (index < 0 || index >= sequence.length) return null;
    final target = index + delta;
    return target < 0 || target >= sequence.length ? null : sequence[target];
  }

  /// Replaces the items with a reloaded list, keeping the selection by ID.
  ///
  /// Reloading a paged list returns only its first pages. If the selection lies
  /// past them and they are otherwise unchanged, the loaded tail is kept so
  /// previous/next still work there.
  PlaybackQueueSnapshot<T> refreshed(List<T> items) {
    if (currentIndex < 0 || currentIndex >= sequence.length) {
      return PlaybackQueueSnapshot<T>(sequence: items);
    }
    final selectedId = sequence[currentIndex].id;
    final index = items.indexWhere((item) => item.id == selectedId);
    var unchanged = items.isNotEmpty && currentIndex >= items.length;
    for (var i = 0; unchanged && i < items.length; i++) {
      unchanged = items[i].id == sequence[i].id;
    }
    if (index < 0 && unchanged) {
      return copyWith(sequence: [...items, ...sequence.skip(items.length)]);
    }
    return PlaybackQueueSnapshot<T>(sequence: items, currentIndex: index);
  }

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
    final index = indexOf(activeId);
    if (index < 0) return null;
    for (var i = index + 1; i < sequence.length; i++) {
      final item = sequence[i];
      if (!excluding.contains(item.id)) return item;
    }
    return null;
  }
}
