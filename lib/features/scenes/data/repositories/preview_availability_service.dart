import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../core/data/auth/media_download.dart';
import '../../../../core/data/graphql/graphql_client.dart';
import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/data/graphql/url_resolver.dart';
import '../../../../core/utils/app_log_store.dart';

/// Resolves whether a scene preview URL points at existing media.
typedef PreviewAvailabilityCheck = Future<bool> Function(String previewUrl);

final previewAvailabilityCheckProvider = Provider<PreviewAvailabilityCheck>((
  ref,
) {
  final service = PreviewAvailabilityService();

  return (rawPreviewUrl) {
    final serverUrl = ref.read(serverUrlProvider);
    final endpoint = Uri.tryParse(serverUrl);
    var url = endpoint == null
        ? rawPreviewUrl
        : resolveGraphqlMediaUrl(
            rawUrl: rawPreviewUrl,
            graphqlEndpoint: endpoint,
          );
    if (kIsWeb) {
      url = ref.read(webMediaUrlProvider)(url);
      return service.isAvailable(url);
    }

    return service.isAvailable(
      url,
      headers: mediaHeadersForUrl(
        url,
        serverUrl,
        ref.read(mediaHeadersProvider),
      ),
    );
  };
});

/// Lightweight media probe for scene previews.
///
/// Stash hands out a preview path even when the file was never generated, so a
/// ranged GET cancelled after the response headers is the cheapest way to tell
/// a real preview from a dead URL before the player tries to open it.
class PreviewAvailabilityService {
  PreviewAvailabilityService({this._client});

  final http.Client? _client;

  Future<bool> isAvailable(String url, {Map<String, String>? headers}) async {
    final client = _client ?? http.Client();
    try {
      final uri = Uri.tryParse(url);
      if (uri == null) return true;

      final (:response, uri: _) = await sendMediaGet(
        client,
        uri,
        headers: {...?headers, 'Range': 'bytes=0-0'},
      );
      // The status is all we need; drop the body without downloading it.
      await response.stream.listen(null).cancel();

      // Only a definitive "gone" response hides the preview. Any other status
      // keeps it available so auth or method quirks never remove a valid entry.
      return response.statusCode != 404 && response.statusCode != 410;
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'isAvailable',
        error,
        stackTrace,
        source: 'preview_availability_service',
      );
      // A failed probe must not hide a preview that might still play.
      return true;
    } finally {
      if (_client == null) client.close();
    }
  }
}
