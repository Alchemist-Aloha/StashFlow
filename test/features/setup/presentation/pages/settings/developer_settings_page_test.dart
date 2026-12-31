import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/data/preferences/one_time_tips.dart';
import 'package:stash_app_flutter/core/data/preferences/secure_storage_provider.dart';
import 'package:stash_app_flutter/core/data/services/server_error_logs.dart';
import 'package:stash_app_flutter/core/utils/app_log_store.dart';
import 'package:stash_app_flutter/features/setup/presentation/pages/server_error_logs_page.dart';
import 'package:stash_app_flutter/features/setup/presentation/pages/settings/developer_settings_page.dart';

import '../../../../../helpers/test_helpers.dart';

void main() {
  testWidgets('Develop settings re-arms every one-time tip', (tester) async {
    seedPreferences({for (final tip in OneTimeTip.values) tip.key: false});
    final prefs = await openPreferences();

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const DeveloperSettingsPage(),
    );
    await tester.pumpAndSettle();
    final reset = find.byKey(const Key('reset-one-time-tips'));
    await tester.ensureVisible(reset);
    await tester.pumpAndSettle();
    await tester.tap(reset);
    await tester.pumpAndSettle();

    for (final tip in OneTimeTip.values) {
      expect(tip.isPending(prefs), isTrue, reason: tip.name);
    }
    expect(find.text('First-run tips will show again.'), findsOneWidget);
  });

  testWidgets('Saving server error logs needs debug logging', (tester) async {
    seedPreferences({});
    final prefs = await openPreferences();
    addTearDown(() => AppLogStore.instance.isEnabled = false);

    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const DeveloperSettingsPage(),
    );
    await tester.pumpAndSettle();
    final toggle = find.widgetWithText(
      SwitchListTile,
      'Auto-Save Log on Server Errors',
    );
    expect(tester.widget<SwitchListTile>(toggle).onChanged, isNull);

    await tester.tap(find.text('Enable Debug Logging'));
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('200').last);
    await tester.pumpAndSettle();

    expect(prefs.getBool(ServerErrorLogs.enabledKey), isTrue);
    expect(prefs.getInt(ServerErrorLogs.linesKey), 200);
  });

  testWidgets('Saved server error logs are shown newest first', (tester) async {
    seedPreferences({});
    FlutterSecureStorage.setMockInitialValues({
      ServerErrorLogs.storageKey: '["older log","newer log"]',
    });
    ServerErrorLogs.instance = ServerErrorLogs(AppSecureStorage());
    addTearDown(() => ServerErrorLogs.instance = null);

    await pumpTestWidget(
      tester,
      prefs: await openPreferences(),
      child: const ServerErrorLogsPage(),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('newer log')).dy,
      lessThan(tester.getTopLeft(find.text('older log')).dy),
    );
  });

  testWidgets('Clear button deletes saved server error logs', (tester) async {
    seedPreferences({});
    FlutterSecureStorage.setMockInitialValues({
      ServerErrorLogs.storageKey: '["older log"]',
    });
    final logs = ServerErrorLogs.instance = ServerErrorLogs(AppSecureStorage());
    addTearDown(() => ServerErrorLogs.instance = null);

    await pumpTestWidget(
      tester,
      prefs: await openPreferences(),
      child: const DeveloperSettingsPage(),
    );
    await tester.pumpAndSettle();
    final clear = find.text('Clear Saved Server Error Logs');
    await tester.ensureVisible(clear);
    await tester.pumpAndSettle();
    await tester.tap(clear);
    await tester.pumpAndSettle();

    expect(find.text('Saved logs cleared.'), findsOneWidget);
    expect(await logs.read(), isEmpty);
  });
}
