import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../scenes/domain/entities/scene.dart';
import '../../domain/playback_queue.dart';
import '../../../../core/utils/app_log_store.dart';

part 'playback_queue_provider.g.dart';

class PlaybackQueueIds {
  const PlaybackQueueIds._();

  static const main = 'main-scenes';

  static String sceneMoreFromStudio({
    required String sceneId,
    required String studioId,
  }) {
    return 'scene:$sceneId:more-from-studio:$studioId';
  }

  static String sceneMoreFromPerformer({
    required String sceneId,
    required String performerId,
  }) {
    return 'scene:$sceneId:more-from-performer:$performerId';
  }

  static String sceneMoreFromFolder(String sceneId) =>
      'scene:$sceneId:more-from-folder';

  static String galleryScenes(String galleryId) => 'gallery:$galleryId:scenes';

  static String studioStrip(String studioId) => 'studio:$studioId:strip';

  static String performerStrip(String performerId) =>
      'performer:$performerId:strip';

  static String tagStrip(String tagId) => 'tag:$tagId:strip';

  static String groupStrip(String groupId) => 'group:$groupId:strip';

  static String studioMedia(String studioId) => 'studio:$studioId:media';

  static String performerMedia(String performerId) =>
      'performer:$performerId:media';

  static String tagMedia(String tagId) => 'tag:$tagId:media';

  static String groupMedia(String groupId) => 'group:$groupId:media';

  /// The path is encoded because it may contain the ID's `:` separator.
  static String folderMedia(String folder) =>
      'folder:${Uri.encodeComponent(folder)}:media';
}

/// Represents the current state of the playback queue.
class PlaybackQueueState {
  final String activeQueueId;

  final Map<String, PlaybackQueueSnapshot<Scene>> queues;

  PlaybackQueueState({
    List<Scene> sequence = const [],
    int currentIndex = -1,
    this.activeQueueId = PlaybackQueueIds.main,
    Map<String, PlaybackQueueSnapshot<Scene>>? queues,
  }) : queues =
           queues ??
           {
             activeQueueId: PlaybackQueueSnapshot<Scene>(
               sequence: sequence,
               currentIndex: currentIndex,
             ),
           };

  PlaybackQueueSnapshot<Scene> get activeQueue =>
      queues[activeQueueId] ?? const PlaybackQueueSnapshot<Scene>();

  /// The list of scenes in the current active playback sequence.
  List<Scene> get sequence => activeQueue.sequence;

  /// The index of the currently active scene within [sequence].
  /// A value of -1 indicates no scene is currently selected or active.
  int get currentIndex => activeQueue.currentIndex;

  PlaybackQueueState copyWith({
    List<Scene>? sequence,
    int? currentIndex,
    String? activeQueueId,
    Map<String, PlaybackQueueSnapshot<Scene>>? queues,
  }) {
    final nextActiveQueueId = activeQueueId ?? this.activeQueueId;
    final nextQueues = Map<String, PlaybackQueueSnapshot<Scene>>.from(
      queues ?? this.queues,
    );

    if (sequence != null || currentIndex != null) {
      final existing =
          nextQueues[nextActiveQueueId] ?? const PlaybackQueueSnapshot<Scene>();
      nextQueues[nextActiveQueueId] = existing.copyWith(
        sequence: sequence,
        currentIndex: currentIndex,
      );
    }

    return PlaybackQueueState(
      activeQueueId: nextActiveQueueId,
      queues: nextQueues,
    );
  }
}

/// A notifier that manages the sequence of scenes for continuous playback.
///
/// This provider is marked as `keepAlive: true` to ensure that the playback
/// sequence is preserved across navigation transitions (e.g., between
/// Grid view, TikTok view, and Scene Details).
///
/// It acts as the single source of truth for "Next" and "Previous" navigation
/// within a given context (like the main scene list).
@Riverpod(keepAlive: true)
class PlaybackQueue extends _$PlaybackQueue {
  @override
  PlaybackQueueState build() {
    AppLogStore.instance.add(
      'PlaybackQueue build: initializing fresh state',
      source: 'playback_queue',
    );
    return PlaybackQueueState();
  }

  /// Replaces a queue's sequence and selects [initialIndex].
  ///
  /// An [initialIndex] of -1 is a refresh of the same list: it keeps the
  /// selected scene by ID, see [PlaybackQueueSnapshot.refreshed].
  void setSequence(
    List<Scene> scenes,
    int initialIndex, {
    String? queueId,
    bool activate = true,
  }) {
    final targetQueueId = queueId ?? state.activeQueueId;
    final previous =
        state.queues[targetQueueId] ?? const PlaybackQueueSnapshot<Scene>();
    final next = initialIndex == -1
        ? previous.refreshed(scenes)
        : PlaybackQueueSnapshot<Scene>(
            sequence: scenes,
            currentIndex: initialIndex,
          );

    AppLogStore.instance.add(
      'PlaybackQueue setSequence: queue=$targetQueueId scenes=${scenes.length}, initialIndex=$initialIndex, previous=(index=${previous.currentIndex}, seqLen=${previous.sequence.length}), next=(index=${next.currentIndex}, seqLen=${next.sequence.length}), activate=$activate',
      source: 'playback_queue',
    );
    state = state.copyWith(
      activeQueueId: activate ? targetQueueId : null,
      queues: {...state.queues, targetQueueId: next},
    );
  }

