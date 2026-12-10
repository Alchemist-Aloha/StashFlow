/// Profile switching, auth-mode ownership and credential hydration.
///
/// Skipped unless `STASH_URL` is set; see `api_key_library_e2e_test.dart`.
@Tags(['e2e'])
library;

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/auth/auth_provider.dart';
import 'package:stash_app_flutter/core/data/auth/auth_service.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_client.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/core/data/graphql/media_headers_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/secure_storage_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';
import 'package:stash_app_flutter/features/setup/domain/models/server_profile.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/profile_credentials_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/server_profiles_provider.dart';

import 'support/stash_e2e.dart';

void main() {
  late Fixture fixture;

  setUpAll(() async {
    if (skipReason != null) return;
    fixture = await loadFixture();
  });

  // Regressions found by the 2026-12-08 auth audit.
  group('profile auth', skip: skipReason, () {
    test(
      'switching to a profile edited while inactive uses its saved auth mode',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final storage = AppSecureStorage(
          secureStorage: MemoryFlutterSecureStorage(),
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
        final url = requireEnv('STASH_URL');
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
          username: requireEnv('STASH_USERNAME'),
          password: requireEnv('STASH_PASSWORD'),
        );
        await profiles.addProfile(b);
        await container.read(authProvider.notifier).setMode(AuthMode.password);
        await profiles.updateProfileCredentials(
          profileId: a,
          apiKey: requireEnv('STASH_API_KEY'),
        );
        await profiles.addProfile(
          ServerProfile(id: a, baseUrl: url, authMode: AuthMode.apiKey),
        );

        // Activate A, then switch B to API key mode while it is inactive.
        await active.set(a);
        await profiles.updateProfileCredentials(
          profileId: b.id,
          apiKey: requireEnv('STASH_API_KEY'),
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
          secureStorage: MemoryFlutterSecureStorage(),
          sharedPreferences: prefs,
        );
        await storage.write(
          key: 'profile_e2e-cold-key_api_key',
          value: requireEnv('STASH_API_KEY'),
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
                baseUrl: requireEnv('STASH_URL'),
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
        final jar = CountingCookieJar();
        final container = await activePasswordProfile(
          requireEnv('STASH_URL'),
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
