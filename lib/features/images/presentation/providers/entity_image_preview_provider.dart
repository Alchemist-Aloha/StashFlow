import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../galleries/presentation/providers/entity_gallery_filter_scope.dart';
import '../../domain/entities/image.dart' as entity;
import 'image_list_provider.dart';

part 'entity_image_preview_provider.g.dart';

/// How many images a details-page strip previews.
///
/// Stays within the first page of the scoped image browser, so an image
/// tapped in the strip is already loaded when its fullscreen viewer opens.
const entityImagePreviewCount = 24;

/// First images of a performer, studio, or tag for its details-page strip.
///
/// Uses the same filter and order as the scoped image browser that the
/// strip's View all opens, so the strip previews that list's first items.
@riverpod
FutureOr<List<entity.Image>> entityImagePreview(
  Ref ref,
  EntityGalleryFilterKind kind,
  String entityId,
) async {
  ref.keepAlive();
  final method = ref.watch(entityImageFilterMethodSettingProvider);
  final repository = ref.watch(imageRepositoryProvider);

  return repository.findImages(
    page: 1,
    perPage: entityImagePreviewCount,
    sort: 'path',
    descending: false,
    imageFilter: imageFilterForEntityGalleries(
      kind: kind,
      entityId: entityId,
      method: method,
    ),
  );
}
