import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/marquee_text.dart';
import '../../../../core/presentation/widgets/rating_control.dart';
import '../../../../core/tv/tv_directional_slider.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../playback/presentation/widgets/video_controls/video_playback_controls.dart'
    show playerEdgeGradient, playerOverlayButtonStyle;
import '../../../playback/presentation/widgets/video_controls/video_progress_bar.dart'
    show PlayerCounterPill, playerProgressSliderTheme;
import '../../domain/entities/image.dart' as entity;
import 'image_details_bottom_sheet.dart';
import 'image_viewer_navigation.dart';

/// Lays media chrome over the shared player scrim. The scrim ignores
/// pointers so swipes that start on it still reach the pager.
Widget _overScrim(
  BuildContext context, {
  required Key key,
  required bool atBottom,
  required Widget child,
}) {
  final theme = Theme.of(context);
  // The fade paints past the chrome so measured clip insets stay tight.
  const fade = 32.0;
  return Stack(
    key: key,
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: 0,
        right: 0,
        top: atBottom ? -fade : 0,
        bottom: atBottom ? 0 : -fade,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: playerEdgeGradient(atBottom: atBottom),
            ),
          ),
        ),
      ),
      // Chrome sits on the dark scrim in every theme, so text stays white.
      Theme(
        data: theme.copyWith(
          textTheme: theme.textTheme.apply(
            bodyColor: Colors.white,
            displayColor: Colors.white,
          ),
        ),
        child: child,
      ),
    ],
  );
}

/// Viewer title and actions for the currently selected image.
class ImageViewerHeader extends StatelessWidget {
  const ImageViewerHeader({
    required this.image,
    required this.ratingFocusNode,
    required this.onRate,
    required this.onIncrementOCount,
    required this.onControlPointerDown,
    super.key,
  });

  final entity.Image image;
  final FocusNode? ratingFocusNode;
  final VoidCallback onRate;
  final VoidCallback? onIncrementOCount;
  final ValueChanged<PointerDownEvent> onControlPointerDown;

