import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/domain/entities/criterion.dart';
import 'package:stash_app_flutter/features/galleries/domain/entities/gallery.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/entity_gallery_filter_scope.dart';
import 'package:stash_app_flutter/features/galleries/presentation/widgets/gallery_card.dart';
import 'package:stash_app_flutter/features/galleries/presentation/widgets/gallery_strip.dart';
import 'package:stash_app_flutter/features/images/domain/entities/image.dart'
    as entity;
import 'package:stash_app_flutter/features/images/presentation/providers/entity_image_preview_provider.dart';
import 'package:stash_app_flutter/features/images/presentation/providers/image_list_provider.dart';
import 'package:stash_app_flutter/features/images/presentation/widgets/entity_images_section.dart';
import 'package:stash_app_flutter/features/images/presentation/widgets/image_card.dart';
import 'package:stash_app_flutter/features/images/presentation/widgets/image_strip.dart';

import '../../../../helpers/test_helpers.dart';

entity.Image _image(String id, {int width = 400, int height = 600}) =>
    entity.Image(
      id: id,
      title: 'Image $id',
      files: [entity.ImageFile(width: width, height: height, path: '$id.jpg')],
      paths: const entity.ImagePaths(thumbnail: ''),
    );

void main() {
  late MockGraphQLImageRepository repository;

  setUp(() {
    repository = MockGraphQLImageRepository();
  });

  Future<List<String>> pumpSection(
    WidgetTester tester, {
    EntityGalleryFilterKind kind = EntityGalleryFilterKind.performer,
    String entityId = '7',
    Map<String, Object> prefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final pushed = <String>[];
    await pumpTestWidget(
      tester,
      prefs: await SharedPreferences.getInstance(),
      overrides: [imageRepositoryProvider.overrideWithValue(repository)],
      child: Scaffold(
        body: SingleChildScrollView(
          child: EntityImagesSection(kind: kind, entityId: entityId),
        ),
      ),
      routes: [
        GoRoute(
          path: '/entity-images/:kind/:id',
          builder: (context, state) {
            pushed.add(state.uri.toString());
            return const Text('image browser');
          },
          routes: [
            GoRoute(
              path: 'image/:imageId',
              builder: (context, state) {
                pushed.add(state.uri.toString());
                return const Text('image viewer');
              },
            ),
          ],
        ),
      ],
    );
    await tester.pumpAndSettle();
    return pushed;
  }

  testWidgets('previews the scoped browser’s first images in path order', (
    tester,
  ) async {
    repository.withData([_image('1'), _image('2')]);

    await pumpSection(tester, kind: EntityGalleryFilterKind.studio);

    expect(repository.findImageCalls, hasLength(1));
    final call = repository.findImageCalls.single;
    expect(call.page, 1);
    expect(call.perPage, entityImagePreviewCount);
    expect(call.sort, 'path');
    expect(call.descending, isFalse);
    expect(
      call.imageFilter,
      imageFilterForEntityGalleries(
        kind: EntityGalleryFilterKind.studio,
        entityId: '7',
      ),
    );
    expect(find.text('Images'), findsOneWidget);
    expect(find.byType(ImageCard), findsNWidgets(2));
  });

  testWidgets('follows the related-galleries image filter setting', (
    tester,
  ) async {
    repository.withData([_image('1')]);

    await pumpSection(
      tester,
      kind: EntityGalleryFilterKind.tag,
      prefs: {
        entityImageFilterMethodPreferenceKey:
            EntityImageFilterMethod.relatedGalleries.name,
      },
    );

    final filter = repository.findImageCalls.single.imageFilter!;
    expect(filter.tags, isNull);
    expect(
      filter.galleriesFilter?.tags,
      const HierarchicalMultiCriterion(value: ['7']),
    );
  });

  testWidgets('is hidden when the entity has no images', (tester) async {
    repository.withEmpty();

    await pumpSection(tester);

    expect(find.text('Images'), findsNothing);
    expect(find.byType(ImageStrip), findsNothing);
  });

  testWidgets('View all opens the scoped image browser', (tester) async {
    repository.withData([_image('1')]);

    final pushed = await pumpSection(tester, entityId: 'a b');
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();

    expect(pushed, ['/entity-images/performer/a%20b']);
  });

  testWidgets('a tapped image opens in the scoped viewer', (tester) async {
    repository.withData([_image('1'), _image('2')]);

    final pushed = await pumpSection(tester);
    await tester.tap(find.byType(ImageCard).last);
    await tester.pumpAndSettle();

    expect(find.text('image viewer'), findsOneWidget);
    expect(pushed.last, '/entity-images/performer/7/image/2');
  });

  testWidgets('image cards are landscape and as wide as gallery cards', (
    tester,
  ) async {
    final images = [
      _image('wide', width: 1600, height: 900),
      _image('tall', width: 600, height: 1600),
    ];
    await pumpTestWidget(
      tester,
      child: Scaffold(
        body: Column(
          children: [
            ImageStrip(images: images),
            const GalleryStrip(
              galleries: [Gallery(id: 'g', title: 'Gallery', coverPath: '')],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final cards = find.descendant(
      of: find.byType(ImageStrip),
      matching: find.byType(Card),
    );
    final wide = tester.getRect(cards.at(0));
    final tall = tester.getRect(cards.at(1));
    expect(wide.size, tall.size);
    expect(wide.width / wide.height, closeTo(16 / 9, 0.01));
    final gallery = tester.getRect(
      find.descendant(
        of: find.byType(GalleryStrip),
        matching: find.byType(GalleryCard),
      ),
    );
    expect(wide.width, closeTo(gallery.width, 0.5));
    expect(wide.left, closeTo(gallery.left, 0.5));
    expect(tall.left - wide.right, closeTo(8, 0.5));
    expect(tester.takeException(), isNull);
  });
}
