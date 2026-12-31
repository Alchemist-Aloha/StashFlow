import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/random_pick_feedback.dart';
import '../../../../core/utils/async_value_extensions.dart';
import '../../domain/entities/tag.dart';
import '../../../../core/utils/l10n_extensions.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/widgets/stash_image.dart';
import '../../../scenes/presentation/providers/entity_media_filter_scope.dart';
import '../providers/tag_details_provider.dart';
import '../../../galleries/presentation/providers/entity_gallery_filter_scope.dart';
import '../../../images/presentation/providers/entity_image_preview_provider.dart';
import '../../../images/presentation/widgets/entity_images_section.dart';
import '../../../galleries/presentation/widgets/entity_galleries_section.dart';
import '../../../scenes/presentation/widgets/entity_scenes_section.dart';

import '../../../../core/presentation/widgets/error_state_view.dart';
import '../../../../core/presentation/widgets/detail_page_scroll_view.dart';
import '../../../related_entities/presentation/providers/related_entities_provider.dart';
import '../../../../core/presentation/widgets/meta_row.dart';
import '../../../related_entities/presentation/widgets/related_entities.dart';
import '../../../../core/presentation/widgets/frosted_app_bar.dart';
import '../../../../core/presentation/widgets/section_header.dart';
import '../../../../core/presentation/widgets/section_panel.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/tv/android_tv_provider.dart';
import '../../../../core/presentation/providers/detail_strip_order.dart';
import '../../../../core/presentation/providers/navigation_customization_provider.dart';

import '../providers/tag_list_provider.dart';

import 'package:stash_app_flutter/features/playback/presentation/providers/playback_queue_provider.dart';

import '../../../../core/utils/app_log_store.dart';

class TagDetailsPage extends ConsumerWidget {
  final String tagId;
  const TagDetailsPage({required this.tagId, this.listCopy, super.key});

  /// The already loaded list entry, shown until the full details arrive. It
  /// lacks some of their fields.
  final Tag? listCopy;

  Widget _buildSectionContainer(BuildContext context, Widget child) {
    return SectionPanel(
      margin: EdgeInsets.only(bottom: context.dimensions.spacingMedium),
      child: child,
    );
  }

