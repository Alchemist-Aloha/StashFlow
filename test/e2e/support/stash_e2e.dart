/// Shared helpers for the live Stash e2e suites in `test/e2e/`.
///
/// Server, credentials and fixture come from the stash-test-server env;
/// see `api_key_library_e2e_test.dart` for how to run the suites.
library;

import 'dart:convert';
import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/auth/auth_provider.dart';
import 'package:stash_app_flutter/core/data/auth/auth_service.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_client.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/core/data/preferences/secure_storage_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/setup/domain/models/server_profile.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/server_profiles_provider.dart';

final Map<String, String> _env = Platform.environment;
final String? skipReason = (_env['STASH_URL'] ?? '').isEmpty
    ? 'STASH_URL not set; start stash-test-server to run e2e tests'
    : null;

String requireEnv(String name) {
  final value = _env[name];
  if (value == null || value.isEmpty) {
    throw StateError('$name must be set for e2e tests');
  }
  return value;
}

/// In-memory replacement for the platform keychain.
class MemoryFlutterSecureStorage extends FlutterSecureStorage {
  final Map<String, String> _values = {};
  bool failNextRead = false;
  String? unreadableKey;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (failNextRead) {
      failNextRead = false;
      throw PlatformException(
        code: 'Exception encountered',
        message: 'Keystore read failed',
      );
    }
    if (key == unreadableKey) throw PlatformException(code: 'Key unavailable');
    return _values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _values.remove(key);
  }
}

/// Fixture profile shared with stash-test-server (`fixtures/profile.json`).
class Fixture {
  Fixture(this.json);

  final Map<String, dynamic> json;

  Map<String, dynamic> get expected => json['expected'] as Map<String, dynamic>;

  int count(String key) => expected[key] as int;

  Map<String, dynamic> get scenes => json['scenes'] as Map<String, dynamic>;

  Map<String, dynamic> scene(String key) => scenes[key] as Map<String, dynamic>;

  List<String> names(String section) => [
    for (final entry in json[section] as List<dynamic>)
      (entry as Map<String, dynamic>)['name'] as String,
  ];

  /// Titles of the handcrafted organized scenes; generated bulk scenes add more.
  List<String> get organizedSceneTitles => [
    for (final scene in scenes.values.cast<Map<String, Object?>>())
      if (scene['organized'] == true) scene['title'] as String,
  ];

  List<String> get sceneTitles => [
    for (final entry in scenes.values)
      if ((entry as Map<String, dynamic>)['title'] case final String title)
        title,
  ];
}

Future<Fixture> loadFixture() async {
  final file = File(requireEnv('STASH_FIXTURE'));
  final decoded = jsonDecode(await file.readAsString());
  return Fixture(decoded as Map<String, dynamic>);
}

/// Builds the same profile-bound GraphQL client the app uses for [profile].
Future<({GraphQLClient client, ProviderContainer container})> clientFor(
  ServerProfile profile,
  Map<String, String> credentials, {
  String? unreadableCredential,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final secureStorage = AppSecureStorage(
    secureStorage: MemoryFlutterSecureStorage()
      ..unreadableKey = unreadableCredential == null
          ? null
          : 'profile_${profile.id}_$unreadableCredential',
    sharedPreferences: prefs,
  );
  for (final MapEntry(:key, :value) in credentials.entries) {
    await secureStorage.write(key: 'profile_${profile.id}_$key', value: value);
  }
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      secureStorageProvider.overrideWithValue(secureStorage),
    ],
  );
  final client = await container.read(
    profileGraphqlClientProvider(profile).future,
  );
  return (client: client, container: container);
}

