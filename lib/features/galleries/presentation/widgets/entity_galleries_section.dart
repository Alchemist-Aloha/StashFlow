import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/section_header.dart';
import '../../../../core/presentation/widgets/section_panel.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../domain/entities/gallery.dart';
import '../gallery_location.dart';
import 'gallery_strip.dart';

/// Details-page section previewing an entity's galleries. Hidden while the
/// entity has none.
class EntityGalleriesSection extends StatelessWidget {
  const EntityGalleriesSection({
    super.key,
    required this.galleries,
    required this.location,
  });

  final AsyncValue<List<Gallery>> galleries;

  /// Opened by View all.
  final String location;

  @override
  Widget build(BuildContext context) {
    return galleries.when(
      data: (galleries) {
        if (galleries.isEmpty) return const SizedBox.shrink();
        return SectionPanel(
          margin: EdgeInsets.only(bottom: context.dimensions.spacingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: context.l10n.galleries_title,
                onViewAll: () => context.push(location),
                padding: EdgeInsets.zero,
              ),
              SizedBox(height: context.dimensions.spacingMedium),
              GalleryStrip(
                galleries: galleries,
                onTap: (gallery) => unawaited(
                  context.push(galleryLocation(context, gallery.id)),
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
