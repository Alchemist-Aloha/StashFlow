import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/widgets/random_pick_feedback.dart';
import '../../../../core/utils/async_value_extensions.dart';
import '../../../related_entities/presentation/providers/related_entities_provider.dart';
import '../../../../core/presentation/widgets/entity_links_section.dart';
import '../../../../core/presentation/widgets/meta_row.dart';
import '../../../related_entities/presentation/widgets/related_entities.dart';
import '../../../../core/presentation/widgets/stash_image.dart';
import '../../../../core/presentation/widgets/rating_control.dart';
import '../../../scenes/presentation/providers/entity_media_filter_scope.dart';
import '../providers/studio_details_provider.dart';
import '../../../galleries/presentation/providers/entity_gallery_filter_scope.dart';
import '../../../images/presentation/providers/entity_image_preview_provider.dart';
import '../../../images/presentation/widgets/entity_images_section.dart';
import '../../../galleries/presentation/widgets/entity_galleries_section.dart';
import '../../../scenes/presentation/widgets/entity_scenes_section.dart';

import '../../../../core/presentation/widgets/error_state_view.dart';
import '../../../../core/presentation/widgets/detail_page_scroll_view.dart';
import '../../../../core/presentation/widgets/frosted_app_bar.dart';
import '../../../../core/presentation/widgets/section_header.dart';
import '../../../../core/presentation/widgets/section_panel.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/tv/android_tv_provider.dart';
import '../../../../core/presentation/providers/detail_strip_order.dart';
import '../../../../core/presentation/providers/navigation_customization_provider.dart';

import '../providers/studio_list_provider.dart';

import 'package:stash_app_flutter/features/playback/presentation/providers/playback_queue_provider.dart';

import '../../domain/entities/studio.dart';
import '../../../../core/utils/app_log_store.dart';

class StudioDetailsPage extends ConsumerWidget {
  final String studioId;
  const StudioDetailsPage({required this.studioId, this.listCopy, super.key});

  /// The already loaded list entry, shown until the full details arrive. It
  /// lacks some of their fields.
  final Studio? listCopy;

  Widget _buildSectionContainer(BuildContext context, Widget child) {
    return SectionPanel(
      margin: EdgeInsets.only(bottom: context.dimensions.spacingMedium),
      child: child,
    );
  }

  /// Edits the loaded studio: saving the list's copy could clear what it lacks.
  Future<void> _openEditor(BuildContext context, WidgetRef ref) async {
    final Studio studio;
    try {
      studio = await ref.read(studioDetailsProvider(studioId).future);
    } on Object {
      return; // The page itself shows the failed load.
    }
    if (!context.mounted) return;
    unawaited(context.push('/studios/studio/${studio.id}/edit', extra: studio));
  }

  Future<void> _openRandomStudio(BuildContext context, WidgetRef ref) async {
    final randomStudio = await pickRandomWithFeedback(
      context,
      () => ref
          .read(studioListProvider.notifier)
          .getRandomStudio(excludeStudioId: studioId),
      emptyMessage: context.l10n.studios_no_random,
    );
    if (!context.mounted || randomStudio == null) return;

    unawaited(
      context.push('/studios/studio/${randomStudio.id}', extra: randomStudio),
    );
  }

  Future<void> _updateRating(
    BuildContext context,
    WidgetRef ref,
    Studio studio,
    int rating,
  ) async {
    try {
      final repository = ref.read(studioRepositoryProvider);
      await repository.updateStudio(
        id: studio.id,
        input: {'rating100': rating},
      );
      await repository.getStudioById(studio.id, refresh: true);
      if (!context.mounted) return;
      ref.invalidate(studioDetailsProvider(studio.id));
      ref.invalidate(studioListProvider);
    } on Object catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'updateRating',
        error,
        stackTrace,
        source: 'studio_details_page',
      );
      // This operation also reports invalid results through StateError.
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.details_failed_update_rating('$error')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studioAsync = ref.watch(studioDetailsProvider(studioId));
    final mediaAsync = ref.watch(
      entityMediaPreviewProvider(EntityMediaFilterKind.studio, studioId),
    );
    final showMedia = mediaAsync.maybeWhen(
      data: (scenes) => scenes.isNotEmpty,
      orElse: () => true,
    );
    final stripOrder = ref.watch(
      detailStripOrderProvider(DetailStripPage.studio),
    );
    final galleriesAsync = ref.watch(
      entityGalleryPreviewProvider(EntityGalleryFilterKind.studio, studioId),
    );
    final randomNavigationEnabled = ref.watch(randomNavigationEnabledProvider);

