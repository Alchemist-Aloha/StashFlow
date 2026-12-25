import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/data/auth/media_download.dart';
import '../../../../core/data/graphql/graphql_client.dart';
import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/data/graphql/url_resolver.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/utils/environment.dart';
import '../../../../core/utils/media_handler.dart';
import '../../../scenes/domain/entities/scene.dart';
import '../../../scenes/domain/entities/scene_title_utils.dart';
import '../../../../core/data/server_profiles/server_profiles_provider.dart';

/// Owns downloaded notification artwork until the media session ends.
///
/// [activeId] reports the scene currently owning the media session; artwork
/// for any other scene is discarded instead of published.
final class NotificationArtworkController {
  NotificationArtworkController(this.ref, this.activeId);
  final Ref ref;
  final String? Function() activeId;

  /// Published cover files stay available until the media session ends.
  ///
  /// audio_service does not expose an artwork-load acknowledgement, so
  /// deleting a previous file during a scene transition can race the native
  /// read.
  // ponytail: session-scoped temp retention; use a native load acknowledgement
  // if long sessions make temporary storage measurable.
  final Set<String> _notificationArtTempPaths = <String>{};
  int _notificationArtGeneration = 0;

  /// Fetches the scene cover image with proper auth headers and updates
  /// the system media notification via a local temp file.
  ///
  /// Android's MediaSession does not support `data:` URIs for album art,
  /// and the system notification image loader cannot supply custom HTTP
  /// headers for auth modes like Basic, Cookie, or Bearer. We work around
  /// both limitations by fetching the image in-app (with auth headers),
  /// writing it to a temp file, and passing a `file://` URI to audio_service.
  void update(Scene scene, Duration? duration) {
    final generation = ++_notificationArtGeneration;
    final screenshotUrl = scene.paths.screenshot?.trim();
    if (screenshotUrl == null || screenshotUrl.isEmpty || isTestMode) {
      mediaHandler?.updateMetadata(
        id: scene.id,
        title: scene.displayTitle,
        studio: scene.studioName,
        duration: duration,
      );
      return;
    }

    // Publish one complete item after the image is ready. This avoids sending
    // a metadata-only item that can race and clear native artwork.
    unawaited(_fetchAndUpdateArt(scene, screenshotUrl, duration, generation));
  }

  /// Deletes published temp notification art files when the session ends.
  void clear() {
    _notificationArtGeneration++;
    for (final path in _notificationArtTempPaths) {
      try {
        File(path).deleteSync();
      } on FileSystemException catch (error, stackTrace) {
        AppLogStore.instance.addError(
          'cleanupNotificationArt',
          error,
          stackTrace,
          source: 'video_player_provider',
        );
        // Best-effort cleanup; ignore failures.
      }
    }
    _notificationArtTempPaths.clear();
  }

  bool _isCurrentNotificationRequest(Scene scene, int generation) {
    return ref.mounted &&
        generation == _notificationArtGeneration &&
        activeId() == scene.id;
  }

  void _publishNotificationMetadata(
    Scene scene,
    Duration? duration,
    int generation, {
    String? thumbnailUri,
  }) {
    if (!_isCurrentNotificationRequest(scene, generation)) return;
    mediaHandler?.updateMetadata(
      id: scene.id,
      title: scene.displayTitle,
      studio: scene.studioName,
      duration: duration,
      thumbnailUri: thumbnailUri,
    );
  }

  Future<void> _fetchAndUpdateArt(
    Scene scene,
    String url,
    Duration? duration,
    int generation,
  ) async {
    File? tempFile;
    Dio? dio;
    try {
      final server = Uri.parse(ref.read(serverUrlProvider));
      final uri = Uri.tryParse(url);
      if (uri == null || !isServerOrigin(uri, server)) {
        // Auth headers must never reach another origin.
        _publishNotificationMetadata(scene, duration, generation);
        return;
      }
      final headers = ref.read(mediaHeadersProvider);
      final apiKey = ref.read(serverApiKeyProvider);

      final effectiveUrl = appendApiKey(url, apiKey.trim(), server: server);

      dio = mediaDio(
        profile: ref.read(activeProfileProvider),
        options: BaseOptions(
          headers: headers,
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 10),
          connectTimeout: const Duration(seconds: 5),
        ),
      );

      final response = await dio.getUri<List<int>>(Uri.parse(effectiveUrl));
      if (response.statusCode != 200 || response.data is! List<int>) {
        AppLogStore.instance.add(
          'Failed to fetch scene cover for notification: '
          'status=${response.statusCode}',
          source: 'player_provider',
        );
        _publishNotificationMetadata(scene, duration, generation);
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final downloadedFile = File(
        '${tempDir.path}/stash_notification_art_${scene.id}_'
        '${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      tempFile = downloadedFile;

      await downloadedFile.writeAsBytes(response.data as List<int>);
      if (!_isCurrentNotificationRequest(scene, generation)) {
        try {
          await downloadedFile.delete();
        } on FileSystemException catch (error, stackTrace) {
          AppLogStore.instance.addError(
            'fetchAndUpdateArt',
            error,
            stackTrace,
            source: 'video_player_provider',
          );
          // Best-effort cleanup for stale downloads.
        }
        return;
      }

      _notificationArtTempPaths.add(downloadedFile.path);
      _publishNotificationMetadata(
        scene,
        duration,
        generation,
        thumbnailUri: Uri.file(downloadedFile.path).toString(),
      );
      return;
    } on Object catch (e) {
      // Playback recovery must also handle non-Exception plugin failures.
      if (tempFile != null) {
        try {
          await tempFile.delete();
        } on FileSystemException catch (error, stackTrace) {
          AppLogStore.instance.addError(
            'fetchAndUpdateArt',
            error,
            stackTrace,
            source: 'video_player_provider',
          );
          // Best-effort cleanup; ignore failures.
        }
      }
      AppLogStore.instance.add(
        'Failed to fetch scene cover for notification: ${e.runtimeType}',
        source: 'player_provider',
      );
      _publishNotificationMetadata(scene, duration, generation);
    } finally {
      dio?.close();
    }
  }
}
