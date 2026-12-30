import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/presentation/providers/detail_strip_order.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/features/setup/presentation/pages/settings/detail_strips_customization_page.dart';

import '../../../../../helpers/test_helpers.dart';
import '../../../../../support/preferences_fixture.dart';

void main() {
  test('saved order drops unknown names and appends missing strips', () async {
    seedPreferences({
      'detail_strip_order_performer': [
        'images',
        'gone',
        'chapters',
        'images',
        'scenes',
      ],
    });
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await openPreferences()),
      ],
    );
    addTearDown(container.dispose);
    expect(
      container.read(detailStripOrderProvider(DetailStripPage.performer)),
      [DetailStrip.images, DetailStrip.scenes, DetailStrip.galleries],
    );
  });

  for (final (width, scale) in [(320.0, 2.0), (500.0, 1.0), (1200.0, 0.5)]) {
    testWidgets('lists every page at width $width, scale $scale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpTestWidget(
        tester,
        child: Theme(
          data: AppTheme.buildTheme(
            Brightness.light,
            Colors.teal,
            fontSizeFactor: scale,
          ),
          child: const DetailStripsCustomizationPage(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Gallery Details'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('dragging saves only that page and Reset restores it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    seedPreferences({});
    final prefs = await openPreferences();
    await pumpTestWidget(
      tester,
      prefs: prefs,
      child: const DetailStripsCustomizationPage(),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ReorderableDragStartListener).first),
    );
    // Small steps, as a finger moves: the row must win over page scrolling.
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 500));
    await gesture.up();
    await tester.pumpAndSettle();
    final saved = prefs.getStringList('detail_strip_order_scene')!;
    expect(saved.first, 'moreFromPerformers');
    expect(saved, hasLength(4));
    expect(prefs.containsKey('detail_strip_order_performer'), isFalse);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(prefs.containsKey('detail_strip_order_scene'), isFalse);
    expect(
      ProviderScope.containerOf(
        tester.element(find.byType(DetailStripsCustomizationPage)),
      ).read(detailStripOrderProvider(DetailStripPage.scene)),
      DetailStripPage.scene.defaultOrder,
    );
  });
}
