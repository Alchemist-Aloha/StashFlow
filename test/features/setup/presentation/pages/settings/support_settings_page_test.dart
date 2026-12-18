import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/navigation/presentation/pages/shell_page.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/navigation_tabs_provider.dart';
import 'package:stash_app_flutter/features/setup/domain/entities/update_info.dart';
import 'package:stash_app_flutter/features/setup/presentation/pages/settings/support_settings_page.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/update_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/app_update_dialog.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../../../../helpers/test_helpers.dart';

class _AvailableUpdate extends AppUpdate {
  _AvailableUpdate([this.version]);

  final String Function()? version;

  @override
  Future<UpdateInfo?> build() async => UpdateInfo(
    isUpdateAvailable: true,
    latestVersion: version?.call() ?? 'v9.0.0',
    currentVersion: '1.0.0',
    releaseUrl: 'https://example.test/release',
    androidApkUrl: 'https://example.test/StashFlow-arm64-v8a.apk',
  );
}

void main() {
  testWidgets(
    'Support refreshes each visit without repeating the startup dialog',
    (tester) async {
      var build = 121;
      var requests = 0;
      final router = GoRouter(
        initialLocation: '/scenes',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) => ShellPage(navigationShell: shell),
            branches: [
              for (final type in NavigationTabType.values)
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/${type.id}',
                      builder: (_, _) => const Scaffold(),
                    ),
                  ],
                ),
            ],
          ),
          GoRoute(
            path: '/support',
            builder: (_, _) => const SupportSettingsPage(),
          ),
        ],
      );
      addTearDown(router.dispose);
      await pumpTestWidget(
        tester,
        overrides: [
          appUpdateProvider.overrideWith(
            () => _AvailableUpdate(() {
              requests++;
              return 'nightly 1.46.0+$build';
            }),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ShellPage)),
        listen: false,
      );
      // Keep the completed result cached across route changes.
      final subscription = container.listen(appUpdateProvider, (_, _) {});
      addTearDown(subscription.close);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(find.byType(AppUpdateDialog), findsOneWidget);
      expect(find.textContaining('1.46.0+121'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AppUpdateDialog), findsNothing);
      expect(await container.read(startupUpdateCheckProvider.future), isNull);
      await tester.pumpAndSettle();

      for (build = 122; build <= 123; build++) {
        unawaited(router.push<void>('/support'));
        await tester.pumpAndSettle();
        expect(find.textContaining('1.46.0+$build'), findsOneWidget);
        expect(find.byType(AppUpdateDialog), findsNothing);
        expect(requests, build - 120);
        router.pop();
        await tester.pumpAndSettle();
      }
    },
  );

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
