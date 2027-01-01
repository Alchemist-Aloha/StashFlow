import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/l10n_extensions.dart';
import '../../../../../core/presentation/theme/app_theme.dart';
import '../../../../../core/presentation/widgets/rating_control.dart';
import '../../../../../core/tv/android_tv_provider.dart';
import '../../../../../core/tv/tv_focus_widgets.dart';

import 'package:media_kit_video/media_kit_video.dart';

import '../../../../scenes/domain/entities/scene.dart';
import '../../../../scenes/domain/entities/scene_title_utils.dart';
import '../../../../scenes/presentation/scene_feedback.dart';
import 'cast_selection_sheet.dart';
import 'scene_stream_menu.dart';
import 'scene_subtitle_menu.dart';
import '../../providers/player_controls_layout.dart';
import '../../providers/video_player_provider.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/data/services/cast_service.dart';
import '../../../../../core/utils/pip_mode.dart';

/// Scrim that keeps fullscreen media chrome legible over any frame.
LinearGradient playerEdgeGradient({required bool atBottom}) => LinearGradient(
  begin: atBottom ? Alignment.bottomCenter : Alignment.topCenter,
  end: atBottom ? Alignment.topCenter : Alignment.bottomCenter,
  colors: [
    Colors.grey.shade900.withAlpha(235),
    Colors.grey.shade800.withAlpha(150),
    Colors.grey.shade700.withAlpha(36),
    Colors.transparent,
  ],
);

/// Shared button treatment for controls over the video image.
///
/// The tap target follows the theme, so touch platforms keep a 48 dp hit area
/// even when the UI scale shrinks the visible button.
ButtonStyle playerOverlayButtonStyle(BuildContext context) {
  final dimensions = context.dimensions;
  final base = IconButton.styleFrom(
    backgroundColor: Colors.transparent,
    foregroundColor: Colors.white,
    disabledBackgroundColor: Colors.transparent,
    disabledForegroundColor: Colors.white54,
    padding: EdgeInsets.all(dimensions.spacingSmall / 2),
    minimumSize: Size.square(dimensions.buttonHeight),
    iconSize: 24 * dimensions.fontSizeFactor,
    shape: const CircleBorder(),
  );
  if (!AndroidTvScope.of(context)) {
    return base;
  }
  final primary = Theme.of(context).colorScheme.primary;
  return base.copyWith(
    side: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: primary, width: 2.5);
      }
      return null;
    }),
    overlayColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return primary.withValues(alpha: 0.30);
      }
      return null;
    }),
  );
}

class VideoTransportControls extends StatelessWidget {
  const VideoTransportControls({
    super.key,
    required this.isPlaying,
    required this.isFullScreen,
    required this.previousScene,
    required this.nextScene,
    required this.onPlayPause,
    required this.onSkipPrevious,
    required this.onSkipNext,
    required this.onInteract,
    this.playPauseFocusNode,
  });

  final bool isPlaying;
  final bool isFullScreen;
  final Scene? previousScene;
  final Scene? nextScene;
  final VoidCallback onPlayPause;
  final VoidCallback onSkipPrevious;
  final VoidCallback onSkipNext;
  final VoidCallback onInteract;
  final FocusNode? playPauseFocusNode;

