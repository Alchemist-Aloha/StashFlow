import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/theme/app_theme.dart';
import '../../../../../core/presentation/widgets/frosted_surface.dart';
import '../../../../../core/tv/tv_directional_slider.dart';

/// Slim scrubber treatment shared by fullscreen media progress bars.
SliderThemeData playerProgressSliderTheme(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;
  return SliderTheme.of(context).copyWith(
    trackHeight: 3,
    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
    overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
    activeTrackColor: colorScheme.primary,
    inactiveTrackColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.25),
    thumbColor: colorScheme.primary,
  );
}

/// Frosted label pill above a media progress bar (time or item position).
class PlayerCounterPill extends StatelessWidget {
  const PlayerCounterPill(
    this.label, {
    super.key,
    this.compact = false,
    this.blur = true,
  });

  final String label;
  final bool compact;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    return FrostedSurface(
      blurSigma: blur ? AppTheme.frostedBlurSigma : 0,
      constraints: BoxConstraints(minWidth: compact ? 48 : 54),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 8,
        vertical: compact ? 3 : 4,
      ),
      borderRadius: BorderRadius.circular(999),
      tint: Colors.black.withValues(alpha: 0.55),
      border: Border.all(color: Colors.white.withAlpha(24)),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: context.textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontSize: compact ? context.fontSizes.tiny : context.fontSizes.small,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class VideoProgressBar extends StatelessWidget {
  const VideoProgressBar({
    super.key,
    required this.durationMs,
    required this.positionStream,
    required this.initialPositionMs,
    required this.isScrubbing,
    required this.currentScrubValue,
    required this.onChangeStart,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final int durationMs;
  final Stream<Duration> positionStream;
  final double initialPositionMs;
  final bool isScrubbing;
  final double currentScrubValue;
  final ValueChanged<double> onChangeStart;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StreamBuilder<Duration>(
            stream: positionStream,
            builder: (context, snapshot) {
              final positionMs = isScrubbing
                  ? currentScrubValue
                  : (snapshot.data?.inMilliseconds.toDouble() ??
                        initialPositionMs);

              return SliderTheme(
                data: playerProgressSliderTheme(context),
                child: TvDirectionalSlider(
                  child: Slider(
                    min: 0,
                    max: durationMs.toDouble(),
                    value: positionMs.clamp(0, durationMs.toDouble()),
                    onChangeStart: onChangeStart,
                    onChanged: onChanged,
                    onChangeEnd: onChangeEnd,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
