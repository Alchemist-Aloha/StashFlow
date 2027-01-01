import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_headers.dart';
import '../auth/auth_mode.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_service.dart';
import 'graphql_deadline_client.dart';
import 'graphql_exception.dart';
import 'http_client_factory.dart';
import 'server_endpoint.dart';
import '../preferences/shared_preferences_provider.dart';
import '../preferences/timeout_setting.dart';
import '../../domain/entities/server_profile.dart';
import '../server_profiles/server_profiles_provider.dart';
import '../server_profiles/profile_credentials_provider.dart';
import '../../utils/environment.dart' as env;

export 'server_endpoint.dart';

part 'graphql_client.g.dart';

const graphqlTimeoutSetting = TimeoutSetting(
  'graphql_request_timeout_seconds',
  15,
);

Duration graphqlRequestTimeout(SharedPreferencesWithCache prefs) =>
    Duration(seconds: graphqlTimeoutSetting.read(prefs));

/// The normalized cache store used by the active GraphQL client.
final graphqlCacheStoreProvider = Provider<Store>((ref) => InMemoryStore());

@riverpod
class SharedPreferencesTrigger extends _$SharedPreferencesTrigger {
  @override
  int build() => 0;
  void trigger() => state++;
}

@riverpod
class ServerUrl extends _$ServerUrl {
  @override
  String build() {
    ref.watch(sharedPreferencesTriggerProvider);
    final profile = ref.watch(activeProfileProvider);
    if (profile != null) {
      return normalizeGraphqlServerUrl(profile.baseUrl);
    }

    final prefs = ref.watch(sharedPreferencesProvider);
    final storedServerUrl = prefs.getString('server_base_url')?.trim() ?? '';
    return normalizeGraphqlServerUrl(storedServerUrl);
  }
}

@riverpod
class ServerApiKey extends _$ServerApiKey {
  @override
  String build() {
    ref.watch(sharedPreferencesTriggerProvider);
    final profile = ref.watch(activeProfileProvider);
    if (profile == null) return '';

    return ref.watch(profileApiKeyProvider(profile.id)).value ?? '';
  }
}

@riverpod
Future<GraphQLClient> profileGraphqlClient(
  Ref ref,
  ServerProfile profile,
) async {
  final prefs = ref.read(sharedPreferencesProvider);
  final url = normalizeGraphqlServerUrl(profile.baseUrl);
  if (url.isEmpty) {
    throw const GraphQLConnectionFailure(GraphQLFailureKind.configuration);
  }

  final isPasswordMode = profile.authMode == AuthMode.password;
  final needsUserPassword =
      isPasswordMode || profile.authMode == AuthMode.basic;
  final [apiKey, username, password] = await Future.wait([
    if (needsUserPassword)
      Future.value('')
    else
      ref.watch(profileApiKeyProvider(profile.id).future),
    if (needsUserPassword)
      ref.watch(profileUsernameProvider(profile.id).future)
    else
      Future.value(''),
    if (needsUserPassword)
      ref.watch(profilePasswordProvider(profile.id).future)
    else
      Future.value(''),
  ]);
  var endpoint = Uri.parse(url);
  var cookieHeader = '';
  if (isPasswordMode) {
    final service = await AuthService.create(
      profile: profile,
      persistSession: false,
    );
    try {
      if (!await service.login(
        graphqlEndpoint: endpoint,
        username: username,
        password: password,
      )) {
        throw const GraphQLConnectionFailure(GraphQLFailureKind.unauthorized);
      }
      cookieHeader = await service.cookieHeaderFor(requestUri: endpoint);
      if (cookieHeader.isEmpty) {
        throw const GraphQLConnectionFailure(GraphQLFailureKind.unauthorized);
      }
      endpoint = service.endpointFor(endpoint);
    } on DioException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        GraphQLConnectionFailure(graphqlLoginFailureKind(error)),
        stackTrace,
      );
    } finally {
      service.dio.close(force: true);
    }
  }
  final headers = getAuthHeaders(
    authState: const AuthState.initial().copyWith(
      mode: profile.authMode,
      username: username,
      password: password,
      cookieHeader: cookieHeader,
    ),
    apiKey: apiKey,
  );
  final httpClient = createGraphqlHttpClient(
    withCredentials: isPasswordMode,
    profile: profile,
  );

  final HttpLink httpLink = HttpLink(
    endpoint.toString(),
    defaultHeaders: headers,
    httpClient: GraphqlDeadlineClient(
      httpClient,
      () => graphqlRequestTimeout(prefs),
    ),
  );

  return GraphQLClient(
    link: httpLink,
    cache:
        GraphQLCache(), // Always use fresh cache for non-active profile checks
    queryRequestTimeout: null, // The transport owns the abortable deadline.
  );
}

