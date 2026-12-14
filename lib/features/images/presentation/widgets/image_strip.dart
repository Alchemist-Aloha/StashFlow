import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/media_card_text.dart';
import '../../../../core/presentation/widgets/stash_image.dart';
import '../../domain/entities/image.dart' as entity;
import 'image_card.dart';

/// Horizontal row of image thumbnails for details pages.
///
/// The row is as tall as a scene or gallery strip, so details-page sections
/// line up; images fill portrait tiles because they carry no text below.
class ImageStrip extends StatefulWidget {
  const ImageStrip({super.key, required this.images, this.onTap});

  final List<entity.Image> images;
  final void Function(entity.Image)? onTap;

  /// Shape of every tile in the row.
  static const double tileAspectRatio = 3 / 4;

  @override
  State<ImageStrip> createState() => _ImageStripState();
}

class _ImageStripState extends State<ImageStrip> {
  final ScrollController _scrollController = ScrollController();
  int _lastVisibleIndex = -1;

  @override
  void initState() {
    super.initState();
    _scheduleInitialPrefetch();
  }

  @override
  void didUpdateWidget(ImageStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.images, widget.images)) {
      _lastVisibleIndex = -1;
      _scheduleInitialPrefetch();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Scene and gallery strips size their cards from this width.
  double _referenceWidth(BuildContext context) =>
      220 * context.dimensions.fontSizeFactor;

  double _verticalPadding(BuildContext context) =>
      context.dimensions.spacingSmall;

  double _rowHeight(BuildContext context) => MediaCardText.stripItemHeight(
    context,
    _referenceWidth(context),
    extra: 2 * _verticalPadding(context),
  );

  /// Slot width, including the card's own inset on both sides.
  double _tileWidth(BuildContext context) {
    final inset = context.dimensions.spacingSmall;
    final cardHeight = _rowHeight(context) - 2 * _verticalPadding(context);
    return (cardHeight * ImageStrip.tileAspectRatio + inset).floorToDouble();
  }

  int _memCacheWidth(BuildContext context) =>
      (_tileWidth(context) * MediaQuery.devicePixelRatioOf(context)).ceil();

  void _prefetch(BuildContext context, entity.Image image) {
    final url = image.paths.thumbnail ?? image.paths.preview;
    if (url == null || url.isEmpty) return;
    unawaited(
      StashImage.prefetch(
        context,
        imageUrl: url,
        memCacheWidth: _memCacheWidth(context),
      ),
    );
  }

  void _scheduleInitialPrefetch() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final images = widget.images;
      final count = images.length < StashImage.defaultPrefetchDistance
          ? images.length
          : StashImage.defaultPrefetchDistance;
      for (var i = 0; i < count; i++) {
        _prefetch(context, images[i]);
      }
    });
  }

  bool _onScroll(ScrollNotification notification, double stride) {
    final images = widget.images;
    if (notification.metrics.axis != Axis.horizontal || images.isEmpty) {
      return false;
    }
    final visibleIndex = (notification.metrics.pixels / stride).floor().clamp(
      0,
      images.length - 1,
    );
    // Scroll events fire every frame; prefetch only when the index moves.
    if (visibleIndex == _lastVisibleIndex) return false;
    _lastVisibleIndex = visibleIndex;

    for (var i = 1; i <= StashImage.defaultPrefetchDistance; i++) {
      final ahead = visibleIndex + i;
      if (ahead < images.length) _prefetch(context, images[ahead]);
      final behind = visibleIndex - i;
      if (behind >= 0) _prefetch(context, images[behind]);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    if (images.isEmpty) return const SizedBox.shrink();

    final onTap = widget.onTap;
    final contentPadding = context.dimensions.spacingMedium;
    // ImageCard insets itself by half the gap on every side, so adjacent
    // cards sit one small spacing apart, like the other strips' cards.
    final halfInset = context.dimensions.spacingSmall / 2;
    final verticalPadding = _verticalPadding(context);
    final tileWidth = _tileWidth(context);
    final memCacheWidth = _memCacheWidth(context);

    return SizedBox(
      height: _rowHeight(context),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) => _onScroll(notification, tileWidth),
        child: Scrollbar(
          controller: _scrollController,
          interactive: true,
          thumbVisibility: true,
          child: ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(
              horizontal: contentPadding - halfInset,
              vertical: verticalPadding - halfInset,
            ),
            scrollDirection: Axis.horizontal,
            itemExtent: tileWidth,
            itemCount: images.length,
            itemBuilder: (context, index) {
              final image = images[index];
              return ImageCard(
                image: image,
                aspectRatio: ImageStrip.tileAspectRatio,
                memCacheWidth: memCacheWidth,
                onTap: onTap == null ? null : () => onTap(image),
              );
            },
          ),
        ),
      ),
    );
  }
}
