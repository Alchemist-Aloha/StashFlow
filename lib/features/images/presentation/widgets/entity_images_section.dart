import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/section_header.dart';
import '../../../../core/presentation/widgets/section_panel.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../galleries/presentation/providers/entity_gallery_filter_scope.dart';
import '../providers/entity_image_preview_provider.dart';
import 'image_strip.dart';

/// Location of the image browser scoped to a performer, studio, or tag.
String entityImagesLocation(EntityGalleryFilterKind kind, String entityId) =>
    '/entity-images/${kind.name}/${Uri.encodeComponent(entityId)}';

/// Details-page section previewing an entity's images in a horizontal strip.
///
/// View all opens the scoped image browser, and a tapped image opens in that
/// browser's fullscreen viewer, so swiping continues through every image.
/// The section is hidden while the entity has no images.
class EntityImagesSection extends ConsumerWidget {
  const EntityImagesSection({
    super.key,
    required this.kind,
    required this.entityId,
  });

  final EntityGalleryFilterKind kind;
  final String entityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imagesAsync = ref.watch(entityImagePreviewProvider(kind, entityId));
    final location = entityImagesLocation(kind, entityId);

    return imagesAsync.when(
      data: (images) {
        if (images.isEmpty) return const SizedBox.shrink();
        return SectionPanel(
          margin: EdgeInsets.only(bottom: context.dimensions.spacingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: context.l10n.images_title,
                onViewAll: () => context.push(location),
                padding: EdgeInsets.zero,
              ),
              SizedBox(height: context.dimensions.spacingMedium),
              ImageStrip(
                images: images,
                onTap: (image) => unawaited(
                  context.push(
                    '$location/image/${Uri.encodeComponent(image.id)}',
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Text(
        context.requestErrorMessage(err),
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
