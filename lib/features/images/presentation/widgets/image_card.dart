import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/presentation/widgets/stash_image.dart';
import '../../../../core/presentation/widgets/thumbnail_badge.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/tv/android_tv_provider.dart';
import '../../../../core/tv/tv_focus_widgets.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../domain/entities/image.dart' as entity;
import 'image_details_bottom_sheet.dart';

class ImageCard extends StatelessWidget {
  const ImageCard.skeleton({
    this.onTap,
    this.memCacheWidth,
    this.focusNode,
    super.key,
  }) : image = const entity.Image(
         id: 'skeleton',
         title: 'Loading',
         rating100: null,
         date: null,
         urls: [],
         files: [entity.ImageFile(width: 1, height: 1, path: '')],
         paths: entity.ImagePaths(thumbnail: '', preview: '', image: ''),
       ),
       aspectRatio = null;

  const ImageCard({
    required this.image,
    this.onTap,
    this.memCacheWidth,
    this.focusNode,
    this.aspectRatio,
    super.key,
  });

  final entity.Image image;
  final VoidCallback? onTap;
  final int? memCacheWidth;

  /// Optional focus node used to restore keyboard focus after fullscreen.
  final FocusNode? focusNode;

  /// Fixed thumbnail shape, for rows of uniform tiles. Defaults to the
  /// image's own shape.
  final double? aspectRatio;

  @override
  Widget build(BuildContext context) {
    final double imageAspectRatio =
        (image.files.isNotEmpty &&
            image.files.first.width > 0 &&
            image.files.first.height > 0)
        ? image.files.first.width.toDouble() /
              image.files.first.height.toDouble()
        : 1.0;

    final isAndroidTv = AndroidTvScope.of(context);
    final openCallback =
        onTap ?? () => context.push('/galleries/images/${image.id}');
    final longPressCallback = image.id == 'skeleton'
        ? null
        : () => ImageDetailsBottomSheet.show(context, image);

    final content = Skeletonizer(
      enabled: image.id == 'skeleton',
      effect: const ShimmerEffect(duration: Duration(seconds: 2)),
      child: Padding(
        padding: EdgeInsets.all(context.dimensions.spacingSmall / 2),
        child: InkWell(
          focusNode: isAndroidTv ? null : focusNode,
          canRequestFocus: !isAndroidTv,
          onTap: openCallback,
          onLongPress: longPressCallback,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          child: Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
            child: AspectRatio(
              aspectRatio: aspectRatio ?? imageAspectRatio.clamp(0.5, 2.0),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  StashImage(
                    imageUrl: image.paths.thumbnail ?? image.paths.preview,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    memCacheWidth: memCacheWidth,
                  ),
                  if (image.isClip)
                    Center(
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(
                            context.dimensions.spacingSmall,
                          ),
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 32 * context.dimensions.fontSizeFactor,
                            semanticLabel: context.l10n.common_play,
                          ),
                        ),
                      ),
                    ),
                  if (image.rating100 != null && image.rating100! > 0)
                    Positioned(
                      bottom: ThumbnailBadge.inset(context, compact: true),
                      right: ThumbnailBadge.inset(context, compact: true),
                      child: ThumbnailBadge.rating(
                        context,
                        rating100: image.rating100!,
                        compact: true,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!isAndroidTv) return content;
    return TvFocusHighlight(
      focusNode: focusNode,
      onTap: image.id == 'skeleton' ? null : openCallback,
      onLongPress: longPressCallback,
      child: content,
    );
  }
}
