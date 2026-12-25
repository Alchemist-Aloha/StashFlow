import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/providers/layout_settings_provider.dart';
import '../../../../core/presentation/widgets/media_card_text.dart';
import '../../../../core/presentation/widgets/stash_image.dart';
import '../../domain/entities/scene.dart';
import '../../../playback/presentation/providers/playback_queue_provider.dart';
import 'scene_card.dart';

class SceneStrip extends ConsumerStatefulWidget {
  const SceneStrip({super.key, required this.scenes, this.queueId, this.onTap});

  final List<Scene> scenes;
  final String? queueId;
  final void Function(Scene)? onTap;

  @override
  ConsumerState<SceneStrip> createState() => _SceneStripState();
}

class _SceneStripState extends ConsumerState<SceneStrip> {
  final ScrollController _scrollController = ScrollController();
  int _lastVisibleIndex = -1;

  @override
  void initState() {
    super.initState();
    _scheduleInitialPrefetch();
  }

  @override
  void didUpdateWidget(SceneStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.scenes, widget.scenes)) {
      _lastVisibleIndex = -1;
      _scheduleInitialPrefetch();
    }
  }

  void _scheduleInitialPrefetch() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scenes = widget.scenes;
      final effectiveItemWidth = 220 * context.dimensions.fontSizeFactor;
      final initialCount = scenes.length < StashImage.defaultPrefetchDistance
          ? scenes.length
          : StashImage.defaultPrefetchDistance;
      for (var i = 0; i < initialCount; i++) {
        unawaited(
          StashImage.prefetch(
            context,
            imageUrl: scenes[i].paths.screenshot,
            memCacheWidth:
                (effectiveItemWidth * MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scenes = widget.scenes;
    final queueId = widget.queueId;
    final onTap = widget.onTap;
    final effectiveItemWidth = 220 * context.dimensions.fontSizeFactor;

    if (scenes.isEmpty) {
      return const SizedBox.shrink();
    }

    final int kPrefetchDistance = StashImage.defaultPrefetchDistance;

    final contentPadding = context.dimensions.spacingMedium;
    final separatorWidth = context.dimensions.spacingSmall;
    final stride = effectiveItemWidth + separatorWidth;
    // Equal breathing room above and below the cards.
    final verticalPadding = context.dimensions.spacingSmall;

    return SizedBox(
      height: MediaCardText.stripItemHeight(
        context,
        effectiveItemWidth,
        // Room for the resume bar some cards draw under the thumbnail.
        extra:
            2 * verticalPadding +
            (ref.watch(showScenePlaybackProgressProvider)
                ? context.dimensions.spacingSmall / 2
                : 0),
      ),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.axis != Axis.horizontal || scenes.isEmpty) {
            return false;
          }

          final offset = notification.metrics.pixels;
          final visibleIndex = ((offset + contentPadding) / stride)
              .floor()
              .clamp(0, scenes.length - 1);

          // ⚡ Bolt: Skip redundant prefetching if the visible index hasn't changed.
          // Scroll events fire rapidly; throttling by index prevents repeated
          // loop iterations and hash lookups on every single frame.
          if (visibleIndex == _lastVisibleIndex) return false;
          _lastVisibleIndex = visibleIndex;

          for (var i = 1; i <= kPrefetchDistance; i++) {
            final ahead = visibleIndex + i;
            if (ahead < scenes.length) {
              unawaited(
                StashImage.prefetch(
                  context,
                  imageUrl: scenes[ahead].paths.screenshot,
                  memCacheWidth:
                      (effectiveItemWidth *
                              MediaQuery.devicePixelRatioOf(context))
                          .ceil(),
                ),
              );
            }
            final behind = visibleIndex - i;
            if (behind >= 0) {
              unawaited(
                StashImage.prefetch(
                  context,
                  imageUrl: scenes[behind].paths.screenshot,
                  memCacheWidth:
                      (effectiveItemWidth *
                              MediaQuery.devicePixelRatioOf(context))
                          .ceil(),
                ),
              );
            }
          }
          return false;
        },
        child: MediaQuery.removePadding(
          context: context,
          // Page-level insets must not lift this strip's scrollbar.
          removeBottom: true,
          child: Scrollbar(
            controller: _scrollController,
            interactive: true,
            thumbVisibility: true,
            child: ListView.builder(
              controller: _scrollController,
              // Every slot is itemExtent wide, so each card keeps a trailing gap;
              // trim it from the end padding to keep the edge inset unchanged.
              padding: EdgeInsets.only(
                left: contentPadding,
                right: contentPadding - separatorWidth,
                top: verticalPadding,
                bottom: verticalPadding,
              ),
              scrollDirection: Axis.horizontal,
              itemExtent: stride,
              itemCount: scenes.length,
              itemBuilder: (context, index) {
                final scene = scenes[index];

                return Padding(
                  padding: EdgeInsets.only(right: separatorWidth),
                  child: SizedBox(
                    width: effectiveItemWidth,
                    child: SceneCard(
                      scene: scene,
                      thumbnailAspectRatio: 16 / 9,
                      showPerformers: false,
                      useHero: false,
                      onTap: queueId != null || onTap != null
                          ? () {
                              final playbackQueueId = queueId;
                              if (playbackQueueId != null) {
                                ref
                                    .read(playbackQueueProvider.notifier)
                                    .setSequence(
                                      scenes,
                                      index,
                                      queueId: playbackQueueId,
                                    );
                              }
                              onTap?.call(scene);
                            }
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
