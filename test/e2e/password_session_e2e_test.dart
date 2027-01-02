/// Password sessions: login, renewal, rolling cookies, HTTPS upgrades and playback cookies.
///
/// Skipped unless `STASH_URL` is set; see `api_key_library_e2e_test.dart`.
@Tags(['e2e'])
library;

import 'dart:async';
import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/auth/auth_provider.dart';
import 'package:stash_app_flutter/core/data/auth/auth_service.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_client.dart';
import 'package:stash_app_flutter/core/data/graphql/media_headers_provider.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';
import 'package:stash_app_flutter/features/playback/data/repositories/stash_player.dart';
import 'package:stash_app_flutter/core/domain/entities/server_profile.dart';

import 'support/stash_e2e.dart';

void main() {
  late Fixture fixture;

  setUpAll(() async {
    if (skipReason != null) return;
    fixture = await loadFixture();
  });

  group('password profile', skip: skipReason, () {
    test('a successful login response arriving after logout cannot restore the jar', () async {
      final received = Completer<void>();
      final release = Completer<void>();
      final proxy = await stashProxy(
        beforeResponse: (request) async {
          if (request.method == 'POST' && request.uri.path == '/login') {
            received.complete();
            await release.future;
          }
        },
      );
      final url = 'http://127.0.0.1:${proxy.port}';
      final jar = CookieJar();
      final container = await activePasswordProfile(url, jar: jar);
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
      final proxy = await stashProxy(rejectSession: () => reject);
      final jar = CookieJar();
      final url = 'http://127.0.0.1:${proxy.port}';
      final container = await activePasswordProfile(url, jar: jar);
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
      final proxy = await stashProxy(prefix: '/stash');
      final origin = 'http://127.0.0.1:${proxy.port}';
      final container = await activePasswordProfile('$origin/stash/graphql');
      final repo = GraphQLSceneRepository(
        container.read(graphqlClientProvider),
      );
      final page = await repo.findScenesPage(perPage: 1);
      final prepare = container.read(preparePlaybackRequestProvider);
      final media = '/scene/${page.scenes.first.id}/stream';
      final inside = await prepare('$origin/stash$media');
      expect(
        await fetchMedia(inside.url, inside.headers, range: 'bytes=0-1023'),
        served([200, 206]),
      );
      final outside = await prepare('$origin/other$media');
      expect(outside.headers.containsKey('Cookie'), isFalse);
    });

    test(
      'a recovering player reuses a session confirmed moments ago',
      () async {
        var queries = 0;
        final proxy = await stashProxy(
          inspect: (request) {
            if (request.uri.path == '/graphql') queries++;
          },
        );
        final url = 'http://127.0.0.1:${proxy.port}';
        final container = await activePasswordProfile(url);
        final page = await GraphQLSceneRepository(
          container.read(graphqlClientProvider),
        ).findScenesPage(perPage: 1);
        final prepare = container.read(preparePlaybackRequestProvider);
        final media = '$url/scene/${page.scenes.first.id}/stream';
        final before = queries;
        final request = await prepare(media, recovers: true);
        expect(queries, before);
        expect(
          await fetchMedia(request.url, request.headers, range: 'bytes=0-1023'),
          served([200, 206]),
        );
        await prepare(media);
        expect(queries, greaterThan(before));

        await container.read(authProvider.notifier).logout();
        final signedOut = container.read(authProvider.notifier).sessionIsFresh;
        expect(signedOut, isFalse);
      },
    );

    test(
      'password connection check does not read a broken, unused API key',
      () async {
        final built = await clientFor(
          ServerProfile(
            id: 'e2e-unused-key',
            baseUrl: requireEnv('STASH_URL'),
            authMode: AuthMode.password,
          ),
          {
            'username': requireEnv('STASH_USERNAME'),
            'password': requireEnv('STASH_PASSWORD'),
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
        final container = await activePasswordProfile(requireEnv('STASH_URL'));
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
        final server = await stashProxy(
          inspect: (request) {
            if (request.method == 'POST' && request.uri.path == '/login') {
              logins++;
              rejected = false;
            }
          },
          rejectSession: () => rejected,
        );
        final url = 'http://127.0.0.1:${server.port}';
        final container = await activePasswordProfile(url);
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
          await fetchMedia(sceneUrl, request.headers, range: 'bytes=0-1023'),
          served([200, 206]),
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
        final server = await stashProxy(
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
        final container = await activePasswordProfile(url);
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
      'native mpv loads captions with the playback session cookie',
      () async {
        MediaKit.ensureInitialized();
        final served = <String>[];
        var expireOnOpen = false, expired = false;
        final server = await stashProxy(
          inspect: (request) {
            if (request.uri.path.endsWith('/caption')) {
              served.add(request.uri.queryParameters['lang']!);
            } else if (request.method == 'POST' &&
                request.uri.path == '/login') {
              expired = false;
            } else if (expireOnOpen && request.uri.path.endsWith('/stream')) {
              expireOnOpen = false;
              expired = true;
            }
          },
          rejectSession: () => expired,
        );
        final url = 'http://127.0.0.1:${server.port}';
        final container = await activePasswordProfile(url);
        final page = await GraphQLSceneRepository(
          container.read(graphqlClientProvider),
        ).findScenesPage(perPage: 100);
        final scene = page.scenes.firstWhere((s) => s.captions.isNotEmpty);
        final player = StashPlayer(
          configuration: const PlayerConfiguration(vo: 'null'),
          prepareRequest: container.read(preparePlaybackRequestProvider),
        );
        addTearDown(player.dispose);
        final native = player.platform as NativePlayer;
        await native.setProperty('cache-on-disk', 'no');
        await native.setProperty('ao', 'null');
        await native.setProperty('vid', 'auto');

        SubtitleTrack caption(String language, String type) =>
            SubtitleTrack.uri(
              '$url/scene/${scene.id}/caption?lang=$language&type=$type',
            );
        Future<String> shown() async {
          final deadline = DateTime.now().add(const Duration(seconds: 15));
          while (DateTime.now().isBefore(deadline)) {
            final text = player.state.subtitle.first;
            if (text.isNotEmpty) return text;
            await Future<void>.delayed(const Duration(milliseconds: 50));
          }
          return fail('No subtitle; served: $served');
        }

        for (final stream in ['stream', 'stream.mp4']) {
          await player.open(
            Media('$url/scene/${scene.id}/$stream'),
            play: false,
          );
          await player.setSubtitleTrack(caption('en', 'vtt'));
          await player.seek(const Duration(seconds: 2));
          final english = await shown();
          await player.setSubtitleTrack(caption('de', 'srt'));
          expect(await shown(), isNot(english));
          await expectLater(
            player.setSubtitleTrack(caption('fr', 'srt')),
            throwsException,
            reason: 'Stash answers an unknown track with an empty body',
          );
          expect(player.state.track.subtitle, caption('de', 'srt'));
        }
        // Seeking reopens a live transcode, which drops external tracks.
        served.clear();
        await player.seek(const Duration(seconds: 1));
        await shown();
        // The redirect check asks once before mpv does.
        expect(served.toSet(), {'de'});

        // Recovering an expired session reopens the media with its caption.
        expireOnOpen = true;
        await player.open(Media('$url/scene/${scene.id}/stream'), play: false);
        await player.setSubtitleTrack(caption('en', 'vtt'));
        await player.stream.width
            .firstWhere((width) => (width ?? 0) > 0)
            .timeout(const Duration(seconds: 15));
        await player.seek(const Duration(seconds: 2));
        expect(await shown(), contains('tide'));
      },
      skip: !const bool.fromEnvironment('RUN_NATIVE_PLAYER'),
    );

    test('cold start replaces an expired stored session', () async {
      var logins = 0;
      final proxy = await stashProxy(
        inspect: (request) {
          if (request.method == 'POST' && request.uri.path == '/login') {
            logins++;
          }
        },
      );
      final url = 'http://127.0.0.1:${proxy.port}';
      final jar = DefaultCookieJar(ignoreExpires: false);
      await jar.saveFromResponse(Uri.parse('$url/graphql'), [
        Cookie('session', 'expired')
          ..path = '/'
          ..expires = DateTime.now().subtract(const Duration(days: 1)),
      ]);
      final container = await activePasswordProfile(url, jar: jar);
      final page = await GraphQLSceneRepository(
        container.read(graphqlClientProvider),
      ).findScenesPage(perPage: 1);
      expect(page.totalCount, fixture.count('scenes'));
      expect(logins, 1);
      final state = container.read(authProvider);
      expect(state.loginStatus, AuthLoginStatus.loggedIn);
      expect(
        state.cookieHeader,
        allOf(startsWith('session='), isNot('session=expired')),
      );
      expect(
        container.read(mediaHeadersProvider)['Cookie'],
        state.cookieHeader,
      );
    });

    test(
      'logout sends the session to Stash and clears the persisted jar',
      () async {
        final logoutCookies = <String?>[];
        final proxy = await stashProxy(
          inspect: (request) {
            if (request.uri.path == '/logout') {
              logoutCookies.add(
                request.headers.value(HttpHeaders.cookieHeader),
              );
            }
          },
        );
        final url = 'http://127.0.0.1:${proxy.port}';
        final dir = await Directory.systemTemp.createTemp(
          'stashflow-e2e-logout-',
        );
        addTearDown(() => dir.delete(recursive: true));
        PersistCookieJar openJar() =>
            PersistCookieJar(storage: FileStorage(dir.path));
        final container = await activePasswordProfile(url, jar: openJar());
        final auth = container.read(authProvider.notifier);
        expect(await auth.login(), isTrue);
        final session = container.read(authProvider).cookieHeader;

        await auth.logout();
        expect(logoutCookies, [session]);
        expect(
          container.read(authProvider).loginStatus,
          AuthLoginStatus.loggedOut,
        );
        expect(
          await openJar().loadForRequest(Uri.parse('$url/graphql')),
          isEmpty,
        );
        await expectLater(
          GraphQLSceneRepository(container.read(graphqlClientProvider))
              .findScenesPage(perPage: 1),
          throwsA(anything),
        );
      },
    );

    test(
      'reuses a valid cold-start cookie and adopts real Stash rolling cookies',
      () async {
        var logins = 0;
        final proxy = await stashProxy(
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
            username: requireEnv('STASH_USERNAME'),
            password: requireEnv('STASH_PASSWORD'),
          ),
          isTrue,
        );
        final original = await auth.cookieHeaderFor(requestUri: endpoint);
        // Stash signs its session with a timestamp at whole-second precision.
        await Future<void>.delayed(const Duration(seconds: 1));
        final jar = openJar();
        final container = await activePasswordProfile(url, jar: jar);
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
          container.read(mediaHeadersProvider)['Cookie'],
          '${rolled.name}=${rolled.value}',
        );
        expect(container.read(graphqlClientProvider), same(client));
      },
    );

    test('cold startup retries a temporarily unavailable login', () async {
      var logins = 0;
      final proxy = await stashProxy(
        unavailable: (request) =>
            request.method == 'POST' &&
            request.uri.path == '/login' &&
            ++logins == 1,
      );
      final container = await activePasswordProfile(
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
        final proxy = await stashProxy(
          unavailable: (request) =>
              offline &&
              request.method == 'POST' &&
              request.uri.path == '/login',
        );
        final container = await activePasswordProfile(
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
        final container = await activePasswordProfile(
          requireEnv('STASH_URL'),
          failFirstRead: true,
        );
        final auth = container.read(authProvider.notifier);
        await auth.setMode(AuthMode.password);
        expect(container.read(authProvider).loginStatus, AuthLoginStatus.error);
        await auth.updateUsername(requireEnv('STASH_USERNAME'));
        await auth.updatePassword(requireEnv('STASH_PASSWORD'));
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
          final tls = await stashProxy(tls: loopbackTls());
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
            final container = await activePasswordProfile(url, jar: jar);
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
          }, TrustTestProxy(tls.port));
          expect(cleartextMethods, ['GET']);
        },
      );
    }

    test(
      'scheme-less password URL uses the same HTTPS endpoint as GraphQL',
      () async {
        final tls = await stashProxy(tls: loopbackTls());
        await HttpOverrides.runWithHttpOverrides(() async {
          final container = await activePasswordProfile(
            '127.0.0.1:${tls.port}',
          );
          final page = await GraphQLSceneRepository(
            container.read(graphqlClientProvider),
          ).findScenesPage(perPage: 1);
          expect(page.totalCount, fixture.count('scenes'));
        }, TrustTestProxy(tls.port));
      },
    );

    test(
      'checks a non-active password profile with a scheme-less URL',
      () async {
        final tls = await stashProxy(tls: loopbackTls());
        await HttpOverrides.runWithHttpOverrides(() async {
          final built = await clientFor(
            ServerProfile(
              id: 'e2e-password',
              baseUrl: '127.0.0.1:${tls.port}',
              authMode: AuthMode.password,
            ),
            {
              'username': requireEnv('STASH_USERNAME'),
              'password': requireEnv('STASH_PASSWORD'),
            },
          );
          addTearDown(built.container.dispose);
          final page = await GraphQLSceneRepository(built.client)
              .findScenesPage(perPage: 1);
          expect(page.totalCount, fixture.count('scenes'));
        }, TrustTestProxy(tls.port));
      },
    );

    test('rejects a wrong password', () async {
      final auth = await AuthService.create(persistSession: false);
      addTearDown(() => auth.dio.close(force: true));
      final endpoint = Uri.parse(
        normalizeGraphqlServerUrl(requireEnv('STASH_URL')),
      );
      final loggedIn = await auth.login(
        graphqlEndpoint: endpoint,
        username: requireEnv('STASH_USERNAME'),
        password: 'definitely-wrong',
      );
      final cookie = await auth.cookieHeaderFor(requestUri: endpoint);
      expect(loggedIn && cookie.isNotEmpty, isFalse);
    });
  });
}
