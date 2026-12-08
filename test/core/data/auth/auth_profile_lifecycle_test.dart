import 'dart:async';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/auth/auth_provider.dart';
import 'package:stash_app_flutter/core/data/auth/auth_service.dart';
import 'package:stash_app_flutter/core/data/preferences/secure_storage_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/setup/domain/models/server_profile.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/server_profiles_provider.dart';

const profileA = ServerProfile(
  id: 'a',
  baseUrl: 'http://server-a/graphql',
  authMode: AuthMode.password,
);
const profileB = ServerProfile(
  id: 'b',
  baseUrl: 'http://server-b/graphql',
  authMode: AuthMode.password,
);

class ProfileSelection extends Notifier<ServerProfile> {
  @override
  ServerProfile build() => profileA;

  void select(ServerProfile profile) => state = profile;
}

final selectionProvider = NotifierProvider<ProfileSelection, ServerProfile>(
  ProfileSelection.new,
);

class DelayedStorage extends AppSecureStorage {
  final values = <String, String>{
    'profile_a_username': 'alice',
    'profile_a_password': 'secret-a',
    'profile_a_cookie_header': 'session=A',
    'profile_b_username': 'bob',
    'profile_b_password': 'secret-b',
    'profile_b_cookie_header': 'session=B',
  };
  String? blockedKey;
  final gate = Completer<void>();

  @override
  Future<String?> read({required String key}) async {
    final value = values[key];
    if (key == blockedKey) await gate.future;
    return value;
  }

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({required String key}) async => values.remove(key);
}

class DelayedLoginService extends AuthService {
  DelayedLoginService() : super(dio: Dio(), cookieJar: CookieJar());

  final response = Completer<bool>();
  bool delayProfileA = false;
  final requests = <(Uri, String, String)>[];
  final sessions = <String>{};

  @override
  Future<bool> login({
    required Uri graphqlEndpoint,
    required String username,
    required String password,
    CancelToken? cancelToken,
  }) async {
    requests.add((graphqlEndpoint, username, password));
    final ok = delayProfileA && graphqlEndpoint.host == 'server-a'
        ? await response.future
        : true;
    if (ok) sessions.add(graphqlEndpoint.host);
    return ok;
  }

  @override
  Future<void> logout({required Uri graphqlEndpoint}) async {
    sessions.remove(graphqlEndpoint.host);
  }

  @override
  Future<String> cookieHeaderFor({required Uri requestUri}) async =>
      !sessions.contains(requestUri.host)
      ? ''
      : requestUri.host == 'server-a'
      ? 'session=A'
      : 'session=B';
}

Future<void> settle() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late DelayedStorage storage;
  late DelayedLoginService service;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    storage = DelayedStorage();
    service = DelayedLoginService();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        secureStorageProvider.overrideWithValue(storage),
        activeProfileProvider.overrideWith(
          (ref) => ref.watch(selectionProvider),
        ),
        authServiceProvider.overrideWith((ref) async => service),
      ],
    );
  });

  tearDown(() {
    container.dispose();
    service.dio.close(force: true);
  });

  test(
    'late hydration cannot replace the active profile credentials',
    () async {
      storage.blockedKey = 'profile_a_username';
      container.read(authProvider);
      await settle();
      container.read(selectionProvider.notifier).select(profileB);
      container.read(authProvider);
      await settle();
      expect(container.read(authProvider).username, 'bob');

      storage.gate.complete();
      await settle();

      final state = container.read(authProvider);
      expect(state.username, 'bob');
      expect(state.password, 'secret-b');
      expect(state.cookieHeader, 'session=B');
    },
  );

  test('late login response cannot update a different profile', () async {
    service.delayProfileA = true;
    container.read(authProvider);
    await settle();
    expect(service.requests.single, (
      Uri.parse(profileA.baseUrl),
      'alice',
      'secret-a',
    ));

    container.read(selectionProvider.notifier).select(profileB);
    container.read(authProvider);
    await settle();
    service.response.complete(false);
    await settle();

    final state = container.read(authProvider);
    expect(state.username, 'bob');
    expect(state.cookieHeader, 'session=B');
    expect(state.loginStatus, AuthLoginStatus.loggedIn);
    expect(state.errorMessage, isNull);
  });

  test(
    'early login waits for hydration and shares the automatic login',
    () async {
      storage.blockedKey = 'profile_a_username';
      service.delayProfileA = true;
      final first = container.read(authProvider.notifier).login();
      final second = container.read(authProvider.notifier).login();
      await settle();
      expect(service.requests, isEmpty);
      expect(container.read(authProvider).errorMessage, isNull);

      storage.gate.complete();
      await settle();
      expect(service.requests.single, (
        Uri.parse(profileA.baseUrl),
        'alice',
        'secret-a',
      ));
      service.response.complete(true);
      expect(await first, isTrue);
      expect(await second, isTrue);
      expect(
        container.read(authProvider).loginStatus,
        AuthLoginStatus.loggedIn,
      );
    },
  );

  test(
    'a login waiting for hydration is cancelled by a profile switch',
    () async {
      storage.blockedKey = 'profile_a_username';
      final login = container.read(authProvider.notifier).login();
      await settle();
      container.read(selectionProvider.notifier).select(profileB);
      container.read(authProvider);
      await settle();

      storage.gate.complete();
      expect(await login, isFalse);
      expect(
        service.requests.every((request) => request.$1.host == 'server-b'),
        isTrue,
      );
      expect(container.read(authProvider).username, 'bob');
    },
  );

  test(
    'credential edits wait for hydration and invalidate an older login',
    () async {
      storage.blockedKey = 'profile_a_username';
      service.delayProfileA = true;
      final edit = container
          .read(authProvider.notifier)
          .updateUsername('new-alice');
      await settle();
      storage.gate.complete();
      await edit;
      await settle();
      expect(container.read(authProvider).username, 'new-alice');

      final login = container.read(authProvider.notifier).login();
      await settle();
      expect(service.requests.last.$2, 'new-alice');
      service.response.complete(true);
      expect(await login, isTrue);
      expect(container.read(authProvider).username, 'new-alice');
    },
  );

  test(
    'logout prevents an in-flight login from restoring runtime auth',
    () async {
      service.delayProfileA = true;
      container.read(authProvider);
      await settle();
      await container.read(authProvider.notifier).logout();
      service.response.complete(true);
      await settle();
      expect(
        container.read(authProvider).loginStatus,
        AuthLoginStatus.loggedOut,
      );
      expect(container.read(authProvider).cookieHeader, isEmpty);
      expect(storage.values['profile_a_cookie_header'], isNull);
    },
  );

  test('failed login does not reuse or erase a legacy raw header', () async {
    service.delayProfileA = true;
    container.read(authProvider);
    await settle();
    expect(container.read(authProvider).cookieHeader, isEmpty);
    expect(storage.values['profile_a_cookie_header'], 'session=A');

    service.response.complete(false);
    await settle();
    expect(container.read(authProvider).loginStatus, AuthLoginStatus.error);
    expect(container.read(authProvider).cookieHeader, isEmpty);
    expect(storage.values['profile_a_cookie_header'], 'session=A');
  });

  test('disposed hydration does not access notifier state', () async {
    storage.blockedKey = 'profile_a_username';
    container.read(authProvider);
    await settle();
    container.dispose();
    storage.gate.complete();
    await settle();
  });
}