@riverpod
class GraphqlClient extends _$GraphqlClient {
  @override
  GraphQLClient build() {
    final url = ref.watch(serverUrlProvider);
    if (url.isEmpty) {
      if (env.isTestMode) {
        // Return a dummy client for tests if URL is not configured
        return GraphQLClient(
          link: HttpLink(
            'http://localhost',
            httpClient: GraphqlDeadlineClient(
              http.Client(),
              () => const Duration(seconds: 15),
            ),
          ),
          cache: GraphQLCache(),
          queryRequestTimeout: null,
        );
      }
      throw const GraphQLConnectionFailure(GraphQLFailureKind.configuration);
    }

    final prefs = ref.read(sharedPreferencesProvider);
    final profile = ref.watch(activeProfileProvider);
    // Cookie rotations must not recreate the query manager or reset watchers.
    final authState = ref.watch(
      authProvider.select(
        (auth) =>
            profile != null && auth.mode == AuthMode.password ? null : auth,
      ),
    );
    final session = profile != null && authState == null;
    final headers = session
        ? const <String, String>{}
        : getAuthHeaders(
            authState: authState!,
            apiKey: ref.watch(serverApiKeyProvider),
          );
    final transport = createGraphqlHttpClient(
      withCredentials: session || authState?.mode == AuthMode.password,
      profile: profile,
    );
    final http.Client httpClient;
    if (session) {
      httpClient = _SessionClient(
        transport,
        ref.read(authProvider.notifier),
        profile,
      );
    } else if (profile != null) {
      // The keychain read finishes after this build; the first request after
      // launch or a profile switch must still carry the credentials.
      final auth = ref.read(authProvider.notifier);
      httpClient = _HeaderClient(transport, () async {
        await auth.hydrated;
        final apiKey = await ref.read(profileApiKeyProvider(profile.id).future);
        if (!ref.mounted) {
          throw const GraphQLConnectionFailure(GraphQLFailureKind.unauthorized);
        }
        return getAuthHeaders(
          authState: ref.read(authProvider),
          apiKey: apiKey,
        );
      });
    } else {
      httpClient = transport;
    }

    final HttpLink httpLink = HttpLink(
      url,
      defaultHeaders: headers,
      httpClient: GraphqlDeadlineClient(
        httpClient,
        () => graphqlRequestTimeout(prefs),
      ),
    );

    return GraphQLClient(
      link: httpLink,
      cache: GraphQLCache(store: ref.watch(graphqlCacheStoreProvider)),
      queryRequestTimeout: null, // The transport owns the abortable deadline.
    );
  }
}

/// Applies headers resolved at send time over the link's default headers.
class _HeaderClient extends http.BaseClient {
  _HeaderClient(this._transport, this._headers);

  final http.Client _transport;
  final Future<Map<String, String>> Function() _headers;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      _transport.send(request..headers.addAll(await _headers()));

  @override
  void close() => _transport.close();
}

class _SessionClient extends http.BaseClient {
  _SessionClient(this._transport, this._auth, this._profile);

  final http.Client _transport;
  final AuthProvider _auth;
  final ServerProfile _profile;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      (await _auth.sendSessionRequest(
        _profile,
        _transport,
        request as http.Request,
      )).response;

  @override
  void close() => _transport.close();
}
