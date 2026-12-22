import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/app_log_store.dart';
import '../../../core/utils/l10n_extensions.dart';
import '../domain/entities/scene.dart';
import 'providers/scene_list_provider.dart';

/// Owns the scene details route: building, recognizing and opening it.
abstract final class SceneNavigation {
  static const _startParameter = 't';

  /// The details location, optionally starting playback at [start] seconds.
  static String detailsPath(String id, {double? start}) =>
      '/scenes/scene/$id${start == null ? '' : '?$_startParameter=$start'}';

  /// Opens a scene the user picked, which starts its playback.
  static Future<void> open(BuildContext context, String id, {double? start}) =>
      GoRouter.of(context)
          .push<void>(detailsPath(id, start: start), extra: true);

  /// The scene that [uri] or one of its child pages belongs to, if any.
  /// `/scene/:id` is the top-level alias used by tools and old links.
  static String? sceneIdOf(Uri uri) => switch (uri.pathSegments) {
    ['scenes', 'scene', final id, ...] || ['scene', final id, ...] => id,
    _ => null,
  };

  /// Whether [uri] is the details page itself rather than a page above it.
  static bool isDetails(Uri uri) => switch (uri.pathSegments) {
    ['scenes', 'scene', _] || ['scene', _] => true,
    _ => false,
  };

  /// The start position requested by [uri]; malformed values are ignored.
  static Duration? startPositionOf(Uri uri) {
    final seconds = double.tryParse(uri.queryParameters[_startParameter] ?? '');
    if (seconds == null || !seconds.isFinite || seconds < 0) return null;
    return Duration(milliseconds: (seconds * 1000).round());
  }

  /// Leaves the details page, also when a direct link left no history.
  static void back(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    if (router.canPop()) {
      router.pop();
    } else {
      router.go('/scenes');
    }
  }

  /// Pushed pages can leave the reported URL at the tab root. Inspect the
  /// router's actual top page before replacing an existing details route.
  static void syncBackground(BuildContext context, String id) {
    final router = GoRouter.of(context);
    if (sceneIdOf(router.state.uri) == id) return;
    AppLogStore.instance.add(
      'SceneNavigation: syncing background to scene $id',
      source: 'scene_navigation',
    );
    router.go(detailsPath(id));
  }
}

final sceneRandomNavigationProvider = Provider(SceneRandomNavigation.new);

/// Opens random scenes for every surface, one request at a time.
class SceneRandomNavigation {
  SceneRandomNavigation(this._ref);

  final Ref _ref;
  bool _busy = false;

  /// The scene opened last, so its page need not wait to load it again.
  Scene? lastOpened;

  /// Returns the opened scene, or null when none was opened. An empty result
  /// or a failed request is reported to the user.
  Future<Scene?> open(BuildContext context, {String? excludeSceneId}) async {
    if (_busy) return null;
    _busy = true;
    try {
      final scene = await _ref
          .read(sceneListProvider.notifier)
          .getRandomScene(excludeSceneId: excludeSceneId);
      if (!context.mounted) return null;
      if (scene == null) {
        _showMessage(context, context.l10n.scenes_no_random);
        return null;
      }
      lastOpened = scene;
      unawaited(SceneNavigation.open(context, scene.id));
      return scene;
    } on Object catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'openRandomScene',
        error,
        stackTrace,
        source: 'scene_navigation',
      );
      if (context.mounted) {
        _showMessage(context, context.requestErrorMessage(error));
      }
      return null;
    } finally {
      _busy = false;
    }
  }

  void _showMessage(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
}
