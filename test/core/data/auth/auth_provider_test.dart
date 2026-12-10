import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/auth/auth_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/secure_storage_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/setup/domain/models/server_profile.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/server_profiles_provider.dart';

class FakeSecureStorage extends FlutterSecureStorage {
  FakeSecureStorage([Map<String, String>? seed]) : _values = {...?seed};

  final Map<String, String> _values;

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

void main() {
  const profileId = 'test_profile';
  final testProfile = ServerProfile(
    id: profileId,
    name: 'Test Profile',
    baseUrl: 'http://localhost:9999/graphql',
    authMode: AuthMode.password,
  );

  group('AuthProvider', () {
    test('a saved cookie alone cannot restore a password session', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final secureStorage = FakeSecureStorage({
        'profile_${profileId}_username': 'alice',
        'profile_${profileId}_cookie_header': 'session=restored',
      });

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          secureStorageProvider.overrideWithValue(
            AppSecureStorage(
              secureStorage: secureStorage,
              sharedPreferences: prefs,
            ),
          ),
          activeProfileProvider.overrideWithValue(testProfile),
        ],
      );
      addTearDown(container.dispose);

      container.read(authProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      final state = container.read(authProvider);
      expect(state.mode, AuthMode.password);
      expect(state.username, 'alice');
      expect(state.password, '');
      expect(state.cookieHeader, '');
      expect(state.loginStatus, AuthLoginStatus.loggedOut);
    });

    test('hydrates basic mode and sets loggedIn status', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final secureStorage = FakeSecureStorage({
        'profile_${profileId}_username': 'alice',
        'profile_${profileId}_password': 'secret',
      });

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          secureStorageProvider.overrideWithValue(
            AppSecureStorage(
              secureStorage: secureStorage,
              sharedPreferences: prefs,
            ),
          ),
          activeProfileProvider.overrideWithValue(
            testProfile.copyWith(authMode: AuthMode.basic),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(authProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      final state = container.read(authProvider);
      expect(state.mode, AuthMode.basic);
      expect(state.username, 'alice');
      expect(state.password, 'secret');
      expect(state.loginStatus, AuthLoginStatus.loggedIn);
    });

    test('hydrates bearer mode and sets loggedIn status', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final secureStorage = FakeSecureStorage({
        'profile_${profileId}_api_key': 'some-token',
      });

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          secureStorageProvider.overrideWithValue(
            AppSecureStorage(
              secureStorage: secureStorage,
              sharedPreferences: prefs,
            ),
          ),
          activeProfileProvider.overrideWithValue(
            testProfile.copyWith(authMode: AuthMode.bearer),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(authProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      final state = container.read(authProvider);
      expect(state.mode, AuthMode.bearer);
      expect(state.loginStatus, AuthLoginStatus.loggedIn);
    });
  });
}
