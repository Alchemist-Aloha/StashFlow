import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/tv/android_tv_provider.dart';
import '../../../../core/tv/tv_key_handler.dart';
import '../../../../core/tv/tv_quick_menu.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../domain/entities/image.dart' as entity;
import 'image_details_bottom_sheet.dart';
import 'image_gallery_saver.dart';
import 'image_rating_dialog.dart';
import 'image_viewer_controls.dart';
import 'image_viewer_navigation.dart';

/// Routes surface taps and TV input between the pager and its overlays. The
/// media stays mounted when controls hide, move focus, or change size.
class ImageViewerGestures extends ConsumerStatefulWidget {
  const ImageViewerGestures({
    required this.image,
    required this.navigation,
    required this.totalItemCount,
    required this.incrementingOCount,
    required this.onIncrementOCount,
    required this.desktopFullscreen,
    required this.onToggleFullscreen,
    required this.mediaBuilder,
    super.key,
  });

  final entity.Image image;
  final ImageViewerNavigation navigation;
  final int totalItemCount;
  final bool incrementingOCount;
  final VoidCallback onIncrementOCount;
  final bool desktopFullscreen;
  final VoidCallback? onToggleFullscreen;
  final Widget Function(
    EdgeInsets controlsInsets,
    VoidCallback toggleOverlays,
    ValueChanged<PointerDownEvent> onControlPointerDown,
  )
  mediaBuilder;

  @override
  ConsumerState<ImageViewerGestures> createState() =>
      _ImageViewerGesturesState();
}

class _ImageViewerGesturesState extends ConsumerState<ImageViewerGestures> {
  final _keyboardFocusNode = FocusNode(debugLabel: 'image_keyboard_shortcuts');
  FocusNode? _tvHeaderFocusNode;
  FocusNode? _tvFooterFocusNode;
  bool _showOverlays = true;
  Offset? _pointerDownPosition;
  DateTime? _pointerDownTime;
  bool _ignoreNextOverlayToggle = false;
  final _headerKey = GlobalKey();
  final _footerKey = GlobalKey();
  EdgeInsets _chromeInsets = EdgeInsets.zero;
  final TvKeyPressTracker _tvKeyTracker = TvKeyPressTracker();
  VoidCallback? _unregisterTvLongBack;

  void _measureChrome() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final header = _headerKey.currentContext?.findRenderObject();
      final footer = _footerKey.currentContext?.findRenderObject();
      if (header is! RenderBox ||
          !header.hasSize ||
          footer is! RenderBox ||
          !footer.hasSize) {
        return;
      }
      final insets = EdgeInsets.only(
        top: header.size.height,
        bottom: footer.size.height,
      );
      if (insets != _chromeInsets) {
        setState(() => _chromeInsets = insets);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    if (ref.read(androidTvModeProvider)) {
      _showOverlays = false;
      _tvHeaderFocusNode = FocusNode(debugLabel: 'image_header_rating');
      _tvFooterFocusNode = FocusNode(debugLabel: 'image_slideshow');
      _unregisterTvLongBack = AndroidTvPlatform.registerLongBackHandler(
        _handleTvLongBack,
      );
    }
  }

  @override
  void dispose() {
    _unregisterTvLongBack?.call();
    _tvKeyTracker.dispose();
    _keyboardFocusNode.dispose();
    _tvHeaderFocusNode?.dispose();
    _tvFooterFocusNode?.dispose();
    super.dispose();
  }

  void _toggleSlideshow() =>
      unawaited(widget.navigation.toggleSlideshow(context));

  void _showDetails() =>
      unawaited(ImageDetailsBottomSheet.show(context, widget.image));

  bool _handleTvLongBack() {
    if (!mounted || !_keyboardFocusNode.hasFocus) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    _openTvImageQuickMenu();
    return true;
  }

  void _openTvImageQuickMenu() {
    _tvKeyTracker.cancelAll();
    final image = widget.image;
    final playing = widget.navigation.playing;
    unawaited(
      showTvQuickMenu(
        context,
        title: ImageDetailsContent.displayTitle(image),
        actions: [
          TvQuickAction(
            icon: playing ? Icons.stop_rounded : Icons.slideshow_rounded,
            label: context.l10n.tv_toggle_slideshow,
            highlighted: playing,
            onSelected: _toggleSlideshow,
          ),

          TvQuickAction(
            icon: Icons.star_rounded,
            label: context.l10n.common_rate,
            onSelected: () =>
                unawaited(showImageRatingDialog(context, ref, image)),
          ),
          TvQuickAction(
            icon: Icons.water_drop_outlined,
            label: '${context.l10n.sort_o_count} (${image.oCounter ?? 0})',
            onSelected: widget.onIncrementOCount,
          ),
          TvQuickAction(
            icon: Icons.info_outline_rounded,
            label: context.l10n.common_details,
            onSelected: () =>
                unawaited(ImageDetailsBottomSheet.show(context, image)),
          ),
          TvQuickAction(
            icon: Icons.close_rounded,
            label: context.l10n.common_close,
            onSelected: () {
              if (context.canPop()) context.pop();
            },
          ),
        ],
      ),
    );
  }

