import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_log_store.dart';
import '../../../core/utils/l10n_extensions.dart';
import '../data/repositories/graphql_scene_repository.dart';
import '../domain/entities/scene.dart';
import 'providers/scene_details_provider.dart';
import 'providers/scene_list_provider.dart';

/// Saves a 0–100 rating and shows it wherever the scene is loaded.
///
/// Like [addSceneO], reports a failure itself and returns whether it was saved.
Future<bool> rateScene(BuildContext context, String sceneId, int rating) =>
    _save(
      context,
      sceneId,
      (repository) => repository.updateSceneRating(sceneId, rating),
      (scene) => scene.copyWith(rating100: rating),
      context.l10n.details_failed_update_rating,
    );

/// Adds one to the scene's O-count.
Future<bool> addSceneO(BuildContext context, String sceneId) => _save(
  context,
  sceneId,
  (repository) => repository.incrementSceneOCounter(sceneId),
  (scene) => scene.copyWith(oCounter: scene.oCounter + 1),
  context.l10n.details_failed_increment_o_count,
);

Future<bool> _save(
  BuildContext context,
  String sceneId,
  Future<void> Function(GraphQLSceneRepository repository) request,
  Scene Function(Scene scene) change,
  String Function(String error) failure,
) async {
  // The control may be gone, for example after leaving fullscreen, before the
  // server answers.
  final container = ProviderScope.containerOf(context, listen: false);
  final repository = container.read(sceneRepositoryProvider);
  try {
    await request(repository);
    // Another server's scenes reuse the same IDs.
    if (identical(container.read(sceneRepositoryProvider), repository)) {
      container.read(applySceneChangeProvider)(sceneId, change);
    }
    return true;
  } on Exception catch (error, stackTrace) {
    AppLogStore.instance.addError(
      'save scene feedback',
      error,
      stackTrace,
      source: 'scene_feedback',
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure(context.requestErrorMessage(error)))),
      );
    }
    return false;
  }
}
