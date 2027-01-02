import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_headers.dart';
import '../auth/auth_mode.dart';
import '../auth/auth_provider.dart';
import '../auth/media_download.dart';
import '../preferences/shared_preferences_provider.dart';
import '../preferences/timeout_setting.dart';
import '../server_profiles/server_profiles_provider.dart';
import 'http_client_factory.dart';
import 'graphql_client.dart';
import 'url_resolver.dart';

final mediaHeadersProvider = Provider<Map<String, String>>((ref) {
  final authState = ref.watch(authProvider);
  final apiKey = ref.watch(serverApiKeyProvider);
  return getAuthHeaders(authState: authState, apiKey: apiKey);
});

/// The exact cookie and effective origin handed to a native player.
typedef PlaybackCookie = ({String origin, String header});

/// Whether to check where a video address leads before a player opens it.
const mediaRedirectCheckKey = 'media_redirect_check';

bool mediaRedirectCheckEnabled(SharedPreferencesWithCache prefs) =>
    prefs.getBool(mediaRedirectCheckKey) ?? true;

/// Kept between videos, so that checking the next one reuses the connection.
final _redirectClientProvider = Provider<http.Client>((ref) {
  final client = createGraphqlHttpClient(
    withCredentials: false,
    profile: ref.watch(activeProfileProvider),
  );
  ref.onDispose(client.close);
  return client;
});

/// Prepares a native Stash stream before handing it to a player that cannot
/// renew session cookies. Probe GraphQL instead of starting a second transcode.
///
/// An address that redirects to another origin is replaced by its target,
/// without headers, because players repeat them on redirects. Users can turn
/// this check off with [mediaRedirectCheckKey].
///
/// [recovers] is for a player that checks the session itself when its stream is
/// refused. It skips the probe, a whole round trip or more, while a recent
/// answer already confirmed the session.
typedef PreparePlaybackRequest =
    Future<({String url, Map<String, String> headers, bool renewed})> Function(
      String url, {
      Map<String, String>? headers,
      PlaybackCookie? previousCookie,
      bool recovers,
    });

final preparePlaybackRequestProvider = Provider<PreparePlaybackRequest>((ref) {
  Future<({String url, Map<String, String> headers, bool renewed})> checked(
    String url,
    Map<String, String> headers, {
    bool renewed = false,
  }) async {
    final prefs = ref.read(sharedPreferencesProvider);
    if (headers.isEmpty || !mediaRedirectCheckEnabled(prefs)) {
      return (url: url, headers: headers, renewed: renewed);
    }
    final target = await mediaRedirectOffServer(
      ref.read(_redirectClientProvider),
      Uri.parse(url),
      headers: headers,
      timeout: Duration(seconds: mediaTimeoutSetting.read(prefs)),
    );
    return target == null
        ? (url: url, headers: headers, renewed: renewed)
        : (
            url: target.toString(),
            headers: const <String, String>{},
            renewed: renewed,
          );
  }

  return (url, {headers, previousCookie, recovers = false}) async {
    if (kIsWeb) {
      return (
        url: ref.read(webMediaUrlProvider)(url),
        headers: const <String, String>{},
        renewed: false,
      );
    }
    final profile = ref.read(activeProfileProvider);
    if (profile == null || ref.read(authProvider).mode != AuthMode.password) {
      return checked(
        url,
        mediaHeadersForUrl(
          url,
          ref.read(serverUrlProvider),
          headers ?? ref.read(mediaHeadersProvider),
        ),
      );
    }
    final endpoint = Uri.tryParse(normalizeGraphqlServerUrl(profile.baseUrl));
    final uri = Uri.tryParse(url);
    if (uri == null ||
        endpoint == null ||
        !uri.hasAuthority ||
        !endpoint.hasAuthority ||
        uri.host != endpoint.host) {
      return (url: url, headers: const <String, String>{}, renewed: false);
    }
    final service = await ref.read(authServiceProvider.future);
    if (!ref.mounted || ref.read(activeProfileProvider) != profile) {
      throw http.ClientException('Stash media profile changed', uri);
    }
    if (uri.origin != endpoint.origin &&
        uri.origin != service.endpointFor(endpoint).origin) {
      return (url: url, headers: const <String, String>{}, renewed: false);
    }
    final auth = ref.read(authProvider.notifier);
    if (recovers && previousCookie == null && auth.sessionIsFresh) {
      final mediaUri = service.endpointFor(uri);
      final cookie = await service.cookieHeaderFor(requestUri: mediaUri);
      if (!ref.mounted || ref.read(activeProfileProvider) != profile) {
        throw http.ClientException('Stash media profile changed', uri);
      }
      if (cookie.isNotEmpty) {
        return checked(mediaUri.toString(), {'Cookie': cookie});
      }
    }
    final client = createGraphqlHttpClient(
      withCredentials: true,
      profile: profile,
    );
    final probe = endpoint.replace(
      queryParameters: {...endpoint.queryParameters, 'query': '{__typename}'},
    );
    try {
      final (:response, :renewed) = await auth
          .sendSessionRequest(
            profile,
            client,
            http.Request('GET', probe),
            previousCookie: previousCookie,
          )
          .timeout(graphqlRequestTimeout(ref.read(sharedPreferencesProvider)));
      await response.stream.listen(null).cancel();
      final mediaUri = service.endpointFor(uri);
      final cookie = await service.cookieHeaderFor(requestUri: mediaUri);
      if (!ref.mounted ||
          ref.read(activeProfileProvider) != profile ||
          response.statusCode != 200) {
        throw http.ClientException('Stash media session unavailable', uri);
      }
      return await checked(mediaUri.toString(), {
        if (cookie.isNotEmpty) 'Cookie': cookie,
      }, renewed: renewed);
    } finally {
      client.close();
    }
  };
});

/// Rewrites media URLs for web players, which cannot send custom auth headers.
/// Native platforms receive the URL unchanged.
final webMediaUrlProvider = Provider<String Function(String url)>((ref) {
  if (!kIsWeb) return (url) => url;
  final authState = ref.watch(authProvider);
  final apiKey = ref.watch(serverApiKeyProvider);
  final server = Uri.parse(ref.watch(serverUrlProvider));
  return (url) => applyWebMediaAuthFallback(
    url: url,
    authMode: authState.mode,
    apiKey: apiKey,
    graphqlEndpoint: server,
    username: authState.username,
    password: authState.password,
  );
});