    final isAndroidTv = AndroidTvScope.of(context);
    // Content scrolls under the frosted bar from a fixed top inset on non-TV;
    // on Android TV the bar docks above the viewport so D-pad focus scrolling
    // never hides focused controls behind it.
    final appBar = FrostedAppBar(
      bar: AppBar(backgroundColor: Colors.transparent),
    );
    final topInset = isAndroidTv ? 0.0 : appBar.topInset(context);

    return Scaffold(
      extendBodyBehindAppBar: !isAndroidTv,
      appBar: appBar,
      floatingActionButton: randomNavigationEnabled
          ? FloatingActionButton.small(
              onPressed: () => _openRandomStudio(context, ref),
              tooltip: context.l10n.random_studio,
              child: const Icon(Icons.casino_outlined),
            )
          : null,
      body: studioAsync
          .orWhileLoading(listCopy)
          .when(
            data: (studio) {
              return RefreshIndicator(
                edgeOffset: topInset,
                onRefresh: () async {
                  // Bypass the GraphQL cache so the details provider reloads fresh data.
                  await ref
                      .read(studioRepositoryProvider)
                      .getStudioById(studioId, refresh: true);
                  ref.invalidate(studioDetailsProvider(studioId));
                  ref.invalidate(
                    entityMediaPreviewProvider(
                      EntityMediaFilterKind.studio,
                      studioId,
                    ),
                  );
                  ref.invalidate(
                    entityGalleryPreviewProvider(
                      EntityGalleryFilterKind.studio,
                      studioId,
                    ),
                  );
                  ref.invalidate(
                    entityImagePreviewProvider(
                      EntityGalleryFilterKind.studio,
                      studioId,
                    ),
                  );
                  await Future.wait([
                    ref.read(studioDetailsProvider(studioId).future),
                    ref.read(
                      entityMediaPreviewProvider(
                        EntityMediaFilterKind.studio,
                        studioId,
                      ).future,
                    ),
                    ref.read(
                      entityGalleryPreviewProvider(
                        EntityGalleryFilterKind.studio,
                        studioId,
                      ).future,
                    ),
                    ref.read(
                      entityImagePreviewProvider(
                        EntityGalleryFilterKind.studio,
                        studioId,
                      ).future,
                    ),
                  ]);
                },
                child: DetailPageScrollView(
                  padding: EdgeInsets.only(
                    top: topInset,
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  header:
                      studio.imagePath != null &&
                          studio.imagePath!.isNotEmpty &&
                          !studio.imagePath!.contains('default=true')
                      ? Container(
                          height: 200,
                          width: double.infinity,
                          color: context.colors.surfaceVariant,
                          child: StashImage(
                            imageUrl: studio.imagePath!,
                            fit: BoxFit.contain,
                            memCacheWidth: 600,
                          ),
                        )
                      : null,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            studio.name,
                            style: context.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.colors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: context.dimensions.spacingSmall),
                    Row(
                      key: const Key('studio_actions'),
                      children: [
                        IconButton(
                          key: const Key('studio_action_favorite'),
                          icon: Icon(
                            studio.favorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                          tooltip: studio.favorite
                              ? context.l10n.common_remove_favorite
                              : context.l10n.common_add_favorite,
                          onPressed: () async {
                            try {
                              await ref
                                  .read(studioRepositoryProvider)
                                  .setStudioFavorite(
                                    studio.id,
                                    !studio.favorite,
                                  );
                              ref.invalidate(studioDetailsProvider(studio.id));
                              ref.invalidate(studioListProvider);
                            } on Object catch (e, stackTrace) {
                              AppLogStore.instance.addError(
                                'build',
                                e,
                                stackTrace,
                                source: 'studio_details_page',
                              );
                              // This operation also reports invalid results through StateError.
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      context.l10n
                                          .details_failed_update_favorite(
                                            e.toString(),
                                          ),
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        SizedBox(width: context.dimensions.spacingSmall),
                        RatingButton(
                          key: const Key('studio_action_rating'),
                          rating100: studio.rating100,
                          onRatingSelected: (rating) =>
                              _updateRating(context, ref, studio, rating),
                        ),
                        SizedBox(width: context.dimensions.spacingSmall),
                        IconButton(
                          key: const Key('studio_action_edit'),
                          tooltip: context.l10n.common_edit,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _openEditor(context, ref),
                        ),
                      ],
                    ),
                    if (studio.aliases.isNotEmpty) ...[
                      SizedBox(height: context.dimensions.spacingSmall),
                      MetaRow(
                        label: context.l10n.common_aliases,
                        value: studio.aliases.join(', '),
                      ),
                    ],
                    if (studio.tags.isNotEmpty) ...[
                      SizedBox(height: context.dimensions.spacingMedium),
                      _buildSectionContainer(
                        context,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(
                              title: context.l10n.details_tags,
                              padding: EdgeInsets.zero,
                            ),
                            SizedBox(height: context.dimensions.spacingSmall),
                            EntityLinkChips(
                              links: [
                                for (final tag in studio.tags)
                                  (
                                    label: tag.name,
                                    route: '/tags/tag/${tag.id}',
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (studio.urls.isNotEmpty)
                      _buildSectionContainer(
                        context,
                        // The server may repeat a URL; list each once.
                        EntityLinksSection(urls: studio.urls.toSet().toList()),
                      ),
                    if (studio.details != null &&
                        studio.details!.trim().isNotEmpty) ...[
                      SizedBox(height: context.dimensions.spacingMedium),
                      _buildSectionContainer(
                        context,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(
                              title: context.l10n.common_details,
                              padding: EdgeInsets.zero,
                            ),
                            SizedBox(height: context.dimensions.spacingSmall),
                            Text(
                              studio.details!,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (studio.parentStudio != null ||
                        studio.childStudios.isNotEmpty) ...[
                      SizedBox(height: context.dimensions.spacingMedium),
                      _buildHierarchySection(context, studio),
                    ],
                    if (showMedia)
                      SizedBox(height: context.dimensions.spacingMedium),
                    for (final strip in stripOrder)
                      ?switch (strip) {
                        DetailStrip.scenes =>
                          showMedia
                              ? EntityScenesSection(
                                  scenes: mediaAsync,
                                  queueId: PlaybackQueueIds.studioStrip(
                                    studio.id,
                                  ),
                                  location:
                                      '/studios/studio/${studio.id}/media',
                                )
                              : null,
                        DetailStrip.galleries => EntityGalleriesSection(
                          galleries: galleriesAsync,
                          location: '/studios/studio/${studio.id}/galleries',
                        ),
                        DetailStrip.images => EntityImagesSection(
                          kind: EntityGalleryFilterKind.studio,
                          entityId: studio.id,
                        ),
                        _ => null,
                      },
                    for (final (kind, title, icon) in [
                      (
                        RelatedEntityKind.performers,
                        context.l10n.performers_title,
                        Icons.person_outline,
                      ),
                      (
                        RelatedEntityKind.groups,
                        context.l10n.groups_title,
                        Icons.group_work,
                      ),
                    ])
                      RelatedEntitiesSection(
                        title: title,
                        fallbackIcon: icon,
                        query: (
                          kind: kind,
                          owner: RelatedEntityOwner.studio,
                          id: studio.id,
                        ),
                      ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => ErrorStateView(
              message: context.requestErrorMessage(err),
              onRetry: () => ref.invalidate(studioDetailsProvider(studioId)),
            ),
          ),
    );
  }

  Widget _buildHierarchySection(BuildContext context, Studio studio) {
    return _buildSectionContainer(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: context.l10n.studio_hierarchy_title,
            padding: EdgeInsets.zero,
          ),
          if (studio.parentStudio case final parent?) ...[
            SizedBox(height: context.dimensions.spacingSmall),
            Text(
              context.l10n.studio_parent_title,
              style: context.textTheme.labelLarge,
            ),
            _relationshipTile(parent),
          ],
          if (studio.childStudios.isNotEmpty) ...[
            SizedBox(height: context.dimensions.spacingSmall),
            Text(
              context.l10n.studio_children_title,
              style: context.textTheme.labelLarge,
            ),
            ...studio.childStudios.map(_relationshipTile),
          ],
        ],
      ),
    );
  }
}

Widget _relationshipTile(StudioRelationship studio) => RelatedEntityTile(
  title: studio.name,
  route: '/studios/studio/${studio.id}',
  imagePath: studio.imagePath,
  fallbackIcon: Icons.business_outlined,
);
