import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/desktop_settings_provider.dart';

void main() {
  test('desktop settings are reset for each app session', () async {
    seedPreferences({'desktop_volume': 0.4, 'desktop_is_muted': true});
    final prefs = await openPreferences();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final settings = container.read(desktopSettingsProvider);
    expect(settings.volume, 1);
    expect(settings.isMuted, isFalse);

    await container.read(desktopSettingsProvider.notifier).setVolume(2);
    await container.read(desktopSettingsProvider.notifier).toggleMute();

    expect(container.read(desktopSettingsProvider).volume, 1);
    expect(container.read(desktopSettingsProvider).isMuted, isTrue);
    expect(prefs.getDouble('desktop_volume'), 0.4);
    expect(prefs.getBool('desktop_is_muted'), isTrue);
  });
}
