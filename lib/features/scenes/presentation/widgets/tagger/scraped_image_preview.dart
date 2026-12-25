import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/presentation/widgets/stash_image.dart';
import 'package:stash_app_flutter/core/utils/app_log_store.dart';
import 'package:stash_app_flutter/features/scenes/data/utils/scrape_normalizer.dart';

/// Displays a remote or embedded cover, decoding it only when the image changes.
class ScrapedImagePreview extends StatefulWidget {
  const ScrapedImagePreview({
    super.key,
    required this.image,
    required this.height,
  });

  final String image;
  final double height;

  @override
  State<ScrapedImagePreview> createState() => _ScrapedImagePreviewState();
}

class _ScrapedImagePreviewState extends State<ScrapedImagePreview> {
  late String _trimmedImage;
  Uint8List? _imageBytes;

  @override
  void initState() {
    super.initState();
    _updateCachedImage();
  }

  @override
  void didUpdateWidget(covariant ScrapedImagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) {
      _updateCachedImage();
    }
  }

  void _updateCachedImage() {
    _trimmedImage = widget.image.trim();
    _imageBytes = _scrapedImageBytes(_trimmedImage);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: _imageBytes != null
              ? Image.memory(
                  excludeFromSemantics: true,
                  _imageBytes!,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stackTrace) =>
                      const _ScrapedImageFallback(),
                )
              : StashImage(imageUrl: _trimmedImage, fit: BoxFit.cover),
        ),
      ),
    );
  }
}

Uint8List? _scrapedImageBytes(String image) {
  final coverImage = normalizedSceneCoverImage(image);
  if (coverImage == null) return null;
  try {
    return base64Decode(coverImage.split(',').last);
  } on FormatException catch (error, stackTrace) {
    AppLogStore.instance.addError(
      'scrapedImageBytes',
      error,
      stackTrace,
      source: 'scene_tagger_page',
    );
    return null;
  }
}

class _ScrapedImageFallback extends StatelessWidget {
  const _ScrapedImageFallback();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Icon(Icons.broken_image_outlined, color: colors.onSurfaceVariant),
    );
  }
}
