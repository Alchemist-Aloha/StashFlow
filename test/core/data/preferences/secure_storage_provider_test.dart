import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/secure_storage_provider.dart';

class _StubFlutterSecureStorage extends FlutterSecureStorage {
  _StubFlutterSecureStorage({this.onRead, this.onWrite, this.onDelete});

  final Future<String?> Function(String key)? onRead;
  final Future<void> Function(String key, String? value)? onWrite;
  final Future<void> Function(String key)? onDelete;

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
    return onRead != null ? onRead!(key) : null;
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
    if (onWrite != null) {
      await onWrite!(key, value);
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
    if (onDelete != null) {
      await onDelete!(key);
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppSecureStorage', () {
    test('default storage disables macOS data protection keychain', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final recordedCalls = <MethodCall>[];
      const channel = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            recordedCalls.add(call);
            return null;
          });
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      final storage = AppSecureStorage(sharedPreferences: prefs);
      await storage.write(key: 'profile_1_cookie_header', value: 'session=1');

      expect(recordedCalls, hasLength(1));
      final args = recordedCalls.single.arguments as Map<Object?, Object?>;
      final options = args['options'] as Map<Object?, Object?>;
      expect(options['usesDataProtectionKeychain'], 'false');
    });

    test(
      'reads fallback value when write fails with -34018 and read returns null',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final storage = AppSecureStorage(
          sharedPreferences: prefs,
          secureStorage: _StubFlutterSecureStorage(
            onWrite: (_, _) async {
              throw PlatformException(
                code: 'Unexpected security result code',
                message: 'Code: -34018, Message: A required entitlement isn\'t present.',
                details: -34018,
              );
            },
            // Simulates macOS 15 SecItemCopyMatching returning errSecItemNotFound -> null.
            onRead: (_) async => null,
            onDelete: (_) async {},
          ),
        );

        await storage.write(
          key: 'profile_test_cookie_header',
          value: 'session=abc',
        );
        expect(
          await storage.read(key: 'profile_test_cookie_header'),
          'session=abc',
        );

        await storage.delete(key: 'profile_test_cookie_header');
        expect(await storage.read(key: 'profile_test_cookie_header'), isNull);
      },
    );

    test(
      'falls back on localized -34018 PlatformException via code and details',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final storage = AppSecureStorage(
          sharedPreferences: prefs,
          secureStorage: _StubFlutterSecureStorage(
            onWrite: (_, _) async {
              throw PlatformException(
                code: 'Unexpected security result code',
                message: 'Code: -34018, Message: 缺少所需的授权。',
                details: -34018,
              );
            },
            onRead: (_) async {
              throw PlatformException(
                code: 'Unexpected security result code',
                message: 'Code: -34018, Message: 缺少所需的授权。',
                details: -34018,
              );
            },
          ),
        );

        await storage.write(key: 'profile_1_password', value: 'tv');
        expect(await storage.read(key: 'profile_1_password'), 'tv');
      },
    );

    test('successful secure write clears stale fallback value', () async {
      SharedPreferences.setMockInitialValues({
        'secure_fallback_profile_1_cookie_header': 'session=stale',
      });
      final prefs = await SharedPreferences.getInstance();
      final keychain = <String, String>{};

      final storage = AppSecureStorage(
        sharedPreferences: prefs,
        secureStorage: _StubFlutterSecureStorage(
          onWrite: (key, value) async {
            if (value != null) keychain[key] = value;
          },
          onRead: (key) async => keychain[key],
          onDelete: (key) async => keychain.remove(key),
        ),
      );

      // Before write, existing fallback value is still readable.
      expect(
        await storage.read(key: 'profile_1_cookie_header'),
        'session=stale',
      );

      // Writing succeeds in keychain and removes the fallback entry.
      await storage.write(
        key: 'profile_1_cookie_header',
        value: 'session=fresh',
      );
      expect(
        prefs.containsKey('secure_fallback_profile_1_cookie_header'),
        isFalse,
      );
      expect(
        await storage.read(key: 'profile_1_cookie_header'),
        'session=fresh',
      );

      // Deleting from keychain does not resurrect the old fallback value.
      keychain.remove('profile_1_cookie_header');
      expect(await storage.read(key: 'profile_1_cookie_header'), isNull);
    });

    test('rethrows unrelated PlatformException', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final storage = AppSecureStorage(
        sharedPreferences: prefs,
        secureStorage: _StubFlutterSecureStorage(
          onWrite: (_, _) async {
            throw PlatformException(code: 'other_error', message: 'boom');
          },
          onRead: (_) async {
            throw PlatformException(code: 'other_error', message: 'boom');
          },
          onDelete: (_) async {
            throw PlatformException(code: 'other_error', message: 'boom');
          },
        ),
      );

      await expectLater(
        () => storage.write(key: 'k', value: 'v'),
        throwsA(isA<PlatformException>()),
      );
      await expectLater(
        () => storage.read(key: 'k'),
        throwsA(isA<PlatformException>()),
      );
      await expectLater(
        () => storage.delete(key: 'k'),
        throwsA(isA<PlatformException>()),
      );
    });
  });
}
