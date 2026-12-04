import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../presentation/theme/app_theme.dart';
import 'android_tv_provider.dart';
import 'tv_key_handler.dart';

/// A TV traversal scope that skips controls mounted before their layout.
///
/// Directional traversal reads focus bounds even for lazy, retained sections
/// outside the viewport. An unlaid child must not block the visible controls.
class TvFocusScopeNode extends FocusScopeNode {
  TvFocusScopeNode({super.debugLabel});

  @override
  Iterable<FocusNode> get traversalDescendants =>
      super.traversalDescendants.where((node) {
        final renderObject = node.context?.findRenderObject();
        return renderObject is RenderBox && renderObject.hasSize;
      });
}

void _ensureTvWidgetVisible(BuildContext context) {
  final renderObject = context.findRenderObject();
  final scrollable = Scrollable.maybeOf(context);
  if (renderObject is! RenderBox ||
      !renderObject.hasSize ||
      scrollable == null) {
    return;
  }
  final viewportBox = scrollable.context.findRenderObject();
  if (viewportBox is! RenderBox || !viewportBox.hasSize) return;

  final topLeft = renderObject.localToGlobal(
    Offset.zero,
    ancestor: viewportBox,
  );
  final itemTop = topLeft.dy;
  final itemBottom = itemTop + renderObject.size.height;
  final viewportHeight = viewportBox.size.height;

  // Prefer keeping the top of the item visible if it is clipped above the
  // viewport or taller than the entire viewport (e.g. tall portrait masonry
  // cards), otherwise only scroll when the bottom extends past the viewport.
  final ScrollPositionAlignmentPolicy policy;
  if (itemTop < 0 || renderObject.size.height >= viewportHeight) {
    policy = ScrollPositionAlignmentPolicy.keepVisibleAtStart;
  } else if (itemBottom > viewportHeight) {
    policy = ScrollPositionAlignmentPolicy.keepVisibleAtEnd;
  } else {
    return;
  }

  unawaited(
    Scrollable.ensureVisible(
      context,
      alignmentPolicy: policy,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
    ),
  );
}

/// High-visibility focus wrapper for media cards and interactive surfaces on
/// Android TV.
///
/// Outside Android TV (`AndroidTvScope.of(context) == false`), this widget is a
/// zero-overhead pass-through that returns [child] directly without changing
/// layout, focus traversal, or input handling on mobile, tablet, desktop, or
/// web.
class TvFocusHighlight extends StatefulWidget {
  const TvFocusHighlight({
    required this.child,
    this.focusNode,
    this.borderRadius,
    this.scaleOnFocus = 1.03,
    this.onTap,
    this.onLongPress,
    this.onFocused,
    this.ensureVisible = true,
    this.autofocus = false,
    super.key,
  });

  final Widget child;
  final FocusNode? focusNode;
  final BorderRadius? borderRadius;
  final double scaleOnFocus;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onFocused;
  final bool ensureVisible;
  final bool autofocus;

  @override
  State<TvFocusHighlight> createState() => _TvFocusHighlightState();
}

class _TvFocusHighlightState extends State<TvFocusHighlight> {
  final TvKeyPressTracker _tracker = TvKeyPressTracker();
  FocusNode? _internalNode;
  bool _focused = false;

  FocusNode get _effectiveNode =>
      widget.focusNode ?? (_internalNode ??= FocusNode());

  @override
  void dispose() {
    _tracker.dispose();
    _internalNode?.dispose();
    super.dispose();
  }

