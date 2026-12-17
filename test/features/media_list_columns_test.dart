import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/presentation/providers/layout_settings_provider.dart';
import 'package:stash_app_flutter/features/galleries/domain/entities/gallery.dart';
import 'package:stash_app_flutter/features/galleries/presentation/pages/galleries_page.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/gallery_list_provider.dart';
import 'package:stash_app_flutter/features/galleries/presentation/widgets/gallery_card.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scenes_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_card.dart';

import '../helpers/test_helpers.dart';

class _LoadingScenes extends SceneList {
  @override
  Future<List<Scene>> build() => Completer<List<Scene>>().future;
}

class _LoadingGalleries extends GalleryList {
  @override
  Future<List<Gallery>> build() => Completer<List<Gallery>>().future;
}

void main() {
  for (final (setting, page, card) in [
    (GridColumnSetting.scene, const ScenesPage(), SceneCard),
    (GridColumnSetting.gallery, const GalleriesPage(), GalleryCard),
  ]) {
    testWidgets('$setting adapts columns until a count is saved', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpTestWidget(
        tester,
        child: page,
        overrides: [
          sceneListProvider.overrideWith(_LoadingScenes.new),
          galleryListProvider.overrideWith(_LoadingGalleries.new),
        ],
      );

      Future<void> check(Size size, int columns) async {
        tester.view.physicalSize = size;
        await tester.pump();
        final cards = find.byType(card);
        final positions = [
          for (var i = 0; i < 4; i++) tester.getTopLeft(cards.at(i)).dx,
        ];
        expect(
          positions.toSet(),
          hasLength(columns),
          reason: '$size: $positions',
        );
      }

      await check(const Size(390, 844), 2);
      await check(const Size(1024, 768), 3);
      await check(const Size(1440, 900), 3);
      final container = ProviderScope.containerOf(
        tester.element(find.byWidget(page)),
        listen: false,
      );
      await container.read(gridColumnSettingProvider(setting).notifier).set(4);
      await check(const Size(1024, 768), 4);
    });
  }
}
