import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/scene.dart';
import 'scene_list_provider.dart';

part 'scene_details_provider.g.dart';

/// Applies a confirmed change to the loaded details and list copies of a
/// scene. Reloading the list instead would drop every page after the first.
final applySceneChangeProvider =
    Provider<void Function(String id, Scene Function(Scene scene) change)>(
      (ref) => (id, change) {
        if (ref.read(sceneDetailsProvider(id).exists)) {
          ref.read(sceneDetailsProvider(id).notifier).change(change);
        }
        if (ref.read(sceneListProvider.exists)) {
          ref.read(sceneListProvider.notifier).changeScene(id, change);
        }
      },
    );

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
