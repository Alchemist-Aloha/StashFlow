import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/auth/auth_provider.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_client.dart';
import 'package:stash_app_flutter/core/data/graphql/media_headers_provider.dart';
import 'package:stash_app_flutter/core/data/server_profiles/server_profiles_provider.dart';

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
        final container = ProviderContainer(
          overrides: [
            activeProfileProvider.overrideWithValue(null),
            serverUrlProvider.overrideWithValue('https://stash.test/graphql'),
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

        const own = 'https://stash.test/scene/1/preview';
        expect((await prepare(own)).headers, auth);
        for (final url in [
          'https://studio.test/trailer.mp4',
          'http://stash.test/scene/1/preview',
          'https://stash.test:444/scene/1/preview',
        ]) {
          final implicit = await prepare(url);
          expect(implicit.url, url);
          expect(implicit.headers, isEmpty);
          expect((await prepare(url, headers: auth)).headers, isEmpty);
        }
      },
    );
  }
}