Future<ProviderContainer> activePasswordProfile(
  String url, {
  CookieJar? jar,
  bool failFirstRead = false,
}) async {
  const id = 'e2e-active-password';
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final keychain = MemoryFlutterSecureStorage();
  final storage = AppSecureStorage(
    secureStorage: keychain,
    sharedPreferences: prefs,
  );
  await storage.write(
    key: 'profile_${id}_username',
    value: requireEnv('STASH_USERNAME'),
  );
  await storage.write(
    key: 'profile_${id}_password',
    value: requireEnv('STASH_PASSWORD'),
  );
  keychain.failNextRead = failFirstRead;
  final cookies = jar ?? CookieJar();
  final dio = Dio();
  addTearDown(() => dio.close(force: true));
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      secureStorageProvider.overrideWithValue(storage),
      activeProfileProvider.overrideWithValue(
        ServerProfile(id: id, baseUrl: url, authMode: AuthMode.password),
      ),
      authServiceProvider.overrideWith(
        (ref) async => AuthService(dio: dio, cookieJar: cookies),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> updateFixtureScene(
  GraphQLClient client,
  Map<String, Object?> input,
) async {
  final result = await client.mutate(
    MutationOptions(
      document: gql(
        r'mutation($input: SceneUpdateInput!) { sceneUpdate(input: $input) { id } }',
      ),
      variables: {'input': input},
    ),
  );
  validateGraphQLResult(result);
}

void restoreSceneActivity(
  GraphQLClient client,
  GraphQLSceneRepository scenes,
  Scene original,
) {
  addTearDown(() async {
    await updateFixtureScene(client, {
      'id': original.id,
      'play_duration': original.playDuration,
    });
    await scenes.saveSceneActivity(
      original.id,
      resumeTime: original.resumeTime,
    );
  });
}

Future<HttpServer> stashProxy({
  void Function(HttpRequest request)? inspect,
  bool Function()? rejectSession,
  bool Function(HttpRequest)? unavailable,
  Future<void> Function(HttpRequest)? beforeForward,
  SecurityContext? tls,
  String prefix = '',
  Future<void> Function(HttpRequest)? beforeResponse,
}) async {
  final upstream = Uri.parse(requireEnv('STASH_URL'));
  final server = tls == null
      ? await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      : await HttpServer.bindSecure(InternetAddress.loopbackIPv4, 0, tls);
  final client = HttpClient()..autoUncompress = false;
  addTearDown(() async {
    client.close(force: true);
    await server.close(force: true);
  });
  server.listen((request) async {
    inspect?.call(request);
    if (unavailable?.call(request) == true) {
      request.response.statusCode = HttpStatus.serviceUnavailable;
      await request.response.close();
      return;
    }
    await beforeForward?.call(request);
    final forwarded = await client.openUrl(
      request.method,
      upstream.resolveUri(
        request.uri.replace(path: request.uri.path.substring(prefix.length)),
      ),
    );
    forwarded.followRedirects = false;
    request.headers.forEach((name, values) {
      if (name != HttpHeaders.hostHeader &&
          name != HttpHeaders.connectionHeader) {
        forwarded.headers.set(name, values);
      }
    });
    if (rejectSession?.call() == true && request.uri.path != '/login') {
      // Simulate an expired signature without changing global Stash configuration.
      forwarded.headers.set(HttpHeaders.cookieHeader, 'session=expired');
    }
    await forwarded.addStream(request);
    final response = await forwarded.close();
    await beforeResponse?.call(request);
    request.response.statusCode = response.statusCode;
    response.headers.forEach((name, values) {
      if (name != HttpHeaders.transferEncodingHeader &&
          name != HttpHeaders.connectionHeader) {
        request.response.headers.set(
          name,
          name == HttpHeaders.setCookieHeader
              ? values
                    .map(
                      (value) =>
                          '${value.replaceFirst('Path=/', 'Path=$prefix/')}'
                          '${tls == null ? '' : '; Secure'}',
                    )
                    .toList()
              : values,
        );
      }
    });
    await request.response.addStream(response);
    await request.response.close();
  });
  return server;
}

/// Public test certificate/key for the ephemeral loopback reverse proxy only.
SecurityContext loopbackTls() => SecurityContext()
  ..useCertificateChainBytes(
    utf8.encode('''
-----BEGIN CERTIFICATE-----
MIIBeTCCAR6gAwIBAgIUQcg+MKs7ceVKk8E0EFn4yLk5l+wwCgYIKoZIzj0EAwIw
FDESMBAGA1UEAwwJbG9jYWxob3N0MB4XDTI2MTIwODAxMTcwM1oXDTQ2MTIwMzAx
MTcwM1owFDESMBAGA1UEAwwJbG9jYWxob3N0MFkwEwYHKoZIzj0CAQYIKoZIzj0D
AQcDQgAEGBQNjWL8GMyFYdoB7RogrRrgx9jKZrFdTtSYhe0mn4GWEtxLG6rGrRtp
JbiNZIQAkYCxAry6YHNGZNoxk6Vj+qNOMEwwHQYDVR0OBBYEFBr4xRsG04+aueh6
KZHXTpJmMavCMA8GA1UdEwEB/wQFMAMBAf8wGgYDVR0RBBMwEYIJbG9jYWxob3N0
hwR/AAABMAoGCCqGSM49BAMCA0kAMEYCIQCQP6K24xE6acBNKYuqLKlqB1y98VS9
/IHD6wQAUL20CAIhAKWbGNGqtxg6RvAh0sXusBr78xK9VGcWAkIMD/u3fFZd
-----END CERTIFICATE-----
'''),
  )
  ..usePrivateKeyBytes(
    utf8.encode('''
-----BEGIN PRIVATE KEY-----
MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQgzefNJnLo0LvnTCZ5
f9jysDOIzE5bzK050s28NvSCkHahRANCAAQYFA2NYvwYzIVh2gHtGiCtGuDH2Mpm
sV1O1JiF7SafgZYS3EsbqsatG2kluI1khACRgLECvLpgc0Zk2jGTpWP6
-----END PRIVATE KEY-----
'''),
  );

class TrustTestProxy extends HttpOverrides {
  TrustTestProxy(this.port);
  final int port;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..badCertificateCallback = (_, host, remotePort) =>
            host == '127.0.0.1' && remotePort == port;
}

/// Requests [path] (relative or absolute) with [headers].
///
/// Returns the status code and the number of body bytes received, so callers
/// can assert that generated media is actually served, not just routed.
Future<({int status, int bytes})> fetchMedia(
  String path,
  Map<String, String> headers, {
  String? range,
}) async {
  final uri = Uri.parse(requireEnv('STASH_URL')).resolve(path);
  final client = HttpClient();
  try {
    final request = await client.getUrl(uri);
    headers.forEach(request.headers.set);
    if (range != null) request.headers.set(HttpHeaders.rangeHeader, range);
    final response = await request.close();
    final bytes = await response.fold<int>(0, (n, chunk) => n + chunk.length);
    return (status: response.statusCode, bytes: bytes);
  } finally {
    client.close(force: true);
  }
}

Matcher served([List<int> statuses = const [200]]) =>
    isA<({int status, int bytes})>()
        .having((r) => r.status, 'status', isIn(statuses))
        .having((r) => r.bytes, 'bytes', greaterThan(0));

class CountingCookieJar extends DefaultCookieJar {
  int saves = 0;

  @override
  Future<void> saveFromResponse(Uri uri, List<Cookie> cookies) {
    saves++;
    return super.saveFromResponse(uri, cookies);
  }
}
