import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/one_time_tips.dart';
import 'package:stash_app_flutter/core/tv/android_tv_provider.dart';
import 'package:stash_app_flutter/features/galleries/domain/entities/gallery.dart';
import 'package:stash_app_flutter/features/galleries/presentation/pages/galleries_page.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/gallery_list_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/navigation_tabs_provider.dart';

import '../../../../helpers/test_helpers.dart';

class _EmptyGalleries extends GalleryList {
  @override
  Future<List<Gallery>> build() async => [];
}

void main() {
  Future<SharedPreferences> pumpGalleries(
    WidgetTester tester, {
    required Map<String, Object> prefs,
    bool androidTv = false,
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final instance = await SharedPreferences.getInstance();
    await pumpTestWidget(
      tester,
      prefs: instance,
      overrides: [
        galleryListProvider.overrideWith(_EmptyGalleries.new),
        if (androidTv) androidTvModeProvider.overrideWithValue(true),
      ],
      child: const GalleriesPage(),
      routes: [
        GoRoute(
          path: '/galleries/images',
          builder: (context, state) => const Text('all images'),
        ),
      ],
    );
    await tester.pumpAndSettle();
    return instance;
  }

  testWidgets('first visit points at the all-images button once', (
    tester,
  ) async {
    final prefs = await pumpGalleries(
      tester,
      prefs: {OneTimeTip.galleryImages.key: true},
    );

    expect(find.text('Browsing images'), findsOneWidget);
    expect(
      find.textContaining('Settings › Interface › Customize Tabs'),
      findsOneWidget,
    );
    expect(OneTimeTip.galleryImages.isPending(prefs), isFalse);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Browsing images'), findsNothing);
    expect(find.byTooltip('All Images'), findsOneWidget);
  });

  testWidgets('upgraded installs with armed tips see it too', (tester) async {
    final prefs = await pumpGalleries(
      tester,
      prefs: {OneTimeTip.sceneViewMode.key: false},
    );

    expect(find.text('Browsing images'), findsOneWidget);
    expect(prefs.getBool(OneTimeTip.galleryImages.key), isFalse);
  });

  testWidgets('installs without armed tips never see it', (tester) async {
    await pumpGalleries(tester, prefs: {});

    expect(find.text('Browsing images'), findsNothing);
  });

  testWidgets('waits while the Images tab replaces the button', (tester) async {
    final prefs = await pumpGalleries(
      tester,
      prefs: {
        OneTimeTip.galleryImages.key: true,
        'navigation_tabs_config': jsonEncode([
          const NavigationTab(type: NavigationTabType.galleries).toJson(),
          const NavigationTab(type: NavigationTabType.images).toJson(),
        ]),
      },
    );

    expect(find.byTooltip('All Images'), findsNothing);
    expect(find.text('Browsing images'), findsNothing);
    expect(OneTimeTip.galleryImages.isPending(prefs), isTrue);
  });

  testWidgets('is not shown on Android TV', (tester) async {
    final prefs = await pumpGalleries(
      tester,
      prefs: {OneTimeTip.galleryImages.key: true},
      androidTv: true,
    );

    expect(find.text('Browsing images'), findsNothing);
    expect(OneTimeTip.galleryImages.isPending(prefs), isTrue);
  });
}
