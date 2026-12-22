import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/graphql/graphql_client.dart';
import '../../../../core/data/graphql/url_resolver.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../playback/domain/playback_activity.dart';
import '../../../playback/domain/playback_source.dart';
import '../../data/repositories/graphql_scene_repository.dart';
import '../../data/repositories/stream_prewarmer.dart';
import '../../data/repositories/stream_resolver.dart';
import '../../domain/entities/scene.dart';
import '../../domain/entities/scene_title_utils.dart';
import 'scene_details_provider.dart';
import 'scene_list_provider.dart';
import 'scene_playback_position_provider.dart';

/// Binds the player's activity events to the active library and its views.
final class ScenePlaybackActivity implements PlaybackActivity {
  ScenePlaybackActivity(this._ref) {
    // The final save runs during owner disposal, where reading a provider is
    // invalid. Follow profile changes and drop the old repository on errors.
    _ref.listen(
      sceneRepositoryProvider,
      (_, next) => _repository = next,
      onError: (_, _) => _repository = null,
      fireImmediately: true,
    );
  }

  final Ref _ref;
  GraphQLSceneRepository? _repository;

  @override
  Future<void> incrementPlayCount(String id) async {
    await _repository?.incrementScenePlayCount(id);
    _changeDetails(
      id,
      (scene) => scene.copyWith(
        playCount: scene.playCount + 1,
        lastPlayedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  @override
  Future<void> save(
    String id,
    double resumeSeconds,
    double playedSeconds,
  ) async {
    await _repository?.saveSceneActivity(
      id,
      resumeTime: resumeSeconds,
      playDuration: playedSeconds,
    );
    _changeDetails(
      id,
      (scene) => scene.copyWith(
        resumeTime: resumeSeconds,
        playDuration: (scene.playDuration ?? 0) + playedSeconds,
      ),
    );
  }

  /// The mutations return no scene, so mirror what they saved.
  void _changeDetails(String id, Scene Function(Scene scene) change) {
    if (_ref.mounted && _ref.read(sceneDetailsProvider(id).exists)) {
      _ref.read(sceneDetailsProvider(id).notifier).change(change);
    }
  }

  @override
  void updatePosition(String id, Duration position) =>
      _ref.read(scenePlaybackPositionProvider(id).notifier).update(position);

  @override
  void removeDeleted(Set<String> ids) {
    if (_ref.read(sceneListProvider.exists)) {
      _ref.read(sceneListProvider.notifier).removeDeletedScenes(ids);
    }
  }
}

/// Maps a scene to the user's preferred stream and authenticated subtitle.
final class ScenePlaybackSources implements PlaybackSources<Scene> {
  ScenePlaybackSources(this._ref);
  final Ref _ref;

  @override
  Future<PlaybackSource?> resolve(Scene item) =>
      _ref.read(streamResolverProvider)(item);

  @override
  String? subtitleUrl(Scene item, String languageCode, String? captionType) =>
      resolveSceneSubtitleUrl(
        paths: item.paths,
        languageCode: languageCode,
        captionType: captionType,
        apiKey: _ref.read(serverApiKeyProvider),
        server: Uri.parse(_ref.read(serverUrlProvider)),
      );

  @override
  String displayTitle(Scene item) => item.displayTitle;

  @override
  Duration? duration(Scene item) => sceneFileDuration(item);

  @override
  Future<void> prewarm(
    Scene item,
    String url, {
    Map<String, String>? headers,
  }) => _ref
      .read(streamPrewarmerProvider.notifier)
      .prewarm(item, url, headers: headers);

  @override
  void cancelPrewarmsExcept(Set<String> itemIds) =>
      _ref.read(streamPrewarmerProvider.notifier).cancelAllExcept(itemIds);
}

/// Builds the authenticated external subtitle URL for a scene caption.
String? resolveSceneSubtitleUrl({
  required ScenePaths paths,
  required String languageCode,
  required Uri server,
  String? captionType,
  String apiKey = '',
}) {
  if (languageCode == 'none') return null;
  final captionPath = paths.caption?.trim() ?? '';
  final vttPath = paths.vtt?.trim() ?? '';
  if (captionPath.isEmpty) {
    return vttPath.isEmpty
        ? null
        : appendApiKey(vttPath, apiKey, server: server);
  }
  final uri = Uri.parse(captionPath);
  final query = Map<String, String>.from(uri.queryParameters);
  if (languageCode.isNotEmpty) query['lang'] = languageCode;
  if (captionType?.isNotEmpty ?? false) query['type'] = captionType!;
  return appendApiKey(
    uri.replace(queryParameters: query).toString(),
    apiKey,
    server: server,
  );
}

/// Owns the details route used by queue changes and fullscreen exit.
abstract final class ScenePlaybackNavigation {
  static String detailsPath(String id) => '/scenes/scene/$id';

  /// Pushed pages can leave the reported URL at the tab root. Inspect the
  /// router's actual top page before replacing an existing details route.
  static void syncBackground(BuildContext context, String id) {
    final router = GoRouter.of(context);
    final segments = router.state.uri.pathSegments;
    if ((segments.length >= 3 &&
            segments[0] == 'scenes' &&
            segments[1] == 'scene' &&
            segments[2] == id) ||
        (segments.length >= 2 && segments[0] == 'scene' && segments[1] == id)) {
      return;
    }
    AppLogStore.instance.add(
      'PlayerState: syncing background to scene $id',
      source: 'player_provider',
    );
    router.go(detailsPath(id));
  }
}
