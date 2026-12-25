import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../../domain/entities/server_profile.dart';
import '../graphql/url_resolver.dart';
import 'server_certificate_policy.dart';

/// External media may be public, but must never receive Stash headers.
Map<String, String> mediaHeadersForUrl(
  String url,
  String serverUrl,
  Map<String, String> headers,
) {
  if (headers.isEmpty) return headers;
  final uri = Uri.tryParse(url);
  final server = Uri.tryParse(serverUrl);
  return uri != null && server != null && isServerOrigin(uri, server)
      ? headers
      : const {};
}

/// Only these responses can redirect a media GET (not e.g. a cache's 304).
bool isMediaRedirect(int status) =>
    const {301, 302, 303, 307, 308}.contains(status);

/// Resolves a hop against its immediate predecessor. Requiring the same origin
/// on every hop preserves the original trust boundary for the entire chain.
Uri mediaRedirectTarget(
  Uri current,
  String? location,
  int redirects, {
  int limit = 5,
}) {
  if (redirects >= limit || location == null || location.trim().isEmpty) {
    throw http.ClientException('Invalid or excessive media redirects');
  }
  final target = current.resolve(location);
  if (!isServerOrigin(target, current) || target.userInfo.isNotEmpty) {
    throw http.ClientException('Unsafe media redirect');
  }
  return target;
}

/// Sends a GET without delegating redirects to the platform. Browser Fetch
/// hides redirect targets, so `followRedirects: false` rejects them outright.
/// The caller owns [client] and the final response stream.
Future<({Uri uri, http.StreamedResponse response})> sendMediaGet(
  http.Client client,
  Uri uri, {
  Map<String, String>? headers,
}) async {
  for (var redirects = 0; ; redirects++) {
    final request = http.Request('GET', uri)..followRedirects = false;
    if (headers != null) request.headers.addAll(headers);
    final response = await client.send(request);
    if (!isMediaRedirect(response.statusCode)) {
      return (uri: uri, response: response);
    }
    await response.stream.listen(null).cancel();
    uri = mediaRedirectTarget(uri, response.headers['location'], redirects);
  }
}

/// Downloads a small media resource, retaining the final URL for relative cues.
Future<({Uri uri, http.Response response})> getMedia(
  Uri uri, {
  Map<String, String>? headers,
  http.Client? client,
}) async {
  final transport = client ?? http.Client();
  try {
    final result = await sendMediaGet(transport, uri, headers: headers);
    return (
      uri: result.uri,
      response: await http.Response.fromStream(result.response),
    );
  } finally {
    if (client == null) transport.close();
  }
}

/// Creates a native media download client. Apply the guard *after* certificate
/// configuration, which can replace Dio's adapter. The caller owns the client.
Dio mediaDio({BaseOptions? options, ServerProfile? profile}) {
  // Dio's browser adapter uses XMLHttpRequest, which always follows redirects.
  if (kIsWeb) throw UnsupportedError('Use getMedia on web');
  final dio = Dio(options);
  configureServerCertificates(dio, profile);
  dio.httpClientAdapter = _MediaAdapter(dio.httpClientAdapter);
  return dio;
}

/// Intercept before Dio buffers bytes or opens a download file, so neither
/// redirect bodies nor credentials are passed on to an untrusted destination.
final class _MediaAdapter implements HttpClientAdapter {
  _MediaAdapter(this._inner);

  final HttpClientAdapter _inner;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final follow = options.followRedirects && options.method == 'GET';
    options.followRedirects = false;
    for (var redirects = 0; ; redirects++) {
      final response = await _inner.fetch(options, requestStream, cancelFuture);
      if (!follow || !isMediaRedirect(response.statusCode)) return response;
      await response.stream.listen(null).cancel();
      final target = mediaRedirectTarget(
        options.uri,
        response.headers['location']?.singleOrNull,
        redirects,
        limit: options.maxRedirects,
      );
      options = options.copyWith(
        path: target.toString(),
        queryParameters: const {},
      );
      requestStream = null;
    }
  }

  @override
  void close({bool force = false}) => _inner.close(force: force);
}
