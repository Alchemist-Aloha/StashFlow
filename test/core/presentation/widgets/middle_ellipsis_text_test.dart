import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/presentation/widgets/middle_ellipsis_text.dart';

void main() {
  Future<String> shown(WidgetTester tester, String text) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 120,
            child: MiddleEllipsisText(
              text,
              maxLines: 2,
              style: const TextStyle(fontSize: 10),
            ),
          ),
        ),
      ),
    );
    return tester.widget<Text>(find.byType(Text)).data!;
  }

  testWidgets('short text is shown whole', (tester) async {
    expect(await shown(tester, 'Short title'), 'Short title');
  });

  testWidgets('long text keeps its start and end', (tester) async {
    const text =
        'studio_scene_with_a_very_long_descriptive_name_that_goes_on_and_on_'
        'and_on_2024-05-01_part2';
    final result = await shown(tester, text);
    final ellipsis = String.fromCharCode(0x2026);
    expect(result, contains(ellipsis));
    final [head, tail] = result.replaceAll('\n', '').split(ellipsis);
    expect(text.startsWith(head), isTrue);
    expect(text.endsWith(tail), isTrue);
    expect(head, startsWith('studio'));
    expect(tail, endsWith('part2'));
  });

  testWidgets('earlier lines wrap naturally before the cut line', (
    tester,
  ) async {
    const text =
        'Alpha beta gamma delta epsilon zeta eta theta iota kappa lambda mu '
        'nu xi omicron pi rho sigma tau upsilon phi chi psi omega final';
    final result = await shown(tester, text);
    final [firstLine, lastLine] = result.split('\n');
    expect(text.startsWith(firstLine), isTrue);
    expect(lastLine, endsWith('final'));
    expect(lastLine, contains(String.fromCharCode(0x2026)));
  });
}