  ButtonStyle _buttonStyle(BuildContext context, {bool emphasized = false}) {
    final dimensions = context.dimensions;
    final colorScheme = Theme.of(context).colorScheme;
    final size = emphasized
        ? dimensions.buttonHeight +
              (isFullScreen
                  ? dimensions.spacingMedium
                  : dimensions.spacingSmall)
        : dimensions.buttonHeight;

    final base = IconButton.styleFrom(
      backgroundColor: emphasized ? colorScheme.primary : Colors.transparent,
      foregroundColor: emphasized ? colorScheme.onPrimary : Colors.white,
      disabledBackgroundColor: Colors.transparent,
      disabledForegroundColor: Colors.white38,
      padding: EdgeInsets.zero,
      minimumSize: Size.square(size),
      shape: const CircleBorder(),
    );
    if (!AndroidTvScope.of(context)) {
      return base;
    }
    return base.copyWith(
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return BorderSide(
            color: emphasized ? Colors.white : colorScheme.primary,
            width: emphasized ? 3.0 : 2.5,
          );
        }
        return null;
      }),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return (emphasized ? Colors.white : colorScheme.primary).withValues(
            alpha: 0.28,
          );
        }
        return null;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = !isFullScreen;
    final scale = context.dimensions.fontSizeFactor;
    final gap = context.dimensions.spacingSmall;
    final hasQueueNavigation = previousScene != null || nextScene != null;

    return Container(
      key: const Key('video_transport_controls'),
      padding: EdgeInsets.all(context.dimensions.spacingSmall / 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasQueueNavigation) ...[
            IconButton(
              tooltip: context.l10n.common_skip_previous,
              style: _buttonStyle(context),
              iconSize: (compact ? 22.0 : 26.0) * scale,
              icon: const Icon(Icons.skip_previous_rounded),
              onPressed: previousScene == null
                  ? null
                  : () {
                      onSkipPrevious();
                      onInteract();
                    },
            ),
            SizedBox(width: gap),
          ],
          IconButton(
            key: const Key('video_play_pause_button'),
            focusNode: playPauseFocusNode,
            tooltip: isPlaying
                ? context.l10n.common_pause
                : context.l10n.common_play,
            style: _buttonStyle(context, emphasized: true),
            iconSize: (compact ? 30.0 : 34.0) * scale,
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                key: ValueKey(isPlaying),
              ),
            ),
            onPressed: () {
              onPlayPause();
              onInteract();
            },
          ),
          if (hasQueueNavigation) ...[
            SizedBox(width: gap),
            IconButton(
              tooltip: context.l10n.common_skip_next,
              style: _buttonStyle(context),
              iconSize: (compact ? 22.0 : 26.0) * scale,
              icon: const Icon(Icons.skip_next_rounded),
              onPressed: nextScene == null
                  ? null
                  : () {
                      onSkipNext();
                      onInteract();
                    },
            ),
          ],
        ],
      ),
    );
  }
}

class VideoPlaybackControls extends ConsumerWidget {
  const VideoPlaybackControls({
    super.key,
    required this.controller,
    required this.scene,
    required this.playbackSpeed,
    required this.isFullScreen,
    required this.onSubtitleSelected,
    required this.onSpeedSelected,
    required this.onFullScreenToggle,
    required this.onInteract,
    required this.desktopVolumeControl,
    required this.onSpeedTap,
    required this.isSpeedSliderVisible,
    this.onStopCast,
    this.transportControls,
    this.placement = PlayerControlPlacement.bottom,
    this.onPlaylist,
    this.onRandomScene,
    this.onTheaterToggle,
  });

  final VideoController controller;
  final Scene scene;
  final double playbackSpeed;
  final bool isFullScreen;
  final ValueChanged<String?> onSubtitleSelected;
  final ValueChanged<double> onSpeedSelected;
  final VoidCallback? onFullScreenToggle;
  final VoidCallback onInteract;
  final Widget? desktopVolumeControl;
  final VoidCallback onSpeedTap;
  final bool isSpeedSliderVisible;
  final VoidCallback? onStopCast;

  /// Desktop/web transport shown to the left of the utility controls.
  final Widget? transportControls;

  /// Which configured group of buttons this instance renders.
  final PlayerControlPlacement placement;
  final VoidCallback? onPlaylist;
  final VoidCallback? onRandomScene;

  /// Null where the host has no theater layout, which hides the button.
  final VoidCallback? onTheaterToggle;

  static const _playbackSpeeds = <double>[
    0.25,
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    2.0,
    3.0,
  ];

