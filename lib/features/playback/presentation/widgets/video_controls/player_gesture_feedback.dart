import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/theme/app_theme.dart';
import '../../../../../core/presentation/widgets/frosted_surface.dart';

/// A centered overlay widget that provides visual feedback for video player gestures.
///
/// Displays an icon and a text label (e.g., speed or volume level) with smooth
/// entrance and exit animations.
class PlayerGestureFeedback extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool visible;

  const PlayerGestureFeedback({
    required this.icon,
    required this.label,
    required this.visible,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: AnimatedScale(
          scale: visible ? 1.0 : 0.8,
          duration: const Duration(milliseconds: 250),
          curve: Curves.elasticOut,
          child: Center(
            child: FrostedSurface(
              blurSigma: visible ? AppTheme.frostedBlurSigma : 0,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16) *
                  context.dimensions.fontSizeFactor,
              borderRadius: BorderRadius.circular(16),
              // The glass capsule carries legibility over the video, which is
              // why the label no longer needs its own drop shadow.
              tint: Colors.black.withValues(alpha: 0.55),
              border: Border.all(color: Colors.white.withAlpha(23)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    color: Colors.white,
                    size: 32 * context.dimensions.fontSizeFactor,
                  ),
                  SizedBox(height: context.dimensions.spacingSmall),
                  Text(
                    label,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
