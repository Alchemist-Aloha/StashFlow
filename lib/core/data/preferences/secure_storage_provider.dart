import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/preferences_cache.dart';

import '../../utils/app_log_store.dart';

abstract interface class AppSecureStorageStore {
  Future<String?> read({required String key});

  Future<void> write({required String key, required String? value});

  Future<void> delete({required String key});
}

class AppSecureStorage implements AppSecureStorageStore {
  AppSecureStorage({
    FlutterSecureStorage? secureStorage,
    this._sharedPreferences,
  }) : _secureStorage =
           secureStorage ??
           const FlutterSecureStorage(
             mOptions: MacOsOptions(usesDataProtectionKeychain: false),
           );

  static const String _fallbackPrefix = 'secure_fallback_';

  final FlutterSecureStorage _secureStorage;
  final SharedPreferencesWithCache? _sharedPreferences;
  SharedPreferencesWithCache? _lazyPrefs;

  @override
  Future<String?> read({required String key}) async {
    try {
      final value = await _secureStorage.read(key: key);
      if (value != null) {
        return value;
      }
    } on PlatformException catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'read',
        e,
        stackTrace,
        source: 'secure_storage_provider',
      );
      if (!_shouldFallback(e)) rethrow;
    }
    final prefs = await _resolvePrefs();
    return prefs?.getString('$_fallbackPrefix$key');
  }

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      return delete(key: key);
    }
    try {
      await _secureStorage.write(key: key, value: value);
      final prefs = await _resolvePrefs();
      await prefs?.remove('$_fallbackPrefix$key');
      return;
    } on PlatformException catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'write',
        e,
        stackTrace,
        source: 'secure_storage_provider',
      );
      if (!_shouldFallback(e)) rethrow;
      final prefs = await _resolvePrefs();
      await prefs?.setString('$_fallbackPrefix$key', value);
    }
  }

  @override
  Future<void> delete({required String key}) async {
    try {
      await _secureStorage.delete(key: key);
    } on PlatformException catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'delete',
        e,
        stackTrace,
        source: 'secure_storage_provider',
      );
      if (!_shouldFallback(e)) rethrow;
    }
    final prefs = await _resolvePrefs();
    await prefs?.remove('$_fallbackPrefix$key');
  }

  bool _shouldFallback(PlatformException e) {
    if (e.code == '-34018' || e.details == -34018 || e.details == '-34018') {
      return true;
    }
    final code = e.code.toLowerCase();
    if (code.contains('unexpected security result code')) {
      return true;
    }
    final message = (e.message ?? '').toLowerCase();
    return message.contains('-34018') ||
        message.contains('required entitlement') ||
        message.contains('unexpected security result code');
  }

  Future<SharedPreferencesWithCache?> _resolvePrefs() async {
    if (_sharedPreferences != null) return _sharedPreferences;
    _lazyPrefs ??= await openPreferences();
    return _lazyPrefs;
  }
}

final secureStorageProvider = Provider<AppSecureStorage>((ref) {
  return AppSecureStorage();
});
