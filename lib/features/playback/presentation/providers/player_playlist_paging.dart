import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../scenes/presentation/providers/entity_media_filter_scope.dart';
import 'playback_queue_provider.dart';
import '../../../scenes/presentation/providers/scene_list_provider.dart';

enum PlaylistPagingKind {
  none,
  main,
  performerMedia,
  studioMedia,
  tagMedia,
  groupMedia,
  folderMedia,
}

class PlaylistPagingTarget {
  const PlaylistPagingTarget(this.kind, {this.entityId});

  const PlaylistPagingTarget.none() : this(PlaylistPagingKind.none);

  final PlaylistPagingKind kind;
  final String? entityId;

  bool get supportsPaging => kind != PlaylistPagingKind.none;
}

PlaylistPagingTarget playlistPagingTargetForQueueId(String queueId) {
  if (queueId == PlaybackQueueIds.main) {
    return const PlaylistPagingTarget(PlaylistPagingKind.main);
  }

  final parts = queueId.split(':');
  if (parts.length != 3 || parts[2] != 'media') {
    return const PlaylistPagingTarget.none();
  }

  return switch (parts[0]) {
    'performer' => PlaylistPagingTarget(
      PlaylistPagingKind.performerMedia,
      entityId: parts[1],
    ),
    'studio' => PlaylistPagingTarget(
      PlaylistPagingKind.studioMedia,
      entityId: parts[1],
    ),
    'tag' => PlaylistPagingTarget(
      PlaylistPagingKind.tagMedia,
      entityId: parts[1],
    ),
    'group' => PlaylistPagingTarget(
      PlaylistPagingKind.groupMedia,
      entityId: parts[1],
    ),
    'folder' => PlaylistPagingTarget(
      PlaylistPagingKind.folderMedia,
      entityId: Uri.decodeComponent(parts[1]),
    ),
    _ => const PlaylistPagingTarget.none(),
  };
}

/// Loads the next page of the list behind a queue, which extends the queue.
/// Completes with whether the list grew; failures propagate to the caller.
final playlistPageLoaderProvider =
    Provider<Future<bool> Function(String queueId)>(
      (ref) => (queueId) {
        final target = playlistPagingTargetForQueueId(queueId);
        final entityId = target.entityId ?? '';
        return switch (target.kind) {
          PlaylistPagingKind.none => Future.value(false),
          PlaylistPagingKind.main => _loadMainNextPage(ref),
          PlaylistPagingKind.performerMedia => _loadEntityNextPage(
            ref,
            EntityMediaFilterKind.performer,
            entityId,
          ),
          PlaylistPagingKind.studioMedia => _loadEntityNextPage(
            ref,
            EntityMediaFilterKind.studio,
            entityId,
          ),
          PlaylistPagingKind.tagMedia => _loadEntityNextPage(
            ref,
            EntityMediaFilterKind.tag,
            entityId,
          ),
          PlaylistPagingKind.groupMedia => _loadEntityNextPage(
            ref,
            EntityMediaFilterKind.group,
            entityId,
          ),
          PlaylistPagingKind.folderMedia => _loadEntityNextPage(
            ref,
            EntityMediaFilterKind.folder,
            entityId,
          ),
        };
      },
    );

Future<bool> _loadMainNextPage(Ref ref) async {
  final before = ref.read(sceneListProvider).value?.length ?? 0;
  await ref.read(sceneListProvider.notifier).fetchNextPage();
  return ref.mounted &&
      (ref.read(sceneListProvider).value?.length ?? 0) > before;
}

Future<bool> _loadEntityNextPage(
  Ref ref,
  EntityMediaFilterKind kind,
  String entityId,
) async {
  final grid = entityMediaGridProvider(kind, entityId);
  if (entityId.isEmpty) return false;
  final before = ref.read(grid).value?.length ?? 0;
  await ref.read(grid.notifier).fetchNextPage();
  return ref.mounted && (ref.read(grid).value?.length ?? 0) > before;
}
