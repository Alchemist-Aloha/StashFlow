import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Opens a caption engine dropdown by [key] and picks the item [label].
Future<void> pickCaptionEngine(
  WidgetTester tester,
  String key,
  String label,
) async {
  final field = find.byKey(ValueKey(key));
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Finds [label] shown as the dropdown [key]'s current value.
Finder captionEngineValue(String key, String label) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(label));
