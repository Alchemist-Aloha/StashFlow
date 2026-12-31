import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/features/galleries/presentation/pages/galleries_page.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/gallery_list_provider.dart';
import 'package:stash_app_flutter/features/images/presentation/pages/images_page.dart';
import 'package:stash_app_flutter/features/galleries/domain/entities/gallery.dart';
import 'package:stash_app_flutter/features/images/presentation/providers/image_list_provider.dart';

import '../../../helpers/test_helpers.dart';

class _RandomGalleryList extends GalleryList {
  _RandomGalleryList({required this.fails});
  final bool fails;

  @override
  Future<List<Gallery>> build() async => const [];

  @override
  Future<Gallery?> getRandomGallery({
    String? performerId,
    String? studioId,
    String? tagId,
    String? excludeGalleryId,
  }) async => fails ? throw Exception('offline') : null;
}

void main() {
  for (final (name, page) in [
    ('Images', const ImagesPage()),
    ('Galleries', const GalleriesPage()),
  ]) {
    for (final fails in [false, true]) {
      testWidgets('$name random button reports ${fails ? 'errors' : 'none'}', (
        tester,
      ) async {
        await pumpTestWidget(
          tester,
          overrides: [
            imageRepositoryProvider.overrideWithValue(
              MockGraphQLImageRepository()..withData(const []),
            ),
            galleryListProvider.overrideWith(
              () => _RandomGalleryList(fails: fails),
            ),
          ],
          child: page,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Random gallery'));
        await tester.pump();
        await tester.pump();

        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          find.text('No galleries available for random navigation'),
          fails ? findsNothing : findsOneWidget,
        );
        await tester.pumpAndSettle();
      });
    }
  }
}