  void _handleFocusChange(bool focused) {
    if (_focused == focused) return;
    setState(() => _focused = focused);
    if (focused) {
      widget.onFocused?.call();
      if (widget.ensureVisible) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_focused) return;
          _ensureTvWidgetVisible(context);
        });
      }
    } else {
      _tracker.cancelAll();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (widget.onTap == null && widget.onLongPress == null) {
      return KeyEventResult.ignored;
    }
    return _tracker.handleKeyEvent(event, {
      TvRemoteButton.confirm: TvButtonBinding(
        onShortPress: widget.onTap,
        onLongPress: widget.onLongPress,
      ),
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!AndroidTvScope.of(context)) {
      return widget.child;
    }

    final colorScheme = Theme.of(context).colorScheme;
    final radius =
        widget.borderRadius ?? BorderRadius.circular(AppTheme.radiusMedium);

    return Focus(
      focusNode: _effectiveNode,
      autofocus: widget.autofocus,
      onFocusChange: _handleFocusChange,
      onKeyEvent: _handleKeyEvent,
      child: AnimatedScale(
        scale: _focused ? widget.scaleOnFocus : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: _focused
                ? [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.45),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: _focused
                ? Border.all(color: colorScheme.primary, width: 3)
                : null,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Makes non-interactive content (such as long details text) reachable and
/// readable with the D-pad on Android TV.
///
/// The block takes focus like a card; Confirm calls [onTap]. While the block is
/// clipped by its enclosing scroll view, Up/Down scroll through it before focus
/// moves on, so text taller than the viewport can be read to the end.
///
/// Outside Android TV, returns [child] directly.
class TvReadableBlock extends StatelessWidget {
  const TvReadableBlock({required this.child, this.onTap, super.key});

  final Widget child;
  final VoidCallback? onTap;

  KeyEventResult _scrollWithin(BuildContext context, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final button = classifyTvRemoteKey(event.logicalKey);
    if (button != TvRemoteButton.up && button != TvRemoteButton.down) {
      return KeyEventResult.ignored;
    }
    final box = context.findRenderObject();
    final scrollable = Scrollable.maybeOf(context);
    final viewport = scrollable?.context.findRenderObject();
    if (box is! RenderBox || viewport is! RenderBox || scrollable == null) {
      return KeyEventResult.ignored;
    }
    final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final viewportHeight = viewport.size.height;
    final hidden = button == TvRemoteButton.down
        ? top + box.size.height - viewportHeight
        : -top;
    if (hidden <= 1) return KeyEventResult.ignored;

    final position = scrollable.position;
    final step = math.min(hidden, viewportHeight * 0.6);
    final target =
        (position.pixels + (button == TvRemoteButton.down ? step : -step))
            .clamp(position.minScrollExtent, position.maxScrollExtent);
    unawaited(
      position.animateTo(
        target,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
      ),
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    if (!AndroidTvScope.of(context)) return child;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) => _scrollWithin(node.context!, event),
      child: TvFocusHighlight(
        scaleOnFocus: 1.0,
        onTap: onTap,
        // Keeps the focus border off the text.
        child: Padding(
          padding: EdgeInsets.all(context.dimensions.spacingSmall),
          child: child,
        ),
      ),
    );
  }
}

/// Keeps D-pad focus inside an Android TV modal. If [onQuickApply] is set,
/// short Confirm activates the focused control and holding Confirm applies.
///
/// Outside Android TV, returns [child] directly.
class TvModalFocusTrap extends StatefulWidget {
  const TvModalFocusTrap({required this.child, this.onQuickApply, super.key});

  final Widget child;
  final VoidCallback? onQuickApply;

  @override
  State<TvModalFocusTrap> createState() => _TvModalFocusTrapState();
}

class _TvModalFocusTrapState extends State<TvModalFocusTrap> {
  final TvKeyPressTracker _tracker = TvKeyPressTracker();
  FocusNode? _confirmTarget;
  late final _confirmBindings = {
    TvRemoteButton.confirm: TvButtonBinding(
      onShortPress: () {
        final target = _confirmTarget;
        final targetContext = target?.context;
        if (target?.hasPrimaryFocus == true && targetContext != null) {
          Actions.maybeInvoke(targetContext, const ActivateIntent());
        }
      },
      // Apply on release so key repeats cannot reach the uncovered route.
      onLongPressEnd: () {
        if (_confirmTarget?.hasPrimaryFocus == true) {
          widget.onQuickApply?.call();
        }
      },
    ),
  };

  void _cancelConfirm() {
    _tracker.cancelAll();
    _confirmTarget = null;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (widget.onQuickApply == null ||
        classifyTvRemoteKey(event.logicalKey) != TvRemoteButton.confirm) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _cancelConfirm();
      if (isTvEditingText()) return KeyEventResult.ignored;
      _confirmTarget = FocusManager.instance.primaryFocus;
    }
    if (_confirmTarget == null) return KeyEventResult.ignored;
    // The scope sees Confirm before the app's ActivateIntent shortcut. Replay
    // that action on release only if the original control still holds focus.
    final result = _tracker.handleKeyEvent(
      event,
      _confirmBindings,
      ignoreWhileEditingText: false,
    );
    if (event is KeyUpEvent) _confirmTarget = null;
    return result;
  }

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AndroidTvScope.of(context)) {
      return widget.child;
    }

    return FocusScope(
      autofocus: true,
      onFocusChange: (hasFocus) {
        if (!hasFocus) _cancelConfirm();
      },
      onKeyEvent: _handleKeyEvent,
      child: widget.child,
    );
  }
}