  String _formatSpeed(double speed) {
    if (speed == speed.toInt()) {
      return '${speed.toInt()}x';
    }
    String s = speed.toStringAsFixed(2);
    if (s.endsWith('0')) {
      s = s.substring(0, s.length - 1);
    }
    return '${s}x';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buttonGap = context.dimensions.spacingSmall;

    final layout = ref.watch(playerControlsLayoutProvider(isFullScreen));
    final buttons = [
      for (final item in layout)
        if (item.visible && item.placement == placement)
          ?_buildButton(context, ref, item.button),
    ];
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) SizedBox(width: buttonGap),
          buttons[i],
        ],
      ],
    );
    if (placement == PlayerControlPlacement.topRight) return row;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Row(
              mainAxisAlignment: transportControls == null
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [?transportControls, row],
            ),
          ),
        );
      },
    );
  }

  /// The widget for [button], or null when unavailable in this context.
  Widget? _buildButton(
    BuildContext context,
    WidgetRef ref,
    PlayerControlButton button,
  ) {
    final scale = context.dimensions.fontSizeFactor;
    final controlIconSize = 24.0 * scale;
    final buttonMinSize = context.dimensions.buttonHeight;
    final colorScheme = Theme.of(context).colorScheme;
    final castState = ref.watch(castServiceProvider);

    switch (button) {
      case PlayerControlButton.stream:
        return SceneStreamMenu(
          controller: controller,
          scene: scene,
          onInteract: onInteract,
        );
      case PlayerControlButton.subtitles:
        return SceneSubtitleMenu(
          controller: controller,
          scene: scene,
          onSubtitleSelected: onSubtitleSelected,
          onInteract: onInteract,
        );
      case PlayerControlButton.speed:
        final speedTrigger = Semantics(
          button: true,
          label: context.l10n.common_playback_speed,
          child: Tooltip(
            message: context.l10n.common_playback_speed,
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                onTap: onSpeedTap,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: buttonMinSize,
                    minHeight: buttonMinSize,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: isSpeedSliderVisible
                          ? Border.all(color: colorScheme.primary, width: 1.5)
                          : null,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Center(
                        child: Text(
                          _formatSpeed(playbackSpeed),
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: isSpeedSliderVisible
                                ? colorScheme.primary
                                : Colors.white,
                            fontSize: context.fontSizes.small,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        if (AndroidTvScope.of(context)) {
          return TvFocusOutline(
            borderRadius: BorderRadius.circular(999),
            ensureVisible: false,
            child: speedTrigger,
          );
        }
        return PopupMenuButton<double>(
          tooltip: context.l10n.common_playback_speed,
          initialValue: playbackSpeed,
          color: colorScheme.surfaceContainerHigh,
          surfaceTintColor: colorScheme.surfaceTint,
          onSelected: (speed) {
            onSpeedSelected(speed);
            onInteract();
          },
          itemBuilder: (context) {
            return _playbackSpeeds
                .map(
                  (speed) => PopupMenuItem<double>(
                    value: speed,
                    child: Row(
                      children: [
                        Icon(
                          speed == playbackSpeed
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          size: 16,
                          color: speed == playbackSpeed
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                        Text(
                          _formatSpeed(speed),
                          style: TextStyle(color: colorScheme.onSurface),
                        ),
                      ],
                    ),
                  ),
                )
                .toList();
          },
          child: speedTrigger,
        );
      case PlayerControlButton.volume:
        return desktopVolumeControl;
      case PlayerControlButton.cast:
        return castState.isCasting
            ? IconButton(
                tooltip: context.l10n.cast_stop_casting,
                style: playerOverlayButtonStyle(context),
                icon: Icon(
                  Icons.cast_connected_rounded,
                  size: controlIconSize,
                  color: colorScheme.primary,
                ),
                onPressed: () {
                  onInteract();
                  onStopCast?.call();
                },
              )
            : IconButton(
                tooltip: context.l10n.cast_cast,
                style: playerOverlayButtonStyle(context),
                icon: Icon(Icons.cast_rounded, size: controlIconSize),
                onPressed: () {
                  onInteract();
                  unawaited(
                    showModalBottomSheet<void>(
                      context: context,
                      backgroundColor: Colors.transparent,
                      isScrollControlled: true,
                      builder: (context) => CastSelectionSheet(
                        videoUrl:
                            controller
                                .player
                                .state
                                .playlist
                                .medias
                                .firstOrNull
                                ?.uri ??
                            '',
                        title: scene.displayTitle,
                      ),
                    ),
                  );
                },
              );
      case PlayerControlButton.pip:
        if (!PipMode.isSupported) return null;
        return IconButton(
          tooltip: context.l10n.common_pip,
          style: playerOverlayButtonStyle(context),
          icon: Icon(
            Icons.picture_in_picture_alt_outlined,
            size: controlIconSize,
          ),
          onPressed: () async {
            final w = controller.player.state.width;
            final h = controller.player.state.height;
            final r = (w != null && h != null && h > 0) ? w / h : 16 / 9;
            await ref
                .read(playerStateProvider.notifier)
                .requestEnterPip(aspectRatio: r);
            onInteract();
          },
        );
      case PlayerControlButton.theater:
        if (isFullScreen || onTheaterToggle == null) return null;
        final theater = ref.watch(theaterModeProvider);
        return IconButton(
          key: const Key('video_theater_button'),
          tooltip: context.l10n.player_control_theater,
          isSelected: theater,
          style: playerOverlayButtonStyle(context),
          icon: Icon(
            theater ? Icons.width_normal_rounded : Icons.width_full_rounded,
            size: controlIconSize,
          ),
          onPressed: () {
            onTheaterToggle!();
            onInteract();
          },
        );
      case PlayerControlButton.fullscreen:
        return GestureDetector(
          onTap: () {}, // Consume tap to prevent propagation
          child: IconButton(
            key: const Key('video_fullscreen_button'),
            tooltip: context.l10n.common_toggle_fullscreen,
            style: playerOverlayButtonStyle(context),
            icon: Icon(
              isFullScreen
                  ? Icons.fullscreen_exit_rounded
                  : Icons.fullscreen_rounded,
              size: controlIconSize,
            ),
            onPressed: () {
              onFullScreenToggle?.call();
              onInteract();
            },
          ),
        );
      case PlayerControlButton.playlist:
        if (onPlaylist == null) return null;
        return IconButton(
          key: Key(
            isFullScreen
                ? 'fullscreen_playlist_button'
                : 'inline_video_playlist_button',
          ),
          tooltip: context.l10n.player_control_playlist,
          style: playerOverlayButtonStyle(context),
          icon: Icon(Icons.queue_music_rounded, size: controlIconSize),
          onPressed: onPlaylist,
        );
      case PlayerControlButton.random:
        if (onRandomScene == null) return null;
        return IconButton(
          key: Key(
            isFullScreen
                ? 'fullscreen_random_scene_button'
                : 'inline_random_scene_button',
          ),
          tooltip: context.l10n.random_scene,
          style: playerOverlayButtonStyle(context),
          icon: Icon(Icons.casino_outlined, size: controlIconSize),
          onPressed: () {
            onRandomScene!();
            onInteract();
          },
        );
      case PlayerControlButton.rating:
        final rating = scene.rating100 ?? 0;
        return _valueButton(
          context,
          key: const Key('video_rating_button'),
          tooltip: context.l10n.common_rate,
          icon: rating > 0 ? Icons.star_rounded : Icons.star_border_rounded,
          iconColor: context.colors.ratingColor,
          value: rating > 0
              ? (rating / 20).toStringAsFixed(rating % 20 == 0 ? 0 : 2)
              : '-',
          onPressed: () => unawaited(
            RatingDialog.show(
              context,
              initialRating: rating,
              onRatingSelected: (value) {
                // The player may have closed while the dialog was open.
                if (!context.mounted) return;
                unawaited(rateScene(context, scene.id, value));
                onInteract();
              },
            ),
          ),
        );
      case PlayerControlButton.oCount:
        return _valueButton(
          context,
          key: const Key('video_o_count_button'),
          tooltip: context.l10n.sort_o_count,
          icon: Icons.water_drop_outlined,
          value: '${scene.oCounter}',
          onPressed: () {
            unawaited(addSceneO(context, scene.id));
            onInteract();
          },
        );
    }
  }

  /// A button as narrow as the icon-only ones, with its value below the icon,
  /// so the default fullscreen buttons fit a phone held upright.
  Widget _valueButton(
    BuildContext context, {
    required Key key,
    required String tooltip,
    required IconData icon,
    required String value,
    required VoidCallback onPressed,
    Color? iconColor,
  }) => IconButton(
    key: key,
    tooltip: tooltip,
    style: playerOverlayButtonStyle(context),
    icon: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 20 * context.dimensions.fontSizeFactor,
          color: iconColor,
        ),
        Text(
          value,
          style: context.textTheme.labelSmall?.copyWith(
            color: Colors.white,
            height: 1.1,
          ),
        ),
      ],
    ),
    onPressed: onPressed,
  );
}
