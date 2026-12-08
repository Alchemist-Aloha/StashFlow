Uri _withGraphqlPathIfMissing(Uri uri) =>
    uri.path.isEmpty || uri.path == '/' ? uri.replace(path: '/graphql') : uri;

/// Normalizes a profile URL consistently for login, GraphQL, and media.
String normalizeGraphqlServerUrl(String url) {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return '';

  final uri = Uri.tryParse(
    trimmed.contains('://') ? trimmed : 'https://$trimmed',
  );
  if (uri == null ||
      uri.host.isEmpty ||
      (uri.scheme != 'http' && uri.scheme != 'https')) {
    return '';
  }
  return _withGraphqlPathIfMissing(uri).toString();
}