/// Wraps a [Slider] on Android TV so D-pad Left/Right adjusts the value by
/// [step] and D-pad Up/Down moves focus cleanly to neighboring controls.
///
/// Outside Android TV, returns [child] directly.
class TvSliderWrapper extends StatefulWidget {
  const TvSliderWrapper({
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
    this.onChangeEnd,
    this.focusNode,
    required this.child,
    super.key,
  });

  final double value;
  final double min;
  final double max;
  final double step;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;
  final FocusNode? focusNode;
  final Widget child;

  @override
  State<TvSliderWrapper> createState() => _TvSliderWrapperState();
}

class _TvSliderWrapperState extends State<TvSliderWrapper> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    if (!AndroidTvScope.of(context)) {
      return widget.child;
    }

    final colorScheme = Theme.of(context).colorScheme;
    return Focus(
      focusNode: widget.focusNode,
      onFocusChange: (focused) {
        if (_focused != focused) setState(() => _focused = focused);
      },
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
          return KeyEventResult.ignored;
        }
        final button = classifyTvRemoteKey(event.logicalKey);
        if (button == TvRemoteButton.left) {
          final next = (widget.value - widget.step).clamp(
            widget.min,
            widget.max,
          );
          widget.onChanged(next);
          widget.onChangeEnd?.call(next);
          return KeyEventResult.handled;
        }
        if (button == TvRemoteButton.right) {
          final next = (widget.value + widget.step).clamp(
            widget.min,
            widget.max,
          );
          widget.onChanged(next);
          widget.onChangeEnd?.call(next);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          border: _focused
              ? Border.all(color: colorScheme.primary, width: 2)
              : null,
        ),
        child: ExcludeFocus(child: widget.child),
      ),
    );
  }
}

/// Simple focus-memory registry keyed by string scope IDs (e.g. tab branch or
/// route) so returning from details or moving Right from the NavigationRail
/// restores focus to the last focused item.
class TvFocusMemory {
  final Map<String, FocusNode> _nodes = {};

  void remember(String scope, FocusNode node) {
    _nodes[scope] = node;
  }

  bool restore(String scope) {
    final node = _nodes[scope];
    if (node == null || !node.canRequestFocus || node.context == null) {
      return false;
    }
    node.requestFocus();
    return true;
  }

  void clear(String scope) => _nodes.remove(scope);
}

