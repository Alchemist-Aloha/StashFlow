import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/auth/auth_provider.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_client.dart';
import 'package:stash_app_flutter/core/data/graphql/media_headers_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/data/server_profiles/server_profiles_provider.dart';

import '../../../support/preferences_fixture.dart';

class MockAuthProvider extends AuthProvider {
  MockAuthProvider(this._state);
  final AuthState _state;

  @override
  AuthState build() => _state;
}

void main() {
  group('mediaHeadersProvider', () {
    test('injects Basic Authorization header and EXCLUDES ApiKey when mode is basic', () {
      final container = ProviderContainer(
        overrides: [
          serverApiKeyProvider.overrideWithValue('some-token'),
          authProvider.overrideWith(
            () => MockAuthProvider(
              AuthState.initial().copyWith(
                mode: AuthMode.basic,
                username: 'alice',
                password: 'secret',
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final headers = container.read(mediaHeadersProvider);

      final expectedBase64 = base64Encode(utf8.encode('alice:secret'));
      expect(headers['Authorization'], 'Basic $expectedBase64');
      expect(headers.containsKey('ApiKey'), false);
    });

    test('injects Bearer Authorization header and EXCLUDES ApiKey when mode is bearer', () {
      final container = ProviderContainer(
        overrides: [
          serverApiKeyProvider.overrideWithValue('some-token'),
          authProvider.overrideWith(
            () => MockAuthProvider(
              AuthState.initial().copyWith(mode: AuthMode.bearer),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final headers = container.read(mediaHeadersProvider);

      expect(headers['Authorization'], 'Bearer some-token');
      expect(headers.containsKey('ApiKey'), false);
    });
  });

  for (final (mode, header) in [
    (AuthMode.apiKey, 'ApiKey'),
    (AuthMode.bearer, 'Authorization'),
    (AuthMode.basic, 'Authorization'),
  ]) {
    test(
      'playback sends ${mode.name} credentials only to the server',
      () async {
        seedPreferences({});
        final prefs = await openPreferences();
        final seen = <String>[];
        final missingAuth = <String>[];
        final foreign = <String>[];
        final other = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => other.close(force: true));
        other.listen((request) {
          foreign.add(request.uri.path);
          unawaited(request.response.close());
        });
        final trailer = 'http://127.0.0.1:${other.port}/trailer.mp4?sig=a';
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((request) {
          final path = request.uri.path;
          seen.add('${request.method} $path');
          if (request.headers.value(header) == null) missingAuth.add(path);
          final location = switch (path) {
            '/away' || '/away/stream.mp4' => trailer,
            '/hop' => '/away',
            '/moved' => '/preview',
            '/loop' => '/loop',
            _ => null,
          };
          if (location != null) {
            request.response
              ..statusCode = HttpStatus.found
              ..headers.set('location', location);
          }
          unawaited(request.response.close());
        });
        final base = 'http://127.0.0.1:${server.port}';
        final container = ProviderContainer(
          overrides: [
            activeProfileProvider.overrideWithValue(null),
            sharedPreferencesProvider.overrideWithValue(prefs),
            serverUrlProvider.overrideWithValue('$base/graphql'),
            serverApiKeyProvider.overrideWithValue('some-token'),
            authProvider.overrideWith(
              () => MockAuthProvider(
                AuthState.initial().copyWith(
                  mode: mode,
                  username: 'alice',
                  password: 'secret',
                ),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);
        final prepare = container.read(preparePlaybackRequestProvider);
        final auth = container.read(mediaHeadersProvider);
        expect(auth, contains(header));

        // Redirects within the server are left to the player.
        for (final path in ['/preview', '/moved', '/scene/1/stream.mp4']) {
          final request = await prepare('$base$path');
          expect(request.url, '$base$path');
          expect(request.headers, auth);
        }
        expect(seen, contains('HEAD /scene/1/stream.mp4'));
        expect(seen, isNot(contains('GET /scene/1/stream.mp4')));

        for (final path in ['/away', '/hop', '/away/stream.mp4']) {
          final request = await prepare('$base$path');
          expect(request.url, trailer);
          expect(request.headers, isEmpty);
        }
        await expectLater(prepare('$base/loop'), throwsA(isA<Exception>()));

        // Turned off, the address is not asked; other sites still get nothing.
        await prefs.setBool(mediaRedirectCheckKey, false);
        seen.clear();
        final unchecked = await prepare('$base/away');
        expect(unchecked.url, '$base/away');
        expect(unchecked.headers, auth);
        expect((await prepare(trailer)).headers, isEmpty);
        expect(seen, isEmpty);
        await prefs.setBool(mediaRedirectCheckKey, true);
        expect(missingAuth, isEmpty);

        seen.clear();
        for (final url in [
          trailer,
          '${base.replaceFirst('http', 'https')}/x',
        ]) {
          final implicit = await prepare(url);
          expect(implicit.url, url);
          expect(implicit.headers, isEmpty);
          expect((await prepare(url, headers: auth)).headers, isEmpty);
        }
        expect(seen, isEmpty);
        expect(foreign, isEmpty);
      },
    );
  }
}
