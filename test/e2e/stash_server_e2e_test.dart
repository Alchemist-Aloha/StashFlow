/// End-to-end checks against a real Stash server seeded by
/// https://github.com/Alchemist-Aloha/stash-test-server.
///
/// Skipped unless `STASH_URL` is set, so the regular `flutter test` run is
/// unaffected. CI provides `STASH_URL`, `STASH_API_KEY`, `STASH_USERNAME`,
/// `STASH_PASSWORD` and `STASH_FIXTURE` (path to the profile JSON). Locally,
/// run the server's `scripts/up.sh`, then:
///
/// ```bash
/// set -a; source ../stash-test-server/stash-test-server.env; set +a
/// flutter test test/e2e
/// ```
///
/// The tests deliberately use plain `test()` (no widget binding) so requests
/// reach the real network; see `test/flutter_test_config.dart`.
@Tags(['e2e'])
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/auth/auth_provider.dart';
import 'package:stash_app_flutter/core/data/auth/auth_service.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_client.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/core/data/graphql/media_headers_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/secure_storage_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/domain/entities/criterion.dart';
import 'package:stash_app_flutter/features/galleries/data/repositories/graphql_gallery_repository.dart';
import 'package:stash_app_flutter/features/groups/data/repositories/graphql_group_repository.dart';
import 'package:stash_app_flutter/features/images/data/repositories/graphql_image_repository.dart';
import 'package:stash_app_flutter/features/performers/data/repositories/graphql_performer_repository.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_marker_repository.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/stash_player.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene_marker.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/playback_activity_tracker.dart';
import 'package:stash_app_flutter/features/setup/data/graphql/config.graphql.dart';
import 'package:stash_app_flutter/features/setup/domain/models/server_profile.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/profile_credentials_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/server_profiles_provider.dart';
import 'package:stash_app_flutter/features/studios/data/repositories/graphql_studio_repository.dart';
import 'package:stash_app_flutter/features/tags/data/repositories/graphql_tag_repository.dart';

final Map<String, String> _env = Platform.environment;
final String? _skipReason = (_env['STASH_URL'] ?? '').isEmpty
    ? 'STASH_URL not set; start stash-test-server to run e2e tests'
    : null;

String _requireEnv(String name) {
  final value = _env[name];
  if (value == null || value.isEmpty) {
    throw StateError('$name must be set for e2e tests');
  }
  return value;
}

