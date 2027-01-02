import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/data/auth/auth_mode.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_client.dart';
import 'package:stash_app_flutter/core/data/graphql/media_headers_provider.dart';
import 'package:stash_app_flutter/core/data/server_profiles/server_profiles_provider.dart';
import 'package:stash_app_flutter/core/domain/entities/server_profile.dart';
import 'package:stash_app_flutter/features/setup/presentation/pages/settings/server_settings_page.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/settings_page_shell.dart';

import '../../../../../helpers/test_helpers.dart';

void main() {
  late SharedPreferencesWithCache prefs;

  setUp(() async {
    seedPreferences({});
    prefs = await openPreferences();
  });

  testWidgets('ServerSettingsPage renders add profile FAB with tooltip', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const Scaffold(body: ServerSettingsPage()),
    );
    await tester.pumpAndSettle();

    final fab = find.byType(FloatingActionButton);
    expect(fab, findsOneWidget);

    final widget = tester.widget<FloatingActionButton>(fab);
    expect(widget.tooltip, isNotNull);
    // The tooltip string comes from l10n.settings_server_profile_add, which should be 'Add Profile' in english
    expect(widget.tooltip, 'Add Profile');
    expect(find.byType(SettingsEmptyState), findsOneWidget);

    await tester.tap(fab);
    await tester.pumpAndSettle();
    final certificateCheckbox = find.byType(CheckboxListTile);
    expect(tester.widget<CheckboxListTile>(certificateCheckbox).value, false);
    expect(
      tester.getTopLeft(certificateCheckbox).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.byType(TextFormField).at(1)).dy,
      ),
    );
    await tester.tap(certificateCheckbox);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(certificateCheckbox).value, true);
  });

  testWidgets(
    'request timeout and redirect check have defaults and are saved',
    (tester) async {
      await pumpTestWidget(
        tester,
        prefs: prefs,
        overrides: [
          serverProfilesProvider.overrideWithValue(const [
            ServerProfile(
              id: 'p',
              baseUrl: 'http://localhost:9999',
              authMode: AuthMode.apiKey,
            ),
          ]),
        ],
        child: const ServerSettingsPage(),
      );
      await tester.pumpAndSettle();
      final slider = find.byType(Slider);
      expect(tester.widget<Slider>(slider).value, 15);
      await tester.drag(slider, const Offset(2000, 0));
      await tester.pumpAndSettle();

      expect(prefs.getInt(graphqlTimeoutSetting.key), 120);

      final redirects = find.byType(Switch);
      expect(tester.widget<Switch>(redirects).value, isTrue);
      await tester.ensureVisible(redirects);
      await tester.pumpAndSettle();
      await tester.tap(redirects);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(redirects).value, isFalse);
      expect(mediaRedirectCheckEnabled(prefs), isFalse);
    },
  );
}