  @override
  Widget build(BuildContext context) {
    final dims = context.dimensions;
    final buttonStyle = playerOverlayButtonStyle(context);

    return _overScrim(
      context,
      key: const Key('image_viewer_header'),
      atBottom: false,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.all(dims.spacingSmall),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: onControlPointerDown,
            child: Row(
              children: [
                IconButton(
                  style: buttonStyle,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.pop(),
                  tooltip: context.l10n.common_back,
                ),
                SizedBox(width: dims.spacingSmall),
                Expanded(
                  child: MarqueeText(
                    text: ImageDetailsContent.displayTitle(image),
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontSize: context.fontSizes.body,
                      fontWeight: FontWeight.bold,
                      shadows: const [
                        Shadow(
                          blurRadius: 4,
                          color: Colors.black54,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: dims.spacingSmall),
                RatingButton(
                  key: const Key('image_rate_button'),
                  focusNode: ratingFocusNode,
                  rating100: image.rating100,
                  style: buttonStyle,
                  onPressed: onRate,
                ),
                IconButton(
                  key: const Key('image_o_count_button'),
                  tooltip: context.l10n.sort_o_count,
                  style: buttonStyle,
                  onPressed: onIncrementOCount,
                  icon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.water_drop_outlined,
                        size: 24 * dims.fontSizeFactor,
                      ),
                      SizedBox(width: dims.spacingSmall / 2),
                      Text(
                        (image.oCounter ?? 0).toString(),
                        style: context.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the scrub preview local until release, without rebuilding the pager.
class ImageViewerFooter extends StatefulWidget {
  const ImageViewerFooter({
    required this.navigation,
    required this.totalItemCount,
    required this.slideshowFocusNode,
    required this.onToggleSlideshow,
    required this.onDownload,
    required this.onDetails,
    required this.desktopFullscreen,
    required this.onToggleFullscreen,
    required this.onControlPointerDown,
    super.key,
  });

  final ImageViewerNavigation navigation;
  final int totalItemCount;
  final FocusNode? slideshowFocusNode;
  final VoidCallback onToggleSlideshow;
  final VoidCallback onDownload;
  final VoidCallback onDetails;
  final bool desktopFullscreen;
  final VoidCallback? onToggleFullscreen;
  final ValueChanged<PointerDownEvent> onControlPointerDown;

  @override
  State<ImageViewerFooter> createState() => _ImageViewerFooterState();
}

class _ImageViewerFooterState extends State<ImageViewerFooter> {
  int? _scrubIndex;

  @override
  Widget build(BuildContext context) {
    final navigation = widget.navigation;
    final totalItemCount = widget.totalItemCount;
    final canScrub = totalItemCount > 1;
    final maxIndex = canScrub ? totalItemCount - 1 : 1;
    final shownIndex = (_scrubIndex ?? navigation.index).clamp(0, maxIndex);
    final buttonStyle = playerOverlayButtonStyle(context);
    // Short, wide screens fold everything into one row to leave room for the
    // media; other screens stack pills, bar and buttons like the video player.
    final viewport = MediaQuery.sizeOf(context);
    final compactFooter = viewport.height < 480 && viewport.width >= 600;
    void scrub(double value) => setState(() => _scrubIndex = value.round());

    final position = PlayerCounterPill(
      '${shownIndex + 1}',
      key: const Key('image_position_pill'),
      compact: compactFooter,
    );
    final total = PlayerCounterPill(
      '$totalItemCount',
      key: const Key('image_total_pill'),
      compact: compactFooter,
    );
    final bar = SliderTheme(
      data: playerProgressSliderTheme(context).copyWith(
        // One division per image; thousands of ticks would be noise.
        tickMarkShape: SliderTickMarkShape.noTickMark,
        showValueIndicator: ShowValueIndicator.never,
      ),
      child: TvDirectionalSlider(
        child: Slider(
          key: const Key('image_progress_bar'),
          max: maxIndex.toDouble(),
          value: shownIndex.toDouble(),
          divisions: canScrub ? maxIndex : null,
          semanticFormatterCallback: (value) =>
              '${value.round() + 1} / $totalItemCount',
          onChangeStart: canScrub ? scrub : null,
          onChanged: canScrub ? scrub : null,
          onChangeEnd: canScrub
              ? (value) {
                  setState(() => _scrubIndex = null);
                  navigation.jumpTo(value.round());
                }
              : null,
        ),
      ),
    );

    final transport = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const Key('image_previous_button'),
          style: buttonStyle,
          icon: const Icon(Icons.skip_previous_rounded),
          tooltip: context.l10n.common_previous,
          onPressed: navigation.canGoPrevious ? navigation.previous : null,
        ),
        IconButton(
          key: const Key('image_slideshow_button'),
          focusNode: widget.slideshowFocusNode,
          style: buttonStyle,
          icon: Icon(
            navigation.playing ? Icons.pause_rounded : Icons.slideshow_rounded,
          ),
          onPressed: widget.onToggleSlideshow,
          tooltip: navigation.playing
              ? context.l10n.common_pause
              : context.l10n.images_slideshow_start_title,
        ),
        IconButton(
          key: const Key('image_next_button'),
          style: buttonStyle,
          icon: const Icon(Icons.skip_next_rounded),
          tooltip: context.l10n.common_next,
          onPressed: navigation.canGoNext ? navigation.next : null,
        ),
      ],
    );
    final utilities = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!kIsWeb)
          IconButton(
            key: const Key('image_download_button'),
            style: buttonStyle,
            icon: const Icon(Icons.download_rounded),
            onPressed: widget.onDownload,
            tooltip: context.l10n.common_download,
          ),
        IconButton(
          key: const Key('image_info_button'),
          style: buttonStyle,
          icon: const Icon(Icons.info_outline_rounded),
          onPressed: widget.onDetails,
          tooltip: context.l10n.common_details,
        ),
        if (widget.onToggleFullscreen != null)
          IconButton(
            key: const Key('image_fullscreen_toggle_button'),
            style: buttonStyle,
            icon: Icon(
              widget.desktopFullscreen
                  ? Icons.fullscreen_exit_rounded
                  : Icons.fullscreen_rounded,
            ),
            onPressed: widget.onToggleFullscreen,
            tooltip: widget.desktopFullscreen
                ? context.l10n.common_exit_fullscreen
                : context.l10n.common_toggle_fullscreen,
          ),
      ],
    );

    final Widget content;
    if (compactFooter) {
      content = Row(
        children: [
          transport,
          position,
          Expanded(child: bar),
          total,
          utilities,
        ],
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(children: [position, const Spacer(), total]),
          ),
          const SizedBox(height: 4),
          bar,
          const SizedBox(height: 2),
          // Like the video player: transport leads, utilities trail, and the
          // row scrolls instead of overflowing at large text scales.
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [transport, utilities],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return _overScrim(
      context,
      key: const Key('image_viewer_footer'),
      atBottom: true,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: widget.onControlPointerDown,
            child: content,
          ),
        ),
      ),
    );
  }
}