/// In-memory replacement for the platform keychain.
class _MemoryFlutterSecureStorage extends FlutterSecureStorage {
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
class _Fixture {
  _Fixture(this.json);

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

Future<_Fixture> _loadFixture() async {
  final file = File(_requireEnv('STASH_FIXTURE'));
  final decoded = jsonDecode(await file.readAsString());
  return _Fixture(decoded as Map<String, dynamic>);
}

/// Builds the same profile-bound GraphQL client the app uses for [profile].
Future<({GraphQLClient client, ProviderContainer container})> _clientFor(
  ServerProfile profile,
  Map<String, String> credentials, {
  String? unreadableCredential,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final secureStorage = AppSecureStorage(
    secureStorage: _MemoryFlutterSecureStorage()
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

Future<ProviderContainer> _activePasswordProfile(
  String url, {
  CookieJar? jar,
  bool failFirstRead = false,
}) async {
  const id = 'e2e-active-password';
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final keychain = _MemoryFlutterSecureStorage();
  final storage = AppSecureStorage(
    secureStorage: keychain,
    sharedPreferences: prefs,
  );
  await storage.write(
    key: 'profile_${id}_username',
    value: _requireEnv('STASH_USERNAME'),
  );
  await storage.write(
    key: 'profile_${id}_password',
    value: _requireEnv('STASH_PASSWORD'),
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

Future<void> _updateFixtureScene(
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

void _restoreSceneActivity(
  GraphQLClient client,
  GraphQLSceneRepository scenes,
  Scene original,
) {
  addTearDown(() async {
    await _updateFixtureScene(client, {
      'id': original.id,
      'play_duration': original.playDuration,
    });
    await scenes.saveSceneActivity(
      original.id,
      resumeTime: original.resumeTime,
    );
  });
}

Future<HttpServer> _stashProxy({
  void Function(HttpRequest request)? inspect,
  bool Function()? rejectSession,
  bool Function(HttpRequest)? unavailable,
  Future<void> Function(HttpRequest)? beforeForward,
  SecurityContext? tls,
  String prefix = '',
  Future<void> Function(HttpRequest)? beforeResponse,
}) async {
  final upstream = Uri.parse(_requireEnv('STASH_URL'));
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
SecurityContext _loopbackTls() => SecurityContext()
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

class _TrustTestProxy extends HttpOverrides {
  _TrustTestProxy(this.port);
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
Future<({int status, int bytes})> _fetch(
  String path,
  Map<String, String> headers, {
  String? range,
}) async {
  final uri = Uri.parse(_requireEnv('STASH_URL')).resolve(path);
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

Matcher _served([List<int> statuses = const [200]]) =>
    isA<({int status, int bytes})>()
        .having((r) => r.status, 'status', isIn(statuses))
        .having((r) => r.bytes, 'bytes', greaterThan(0));

void main() {
  late _Fixture fixture;

  setUpAll(() async {
    if (_skipReason != null) return;
    fixture = await _loadFixture();
  });

  group('API key profile', skip: _skipReason, () {
    late GraphQLClient client;
    late ProviderContainer container;
    late Map<String, Scene> scenesByTitle;

    setUpAll(() async {
      final profile = ServerProfile(
        id: 'e2e-api-key',
        name: 'stash-test-server',
        baseUrl: _requireEnv('STASH_URL'),
        authMode: AuthMode.apiKey,
      );
      final built = await _clientFor(profile, {
        'api_key': _requireEnv('STASH_API_KEY'),
      });
      client = built.client;
      container = built.container;

      final page = await GraphQLSceneRepository(client)
          .findScenesPage(perPage: 100);
      scenesByTitle = {for (final s in page.scenes) s.title: s};
    });

    tearDownAll(() => container.dispose());

    test('lists every fixture scene', () async {
      final page = await GraphQLSceneRepository(client)
          .findScenesPage(perPage: 100);
      expect(page.totalCount, fixture.count('scenes'));
      expect(scenesByTitle.keys, containsAll(fixture.sceneTitles));
    });

    test('filters organized scenes server-side', () async {
      final page = await GraphQLSceneRepository(client)
          .findScenesPage(perPage: 100, organized: true);
      expect(page.totalCount, fixture.count('organized_scenes'));
      expect(page.scenes, hasLength(fixture.count('organized_scenes')));
      expect(
        page.scenes,
        everyElement(
          isA<Scene>().having((s) => s.organized, 'organized', isTrue),
        ),
      );
      expect(
        page.scenes.map((scene) => scene.title),
        containsAll(fixture.organizedSceneTitles),
      );
    });

    test('pages through organized scenes in descending rating order', () async {
      const perPage = 5;
      final total = fixture.count('organized_scenes');
      final scenes = GraphQLSceneRepository(client);
      // One page past the end, which must come back empty.
      final pages = [
        for (var page = 1; page <= total ~/ perPage + 2; page++)
          await scenes.findScenesPage(
            page: page,
            perPage: perPage,
            organized: true,
            sort: 'rating',
          ),
      ];

      expect(pages.map((page) => page.totalCount), everyElement(total));
      expect(pages.last.scenes, isEmpty);
      expect(
        pages.map((page) => page.scenes.length).where((n) => n > 0),
        everyElement(lessThanOrEqualTo(perPage)),
      );
      final paged = pages.expand((page) => page.scenes).toList();
      expect(paged, hasLength(total));
      expect(paged.map((scene) => scene.id).toSet(), hasLength(total));
      // Descending rating; unrated scenes (null) sort last.
      final ratings = [for (final scene in paged) scene.rating100 ?? -1];
      for (var i = 1; i < ratings.length; i++) {
        expect(
          ratings[i],
          lessThanOrEqualTo(ratings[i - 1]),
          reason: 'rating order at index $i: $ratings',
        );
      }
      expect(
        paged.map((scene) => scene.title),
        containsAll(fixture.organizedSceneTitles),
      );
    });

    test(
      'filters the marker library and serves the matching marker media',
      () async {
        final tags = await GraphQLTagRepository(client).findTags(perPage: 100);
        final outdoor = tags.singleWhere((tag) => tag.name == 'Outdoor');
        final markers = await GraphQLSceneMarkerRepository(client)
            .findSceneMarkers(
              filter: SceneMarkerFilter(
                tags: HierarchicalMultiCriterion(value: [outdoor.id]),
              ),
            );

        expect(markers.map((marker) => marker.title), ['Wave sequence']);
        final marker = markers.single;
        expect(marker.sceneId, scenesByTitle['Coastal Drift']!.id);
        expect(marker.primaryTagName, 'Ocean');
        expect((marker.seconds, marker.endSeconds), (12.0, 20.0));
        final headers = {'ApiKey': _requireEnv('STASH_API_KEY')};
        expect(await _fetch(marker.screenshot!, headers), _served());
        expect(await _fetch(marker.preview!, headers), _served());
      },
    );

    test('loads full scene details', () async {
      final want = fixture.scene('Aurora Pictures/Coastal Drift.mp4');
      final summary = scenesByTitle['Coastal Drift'];
      expect(summary, isNotNull);

      final scene = await GraphQLSceneRepository(client)
          .getSceneById(summary!.id, refresh: true);
      expect(scene.studioName, want['studio']);
      expect(scene.rating100, want['rating100']);
      expect(scene.organized, isTrue);
      expect(scene.oCounter, want['o_count']);
      expect(scene.playCount, want['play_count']);
      expect(
        scene.performerNames,
        unorderedEquals(want['performers'] as List<dynamic>),
      );
      expect(scene.tagNames, unorderedEquals(want['tags'] as List<dynamic>));
      expect(
        scene.captions.map((c) => c.languageCode),
        unorderedEquals(['en', 'de']),
      );
      expect(
        scene.markers.map((m) => m.title),
        unorderedEquals([
          for (final m in want['markers'] as List<dynamic>)
            (m as Map<String, dynamic>)['title'],
        ]),
      );
      expect(scene.groups.map((g) => (g.name, g.sceneIndex)).toList(), [
        ('Tidal Trilogy', 1),
      ]);
      expect(scene.files.first.width, 1920);
      expect(scene.files.first.height, 1080);
    });

    test('serves generated media and streams with API key auth', () async {
      final scene = await GraphQLSceneRepository(client)
          .getSceneById(scenesByTitle['Coastal Drift']!.id);
      final headers = {'ApiKey': _requireEnv('STASH_API_KEY')};

      expect(await _fetch(scene.paths.screenshot!, headers), _served());
      expect(await _fetch(scene.paths.preview!, headers), _served());
      expect(await _fetch(scene.paths.sprite!, headers), _served());
      expect(await _fetch(scene.paths.vtt!, headers), _served());
      expect(
        await _fetch(scene.paths.stream!, headers, range: 'bytes=0-1023'),
        _served([200, 206]),
      );
    });

    test('lists performers, studios, tags and groups', () async {
      final performers = await GraphQLPerformerRepository(client)
          .findPerformers(perPage: 100);
      expect(performers, hasLength(fixture.count('performers')));
      expect(
        performers.map((p) => p.name),
        containsAll(fixture.names('performers')),
      );
      final mara = performers.singleWhere((p) => p.name == 'Mara Quill');
      expect(mara.favorite, isTrue);
      expect(mara.birthdate, '1990-03-14');
      expect(mara.aliasList, contains('M. Quill'));
      expect(mara.sceneCount, greaterThanOrEqualTo(2));

      final studios = await GraphQLStudioRepository(client)
          .findStudios(perPage: 100);
      expect(studios, hasLength(fixture.count('studios')));
      expect(studios.map((s) => s.name), containsAll(fixture.names('studios')));
      // The list fragment omits parent_studio; only the detail query has it.
      final aurora = await GraphQLStudioRepository(client).getStudioById(
        studios.singleWhere((s) => s.name == 'Aurora Pictures').id,
        refresh: true,
      );
      expect(aurora.parentStudio?.name, 'Meridian Media Group');

      final tags = await GraphQLTagRepository(client).findTags(perPage: 100);
      expect(tags, hasLength(fixture.count('tags')));
      expect(tags.map((t) => t.name), containsAll(fixture.names('tags')));
      // Like studios, the tag list fragment omits the hierarchy.
      final fractal = await GraphQLTagRepository(client).getTagById(
        tags.singleWhere((t) => t.name == 'Fractal').id,
        refresh: true,
      );
      expect(fractal.parents.map((p) => p.name), ['Abstract']);

      final groups = await GraphQLGroupRepository(client)
          .findGroups(perPage: 100);
      expect(groups, hasLength(fixture.count('groups')));
      expect(groups.map((g) => g.name), containsAll(fixture.names('groups')));
    });

    test('lists images and galleries', () async {
      final images = await GraphQLImageRepository(client)
          .findImages(perPage: 100);
      expect(images, hasLength(fixture.count('images')));

      final galleries = await GraphQLGalleryRepository(client)
          .findGalleries(perPage: 100);
      expect(galleries, hasLength(fixture.count('galleries')));
      expect(
        galleries.map((g) => g.title),
        containsAll([
          for (final g in fixture.json['galleries'] as List<dynamic>)
            (g as Map<String, dynamic>)['title'],
        ]),
      );
    });

    test('distinguishes image clips from animated GIFs', () async {
      final images = await GraphQLImageRepository(client)
          .findImages(perPage: 100);
      // Stash stores both as VideoFile; the app plays only real videos as clips.
      expect(images.where((i) => i.isClip).map((i) => i.title), ['Loop Clip']);
      final spinner = images.singleWhere((i) => i.title == 'Spinner');
      expect(spinner.isGif, isTrue);
      expect(spinner.isClip, isFalse);
    });

    test(
      'loads gallery chapters, group hierarchy and performer fields',
      () async {
        final galleries = await GraphQLGalleryRepository(client)
            .findGalleries(perPage: 100);
        final ocean = await GraphQLGalleryRepository(client).getGalleryById(
          galleries.singleWhere((g) => g.title == 'Ocean Studies').id,
          refresh: true,
        );
        expect(ocean.chapters.map((c) => (c.title, c.imageIndex)), [
          ('Calm', 1),
          ('Storm', 5),
        ]);

        final groups = await GraphQLGroupRepository(client)
            .findGroups(perPage: 100);
        final collection = await GraphQLGroupRepository(client).getGroupById(
          groups.singleWhere((g) => g.name == 'Patterns Collection').id,
          refresh: true,
        );
        expect(collection.subGroups.map((g) => g.name), ['Patterns Vol. 1']);

        final want = (fixture.json['performers'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .singleWhere((p) => p['name'] == 'Mara Quill');
        final performers = await GraphQLPerformerRepository(client)
            .findPerformers(perPage: 100);
        final mara = await GraphQLPerformerRepository(client).getPerformerById(
          performers.singleWhere((p) => p.name == 'Mara Quill').id,
          refresh: true,
        );
        expect(mara.tattoos, want['tattoos']);
        expect(mara.customFields, want['custom_fields']);
        expect(mara.stashIds.map((s) => s.stashId), [
          for (final s in want['stash_ids'] as List<dynamic>)
            (s as Map<String, dynamic>)['stash_id'],
        ]);
      },
    );

    test('loads scene custom fields and stash IDs', () async {
      final want = fixture.scene('Aurora Pictures/Coastal Drift.mp4');
      final scene = await GraphQLSceneRepository(client)
          .getSceneById(scenesByTitle['Coastal Drift']!.id, refresh: true);
      expect(scene.customFields, want['custom_fields']);
      expect(scene.stashIds, hasLength(1));
    });

    test('finds the phash duplicate pair', () async {
      final groups = await GraphQLSceneRepository(client)
          .findDuplicateScenes(distance: 8);
      expect(
        groups.map(
          (group) => group.scenes.map(
            (scene) => scene.path?.split(RegExp(r'[/\\]')).last,
          ),
        ),
        contains(
          unorderedEquals(['Harbor Lights.mp4', 'Harbor Lights (480p).mp4']),
        ),
      );
    });

    test('lists and runs the fixture scraper', () async {
      final scenes = GraphQLSceneRepository(client);
      final scrapers = await scenes.listScrapers(types: ['SCENE']);
      expect(scrapers.map((s) => s.id), contains('fixture_scraper'));

      final byUrl = await scenes.scrapeSceneURL(
        'https://example.com/scenes/coastal-drift',
      );
      expect(byUrl?.title, 'Coastal Drift');
      expect(byUrl?.details, startsWith('Scraped: '));

      final byName = await scenes.scrapeSingleScene(
        scraperId: 'fixture_scraper',
        query: 'Harbor',
      );
      expect(byName.map((s) => s.title), ['Harbor Lights']);

      final performers = await GraphQLPerformerRepository(client)
          .scrapePerformer(scraperId: 'fixture_scraper', query: 'Mara');
      expect(performers.map((p) => p.name), ['Mara Quill']);
    });

    test('reads configured stash-box endpoints', () async {
      final result = await client.query$GetStashBoxes();
      expect(result.hasException, isFalse, reason: '${result.exception}');
      final boxes = result.parsedData!.configuration.general.stashBoxes;
      expect(boxes.map((b) => b.name), [
        for (final b in fixture.json['stash_boxes'] as List<dynamic>)
          (b as Map<String, dynamic>)['name'],
      ]);
    });

    test(
      'writes ratings, favourites and markers, then restores them',
      () async {
        final scenes = GraphQLSceneRepository(client);
        final drift = scenesByTitle['Coastal Drift']!;
        final original = await scenes.getSceneById(drift.id, refresh: true);
        final originalRating = original.rating100!;
        addTearDown(() => scenes.updateSceneRating(drift.id, originalRating));
        await scenes.updateSceneRating(drift.id, 20);
        expect(
          (await scenes.getSceneById(drift.id, refresh: true)).rating100,
          20,
        );

        // An explicit primary tag stops the app creating one named after the marker.
        final intro = (await GraphQLTagRepository(
          client,
        ).findTags(perPage: 100)).singleWhere((t) => t.name == 'Intro');
        final marker = await scenes.createSceneMarker(
          sceneId: drift.id,
          title: 'e2e marker',
          seconds: 3,
          primaryTagId: intro.id,
        );
        try {
          final persisted = await scenes.getSceneById(drift.id, refresh: true);
          final saved = persisted.markers.singleWhere(
            (entry) => entry.id == marker.id,
          );
          expect(saved.title, 'e2e marker');
          expect(saved.seconds, 3);
          expect(saved.primaryTagId, intro.id);
        } finally {
          await scenes.deleteSceneMarker(marker.id);
        }
        final cleaned = await scenes.getSceneById(drift.id, refresh: true);
        expect(
          cleaned.markers.map((entry) => entry.id),
          isNot(contains(marker.id)),
        );

        final performers = GraphQLPerformerRepository(client);
        final theo = (await performers.findPerformers(perPage: 100))
            .singleWhere((p) => p.name == 'Theo Vance');
        addTearDown(() => performers.setPerformerFavorite(theo.id, false));
        await performers.setPerformerFavorite(theo.id, true);
        expect(
          (await performers.getPerformerById(theo.id, refresh: true)).favorite,
          isTrue,
        );
      },
    );

    test('scene editor clears fields without organizing the scene', () async {
      final scenes = GraphQLSceneRepository(client);
      final original = await scenes.getSceneById(
        scenesByTitle['Ember Field']!.id,
      );
      expect(original.organized, isFalse);
      expect(original.studioId, isNotNull);
      addTearDown(
        () => _updateFixtureScene(client, {
          'id': original.id,
          'title': original.title,
          'details': original.details,
          'urls': original.urls,
          'studio_id': original.studioId,
          'organized': original.organized,
        }),
      );
      await _updateFixtureScene(client, {
        'id': original.id,
        'details': 'Description to clear',
        'urls': ['https://example.com/scene-to-edit'],
      });

      await scenes.saveSceneEdits(
        sceneId: original.id,
        title: '',
        details: '',
        date: original.date,
        urls: const [],
        performerIds: original.performerIds,
        tagIds: original.tagIds,
        studioId: null,
      );

      final saved = await scenes.getSceneById(original.id, refresh: true);
      expect(
        {
          'title': saved.title,
          'details': saved.details ?? '',
          'urls': saved.urls,
          'studio': saved.studioId,
          'organized': saved.organized,
        },
        {
          'title': '',
          'details': '',
          'urls': <String>[],
          'studio': null,
          'organized': false,
        },
      );
      expect(saved.date, original.date);
      expect(saved.rating100, original.rating100);
    });

    test('closing after a paused seek to zero saves that position', () async {
      final scenes = GraphQLSceneRepository(client);
      final original = await scenes.getSceneById(
        scenesByTitle['Coastal Drift']!.id,
      );
      _restoreSceneActivity(client, scenes, original);

      var now = DateTime.utc(2026);
      var position = const Duration(seconds: 20);
      final tracker = PlaybackActivityTracker(
        now: () => now,
        isMounted: () => true,
        incrementPlayCount: scenes.incrementScenePlayCount,
        saveSceneActivity: (id, resume, elapsed) => scenes.saveSceneActivity(
          id,
          resumeTime: resume,
          playDuration: elapsed,
        ),
        refreshSceneDetails: (_) {},
        log: (_) {},
      );
      addTearDown(tracker.dispose);
      tracker.start(
        sceneId: original.id,
        resumePositionProvider: () => position,
      );
      now = now.add(const Duration(seconds: 1));
      await tracker.stop();
      expect((await scenes.getSceneById(original.id)).resumeTime, 20);

      position = Duration.zero;
      await tracker.stop();
      final saved = await scenes.getSceneById(original.id, refresh: true);
      expect(saved.resumeTime, 0);
      expect(saved.playDuration, original.playDuration! + 1);
    });

    test('a delayed checkpoint cannot overwrite a newer pause', () async {
      final scenes = GraphQLSceneRepository(client);
      final original = await scenes.getSceneById(
        scenesByTitle['Coastal Drift']!.id,
      );
      _restoreSceneActivity(client, scenes, original);
      final firstAtProxy = Completer<void>();
      final releaseFirst = Completer<void>();
      final proxy = await _stashProxy(
        beforeForward: (_) async {
          if (firstAtProxy.isCompleted) return;
          firstAtProxy.complete();
          await releaseFirst.future;
        },
      );
      final viaProxy = await _clientFor(
        ServerProfile(
          id: 'delayed-checkpoint',
          baseUrl: 'http://127.0.0.1:${proxy.port}',
          authMode: AuthMode.apiKey,
        ),
        {'api_key': _requireEnv('STASH_API_KEY')},
      );
      addTearDown(viaProxy.container.dispose);
      final delayedScenes = GraphQLSceneRepository(viaProxy.client);
      var now = DateTime.utc(2026);
      var position = const Duration(seconds: 4);
      final tracker = PlaybackActivityTracker(
        now: () => now,
        isMounted: () => true,
        incrementPlayCount: delayedScenes.incrementScenePlayCount,
        saveSceneActivity: (id, resume, elapsed) => delayedScenes
            .saveSceneActivity(id, resumeTime: resume, playDuration: elapsed),
        refreshSceneDetails: (_) {},
        log: (_) {},
      );
      addTearDown(tracker.dispose);
      void playBriefly() {
        tracker.start(
          sceneId: original.id,
          resumePositionProvider: () => position,
        );
        now = now.add(const Duration(seconds: 1));
      }

      playBriefly();
      final first = tracker.stop();
      Future<void>? second;
      try {
        await firstAtProxy.future.timeout(const Duration(seconds: 3));
        position = const Duration(seconds: 13);
        playBriefly();
        second = tracker.stop();
        // If the newer save can overtake the first, let it reach Stash first.
        await Future.any([
          second,
          Future<void>.delayed(const Duration(seconds: 2)),
        ]);
      } finally {
        releaseFirst.complete();
        await Future.wait([first, ?second]);
      }

      final saved = await scenes.getSceneById(original.id, refresh: true);
      expect(saved.resumeTime, 13);
      expect(saved.playDuration, original.playDuration! + 2);
    });

    test('rejects an invalid API key', () async {
      final built = await _clientFor(
        ServerProfile(
          id: 'e2e-bad-key',
          baseUrl: _requireEnv('STASH_URL'),
          authMode: AuthMode.apiKey,
        ),
        {'api_key': 'not-a-valid-key'},
      );
      addTearDown(built.container.dispose);
      await expectLater(
        GraphQLSceneRepository(built.client).findScenesPage(perPage: 1),
        throwsA(
          isA<AppGraphQLException>().having(
            (error) => error.kind,
            'kind',
            GraphQLFailureKind.unauthorized,
          ),
        ),
      );
    });
  });

  group('password profile', skip: _skipReason, () {
    test('a successful login response arriving after logout cannot restore the jar', () async {
      final received = Completer<void>();
      final release = Completer<void>();
      final proxy = await _stashProxy(
        beforeResponse: (request) async {
          if (request.method == 'POST' && request.uri.path == '/login') {
            received.complete();
            await release.future;
          }
        },
      );
      final url = 'http://127.0.0.1:${proxy.port}';
      final jar = CookieJar();
      final container = await _activePasswordProfile(url, jar: jar);
      final auth = container.read(authProvider.notifier);
      final pending = auth.login();
      await received.future;
      try {
        await auth.logout();
      } finally {
        release.complete();
      }
      expect(await pending, isFalse);
      expect(
        (await jar.loadForRequest(Uri.parse('$url/graphql'))).isEmpty,
        isTrue,
      );
      expect(
        container.read(authProvider).loginStatus,
        AuthLoginStatus.loggedOut,
      );
    });

    test('a rejected login replay does not leave a usable session in state or the jar', () async {
      var reject = false;
      final proxy = await _stashProxy(rejectSession: () => reject);
      final jar = CookieJar();
      final url = 'http://127.0.0.1:${proxy.port}';
      final container = await _activePasswordProfile(url, jar: jar);
      expect(await container.read(authProvider.notifier).login(), isTrue);
      final repo = GraphQLSceneRepository(
        container.read(graphqlClientProvider),
      );
      reject = true;
      await expectLater(repo.findScenesPage(perPage: 1), throwsA(anything));
      expect(container.read(authProvider).cookieHeader.isEmpty, isTrue);
      expect(
        (await jar.loadForRequest(Uri.parse('$url/graphql'))).isEmpty,
        isTrue,
      );
      reject = false;
      expect(
        (await repo.findScenesPage(perPage: 1)).totalCount,
        fixture.count('scenes'),
      );
    });

    test('playback respects a reverse proxy session cookie path', () async {
      final proxy = await _stashProxy(prefix: '/stash');
      final origin = 'http://127.0.0.1:${proxy.port}';
      final container = await _activePasswordProfile('$origin/stash/graphql');
      final repo = GraphQLSceneRepository(
        container.read(graphqlClientProvider),
      );
      final page = await repo.findScenesPage(perPage: 1);
      final prepare = container.read(preparePlaybackRequestProvider);
      final media = '/scene/${page.scenes.first.id}/stream';
      final inside = await prepare('$origin/stash$media');
      expect(
        await _fetch(inside.url, inside.headers, range: 'bytes=0-1023'),
        _served([200, 206]),
      );
      final outside = await prepare('$origin/other$media');
      expect(outside.headers.containsKey('Cookie'), isFalse);
    });

    test(
      'password connection check does not read a broken, unused API key',
      () async {
        final built = await _clientFor(
          ServerProfile(
            id: 'e2e-unused-key',
            baseUrl: _requireEnv('STASH_URL'),
            authMode: AuthMode.password,
          ),
          {
            'username': _requireEnv('STASH_USERNAME'),
            'password': _requireEnv('STASH_PASSWORD'),
          },
          unreadableCredential: 'api_key',
        );
        addTearDown(built.container.dispose);
        final page = await GraphQLSceneRepository(built.client)
            .findScenesPage(perPage: 1);
        expect(page.totalCount, fixture.count('scenes'));
      },
    );

    test(
      'first active-profile GraphQL request waits for password login',
      () async {
        final container = await _activePasswordProfile(
          _requireEnv('STASH_URL'),
        );
        final client = container.read(graphqlClientProvider);
        final page = await GraphQLSceneRepository(client)
            .findScenesPage(perPage: 1);
        expect(page.totalCount, fixture.count('scenes'));
      },
    );

    test(
      'existing GraphQL client relogs once after Stash rejects the session',
      () async {
        var logins = 0;
        var rejected = false;
        final server = await _stashProxy(
          inspect: (request) {
            if (request.method == 'POST' && request.uri.path == '/login') {
              logins++;
              rejected = false;
            }
          },
          rejectSession: () => rejected,
        );
        final url = 'http://127.0.0.1:${server.port}';
        final container = await _activePasswordProfile(url);
        expect(await container.read(authProvider.notifier).login(), isTrue);
        final client = container.read(graphqlClientProvider);
        rejected = true;
        final repo = GraphQLSceneRepository(client);
        final prepare = container.read(preparePlaybackRequestProvider);
        final pending = prepare('$url/scene/1/stream');
        final page = await repo.findScenesPage(perPage: 1);
        final request = await pending;
        expect(page.totalCount, fixture.count('scenes'));
        expect(logins, 2);
        expect(request.headers['Cookie'], isNotEmpty);
        final sceneUrl = '$url/scene/${page.scenes.first.id}/stream';
        expect(
          await _fetch(sceneUrl, request.headers, range: 'bytes=0-1023'),
          _served([200, 206]),
        );
      },
    );

    for (final stream in ['stream.mp4', 'stream']) {
      test('native mpv reopens $stream after Stash rejects its playback cookie', () async {
        MediaKit.ensureInitialized();
        var logins = 0;
        var expired = false;
        var rejectFirstMedia = true;
        final requests = <String>[];
        final server = await _stashProxy(
          inspect: (request) {
            requests.add('${request.method} ${request.uri.path}');
            if (request.method == 'POST' && request.uri.path == '/login') {
              logins++;
              expired = false;
            } else if (rejectFirstMedia &&
                request.uri.path.endsWith('/$stream')) {
              rejectFirstMedia = false;
              expired = true;
            }
          },
          rejectSession: () => expired,
        );
        final url = 'http://127.0.0.1:${server.port}';
        final container = await _activePasswordProfile(url);
        final page = await GraphQLSceneRepository(
          container.read(graphqlClientProvider),
        ).findScenesPage(perPage: 1);
        final player = StashPlayer(
          configuration: const PlayerConfiguration(vo: 'null'),
          prepareRequest: container.read(preparePlaybackRequestProvider),
        );
        addTearDown(player.dispose);
        final native = player.platform as NativePlayer;
        await native.setProperty('cache-on-disk', 'no');
        await native.setProperty('ao', 'null');
        // This headless player has no VideoController to enable video.
        await native.setProperty('vid', 'auto');
        final errors = <String>[];
        final logs = player.stream.log.listen((log) {
          if (log.level == 'error') errors.add('${log.prefix}: ${log.text}');
        });
        addTearDown(logs.cancel);
        final frame = player.stream.width
            .firstWhere((width) => (width ?? 0) > 0)
            .timeout(
              const Duration(seconds: 10),
              onTimeout: () => fail(
                'No decoded video after $logins login(s); requests: $requests; mpv: $errors',
              ),
            );
        await player.open(Media('$url/scene/${page.scenes.first.id}/$stream'));
        expect(await frame, greaterThan(0));
        expect(logins, 2);
      }, skip: !const bool.fromEnvironment('RUN_NATIVE_PLAYER'));
    }

    test(
      'reuses a valid cold-start cookie and adopts real Stash rolling cookies',
      () async {
        var logins = 0;
        final proxy = await _stashProxy(
          inspect: (request) {
            if (request.method == 'POST' && request.uri.path == '/login') {
              logins++;
            }
          },
        );
        final url = 'http://127.0.0.1:${proxy.port}';
        final endpoint = Uri.parse('$url/graphql');
        final dir = await Directory.systemTemp.createTemp(
          'stashflow-e2e-cookies-',
        );
        addTearDown(() => dir.delete(recursive: true));
        PersistCookieJar openJar() =>
            PersistCookieJar(storage: FileStorage(dir.path));
        final auth = AuthService(dio: Dio(), cookieJar: openJar());
        addTearDown(() => auth.dio.close(force: true));
        expect(
          await auth.login(
            graphqlEndpoint: endpoint,
            username: _requireEnv('STASH_USERNAME'),
            password: _requireEnv('STASH_PASSWORD'),
          ),
          isTrue,
        );
        final original = await auth.cookieHeaderFor(requestUri: endpoint);
        // Stash signs its session with a timestamp at whole-second precision.
        await Future<void>.delayed(const Duration(seconds: 1));
        final jar = openJar();
        final container = await _activePasswordProfile(url, jar: jar);
        final subscription = container.listen(graphqlClientProvider, (_, _) {});
        addTearDown(subscription.close);
        final client = container.read(graphqlClientProvider);
        final page = await GraphQLSceneRepository(client)
            .findScenesPage(perPage: 1);
        expect(page.totalCount, fixture.count('scenes'));
        expect(logins, 1);
        final rolled = (await jar.loadForRequest(endpoint)).single;
        expect('${rolled.name}=${rolled.value}', isNot(original));
        expect(
          container.read(mediaPlaybackHeadersProvider)['Cookie'],
          '${rolled.name}=${rolled.value}',
        );
        expect(container.read(graphqlClientProvider), same(client));
      },
    );

    test('cold startup retries a temporarily unavailable login', () async {
      var logins = 0;
      final proxy = await _stashProxy(
        unavailable: (request) =>
            request.method == 'POST' &&
            request.uri.path == '/login' &&
            ++logins == 1,
      );
      final container = await _activePasswordProfile(
        'http://127.0.0.1:${proxy.port}',
      );
      final page = await GraphQLSceneRepository(
        container.read(graphqlClientProvider),
      ).findScenesPage(perPage: 1);
      expect(page.totalCount, fixture.count('scenes'));
      expect(logins, 2);
    });

    test(
      'the same client can retry after the startup retry is exhausted',
      () async {
        var offline = true;
        final proxy = await _stashProxy(
          unavailable: (request) =>
              offline &&
              request.method == 'POST' &&
              request.uri.path == '/login',
        );
        final container = await _activePasswordProfile(
          'http://127.0.0.1:${proxy.port}',
        );
        final repo = GraphQLSceneRepository(
          container.read(graphqlClientProvider),
        );
        await expectLater(repo.findScenesPage(perPage: 1), throwsA(anything));
        expect(container.read(authProvider).loginStatus, AuthLoginStatus.error);
        offline = false;
        expect(
          (await repo.findScenesPage(perPage: 1)).totalCount,
          fixture.count('scenes'),
        );
      },
    );

    test(
      'Keystore read failure does not prevent credential edits or login',
      () async {
        final container = await _activePasswordProfile(
          _requireEnv('STASH_URL'),
          failFirstRead: true,
        );
        final auth = container.read(authProvider.notifier);
        await auth.setMode(AuthMode.password);
        expect(container.read(authProvider).loginStatus, AuthLoginStatus.error);
        await auth.updateUsername(_requireEnv('STASH_USERNAME'));
        await auth.updatePassword(_requireEnv('STASH_PASSWORD'));
        expect(await auth.login(), isTrue);
        final page = await GraphQLSceneRepository(
          container.read(graphqlClientProvider),
        ).findScenesPage(perPage: 1);
        expect(page.totalCount, fixture.count('scenes'));
      },
    );

    for (final status in [301, 302, 307, 308]) {
      test(
        'HTTP $status upgrade keeps password POST and media on HTTPS',
        () async {
          final tls = await _stashProxy(tls: _loopbackTls());
          final redirect = await HttpServer.bind(
            InternetAddress.loopbackIPv4,
            0,
          );
          addTearDown(() => redirect.close(force: true));
          final cleartextMethods = <String>[];
          redirect.listen((request) async {
            cleartextMethods.add(request.method);
            request.response.statusCode = status;
            request.response.headers.set(
              'location',
              'https://127.0.0.1:${tls.port}${request.uri}',
            );
            await request.response.close();
          });
          await HttpOverrides.runWithHttpOverrides(() async {
            final url = 'http://127.0.0.1:${redirect.port}';
            final jar = CookieJar();
            final container = await _activePasswordProfile(url, jar: jar);
            final repo = GraphQLSceneRepository(
              container.read(graphqlClientProvider),
            );
            final page = await repo.findScenesPage(perPage: 1);
            expect(page.totalCount, fixture.count('scenes'));
            final request = await container.read(
              preparePlaybackRequestProvider,
            )('$url/scene/1/stream');
            expect(
              Uri.parse(request.url).origin,
              'https://127.0.0.1:${tls.port}',
            );
            expect(request.headers['Cookie'], startsWith('session='));
            final secure = await jar.loadForRequest(Uri.parse(request.url));
            expect(secure.single.secure, isTrue);
          }, _TrustTestProxy(tls.port));
          expect(cleartextMethods, ['GET']);
        },
      );
    }

    test(
      'scheme-less password URL uses the same HTTPS endpoint as GraphQL',
      () async {
        final tls = await _stashProxy(tls: _loopbackTls());
        await HttpOverrides.runWithHttpOverrides(() async {
          final container = await _activePasswordProfile(
            '127.0.0.1:${tls.port}',
          );
          final page = await GraphQLSceneRepository(
            container.read(graphqlClientProvider),
          ).findScenesPage(perPage: 1);
          expect(page.totalCount, fixture.count('scenes'));
        }, _TrustTestProxy(tls.port));
      },
    );

    test(
      'checks a non-active password profile with a scheme-less URL',
      () async {
        final tls = await _stashProxy(tls: _loopbackTls());
        await HttpOverrides.runWithHttpOverrides(() async {
          final built = await _clientFor(
            ServerProfile(
              id: 'e2e-password',
              baseUrl: '127.0.0.1:${tls.port}',
              authMode: AuthMode.password,
            ),
            {
              'username': _requireEnv('STASH_USERNAME'),
              'password': _requireEnv('STASH_PASSWORD'),
            },
          );
          addTearDown(built.container.dispose);
          final page = await GraphQLSceneRepository(built.client)
              .findScenesPage(perPage: 1);
          expect(page.totalCount, fixture.count('scenes'));
        }, _TrustTestProxy(tls.port));
      },
    );

    test('rejects a wrong password', () async {
      final auth = await AuthService.create(persistSession: false);
      addTearDown(() => auth.dio.close(force: true));
      final endpoint = Uri.parse(
        normalizeGraphqlServerUrl(_requireEnv('STASH_URL')),
      );
      final loggedIn = await auth.login(
        graphqlEndpoint: endpoint,
        username: _requireEnv('STASH_USERNAME'),
        password: 'definitely-wrong',
      );
      final cookie = await auth.cookieHeaderFor(requestUri: endpoint);
      expect(loggedIn && cookie.isNotEmpty, isFalse);
    });
  });

  // Regressions found by the 2026-12-08 auth audit.
  group('auth audit', skip: _skipReason, () {
    test(
      'switching to a profile edited while inactive uses its saved auth mode',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final storage = AppSecureStorage(
          secureStorage: _MemoryFlutterSecureStorage(),
          sharedPreferences: prefs,
        );
        final dio = Dio();
        addTearDown(() => dio.close(force: true));
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            secureStorageProvider.overrideWithValue(storage),
            authServiceProvider.overrideWith(
              (ref) async => AuthService(dio: dio, cookieJar: CookieJar()),
            ),
          ],
        );
        addTearDown(container.dispose);
        final keep = container.listen(graphqlClientProvider, (_, _) {});
        addTearDown(keep.close);
        final profiles = container.read(serverProfilesProvider.notifier);
        final active = container.read(activeServerProfileIdProvider.notifier);
        final url = _requireEnv('STASH_URL');
        final b = ServerProfile(
          id: 'e2e-b',
          baseUrl: url,
          authMode: AuthMode.password,
        );
        const a = 'e2e-a';

        // Same calls as ServerProfileDrawer._saveProfile for the active B.
        await profiles.updateProfileCredentials(
          profileId: b.id,
          apiKey: '',
          username: _requireEnv('STASH_USERNAME'),
          password: _requireEnv('STASH_PASSWORD'),
        );
        await profiles.addProfile(b);
        await container.read(authProvider.notifier).setMode(AuthMode.password);
        await profiles.updateProfileCredentials(
          profileId: a,
          apiKey: _requireEnv('STASH_API_KEY'),
        );
        await profiles.addProfile(
          ServerProfile(id: a, baseUrl: url, authMode: AuthMode.apiKey),
        );

        // Activate A, then switch B to API key mode while it is inactive.
        await active.set(a);
        await profiles.updateProfileCredentials(
          profileId: b.id,
          apiKey: _requireEnv('STASH_API_KEY'),
          username: '',
          password: '',
        );
        await profiles.updateProfile(b.copyWith(authMode: AuthMode.apiKey));
        await active.set(b.id);
        await container.read(profileApiKeyProvider(b.id).future);
        await pumpEventQueue();

        // AuthProvider prefers a per-profile pref written only while active.
        expect(container.read(authProvider).mode, AuthMode.apiKey);
        final page = await GraphQLSceneRepository(
          container.read(graphqlClientProvider),
        ).findScenesPage(perPage: 1);
        expect(page.totalCount, fixture.count('scenes'));
      },
    );

    test(
      'the first request after activating an API key profile is authenticated',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final storage = AppSecureStorage(
          secureStorage: _MemoryFlutterSecureStorage(),
          sharedPreferences: prefs,
        );
        await storage.write(
          key: 'profile_e2e-cold-key_api_key',
          value: _requireEnv('STASH_API_KEY'),
        );
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            secureStorageProvider.overrideWithValue(storage),
          ],
        );
        addTearDown(container.dispose);
        final keep = container.listen(graphqlClientProvider, (_, _) {});
        addTearDown(keep.close);
        await container
            .read(serverProfilesProvider.notifier)
            .addProfile(
              ServerProfile(
                id: 'e2e-cold-key',
                baseUrl: _requireEnv('STASH_URL'),
                authMode: AuthMode.apiKey,
              ),
            );
        // A list page issues this as soon as it builds after launch or a
        // profile switch; the keychain read is still in flight.
        final page = await GraphQLSceneRepository(
          container.read(graphqlClientProvider),
        ).findScenesPage(perPage: 1);
        expect(page.totalCount, fixture.count('scenes'));
      },
    );

    test(
      'Stash rolling cookies do not republish media headers per request',
      () async {
        final jar = _CountingCookieJar();
        final container = await _activePasswordProfile(
          _requireEnv('STASH_URL'),
          jar: jar,
        );
        expect(await container.read(authProvider.notifier).login(), isTrue);
        var headerChanges = 0;
        final sub = container.listen(
          mediaHeadersProvider,
          (_, _) => headerChanges++,
        );
        addTearDown(sub.close);
        final client = container.read(graphqlClientProvider);
        jar.saves = 0;
        const requests = 4;
        for (var i = 0; i < requests; i++) {
          // Stash re-signs the session each second it sees a request.
          await Future<void>.delayed(const Duration(milliseconds: 1100));
          final result = await client.query(
            QueryOptions(
              document: gql('{ findScenes(filter: {per_page: 1}) { count } }'),
              fetchPolicy: FetchPolicy.noCache,
            ),
          );
          validateGraphQLResult(result);
        }
        // A one-hour Stash session needs no refresh within seconds. Every
        // header change rebuilds each visible card and image widget.
        expect(
          (headerChanges: headerChanges, jarWrites: jar.saves),
          (headerChanges: 0, jarWrites: 0),
        );
      },
    );
  });
}

class _CountingCookieJar extends DefaultCookieJar {
  int saves = 0;

  @override
  Future<void> saveFromResponse(Uri uri, List<Cookie> cookies) {
    saves++;
    return super.saveFromResponse(uri, cookies);
  }
}
