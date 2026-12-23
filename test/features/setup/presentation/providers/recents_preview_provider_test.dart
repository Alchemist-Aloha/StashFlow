import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/pages/settings/security_settings_page.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/recents_preview_provider.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../../../support/preferences_fixture.dart';

void main() {
  const channel = MethodChannel('stash_app_flutter/recents_preview');

  Future<List<Object?>> pump(WidgetTester tester) async {
    final sent = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      sent.add(call.arguments);
      return null;
    });
    seedPreferences({});
    final prefs = await openPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SecuritySettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return sent;
  }

  testWidgets('Android starts hidden, then saves and applies a new choice', (
    tester,
  ) async {
    final sent = await pump(tester);
    expect(sent, ['hidden']);

    await tester.ensureVisible(find.text('Blurred'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Blurred'));
    await tester.pumpAndSettle();

    expect(sent, ['hidden', 'blurred']);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SecuritySettingsPage)),
    );
    expect(
      container.read(recentsPreviewModeProvider),
      RecentsPreviewMode.blurred,
    );
    expect(
      container
          .read(sharedPreferencesProvider)
          .getString('recents_preview_mode'),
      'blurred',
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('other platforms do not offer the setting', (tester) async {
    await pump(tester);
    expect(find.text('Recent apps preview'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
