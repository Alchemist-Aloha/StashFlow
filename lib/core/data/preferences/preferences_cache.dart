import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences/util/legacy_to_async_migration_util.dart';

SharedPreferencesWithCache? _cache;
Future<SharedPreferencesWithCache>? _opening;

/// One cache per isolate, shared by startup, keybindings and secure fallback.
Future<SharedPreferencesWithCache> openPreferences() async {
  if (_cache case final cache?) return cache;
  if (_opening case final pending?) return pending;
  final pending = _opening = _open();
  try {
    final result = await pending;
    if (identical(_opening, pending)) _cache = result;
    return result;
  } finally {
    if (identical(_opening, pending)) _opening = null;
  }
}

/// Drops the isolate cache when tests replace the platform store.
@visibleForTesting
void resetPreferencesCache() {
  _cache = null;
  _opening = null;
}

Future<SharedPreferencesWithCache> _open() async {
  const marker = 'stashflow_preferences_migrated_v1';
  const options = SharedPreferencesOptions();
  final legacy = await SharedPreferences.getInstance();
  await migrateLegacySharedPreferencesToSharedPreferencesAsyncIfNecessary(
    legacySharedPreferencesInstance: legacy,
    sharedPreferencesAsyncOptions: options,
    migrationCompletedKey: marker,
  );
  // Do not leave a second plaintext copy after secure storage takes ownership.
  for (final key in legacy.getKeys()) {
    if (key == 'server_api_key' || key.startsWith('secure_fallback_')) {
      if (!await legacy.remove(key)) {
        throw StateError('Failed to remove legacy credentials');
      }
    }
  }
  return SharedPreferencesWithCache.create(
    sharedPreferencesOptions: options,
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
}