  /// Returns to the retained queue that supplied [sceneId], so replaying an
  /// earlier scene does not continue in a later scene's queue. Scenes that no
  /// queue has selected, such as random ones, leave the active queue alone.
  void activateQueueForScene(String sceneId) {
    if (state.activeQueue.indexOf(sceneId) >= 0) return;
    for (final MapEntry(key: queueId, value: queue)
        in state.queues.entries.toList().reversed) {
      final index = queue.currentIndex;
      if (index < 0 || index >= queue.sequence.length) continue;
      if (queue.sequence[index].id != sceneId) continue;
      state = state.copyWith(activeQueueId: queueId);
      return;
    }
  }

  /// Selects [sceneId] in [scenes], the list it was picked from.
  void setSequenceForScene(String queueId, List<Scene> scenes, String sceneId) {
    final index = scenes.indexWhere((scene) => scene.id == sceneId);
    if (index == -1) return;
    setSequence(scenes, index, queueId: queueId);
  }

  /// Explicitly sets the current index in the queue.
  /// Typically called when a user selects a specific scene from a list.
  void setIndex(int index, {bool notify = true, String? queueId}) {
    final targetQueueId = queueId ?? state.activeQueueId;
    final targetQueue =
        state.queues[targetQueueId] ?? const PlaybackQueueSnapshot<Scene>();

    AppLogStore.instance.add(
      'PlaybackQueue setIndex: queue=$targetQueueId $index (current=${targetQueue.currentIndex}, total=${targetQueue.sequence.length}, notify=$notify)',
      source: 'playback_queue',
    );
    if (index >= 0 && index < targetQueue.sequence.length) {
      final nextQueues = Map<String, PlaybackQueueSnapshot<Scene>>.from(
        state.queues,
      );
      nextQueues[targetQueueId] = targetQueue.copyWith(currentIndex: index);
      state = state.copyWith(activeQueueId: targetQueueId, queues: nextQueues);
    }
  }

  /// Synchronizes the queue index by finding a scene ID within the current sequence.
  /// Useful for recovering state after a deep link or app restart.
  void findAndSetIndex(String sceneId, {String? queueId}) {
    if (sceneId.isEmpty) return;
    final targetQueueId = queueId ?? state.activeQueueId;
    final targetQueue =
        state.queues[targetQueueId] ?? const PlaybackQueueSnapshot<Scene>();
    final index = targetQueue.sequence.indexWhere((s) => s.id == sceneId);
    AppLogStore.instance.add(
      'PlaybackQueue findAndSetIndex: queue=$targetQueueId sceneId=$sceneId, found at index $index',
      source: 'playback_queue',
    );
    if (index != -1) {
      final nextQueues = Map<String, PlaybackQueueSnapshot<Scene>>.from(
        state.queues,
      );
      nextQueues[targetQueueId] = targetQueue.copyWith(currentIndex: index);
      state = state.copyWith(queues: nextQueues);
    }
  }

  /// Replaces a scene's copies in every retained queue, keeping their order.
  void changeScene(String id, Scene Function(Scene scene) change) {
    final queues = {
      for (final MapEntry(:key, value: queue) in state.queues.entries)
        if (queue.sequence.any((scene) => scene.id == id))
          key: queue.copyWith(
            sequence: [
              for (final scene in queue.sequence)
                scene.id == id ? change(scene) : scene,
            ],
          ),
    };
    if (queues.isEmpty) return;
    state = state.copyWith(queues: {...state.queues, ...queues});
  }

  /// Removes confirmed deletions from every retained playback queue.
  ///
  /// If the current item was removed, keep the nearest surviving previous
  /// item selected until playback explicitly commits a successor.
  void removeScenes(Set<String> sceneIds) {
    if (sceneIds.isEmpty) return;

    Map<String, PlaybackQueueSnapshot<Scene>>? nextQueues;
    for (final entry in state.queues.entries) {
      final next = entry.value.without(sceneIds);
      if (identical(next, entry.value)) continue;
      AppLogStore.instance.add(
        'PlaybackQueue removeScenes: queue=${entry.key} scenes=$sceneIds nextIndex=${next.currentIndex} nextLen=${next.sequence.length}',
        source: 'playback_queue',
      );
      (nextQueues ??= Map.of(state.queues))[entry.key] = next;
    }
    if (nextQueues != null) {
      state = PlaybackQueueState(
        activeQueueId: state.activeQueueId,
        queues: nextQueues,
      );
    }
  }
}
