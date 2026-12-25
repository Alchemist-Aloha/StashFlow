import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/stash_image.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../domain/entities/image.dart' as entity;
import 'image_clip_player.dart';
import 'image_viewer_navigation.dart';
import 'zoomable_image.dart';

/// Coordinates zoom and paging gestures, mounting a clip player only for the
/// selected page. Changing the overlay clearance never replaces that player.
class ImageViewerPager extends ConsumerStatefulWidget {
  const ImageViewerPager({
    required this.items,
    required this.headers,
    required this.navigation,
    required this.scrollDirection,
    required this.controlsInsets,
    required this.onPageChanged,
    required this.onToggleOverlays,
    required this.onControlPointerDown,
    super.key,
  });

  final List<entity.Image> items;
  final Map<String, String> headers;
  final ImageViewerNavigation navigation;
  final Axis scrollDirection;
  final EdgeInsets controlsInsets;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onToggleOverlays;
  final ValueChanged<PointerDownEvent> onControlPointerDown;

  @override
  ConsumerState<ImageViewerPager> createState() => _ImageViewerPagerState();
}

class _ImageViewerPagerState extends ConsumerState<ImageViewerPager> {
  // Locks the pager while this image is zoomed; its edge drags page instead.
  String? _zoomedImageId;
  // Bumped by a failed image's retry so its provider and widget reload.
  final Map<String, int> _imageRetries = {};

  Future<void> _retryImage(
    String imageId,
    String url,
    Map<String, String> headers,
  ) async {
    // Drop the failed entry from memory and any partial file from disk.
    await StashImage.provider(ref, url, headers: headers).evict();
    if (!kIsWeb) {
      await StashImage.cacheManager.removeFile(url).catchError((_) {});
    }
    if (!mounted) return;
    setState(() => _imageRetries[imageId] = (_imageRetries[imageId] ?? 0) + 1);
  }

  Widget _buildImageError(BuildContext context, VoidCallback onRetry) {
    return Center(
      child: Semantics(
        button: true,
        label: context.l10n.failed_to_load_tap_to_retry,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onRetry,
            borderRadius: BorderRadius.circular(
              context.dimensions.spacingMedium,
            ),
            child: Padding(
              padding: EdgeInsets.all(context.dimensions.spacingLarge),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.broken_image,
                    color: Colors.white54,
                    size: 64 * context.dimensions.fontSizeFactor,
                  ),
                  SizedBox(height: context.dimensions.spacingMedium),
                  Text(
                    context.l10n.failed_to_load_tap_to_retry,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigation = widget.navigation;
    final zoomed = _zoomedImageId == widget.items[navigation.index].id;
    return NotificationListener<ScrollStartNotification>(
      onNotification: (notification) {
        if (notification.depth == 0 && notification.dragDetails != null) {
          navigation.cancelManualNavigation();
        }
        return false;
      },
      child: ZoomablePagerPinch(
        child: PageView.builder(
          controller: navigation.controller,
          scrollDirection: widget.scrollDirection,
          itemCount: widget.items.length,
          physics: zoomed
              ? const NeverScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                )
              : const BouncingScrollPhysics(),
          onPageChanged: (index) {
            _zoomedImageId = null;
            widget.onPageChanged(index);
          },
          itemBuilder: _buildPage,
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context, int index) {
    final headers = widget.headers;

    final image = widget.items[index];
    final imageUrl = image.paths.image ?? image.paths.preview;

    if (imageUrl == null || imageUrl.isEmpty) {
      return const Center(
        child: Icon(Icons.broken_image, color: Colors.white54, size: 64),
      );
    }

    if (image.isClip) {
      return index == widget.navigation.index
          ? Listener(
              onPointerDown: widget.onControlPointerDown,
              child: ImageClipPlayer(
                key: ValueKey((image.id, imageUrl, headers)),
                url: imageUrl,
                onTap: widget.onToggleOverlays,
                controlsInsets: widget.controlsInsets,
              ),
            )
          : StashImage(imageUrl: image.paths.thumbnail, fit: BoxFit.contain);
    }

    final file = image.files.firstOrNull;
    final retry = _imageRetries[image.id] ?? 0;
    return RepaintBoundary(
      child: ZoomableImage(
        key: ValueKey((image.id, retry)),
        pageController: widget.navigation.controller,
        axis: widget.scrollDirection,
        contentSize: file == null || file.width <= 0 || file.height <= 0
            ? null
            : Size(file.width.toDouble(), file.height.toDouble()),
        onZoomChanged: (zoomed) {
          final id = zoomed ? image.id : null;
          if (!zoomed && _zoomedImageId != image.id) {
            return;
          }
          setState(() => _zoomedImageId = id);
        },
        child: Image(
          image: StashImage.provider(ref, imageUrl, headers: headers),
          excludeFromSemantics: true,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          frameBuilder: (context, child, frame, sync) {
            if (frame != null || sync) {
              return child;
            }
            return const Center(child: CircularProgressIndicator());
          },
          errorBuilder: (context, error, stack) => _buildImageError(
            context,
            () => _retryImage(image.id, imageUrl, headers),
          ),
        ),
      ),
    );
  }
}
