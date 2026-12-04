import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tv_focus_widgets.dart';

/// The 6 physical buttons guaranteed on every Android TV remote control.
enum TvRemoteButton { up, down, left, right, confirm, back }

/// Classifies a [LogicalKeyboardKey] into one of the 6 TV remote buttons, or
/// returns `null` if it is not one of the 6 core remote keys.
TvRemoteButton? classifyTvRemoteKey(LogicalKeyboardKey key) {
  if (key == LogicalKeyboardKey.arrowUp) return TvRemoteButton.up;
  if (key == LogicalKeyboardKey.arrowDown) return TvRemoteButton.down;
  if (key == LogicalKeyboardKey.arrowLeft) return TvRemoteButton.left;
  if (key == LogicalKeyboardKey.arrowRight) return TvRemoteButton.right;
  if (key == LogicalKeyboardKey.select ||
      key == LogicalKeyboardKey.enter ||
      key == LogicalKeyboardKey.numpadEnter ||
      key == LogicalKeyboardKey.gameButtonA) {
    return TvRemoteButton.confirm;
  }
  if (key == LogicalKeyboardKey.goBack ||
      key == LogicalKeyboardKey.escape ||
      key == LogicalKeyboardKey.browserBack) {
    return TvRemoteButton.back;
  }
  return null;
}

/// Returns true when the currently focused widget is an [EditableText], so TV
/// navigation shortcuts do not interfere with on-screen keyboard text input.
bool isTvEditingText() {
  final focusContext = FocusManager.instance.primaryFocus?.context;
  return focusContext?.widget is EditableText ||
      focusContext?.findAncestorWidgetOfExactType<EditableText>() != null;
}

/// Allows D-pad Up and Down to exit single-line [EditableText] fields on
/// Android TV instead of being consumed for intra-field caret movement.
KeyEventResult handleTvSingleLineTextFieldArrows(KeyEvent event) {
  if (event is! KeyDownEvent) return KeyEventResult.ignored;
  final button = classifyTvRemoteKey(event.logicalKey);
  if (button != TvRemoteButton.up && button != TvRemoteButton.down) {
    return KeyEventResult.ignored;
  }
  final primary = FocusManager.instance.primaryFocus;
  final focusContext = primary?.context;
  if (primary == null || focusContext == null) return KeyEventResult.ignored;

  final editable = focusContext.widget is EditableText
      ? focusContext.widget as EditableText
      : focusContext.findAncestorWidgetOfExactType<EditableText>();
  if (editable == null || editable.maxLines != 1) {
    return KeyEventResult.ignored;
  }

  final direction = button == TvRemoteButton.up
      ? TraversalDirection.up
      : TraversalDirection.down;
  final gateState = focusContext
      .findAncestorStateOfType<TvTextFieldGateState>();
  if (gateState != null) {
    gateState.exitAndMoveFocus(direction);
    return KeyEventResult.handled;
  }
  return primary.focusInDirection(direction)
      ? KeyEventResult.handled
      : KeyEventResult.ignored;
}

/// Callbacks for a single [TvRemoteButton] handled by [TvKeyPressTracker].
class TvButtonBinding {
  const TvButtonBinding({
    this.onShortPress,
    this.onLongPress,
    this.onLongPressTick,
    this.onLongPressEnd,
    this.repeatInterval = const Duration(milliseconds: 160),
  });

  /// Fired on release when the button was released before the long-press delay.
  final VoidCallback? onShortPress;

  /// Fired once when the button is held past the long-press delay.
  final VoidCallback? onLongPress;

  /// Optional callback fired repeatedly while the button stays held after
  /// [onLongPress], receiving the 1-based tick count (e.g. for accelerating
  /// video timeline scrubbing).
  final void Function(int tickCount)? onLongPressTick;

  /// Fired on key release after [onLongPress] was triggered.
  final VoidCallback? onLongPressEnd;

  /// Interval between [onLongPressTick] invocations while held.
  final Duration repeatInterval;
}

class _ActiveKeyPress {
  _ActiveKeyPress({required this.binding});

