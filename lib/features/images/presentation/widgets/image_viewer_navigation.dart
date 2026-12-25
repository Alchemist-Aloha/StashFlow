import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/providers/keybinds_provider.dart';
import '../../../../core/utils/l10n_extensions.dart';
import 'slideshow_settings_dialog.dart';

/// One viewer's page position, manual transitions and slideshow clock. All
/// input methods share the same destination while a transition is in flight.
class ImageViewerNavigation {
  ImageViewerNavigation({required this.onSlideshowChanged});

  final VoidCallback onSlideshowChanged;
  PageController? _controller;
  int _index = 0;
  int _count = 0;
  int? _manualTarget;
  int _revision = 0;
  bool _disableAnimations = false;
  Timer? _timer;
  SlideshowSettings _settings = defaultSlideshowSettings;

  bool get initialized => _controller != null;
  PageController get controller => _controller!;
  int get index => _index;
  bool get canGoPrevious => _index > 0;
  bool get canGoNext => _index < _count - 1;
  bool get playing => _timer != null;

  /// Re-anchor the pager only when the selected image moves in the list.
  /// Returns true when a new controller needs its initial selection published.
  bool sync(int selectedIndex, int count, {required bool disableAnimations}) {
    _count = count;
    _disableAnimations = disableAnimations;
    if (initialized && selectedIndex == _index) return false;
    cancelManualNavigation();
    _controller?.dispose();
    _index = selectedIndex;
    _controller = PageController(initialPage: selectedIndex);
    return true;
  }

  /// The page crossing the viewport midpoint, not necessarily the final target.
  void pageChanged(int index) => _index = index;

  /// A touch drag or jump takes precedence over any queued manual target.
  void cancelManualNavigation() {
    _manualTarget = null;
    _revision++;
  }

  void previous() => moveBy(-1);
  void next() => moveBy(1);

  /// Advance from the intended destination, including for held remote buttons.
  void moveBy(int delta) {
    if (_controller?.hasClients != true) return;
    final current = _manualTarget ?? _index;
    final target = (current + delta).clamp(0, _count - 1);
    if (current == target) return;
    if (_disableAnimations) {
      jumpTo(target);
    } else {
      unawaited(_animateTo(target));
    }
  }

  Future<void> _animateTo(int target) async {
    _manualTarget = target;
    final revision = ++_revision;
    await controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    );
    // Superseded animations complete too; don't clear a newer destination.
    if (revision == _revision) cancelManualNavigation();
  }

  /// Scrubbing beyond loaded items jumps to the last loaded page, which
  /// triggers the normal request for more images.
  void jumpTo(int index) {
    if (_controller?.hasClients != true) return;
    cancelManualNavigation();
    controller.jumpToPage(index.clamp(0, _count - 1));
  }

  Future<void> toggleSlideshow(BuildContext context) async {
    if (playing) {
      stopSlideshow();
      onSlideshowChanged();
      return;
    }
    if (_count <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.images_slideshow_need_two)),
      );
      return;
    }

    final count = _count;
    final settings = await showSlideshowSettingsDialog(context, _settings);
    if (settings == null || !context.mounted) return;
    _settings = settings;
    _timer?.cancel();
    _timer = Timer.periodic(settings.interval, (_) => _advanceSlideshow(count));
    onSlideshowChanged();
  }

  void _advanceSlideshow(int count) {
    // A manual transition always wins over a slideshow tick.
    if (!controller.hasClients || _manualTarget != null) return;
    final forward = _settings.direction == SlideshowDirection.forward;
    var target = _index + (forward ? 1 : -1);
    if (target < 0 || target >= count) {
      if (!_settings.loop) {
        stopSlideshow();
        onSlideshowChanged();
        return;
      }
      target = forward ? 0 : count - 1;
    }
    unawaited(
      controller.animateToPage(
        target,
        duration: _settings.transition,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  /// Stop without scheduling a rebuild when leaving the viewer or showing an error.
  void stopSlideshow() {
    _timer?.cancel();
    _timer = null;
  }

  /// Resolve the current keymap against the same commands as touch and TV.
  Map<ShortcutActivator, VoidCallback> shortcuts(
    Keybinds keybinds, {
    required VoidCallback close,
    required VoidCallback? toggleFullscreen,
  }) {
    final bindings = <ShortcutActivator, VoidCallback>{};
    for (final entry in keybinds.binds.entries) {
      final VoidCallback? callback = switch (entry.key) {
        KeybindAction.previousImage => previous,
        KeybindAction.nextImage => next,
        KeybindAction.firstImage => () => jumpTo(0),
        KeybindAction.lastImage => () => jumpTo(_count - 1),
        KeybindAction.closeImage => close,
        KeybindAction.toggleImageFullscreen => toggleFullscreen,
        _ => null,
      };
      if (callback != null) bindings[entry.value.toActivator()] = callback;
    }
    return bindings;
  }

  void dispose() {
    stopSlideshow();
    cancelManualNavigation();
    _controller?.dispose();
  }
}
