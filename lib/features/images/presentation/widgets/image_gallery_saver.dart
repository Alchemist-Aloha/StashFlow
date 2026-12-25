import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/data/auth/media_download.dart';
import '../../../../core/data/graphql/graphql_client.dart';
import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/utils/gal_error_message.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../domain/entities/image.dart' as entity;

/// Downloads [image] with the active media headers and stores it in the photo
/// library (or Downloads on Linux), reporting progress with snack bars.
Future<void> saveImageToGallery(
  BuildContext context,
  WidgetRef ref,
  entity.Image image,
) async {
  final imageUrl = image.paths.image ?? image.paths.preview;
  if (imageUrl == null || imageUrl.isEmpty) return;

  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(context.l10n.saving_image),
      duration: const Duration(seconds: 1),
    ),
  );

  try {
    if (kIsWeb) return;
    final headers = mediaHeadersForUrl(
      imageUrl,
      ref.read(serverUrlProvider),
      ref.read(mediaHeadersProvider),
    );

    final bool isLinux = Platform.isLinux;
    final Directory baseDir = isLinux
        ? (await getDownloadsDirectory() ?? await getTemporaryDirectory())
        : await getTemporaryDirectory();

    final dio = mediaDio();
    final response = await dio
        .get<List<int>>(
          imageUrl,
          options: Options(headers: headers, responseType: ResponseType.bytes),
        )
        .whenComplete(dio.close);

    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw Exception('Failed to download image bytes: empty response');
    }
    final contentType = response.headers.value('content-type');
    debugPrint('Downloaded ${bytes.length} bytes, Content-Type: $contentType');

    // Determine extension from Content-Type
    String extension = image.isClip
        ? image.files.first.path.split('.').last.toLowerCase()
        : (image.isGif ? 'gif' : 'jpg');
    if (!RegExp(r'^[a-z0-9]{1,10}$').hasMatch(extension)) {
      extension = image.isClip ? 'mp4' : 'jpg';
    }
    if (contentType != null) {
      if (contentType.contains('video/mp4')) {
        extension = 'mp4';
      } else if (contentType.contains('video/webm')) {
        extension = 'webm';
      } else if (contentType.contains('webp')) {
        extension = 'webp';
      } else if (contentType.contains('png')) {
        extension = 'png';
      } else if (contentType.contains('gif')) {
        extension = 'gif';
      } else if (contentType.contains('jpeg') || contentType.contains('jpg')) {
        extension = 'jpg';
      }
    }

    final name = 'stash_${image.id}.$extension';
    final savePath = '${baseDir.path}/$name';
    final file = File(savePath);
    await file.writeAsBytes(bytes);

    if (isLinux) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.common_saved_to(savePath)),
            action: SnackBarAction(
              label: context.l10n.common_show,
              onPressed: () => launchUrl(Uri.file(baseDir.path)),
            ),
          ),
        );
      }
      return;
    }

    // Check photo-library permission on platforms supported by Gal.
    bool hasPermission = await Gal.hasPermission(toAlbum: true);
    debugPrint('Gal.hasPermission(toAlbum: true): $hasPermission');
    if (!hasPermission) {
      hasPermission = await Gal.requestPermission(toAlbum: true);
      debugPrint('Gal.requestPermission(toAlbum: true): $hasPermission');
    }

    if (!hasPermission) {
      throw Exception('Gallery access denied');
    }

    try {
      debugPrint('Saving to gallery via putImage: $savePath');
      if (image.isClip) {
        await Gal.putVideo(savePath, album: 'StashFlow');
      } else {
        await Gal.putImage(savePath, album: 'StashFlow');
      }
    } finally {
      if (await file.exists()) {
        await file.delete();
        debugPrint('Cleaned up temporary file: $savePath');
      }
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saved_to_album)));
    }
  } on GalException catch (e, stackTrace) {
    AppLogStore.instance.addError(
      'saveImageToGallery',
      e,
      stackTrace,
      source: 'image_fullscreen_page',
    );
    final message = galErrorMessage(e.type);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.gallery_error(message))),
      );
    }
  } on Exception catch (e, stackTrace) {
    AppLogStore.instance.addError(
      'saveImageToGallery',
      e,
      stackTrace,
      source: 'image_fullscreen_page',
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.failed_to_save(context.requestErrorMessage(e)),
          ),
        ),
      );
    }
  }
}
