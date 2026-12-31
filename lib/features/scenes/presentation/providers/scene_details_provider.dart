import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/scene.dart';
import '../../../playback/presentation/providers/playback_queue_provider.dart';
import '../../../playback/presentation/providers/video_player_provider.dart';
import 'scene_list_provider.dart';

part 'scene_details_provider.g.dart';

/// Applies a confirmed change to every loaded copy of a scene: details, list,
/// playback queues and the player. Reloading the list instead would drop every page after the first.
final applySceneChangeProvider =
    Provider<void Function(String id, Scene Function(Scene scene) change)>(
      (ref) => (id, change) {
        if (ref.read(sceneDetailsProvider(id).exists)) {
          ref.read(sceneDetailsProvider(id).notifier).change(change);
        }
        if (ref.read(sceneListProvider.exists)) {
          ref.read(sceneListProvider.notifier).changeScene(id, change);
        }
        if (ref.read(playbackQueueProvider.exists)) {
          ref.read(playbackQueueProvider.notifier).changeScene(id, change);
        }
        if (ref.read(playerStateProvider.exists)) {
          ref.read(playerStateProvider.notifier).changeScene(id, change);
        }
      },
    );

/// The folder part of a server file [path], which may use either separator.
String? sceneParentFolder(String? path) {
  final end = path?.lastIndexOf(RegExp(r'[\\/]')) ?? -1;
  return end < 0 ? null : path!.substring(0, end);
}

@riverpod
class SceneDetails extends _$SceneDetails {
  @override
  FutureOr<Scene> build(String id) async {
    ref.keepAlive();
    final repository = ref.read(sceneRepositoryProvider);
    return repository.getSceneById(id);
  }

  /// Reloads the details and updates the scene's entry in the loaded list.
  Future<void> refresh() async {
    final next = await AsyncValue.guard(
      () => ref.read(sceneRepositoryProvider).getSceneById(id, refresh: true),
    );
    if (!ref.mounted) return;
    state = next;
    if (next case AsyncData(:final value)) {
      ref.read(applySceneChangeProvider)(id, (_) => value);
    }
  }

  /// Applies a confirmed change locally; a pending load brings its own data.
  void change(Scene Function(Scene scene) change) {
    if (state.isLoading) return;
    if (state.value case final scene?) state = AsyncData(change(scene));
  }
}
