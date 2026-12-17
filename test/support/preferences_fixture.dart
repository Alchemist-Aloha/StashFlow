import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stash_app_flutter/core/data/preferences/preferences_cache.dart';

export 'package:stash_app_flutter/core/data/preferences/preferences_cache.dart'
    show openPreferences;
export 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferencesWithCache;

/// Starts with a fresh destination store and legacy installation data.
void seedPreferences(Map<String, Object> values) {
  resetPreferencesCache();
  SharedPreferences.setMockInitialValues(values);
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
}
