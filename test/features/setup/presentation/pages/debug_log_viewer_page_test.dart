import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/utils/app_log_store.dart';
import 'package:stash_app_flutter/features/setup/presentation/pages/debug_log_viewer_page.dart';

void main() {
  testWidgets('logging during a build does not rebuild the open viewer', (
    tester,
  ) async {
    final log = AppLogStore.instance
      ..isEnabled = true
      ..clear();
    addTearDown(
      () => log
        ..isEnabled = false
        ..clear(),
    );

    Widget app({required bool logInBuild}) => MaterialApp(
      home: Column(
        children: [
          const Expanded(child: DebugLogViewerPage()),
          Builder(
            builder: (_) {
              if (logInBuild) log.add('from build');
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
    await tester.pumpWidget(app(logInBuild: false));
    await tester.pumpWidget(app(logInBuild: true));
    expect(tester.takeException(), isNull);

    await tester.pump();
    expect(find.textContaining('from build'), findsOneWidget);
  });
}