  final TvButtonBinding binding;
  Timer? longPressTimer;
  Timer? repeatTimer;
  bool longPressTriggered = false;
  int repeatCount = 0;

  void cancelTimers() {
    longPressTimer?.cancel();
    longPressTimer = null;
    repeatTimer?.cancel();
    repeatTimer = null;
  }
}

/// Tracks short-press vs. long-press state for the 6 Android TV remote buttons.
///
/// Only buttons present in [bindings] are intercepted; all other keys return
/// [KeyEventResult.ignored] so standard Flutter focus traversal continues
/// unaffected.
class TvKeyPressTracker {
  TvKeyPressTracker({
    this.longPressDuration = const Duration(milliseconds: 450),
  });

  final Duration longPressDuration;
  final Map<TvRemoteButton, _ActiveKeyPress> _active = {};

  /// Whether [button] is currently held in an active long-press state.
  bool isLongPressing(TvRemoteButton button) =>
      _active[button]?.longPressTriggered ?? false;

  /// Processes a Flutter [KeyEvent] against [bindings].
  ///
  /// When [allowUnboundShortPassThrough] is `false` (default), a button that
  /// only defines [TvButtonBinding.onLongPress] still consumes `KeyDownEvent`
  /// while timing the hold and can execute [onUnboundShortPress] if released
  /// early.
  KeyEventResult handleKeyEvent(
    KeyEvent event,
    Map<TvRemoteButton, TvButtonBinding> bindings, {
    bool ignoreWhileEditingText = true,
  }) {
    if (ignoreWhileEditingText && isTvEditingText()) {
      return KeyEventResult.ignored;
    }

    final button = classifyTvRemoteKey(event.logicalKey);
    if (button == null) return KeyEventResult.ignored;

    final binding = bindings[button];
    if (binding == null) return KeyEventResult.ignored;

    if (event is KeyDownEvent) {
      // Ignore duplicate down events while already tracked.
      if (_active.containsKey(button)) {
        return KeyEventResult.handled;
      }

      // If no long-press handler is attached, fire short press immediately on
      // key-down for snappy response.
      if (binding.onLongPress == null &&
          binding.onLongPressTick == null &&
          binding.onLongPressEnd == null) {
        binding.onShortPress?.call();
        return KeyEventResult.handled;
      }

      final state = _ActiveKeyPress(binding: binding);
      _active[button] = state;
      state.longPressTimer = Timer(longPressDuration, () {
        if (_active[button] != state) return;
        state.longPressTriggered = true;
        binding.onLongPress?.call();
        if (binding.onLongPressTick != null) {
          state.repeatTimer = Timer.periodic(binding.repeatInterval, (_) {
            if (_active[button] != state) {
              state.cancelTimers();
              return;
            }
            state.repeatCount += 1;
            binding.onLongPressTick?.call(state.repeatCount);
          });
        }
      });
      return KeyEventResult.handled;
    }

    if (event is KeyRepeatEvent) {
      if (_active.containsKey(button)) {
        // Suppress OS key-repeat while our timer manages long-press & ticks.
        return KeyEventResult.handled;
      }
      // If we didn't capture the initial down (e.g. only short-press was bound
      // without long-press), allow repeat to invoke short press for directional
      // scrubbing if appropriate.
      if (binding.onLongPress == null && binding.onShortPress != null) {
        binding.onShortPress!.call();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if (event is KeyUpEvent) {
      final state = _active.remove(button);
      if (state == null) {
        // Key-up without a tracked down (e.g. focus moved while key was held).
        return KeyEventResult.ignored;
      }
      state.cancelTimers();
      if (state.longPressTriggered) {
        state.binding.onLongPressEnd?.call();
      } else {
        state.binding.onShortPress?.call();
      }
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  /// Cancels any active timers and resets tracked press state.
  void cancelAll() {
    for (final state in _active.values) {
      state.cancelTimers();
    }
    _active.clear();
  }

  /// Releases all timers. Must be called from `State.dispose`.
  void dispose() => cancelAll();
}
