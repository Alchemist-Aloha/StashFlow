import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/tv/tv_key_handler.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../setup/presentation/providers/navigation_tabs_provider.dart';

/// Expandable left navigation rail used exclusively in Android TV mode.
///
/// Mirrors the tablet [NavigationRail] visually while collapsed, and smoothly
/// widens with full destination labels when D-pad focus enters the rail.
class TvNavigationRail extends StatefulWidget {
  const TvNavigationRail({
    required this.visibleTabs,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onMoveRight,
    required this.focusScopeNode,
    this.onLongConfirmSelected,
    this.activeSceneId,
    this.isPlaying = false,
    this.onOpenNowPlaying,
    super.key,
  });

  final List<NavigationTab> visibleTabs;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onMoveRight;
  final FocusScopeNode focusScopeNode;
  final VoidCallback? onLongConfirmSelected;
  final String? activeSceneId;
  final bool isPlaying;
  final VoidCallback? onOpenNowPlaying;

  @override
  State<TvNavigationRail> createState() => TvNavigationRailState();
}

class TvNavigationRailState extends State<TvNavigationRail> {
  final Map<NavigationTabType, FocusNode> _tabNodes = {};
  final FocusNode _nowPlayingNode = FocusNode(
    debugLabel: 'tv_rail_now_playing',
  );
  bool _hasFocus = false;

  FocusNode _nodeFor(NavigationTabType type) {
    return _tabNodes.putIfAbsent(
      type,
      () => FocusNode(debugLabel: 'tv_rail_${type.name}'),
    );
  }

  /// Moves D-pad focus directly to the currently selected tab destination.
  void focusSelectedDestination() {
    if (widget.visibleTabs.isEmpty) return;
    final idx = widget.selectedIndex.clamp(0, widget.visibleTabs.length - 1);
    final node = _nodeFor(widget.visibleTabs[idx].type);
    if (node.canRequestFocus) {
      node.requestFocus();
    }
  }

  @override
  void dispose() {
    for (final node in _tabNodes.values) {
      node.dispose();
    }
    _nowPlayingNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dims = context.dimensions;

    return FocusScope(
      node: widget.focusScopeNode,
      onFocusChange: (focused) {
        if (_hasFocus != focused) {
          setState(() => _hasFocus = focused);
        }
      },
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            classifyTvRemoteKey(event.logicalKey) == TvRemoteButton.right) {
          widget.onMoveRight();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: AnimatedContainer(
          key: const Key('tv_navigation_rail'),
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          width: _hasFocus ? 220 : 76,
          color: colorScheme.surface,
          padding: EdgeInsets.symmetric(
            vertical: dims.spacingSmall,
            horizontal: dims.spacingSmall,
          ),
          child: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  itemCount: widget.visibleTabs.length,
                  separatorBuilder: (_, _) =>
                      SizedBox(height: dims.spacingSmall / 2),
                  itemBuilder: (context, index) {
                    final tab = widget.visibleTabs[index];
                    final isSelected = index == widget.selectedIndex;
                    return FocusTraversalOrder(
                      order: NumericFocusOrder(index.toDouble()),
                      child: _TvRailItem(
                        key: Key('tv_rail_tab_${tab.type.name}'),
                        focusNode: _nodeFor(tab.type),
                        icon: tab.type.icon,
                        label: tab.type.localizedLabel(context),
                        expanded: _hasFocus,
                        selected: isSelected,
                        onShortConfirm: () =>
                            widget.onDestinationSelected(index),
                        onLongConfirm: isSelected
                            ? widget.onLongConfirmSelected
                            : () => widget.onDestinationSelected(index),
                      ),
                    );
                  },
                ),
              ),
              if (widget.activeSceneId != null &&
                  widget.onOpenNowPlaying != null) ...[
                const Divider(height: 1),
                SizedBox(height: dims.spacingSmall),
                FocusTraversalOrder(
                  order: NumericFocusOrder(
                    widget.visibleTabs.length.toDouble(),
                  ),
                  child: _TvRailItem(
                    key: const Key('tv_rail_now_playing'),
                    focusNode: _nowPlayingNode,
                    icon: widget.isPlaying
                        ? Icons.equalizer_rounded
                        : Icons.play_circle_outline_rounded,
                    label: context.l10n.tv_now_playing,
                    expanded: _hasFocus,
                    selected: false,
                    accent: true,
                    onShortConfirm: widget.onOpenNowPlaying!,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TvRailItem extends StatefulWidget {
  const _TvRailItem({
    required this.focusNode,
    required this.icon,
    required this.label,
    required this.expanded,
    required this.selected,
    required this.onShortConfirm,
    this.onLongConfirm,
    this.accent = false,
    super.key,
  });

  final FocusNode focusNode;
  final IconData icon;
  final String label;
  final bool expanded;
  final bool selected;
  final VoidCallback onShortConfirm;
  final VoidCallback? onLongConfirm;
  final bool accent;

  @override
  State<_TvRailItem> createState() => _TvRailItemState();
}

class _TvRailItemState extends State<_TvRailItem> {
  final TvKeyPressTracker _tracker = TvKeyPressTracker();
  bool _focused = false;

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dims = context.dimensions;

    final backgroundColor = widget.selected
        ? colorScheme.secondaryContainer
        : _focused
        ? colorScheme.primaryContainer.withValues(alpha: 0.45)
        : widget.accent
        ? colorScheme.primaryContainer.withValues(alpha: 0.22)
        : Colors.transparent;

    final foregroundColor = widget.selected
        ? colorScheme.onSecondaryContainer
        : _focused || widget.accent
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;

    return Focus(
      focusNode: widget.focusNode,
      onFocusChange: (focused) {
        if (_focused != focused) setState(() => _focused = focused);
        if (!focused) _tracker.cancelAll();
      },
      onKeyEvent: (node, event) {
        return _tracker.handleKeyEvent(event, {
          TvRemoteButton.confirm: TvButtonBinding(
            onShortPress: widget.onShortConfirm,
            onLongPress: widget.onLongConfirm,
          ),
        });
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          canRequestFocus: false,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          onTap: widget.onShortConfirm,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: dims.buttonHeight,
            padding: EdgeInsets.symmetric(horizontal: dims.spacingSmall + 4),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              border: _focused
                  ? Border.all(color: colorScheme.primary, width: 2.5)
                  : null,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final iconSize = 24 * dims.fontSizeFactor;
                final showLabel =
                    widget.expanded &&
                    constraints.maxWidth >= iconSize + dims.spacingMedium + 24;
                return Row(
                  mainAxisAlignment: showLabel
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: [
                    Icon(widget.icon, color: foregroundColor, size: iconSize),
                    if (showLabel) ...[
                      SizedBox(width: dims.spacingMedium),
                      Expanded(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.labelLarge?.copyWith(
                            color: foregroundColor,
                            fontWeight: widget.selected || _focused
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
