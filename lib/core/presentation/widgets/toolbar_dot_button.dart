import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Toolbar icon button that shows a dot while [active], for example while a
/// filter or a non-default sort applies.
class ToolbarDotButton extends StatelessWidget {
  const ToolbarDotButton({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(icon: Icon(icon), tooltip: tooltip, onPressed: onPressed),
        if (active)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: context.colors.secondary,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
            ),
          ),
      ],
    );
  }
}
