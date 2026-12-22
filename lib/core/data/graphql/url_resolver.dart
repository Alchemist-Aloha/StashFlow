import 'package:graphql/client.dart';

import '../auth/auth_mode.dart';

extension GraphQLClientEndpoint on GraphQLClient {
  /// Server URL that relative media paths in results resolve against.
  Uri get endpoint => switch (link) {
    HttpLink(:final uri) => uri,
    _ => Uri.parse('http://localhost:9999/graphql'),
  };
}

String resolveGraphqlMediaUrl({
  required String? rawUrl,
  required Uri graphqlEndpoint,
}) {
  final value = rawUrl?.trim() ?? '';
  if (value.isEmpty) return '';

  final parsed = Uri.tryParse(value);
  if (parsed != null && parsed.hasScheme && parsed.host.isNotEmpty) {
    return parsed.toString();
  }

  if (value.startsWith('//')) {
    return '${graphqlEndpoint.scheme}:$value';
  }

  final base = Uri(
    scheme: graphqlEndpoint.scheme,
    userInfo: graphqlEndpoint.userInfo,
    host: graphqlEndpoint.host,
    port: graphqlEndpoint.hasPort ? graphqlEndpoint.port : null,
  );

  final resolved = base.resolve(value);

  if (graphqlEndpoint.queryParameters.isNotEmpty) {
    final mergedParams = Map<String, dynamic>.from(
      graphqlEndpoint.queryParameters,
    )..addAll(resolved.queryParameters);
    return resolved.replace(queryParameters: mergedParams).toString();
  }

  return resolved.toString();
}

/// Appends Basic Auth credentials to the given [url] if provided.
String appendBasicAuth(String url, String username, String password) {
  final uri = Uri.tryParse(url);
  if (uri == null) return url;
  if (username.isEmpty && password.isEmpty) return url;

  final encodedUser = Uri.encodeComponent(username);
  final encodedPass = Uri.encodeComponent(password);

  return uri.replace(userInfo: '$encodedUser:$encodedPass').toString();
}

/// Whether [url] is on the active Stash [server]'s origin.
///
/// Credentials (API keys, Basic user info, auth headers) may only be attached
/// to such URLs, so a server-supplied link cannot leak them to a third party.
bool isServerOrigin(Uri url, Uri server) =>
    server.host.isNotEmpty &&
    (url.scheme == 'https' || url.scheme == 'http') &&
    url.scheme == server.scheme &&
    url.host.toLowerCase() == server.host.toLowerCase() &&
    url.port == server.port;

/// Appends an API key to the given [url] as a query parameter.
///
/// This is used to allow external system components (like the Android notification shade)
/// to access media assets that normally require authentication. URLs outside
/// the [server] origin are returned unchanged.
String appendApiKey(String url, String apiKey, {required Uri server}) {
  final trimmedApiKey = apiKey.trim();
  if (trimmedApiKey.isEmpty) return url;

  final uri = Uri.tryParse(url);
  if (uri == null || !isServerOrigin(uri, server)) return url;

  // Stash uses 'apikey' as the query parameter for authentication.
  final newParams = Map<String, dynamic>.from(uri.queryParameters);
  newParams['apikey'] = trimmedApiKey;

  return uri.replace(queryParameters: newParams).toString();
}

/// Masks credentials ([appendBasicAuth] user info and [appendApiKey] query
/// parameter) so [url] is safe to write to the copyable debug log.
String redactUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return '<unparseable url>';
  var redacted = uri;
  if (uri.userInfo.isNotEmpty) redacted = redacted.replace(userInfo: '***:***');
  if (uri.queryParameters.containsKey('apikey')) {
    redacted = redacted.replace(
      queryParameters: {...uri.queryParameters, 'apikey': '***'},
    );
  }
  return redacted.toString();
}

/// Strips credentials and the whole query, which may hold a signature, from
/// every URL inside [text], such as a player error message.
String redactUrls(String text) => text.replaceAllMapped(
  RegExp(r'[a-z][a-z0-9+.-]*://\S+', caseSensitive: false),
  (match) => redactUrl(match[0]!.split('?').first),
);

/// Applies a web-specific media auth fallback when custom headers are unavailable.
///
/// Priority:
/// 1) If an API key exists, append it as `apikey` query param.
/// 2) If Basic auth is used, inject credentials into the URL (UserInfo).
///    This is necessary for standard <video> tags on Web which don't support custom headers.
String applyWebMediaAuthFallback({
  required String url,
  required AuthMode authMode,
  required String apiKey,
  required Uri graphqlEndpoint,
  String? username,
  String? password,
}) {
  final trimmedUrl = url.trim();
  if (trimmedUrl.isEmpty) return trimmedUrl;
  final uri = Uri.tryParse(trimmedUrl);
  if (uri == null || !isServerOrigin(uri, graphqlEndpoint)) return trimmedUrl;

  // Priority: If we have an API key, it's our best fallback for the URL itself.
  final trimmedApiKey = apiKey.trim();
  if (trimmedApiKey.isNotEmpty) {
    return appendApiKey(trimmedUrl, trimmedApiKey, server: graphqlEndpoint);
  }

  if (authMode == AuthMode.basic && username != null && password != null) {
    return appendBasicAuth(trimmedUrl, username, password);
  }

  return trimmedUrl;
}
