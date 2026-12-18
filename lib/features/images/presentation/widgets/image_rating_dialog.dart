import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/presentation/widgets/rating_control.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../galleries/presentation/providers/gallery_details_provider.dart';
import '../../../galleries/presentation/providers/gallery_list_provider.dart';
import '../../domain/entities/image.dart' as entity;
import '../providers/image_list_provider.dart';

enum _RatingTarget { image, gallery }

const _ratingTargetGalleryKey = 'image_rating_target_gallery';

/// Rates [image] or its gallery; the last chosen target is remembered so
/// repeated rating workflows are fast.
Future<void> showImageRatingDialog(
  BuildContext context,
  WidgetRef ref,
  entity.Image image,
) async {
  // Rating dialog supports both image-level and gallery-level rating updates.
  // The last chosen target is persisted so repeated rating workflows are fast.
  final prefs = ref.read(sharedPreferencesProvider);
  final galleryId = ref.read(imageFilterStateProvider).galleryId;
  final canRateGallery = galleryId != null;

  var target =
      (prefs.getBool(_ratingTargetGalleryKey) ?? false) && canRateGallery
      ? _RatingTarget.gallery
      : _RatingTarget.image;
  var rating = image.rating100 ?? 0;

  if (target == _RatingTarget.gallery && galleryId != null) {
    try {
      final gallery = await ref
          .read(galleryRepositoryProvider)
          .getGalleryById(galleryId, refresh: true);
      rating = gallery.rating100 ?? 0;
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'showRatingDialog',
        error,
        stackTrace,
        source: 'image_rating_dialog',
      );
      rating = 0;
    }
  }

  if (!context.mounted) return;

  final result = await showDialog<(_RatingTarget, int)>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            scrollable: true,
            title: Text(context.l10n.common_rate),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<_RatingTarget>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment<_RatingTarget>(
                      value: _RatingTarget.image,
                      icon: Icon(Icons.image_outlined),
                      label: Text(context.l10n.common_image),
                    ),
                    ButtonSegment<_RatingTarget>(
                      value: _RatingTarget.gallery,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(context.l10n.common_gallery),
                      enabled: canRateGallery,
                    ),
                  ],
                  selected: <_RatingTarget>{target},
                  onSelectionChanged: (selection) async {
                    final nextTarget = selection.first;
                    var nextRating = image.rating100 ?? 0;

                    if (nextTarget == _RatingTarget.gallery &&
                        galleryId != null) {
                      try {
                        final gallery = await ref
                            .read(galleryRepositoryProvider)
                            .getGalleryById(galleryId, refresh: true);
                        nextRating = gallery.rating100 ?? 0;
                      } on Exception catch (error, stackTrace) {
                        AppLogStore.instance.addError(
                          'showRatingDialog',
                          error,
                          stackTrace,
                          source: 'image_rating_dialog',
                        );
                        nextRating = 0;
                      }
                    }

                    if (!dialogContext.mounted) return;
                    setDialogState(() {
                      target = nextTarget;
                      rating = nextRating;
                    });
                  },
                ),
                if (!canRateGallery) ...[
                  SizedBox(height: context.dimensions.spacingSmall),
                  Text(
                    context.l10n.images_gallery_rating_unavailable,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                SizedBox(height: context.dimensions.spacingMedium),
                RatingPicker(
                  rating100: rating,
                  onChanged: (value) {
                    setDialogState(() => rating = value);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(context.l10n.common_cancel),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop((target, rating));
                },
                child: Text(context.l10n.common_apply),
              ),
            ],
          );
        },
      );
    },
  );

  if (result == null || !context.mounted) return;

  final selectedTarget = result.$1;
  final selectedRating = result.$2;
  await prefs.setBool(
    _ratingTargetGalleryKey,
    selectedTarget == _RatingTarget.gallery,
  );

  try {
    if (selectedTarget == _RatingTarget.image) {
      await ref
          .read(imageChangedProvider.notifier)
          .updateRating(image, selectedRating);
    } else {
      if (galleryId == null) {
        throw Exception('No gallery context available.');
      }
      final repository = ref.read(galleryRepositoryProvider);
      await repository.updateGalleryRating(galleryId, selectedRating);
      final updatedGallery = await repository.getGalleryById(
        galleryId,
        refresh: true,
      );
      if (!context.mounted) return;
      ref
          .read(galleryListProvider.notifier)
          .updateGalleryInList(updatedGallery);
      ref.invalidate(galleryDetailsProvider(galleryId));
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          selectedTarget == _RatingTarget.image
              ? context.l10n.image_rating_updated
              : context.l10n.gallery_rating_updated,
        ),
      ),
    );
  } on Exception catch (e, stackTrace) {
    AppLogStore.instance.addError(
      'showRatingDialog',
      e,
      stackTrace,
      source: 'image_rating_dialog',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.l10n.details_failed_update_rating(
            context.requestErrorMessage(e),
          ),
        ),
      ),
    );
  }
}
