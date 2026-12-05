import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/features/setup/domain/entities/update_info.dart';
import 'package:stash_app_flutter/features/setup/presentation/pages/settings/support_settings_page.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/update_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/app_update_dialog.dart';

import '../../../../../helpers/test_helpers.dart';

class _AvailableUpdate extends AppUpdate {
  @override
  Future<UpdateInfo?> build() async => const UpdateInfo(
    isUpdateAvailable: true,
    latestVersion: 'v9.0.0',
    currentVersion: '1.0.0',
    releaseUrl: 'https://example.test/release',
    androidApkUrl: 'https://example.test/StashFlow-arm64-v8a.apk',
  );
}

void main() {
  testWidgets('Android update card opens the in-app installer', (tester) async {
    await pumpTestWidget(
      tester,
      overrides: [appUpdateProvider.overrideWith(_AvailableUpdate.new)],
      child: const SupportSettingsPage(),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.download_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.download_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(AppUpdateDialog), findsOneWidget);
    expect(find.text('Download & Install'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
