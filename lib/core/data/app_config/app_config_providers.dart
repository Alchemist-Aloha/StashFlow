import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../preferences/secure_storage_provider.dart';
import '../preferences/shared_preferences_provider.dart';
import 'app_config_service.dart';

/// Installed by the composition root alongside the preference store.
final appConfigSettingsProvider = Provider<AppConfigSettings>((ref) {
  throw StateError('No portable settings registry installed');
});

final appConfigServiceProvider = FutureProvider<AppConfigService>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return AppConfigService(
    settingsRegistry: ref.watch(appConfigSettingsProvider),
    preferences: ref.watch(sharedPreferencesProvider),
    secureStorage: ref.watch(secureStorageProvider),
    appVersion: '${info.version}+${info.buildNumber}',
    now: DateTime.now,
  );
});
