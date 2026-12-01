import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../presentation/theme/app_theme.dart';
import '../presentation/widgets/bottom_sheet_panel_chrome.dart';
import '../utils/l10n_extensions.dart';

/// A single action displayed in the Android TV Quick Menu (opened via
/// Long-Press Back or Long-Press Confirm in context).
class TvQuickAction {
  const TvQuickAction({
    required this.icon,
    required this.label,
    required this.onSelected,
    this.subtitle,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onSelected;
  final bool highlighted;
}

/// Displays a centered, D-pad-friendly Quick Menu dialog on Android TV.
///
/// The first item receives initial focus automatically so the user can select
/// an action immediately with Up/Down + Confirm or dismiss with Back.
Future<void> showTvQuickMenu(
  BuildContext context, {
  required String title,
  required List<TvQuickAction> actions,
  String? hintText,
}) async {
  if (actions.isEmpty) return;

  final selectedIndex = await showDialog<int>(
    context: context,
    builder: (dialogContext) {
      final dims = dialogContext.dimensions;
      final colors = dialogContext.colors;
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(dims.spacingLarge),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 540),
          child: FrostedPanel(
            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            child: FocusScope(
              autofocus: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      dims.spacingLarge,
                      dims.spacingMedium,
                      dims.spacingMedium,
                      dims.spacingSmall,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: dialogContext.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: dialogContext.l10n.common_close,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(
                        vertical: dims.spacingSmall,
                      ),
                      itemCount: actions.length,
                      itemBuilder: (context, index) {
                        final action = actions[index];
                        return ListTile(
                          autofocus: index == 0,
                          leading: Icon(
                            action.icon,
                            color: action.highlighted
                                ? colors.primary
                                : colors.onSurface,
                          ),
                          title: Text(
                            action.label,
                            style: dialogContext.textTheme.bodyLarge?.copyWith(
                              fontWeight: action.highlighted
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: action.highlighted
                                  ? colors.primary
                                  : colors.onSurface,
                            ),
                          ),
                          subtitle: action.subtitle == null
                              ? null
                              : Text(action.subtitle!),
                          onTap: () => Navigator.of(dialogContext).pop(index),
                        );
                      },
                    ),
                  ),
                  if (hintText != null && hintText.isNotEmpty) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: dims.spacingLarge,
                        vertical: dims.spacingSmall,
                      ),
                      child: Text(
                        hintText,
                        style: dialogContext.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  if (selectedIndex != null &&
      selectedIndex >= 0 &&
      selectedIndex < actions.length) {
    actions[selectedIndex].onSelected();
  }
}

/// Callback interface exposed by [ShellPage] on Android TV so child pages can
/// request focusing the left NavigationRail (e.g., on Long-Press Left).
class TvShellController extends InheritedWidget {
  const TvShellController({
    required this.focusNavigationRail,
    required this.focusContent,
    required this.openNowPlaying,
    required super.child,
    super.key,
  });

  final VoidCallback focusNavigationRail;
  final VoidCallback focusContent;
  final VoidCallback? openNowPlaying;

  static TvShellController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<TvShellController>();
  }

  static TvShellController? maybeRead(BuildContext context) {
    return context.getInheritedWidgetOfExactType<TvShellController>();
  }

  @override
  bool updateShouldNotify(TvShellController oldWidget) =>
      focusNavigationRail != oldWidget.focusNavigationRail ||
      focusContent != oldWidget.focusContent ||
      openNowPlaying != oldWidget.openNowPlaying;
}