  late final _tvBindings = {
    TvRemoteButton.left: TvButtonBinding(
      onShortPress: () => widget.navigation.previous(),
      onLongPress: () => widget.navigation.moveBy(-5),
      onLongPressTick: (_) => widget.navigation.moveBy(-5),
    ),
    TvRemoteButton.right: TvButtonBinding(
      onShortPress: () => widget.navigation.next(),
      onLongPress: () => widget.navigation.moveBy(5),
      onLongPressTick: (_) => widget.navigation.moveBy(5),
    ),
    TvRemoteButton.up: TvButtonBinding(
      onShortPress: () => _setOverlaysVisible(true, focusHeader: true),
      onLongPressEnd: () {
        _tvKeyTracker.cancelAll();
        _showDetails();
      },
    ),
    TvRemoteButton.down: TvButtonBinding(
      onShortPress: () => _setOverlaysVisible(true),
      onLongPressEnd: _toggleSlideshow,
    ),
    TvRemoteButton.confirm: TvButtonBinding(
      onShortPress: () => _setOverlaysVisible(true),
      // Release before moving focus to the menu so repeats cannot select it.
      onLongPressEnd: _openTvImageQuickMenu,
    ),
  };

  KeyEventResult _handleTvKeyEvent(FocusNode node, KeyEvent event) {
    if (_showOverlays) return KeyEventResult.ignored;
    return _tvKeyTracker.handleKeyEvent(event, _tvBindings);
  }

  void _toggleOverlays() => _setOverlaysVisible(!_showOverlays);

  void _setOverlaysVisible(bool visible, {bool focusHeader = false}) {
    setState(() => _showOverlays = visible);
    if (_tvFooterFocusNode == null) return;

    _tvKeyTracker.cancelAll();
    final target = !visible
        ? _keyboardFocusNode
        : focusHeader
        ? _tvHeaderFocusNode
        : _tvFooterFocusNode;
    // FocusNode defers the request until the newly shown control is attached.
    target?.requestFocus();
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_tvFooterFocusNode == null || !_showOverlays) {
      _keyboardFocusNode.requestFocus();
    }
    _pointerDownPosition = event.position;
    _pointerDownTime = DateTime.now();
  }

  void _onPointerUp(PointerUpEvent event) {
    if (_ignoreNextOverlayToggle) {
      _ignoreNextOverlayToggle = false;
      return;
    }

    final downPos = _pointerDownPosition;
    final downTime = _pointerDownTime;
    _pointerDownPosition = null;
    _pointerDownTime = null;

    if (downPos == null || downTime == null) return;

    final movedDistance = (event.position - downPos).distance;
    final elapsed = DateTime.now().difference(downTime);

    // Use pointer events instead of a GestureDetector so swipe gestures
    // are not forced to compete with an extra tap recognizer.
    if (elapsed <= const Duration(milliseconds: 220) && movedDistance < 10) {
      _toggleOverlays();
    }
  }

  void _onOverlayPointerDown(PointerDownEvent event) {
    // Mark the next pointer-up as consumed so overlay control taps do not
    // toggle UI chrome visibility.
    _ignoreNextOverlayToggle = true;
    _pointerDownPosition = null;
    _pointerDownTime = null;
  }

  @override
  Widget build(BuildContext context) {
    final isAndroidTv = ref.watch(androidTvModeProvider);
    final image = widget.image;
    if (_showOverlays) _measureChrome();
    final surface = Focus(
      key: const Key('image_keyboard_shortcuts'),
      focusNode: _keyboardFocusNode,
      autofocus: true,
      skipTraversal: isAndroidTv,
      descendantsAreTraversable: !isAndroidTv || _showOverlays,
      onKeyEvent: isAndroidTv ? _handleTvKeyEvent : null,
      onFocusChange: isAndroidTv
          ? (hasFocus) {
              if (!hasFocus) _tvKeyTracker.cancelAll();
            }
          : null,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _onPointerDown,
        onPointerUp: _onPointerUp,
        child: NotificationListener<SizeChangedLayoutNotification>(
          onNotification: (_) {
            _measureChrome();
            return false;
          },
          child: Stack(
            children: [
              Positioned.fill(
                key: const Key('image_viewer_media'),
                child: widget.mediaBuilder(
                  _showOverlays ? _chromeInsets : EdgeInsets.zero,
                  _toggleOverlays,
                  _onOverlayPointerDown,
                ),
              ),
              if (_showOverlays) ...[
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SizeChangedLayoutNotifier(
                    key: _headerKey,
                    child: ImageViewerHeader(
                      image: image,
                      ratingFocusNode: _tvHeaderFocusNode,
                      onRate: () => showImageRatingDialog(context, ref, image),
                      onIncrementOCount: widget.incrementingOCount
                          ? null
                          : widget.onIncrementOCount,
                      onControlPointerDown: _onOverlayPointerDown,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: SizeChangedLayoutNotifier(
                    key: _footerKey,
                    child: ImageViewerFooter(
                      navigation: widget.navigation,
                      totalItemCount: widget.totalItemCount,
                      slideshowFocusNode: _tvFooterFocusNode,
                      onToggleSlideshow: _toggleSlideshow,
                      onDownload: () => saveImageToGallery(context, ref, image),
                      onDetails: _showDetails,
                      desktopFullscreen: widget.desktopFullscreen,
                      onToggleFullscreen: widget.onToggleFullscreen,
                      onControlPointerDown: _onOverlayPointerDown,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (!isAndroidTv) return surface;
    return PopScope(
      canPop: !_showOverlays,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _showOverlays) _setOverlaysVisible(false);
      },
      child: surface,
    );
  }
}