/// Non-focusable visual focus observer for Android TV controls that already
/// own an internal focus node (such as [ListTile], [CheckboxListTile],
/// [FloatingActionButton], or tappable panels).
///
/// Does not add an extra focus stop (`canRequestFocus: false`,
/// `skipTraversal: true`). Outside Android TV, returns [child] directly.
class TvFocusOutline extends StatefulWidget {
  const TvFocusOutline({
    required this.child,
    this.borderRadius,
    this.borderWidth = 2.5,
    this.ensureVisible = true,
    super.key,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final double borderWidth;
  final bool ensureVisible;

  @override
  State<TvFocusOutline> createState() => _TvFocusOutlineState();
}

class _TvFocusOutlineState extends State<TvFocusOutline> {
  bool _hasFocus = false;

  void _handleFocusChange(bool hasFocus) {
    if (_hasFocus == hasFocus) return;
    setState(() => _hasFocus = hasFocus);
    if (hasFocus && widget.ensureVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_hasFocus) return;
        _ensureTvWidgetVisible(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AndroidTvScope.of(context)) {
      return widget.child;
    }

    final colorScheme = Theme.of(context).colorScheme;
    final radius =
        widget.borderRadius ?? BorderRadius.circular(AppTheme.radiusMedium);

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: _handleFocusChange,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: _hasFocus
              ? Border.all(
                  color: colorScheme.primary,
                  width: widget.borderWidth,
                )
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Builder for the text field managed by [TvTextFieldGate].
///
/// Outside Android TV, [focusNode] is forwarded unchanged (typically `null`)
/// and [onEditingComplete] is `null`, preserving exact non-TV behavior.
typedef TvTextFieldBuilder = Widget Function(
  BuildContext context,
  FocusNode? focusNode,
  VoidCallback? onEditingComplete,
);

/// Android TV activation gate for text inputs so D-pad traversal does not
/// automatically open the on-screen keyboard (Gboard) and trap navigation.
///
/// - **Browse mode** (default when focused via D-pad): the outer gate node
///   holds focus with a high-contrast primary border while the inner text field
///   is excluded from focus, so D-pad Up/Down/Left/Right traverse freely.
/// - **Edit mode** (entered by pressing Confirm / Select / Enter or tapping):
///   enables and focuses the inner text field so the on-screen keyboard opens.
/// - **Exiting edit mode**: pressing Back (including dismissing the Android
///   IME), submitting via Done/Next, or moving focus away exits edit mode and
///   returns focus to the browse gate without dismissing enclosing modals.
///
/// Outside Android TV (`AndroidTvScope.of(context) == false`), calls [builder]
/// directly with zero wrapper overhead.
class TvTextFieldGate extends StatefulWidget {
  const TvTextFieldGate({
    required this.builder,
    this.gateFocusNode,
    this.fieldFocusNode,
    this.autofocus = false,
    this.moveFocusNextOnSubmit = false,
    this.borderRadius,
    super.key,
  });

  final TvTextFieldBuilder builder;
  final FocusNode? gateFocusNode;
  final FocusNode? fieldFocusNode;
  final bool autofocus;
  final bool moveFocusNextOnSubmit;
  final BorderRadius? borderRadius;

  @override
  State<TvTextFieldGate> createState() => TvTextFieldGateState();
}

class TvTextFieldGateState extends State<TvTextFieldGate> {
  FocusNode? _internalGateNode;
  FocusNode? _internalFieldNode;
  bool _gateFocused = false;
  bool _isEditing = false;
  bool _hadImeVisible = false;
  bool _consumeNextConfirmUp = false;
  bool _isExitingToGate = false;

  FocusNode get _gateNode =>
      widget.gateFocusNode ??
      (_internalGateNode ??= FocusNode(debugLabel: 'tv_text_field_gate'));

  FocusNode get _fieldNode =>
      widget.fieldFocusNode ??
      (_internalFieldNode ??= FocusNode(debugLabel: 'tv_text_field_inner'));

  @override
  void initState() {
    super.initState();
    _fieldNode.addListener(_onFieldFocusChange);
  }

  @override
  void didUpdateWidget(covariant TvTextFieldGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fieldFocusNode != widget.fieldFocusNode) {
      (oldWidget.fieldFocusNode ?? _internalFieldNode)?.removeListener(
        _onFieldFocusChange,
      );
      _fieldNode.addListener(_onFieldFocusChange);
    }
  }

  @override
  void dispose() {
    _fieldNode.removeListener(_onFieldFocusChange);
    _internalGateNode?.dispose();
    _internalFieldNode?.dispose();
    super.dispose();
  }

  void _onFieldFocusChange() {
    if (!_fieldNode.hasFocus && _isEditing && !_isExitingToGate) {
      setState(() {
        _isEditing = false;
        _hadImeVisible = false;
      });
    }
  }

  void _enterEditMode() {
    if (_isEditing) return;
    setState(() {
      _isEditing = true;
      _hadImeVisible = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isEditing) return;
      _fieldNode.requestFocus();
    });
  }

  /// Exits edit mode, returns focus to the browse gate, and then moves focus
  /// in [direction] from the gate so Flutter's directional traversal history
  /// records the always-focusable gate node instead of the soon-to-be-excluded
  /// inner text field node.
  void exitAndMoveFocus(TraversalDirection direction) {
    if (!_isEditing) {
      _gateNode.focusInDirection(direction);
      return;
    }
    _exitEditMode(focusGate: true, moveInDirection: direction);
  }

  void _exitEditMode({
    required bool focusGate,
    TraversalDirection? moveInDirection,
  }) {
    if (!_isEditing) return;
    _isExitingToGate = focusGate;
    setState(() {
      _isEditing = false;
      _hadImeVisible = false;
    });
    unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.hide'));
    if (focusGate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _isExitingToGate = false;
        if (!mounted || _isEditing) return;
        _gateNode.requestFocus();
        if (moveInDirection != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _isEditing || !_gateNode.hasPrimaryFocus) return;
            _gateNode.focusInDirection(moveInDirection);
          });
        }
      });
    } else {
      _isExitingToGate = false;
    }
  }

  void _handleEditingComplete() {
    _exitEditMode(
      focusGate: true,
      moveInDirection: widget.moveFocusNextOnSubmit
          ? TraversalDirection.down
          : null,
    );
  }

  void _handleGateFocusChange(bool focused) {
    final primary = _gateNode.hasPrimaryFocus;
    if (_gateFocused != primary) {
      setState(() => _gateFocused = primary);
    }
    if (primary) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_gateFocused) return;
        _ensureTvWidgetVisible(context);
      });
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final button = classifyTvRemoteKey(event.logicalKey);
    if (_consumeNextConfirmUp &&
        event is KeyUpEvent &&
        button == TvRemoteButton.confirm) {
      _consumeNextConfirmUp = false;
      return KeyEventResult.handled;
    }

    if (_isEditing) {
      if (event is KeyDownEvent && button == TvRemoteButton.back) {
        _exitEditMode(focusGate: true);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if (event is KeyDownEvent && button == TvRemoteButton.confirm) {
      _consumeNextConfirmUp = true;
      _enterEditMode();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    if (!AndroidTvScope.of(context)) {
      return widget.builder(context, widget.fieldFocusNode, null);
    }

    // When Android's on-screen keyboard (Gboard) is dismissed via the TV Back
    // button, Android consumes KEYCODE_BACK in the IME window and shrinks
    // viewInsets.bottom to 0 without unfocusing EditableText. Exit edit mode
    // automatically so D-pad traversal resumes immediately on the browse gate.
    final imeVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (_isEditing) {
      if (imeVisible) {
        _hadImeVisible = true;
      } else if (_hadImeVisible) {
        _hadImeVisible = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _isEditing) {
            _exitEditMode(focusGate: true);
          }
        });
      }
    }

    final colorScheme = Theme.of(context).colorScheme;
    final radius =
        widget.borderRadius ?? BorderRadius.circular(AppTheme.radiusMedium);
    final showBrowseBorder = _gateFocused && !_isEditing;

    return PopScope(
      canPop: !_isEditing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isEditing) {
          _exitEditMode(focusGate: true);
        }
      },
      child: Focus(
        focusNode: _gateNode,
        autofocus: widget.autofocus,
        canRequestFocus: !_isEditing,
        descendantsAreFocusable: _isEditing,
        descendantsAreTraversable: _isEditing,
        onFocusChange: _handleGateFocusChange,
        onKeyEvent: _handleKeyEvent,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _isEditing ? null : _enterEditMode,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: showBrowseBorder
                  ? [
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.35),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: radius,
              border: showBrowseBorder
                  ? Border.all(color: colorScheme.primary, width: 3)
                  : null,
            ),
            child: IgnorePointer(
              ignoring: !_isEditing,
              child: widget.builder(
                context,
                _fieldNode,
                _handleEditingComplete,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
