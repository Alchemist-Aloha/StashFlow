import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/l10n_extensions.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/widgets/frosted_surface.dart';
import '../../../../core/presentation/widgets/stash_image.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/marquee_text.dart';
import '../../../scenes/domain/entities/scene_title_utils.dart';
import '../../../playback/presentation/providers/video_player_provider.dart';
import '../../../playback/presentation/widgets/player_surface.dart';
import '../../../scenes/presentation/scene_navigation.dart';

class MiniPlayer extends ConsumerStatefulWidget {
  /// Height of the floating player band.
  ///
  /// The shell publishes this height as the bottom inset pages reserve while
  /// the band is showing, so the glass and its inset cannot drift apart.
  static const double height = 66.0;

  const MiniPlayer({super.key});

  @override
  ConsumerState<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends ConsumerState<MiniPlayer> {
  // Captured here because `ref` is unsafe to use in `dispose`.
  late final PlayerState _playerNotifier = ref.read(
    playerStateProvider.notifier,
  );

  @override
  void initState() {
    super.initState();
    // Being mounted is what makes the mini player the playback surface, so
    // playback transitions must not push a details route while it is alive.
    _playerNotifier.setMiniPlayerVisible(true);
  }

  @override
  void dispose() {
    _playerNotifier.setMiniPlayerVisible(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeScene = ref.watch(
      playerStateProvider.select((s) => s.activeScene),
    );
    final isPlaying = ref.watch(playerStateProvider.select((s) => s.isPlaying));
    final videoController = ref.watch(
      playerStateProvider.select((s) => s.videoController),
    );
    final useActualSceneVideo = ref.watch(
      playerStateProvider.select((s) => s.useActualSceneVideoInMiniPlayer),
    );

    if (activeScene == null) return const SizedBox.shrink();

    final displayTitle = activeScene.displayTitle;
    final showLiveVideo = useActualSceneVideo && videoController != null;
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: context.l10n.mini_player_semantics_label(displayTitle),
      child: FrostedSurface(
        height: MiniPlayer.height,
        // Library artwork runs behind this band, so the tint stays translucent
        // and the top hairline marks the edge the glass needs.
        tint: context.colors.surface.withValues(
          alpha: AppTheme.frostedChromeAlpha,
        ),
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(
              alpha: AppTheme.frostedHairlineAlpha,
            ),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        child: InkWell(
          onTap: () =>
              context.push(SceneNavigation.detailsPath(activeScene.id)),
          child: RepaintBoundary(
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppTheme.radiusMedium,
                      ),
                      child: showLiveVideo
                          ? IgnorePointer(
                              child: PlayerSurface(
                                scene: activeScene,
                                controller: videoController,
                                onFullScreenToggle: () {},
                                fit: BoxFit.cover,
                                squareFit: BoxFit.cover,
                                showControls: false,
                              ),
                            )
                          : StashImage(
                              imageUrl: activeScene.paths.screenshot ?? '',
                              fit: BoxFit.cover,
                              memCacheWidth: 320,
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MarqueeText(
                        text: displayTitle,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colors.onSurface,
                        ),
                      ),
                      Text(
                        activeScene.studioName ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: isPlaying
                      ? context.l10n.common_pause
                      : context.l10n.common_play,
                  onPressed: () =>
                      ref.read(playerStateProvider.notifier).togglePlayPause(),
                  icon: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: context.colors.onSurface,
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.common_close,
                  onPressed: () =>
                      ref.read(playerStateProvider.notifier).stop(),
                  icon: Icon(Icons.close, color: context.colors.onSurface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