  Future<void> _openRandomTag(BuildContext context, WidgetRef ref) async {
    final randomTag = await pickRandomWithFeedback(
      context,
      () =>
          ref.read(tagListProvider.notifier).getRandomTag(excludeTagId: tagId),
      emptyMessage: context.l10n.tags_no_random,
    );
    if (!context.mounted || randomTag == null) return;

    unawaited(context.push('/tags/tag/${randomTag.id}', extra: randomTag));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagAsync = ref.watch(tagDetailsProvider(tagId));
    final mediaAsync = ref.watch(
      entityMediaPreviewProvider(EntityMediaFilterKind.tag, tagId),
    );
    final showMedia = mediaAsync.maybeWhen(
      data: (scenes) => scenes.isNotEmpty,
      orElse: () => true,
    );
    final stripOrder = ref.watch(detailStripOrderProvider(DetailStripPage.tag));
    final galleriesAsync = ref.watch(
      entityGalleryPreviewProvider(EntityGalleryFilterKind.tag, tagId),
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
              onPressed: () => _openRandomTag(context, ref),
              tooltip: context.l10n.random_tag,
              child: const Icon(Icons.casino_outlined),
            )
          : null,
      body: tagAsync
          .orWhileLoading(listCopy)
          .when(
            data: (tag) {
              return RefreshIndicator(
                edgeOffset: topInset,
                onRefresh: () async {
                  // Bypass the GraphQL cache so the details provider reloads fresh data.
                  await ref
                      .read(tagRepositoryProvider)
                      .getTagById(tagId, refresh: true);
                  ref.invalidate(tagDetailsProvider(tagId));
                  ref.invalidate(
                    entityMediaPreviewProvider(
                      EntityMediaFilterKind.tag,
                      tagId,
                    ),
                  );
                  ref.invalidate(
                    entityGalleryPreviewProvider(
                      EntityGalleryFilterKind.tag,
                      tagId,
                    ),
                  );
                  ref.invalidate(
                    entityImagePreviewProvider(
                      EntityGalleryFilterKind.tag,
                      tagId,
                    ),
                  );
                  await Future.wait([
                    ref.read(tagDetailsProvider(tagId).future),
                    ref.read(
                      entityMediaPreviewProvider(
                        EntityMediaFilterKind.tag,
                        tagId,
                      ).future,
                    ),
                    ref.read(
                      entityGalleryPreviewProvider(
                        EntityGalleryFilterKind.tag,
                        tagId,
                      ).future,
                    ),
                    ref.read(
                      entityImagePreviewProvider(
                        EntityGalleryFilterKind.tag,
                        tagId,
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
                      tag.imagePath != null &&
                          tag.imagePath!.isNotEmpty &&
                          !tag.imagePath!.contains('default=true')
                      ? Container(
                          height: 200,
                          width: double.infinity,
                          color: context.colors.surfaceVariant,
                          child: StashImage(
                            imageUrl: tag.imagePath!,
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
                            tag.name,
                            style: context.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.colors.onSurface,
                            ),
                          ),
                        ),
                        IconButton.filledTonal(
                          icon: Icon(
                            tag.favorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                          tooltip: tag.favorite
                              ? context.l10n.common_remove_favorite
                              : context.l10n.common_add_favorite,
                          onPressed: () async {
                            try {
                              await ref
                                  .read(tagRepositoryProvider)
                                  .setTagFavorite(tag.id, !tag.favorite);
                              ref.invalidate(tagDetailsProvider(tag.id));
                              ref.invalidate(tagListProvider);
                            } on Object catch (e, stackTrace) {
                              AppLogStore.instance.addError(
                                'build',
                                e,
                                stackTrace,
                                source: 'tag_details_page',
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
                      ],
                    ),
                    if (tag.aliases.isNotEmpty) ...[
                      SizedBox(height: context.dimensions.spacingSmall),
                      MetaRow(
                        label: context.l10n.common_aliases,
                        value: tag.aliases.join(', '),
                      ),
                    ],
                    for (final (title, relations) in [
                      (context.l10n.tags_field_parent_tags, tag.parents),
                      (context.l10n.tags_field_child_tags, tag.children),
                    ])
                      if (relations.isNotEmpty) ...[
                        SizedBox(height: context.dimensions.spacingMedium),
                        _buildSectionContainer(
                          context,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionHeader(
                                title: title,
                                padding: EdgeInsets.zero,
                              ),
                              SizedBox(height: context.dimensions.spacingSmall),
                              EntityLinkChips(
                                links: [
                                  for (final related in relations)
                                    (
                                      label: related.name,
                                      route: '/tags/tag/${related.id}',
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    if (tag.description != null &&
                        tag.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: AppTheme.spacingMedium),
                      _buildSectionContainer(
                        context,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(
                              title: context.l10n.common_details,
                              padding: EdgeInsets.zero,
                            ),
                            const SizedBox(height: AppTheme.spacingSmall),
                            Text(
                              tag.description!,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (showMedia)
                      const SizedBox(height: AppTheme.spacingMedium),
                    for (final strip in stripOrder)
                      ?switch (strip) {
                        DetailStrip.scenes =>
                          showMedia
                              ? EntityScenesSection(
                                  scenes: mediaAsync,
                                  queueId: PlaybackQueueIds.tagStrip(tag.id),
                                  location: '/tags/tag/${tag.id}/media',
                                )
                              : null,
                        DetailStrip.galleries => EntityGalleriesSection(
                          galleries: galleriesAsync,
                          location: '/tags/tag/${tag.id}/galleries',
                        ),
                        DetailStrip.images => EntityImagesSection(
                          kind: EntityGalleryFilterKind.tag,
                          entityId: tag.id,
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
                        RelatedEntityKind.studios,
                        context.l10n.studios_title,
                        Icons.business_outlined,
                      ),
                      (
                        RelatedEntityKind.groups,
                        context.l10n.groups_title,
                        Icons.group_work,
                      ),
                      (
                        RelatedEntityKind.markers,
                        context.l10n.markers_title,
                        Icons.bookmark_outline,
                      ),
                    ])
                      RelatedEntitiesSection(
                        title: title,
                        fallbackIcon: icon,
                        query: (
                          kind: kind,
                          owner: RelatedEntityOwner.tag,
                          id: tag.id,
                        ),
                      ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => ErrorStateView(
              message: context.requestErrorMessage(err),
              onRetry: () => ref.invalidate(tagDetailsProvider(tagId)),
            ),
          ),
    );
  }
}
