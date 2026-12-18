import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/data/auth/media_download.dart';
import '../../../../core/data/graphql/graphql_client.dart';
import '../../../../core/presentation/widgets/stash_image.dart';
import '../../domain/entities/image.dart' as entity;

/// Keeps the previous and next images decoded, beyond the image cache's byte
/// budget, so paging either way shows them without a decode. Call [dispose]
/// when the viewer closes.
class ImageNeighbourCache {
  /// RGBA bytes the pinned neighbours may hold together (about two 8 MP
  /// images); unknown dimensions count as zero.
  static const _decodeBudgetBytes = 64 * 1024 * 1024;

  final Map<String, (ImageStream, ImageStreamListener)> _pinned = {};

  /// Pins the direct neighbours of [index] decoded and warms nearby files.
  void update(
    BuildContext context,
    WidgetRef ref,
    List<entity.Image> items,
    int index,
    Map<String, String> headers,
  ) {
    _keepNeighboursDecoded(context, ref, items, index, headers);
    if (kIsWeb) return;

    // Warm raw files on disk; only the direct neighbours are decoded.
    final serverUrl = ref.read(serverUrlProvider);
    for (final i in [index + 1, index + 2, index - 1]) {
      if (i < 0 || i >= items.length || items[i].isClip) continue;
      final url = items[i].paths.image ?? items[i].paths.preview;
      if (url == null || url.isEmpty) continue;
      StashImage.cacheManager
          .getFileStream(
            url,
            headers: mediaHeadersForUrl(url, serverUrl, headers),
          )
          .drain<void>()
          .ignore();
    }
  }

  void _keepNeighboursDecoded(
    BuildContext context,
    WidgetRef ref,
    List<entity.Image> items,
    int index,
    Map<String, String> headers,
  ) {
    // Next before previous, so forward paging wins when the budget is tight.
    // Neighbours that do not fit stay warm on disk and decode on arrival.
    var budget = _decodeBudgetBytes;
    final wanted = <String>{};
    for (final i in [index + 1, index - 1]) {
      if (i < 0 || i >= items.length || items[i].isClip) continue;
      final url = items[i].paths.image ?? items[i].paths.preview;
      if (url == null || url.isEmpty) continue;
      final file = items[i].files.firstOrNull;
      final bytes = file == null ? 0 : file.width * file.height * 4;
      if (bytes > budget) continue;
      budget -= bytes;
      wanted.add(url);
    }
    // Pin new neighbours before releasing old ones: the page just left is
    // still mounted, so its decoded image is reused as the new previous.
    final configuration = createLocalImageConfiguration(context);
    for (final url in wanted) {
      if (_pinned.containsKey(url)) continue;
      final stream = StashImage.provider(
        ref,
        url,
        headers: headers,
      ).resolve(configuration);
      // The visible page reports load errors; this listener only pins.
      final listener = ImageStreamListener((_, _) {}, onError: (_, _) {});
      stream.addListener(listener);
      _pinned[url] = (stream, listener);
    }
    _release((url) => !wanted.contains(url));
  }

  void _release(bool Function(String url) test) {
    _pinned.removeWhere((url, entry) {
      if (!test(url)) return false;
      entry.$1.removeListener(entry.$2);
      return true;
    });
  }

  void dispose() => _release((_) => true);
}
