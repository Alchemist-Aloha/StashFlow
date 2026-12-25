import 'package:material_ui/material_ui.dart';

import '../../../../core/tv/tv_directional_slider.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/utils/l10n_extensions.dart';

/// Image order while a slideshow is running.
enum SlideshowDirection { forward, backward }

/// Image slideshow timing and order.
typedef SlideshowSettings = ({
  Duration interval,
  Duration transition,
  bool loop,
  SlideshowDirection direction,
});

/// Initial settings for each new viewer.
const SlideshowSettings defaultSlideshowSettings = (
  interval: Duration(seconds: 3),
  transition: Duration(milliseconds: 380),
  loop: true,
  direction: SlideshowDirection.forward,
);

/// Asks for slideshow settings; returns null when the user cancels.
Future<SlideshowSettings?> showSlideshowSettingsDialog(
  BuildContext context,
  SlideshowSettings initial,
) async {
  double intervalSeconds = initial.interval.inMilliseconds / 1000;
  double transitionMs = initial.transition.inMilliseconds.toDouble();
  bool loop = initial.loop;
  SlideshowDirection direction = initial.direction;

  final shouldStart = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(context.l10n.images_slideshow_start_title),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.images_slideshow_interval(intervalSeconds)),
                  TvDirectionalSlider(
                    child: Slider(
                      value: intervalSeconds,
                      min: 1,
                      max: 15,
                      divisions: 28,
                      label: context.l10n.images_slideshow_interval(
                        intervalSeconds,
                      ),
                      onChanged: (v) {
                        setDialogState(() => intervalSeconds = v);
                      },
                    ),
                  ),
                  SizedBox(height: context.dimensions.spacingSmall),
                  Text(
                    context.l10n.images_slideshow_transition_ms(
                      transitionMs.round(),
                    ),
                  ),
                  TvDirectionalSlider(
                    child: Slider(
                      value: transitionMs,
                      min: 120,
                      max: 1400,
                      divisions: 32,
                      label: context.l10n.images_slideshow_transition_ms(
                        transitionMs.round(),
                      ),
                      onChanged: (v) {
                        setDialogState(() => transitionMs = v);
                      },
                    ),
                  ),
                  SizedBox(height: context.dimensions.spacingSmall),
                  SegmentedButton<SlideshowDirection>(
                    segments: [
                      ButtonSegment<SlideshowDirection>(
                        value: SlideshowDirection.forward,
                        label: Text(context.l10n.common_forward),
                        icon: Icon(Icons.arrow_downward_rounded),
                      ),
                      ButtonSegment<SlideshowDirection>(
                        value: SlideshowDirection.backward,
                        label: Text(context.l10n.common_backward),
                        icon: Icon(Icons.arrow_upward_rounded),
                      ),
                    ],
                    selected: <SlideshowDirection>{direction},
                    onSelectionChanged: (selection) {
                      setDialogState(() => direction = selection.first);
                    },
                  ),
                  SizedBox(height: context.dimensions.spacingSmall),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.images_slideshow_loop_title),
                    value: loop,
                    onChanged: (v) {
                      setDialogState(() => loop = v);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(context.l10n.common_cancel),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(context.l10n.common_start),
              ),
            ],
          );
        },
      );
    },
  );
  if (shouldStart != true) return null;
  return (
    interval: Duration(milliseconds: (intervalSeconds * 1000).round()),
    transition: Duration(milliseconds: transitionMs.round()),
    loop: loop,
    direction: direction,
  );
}
