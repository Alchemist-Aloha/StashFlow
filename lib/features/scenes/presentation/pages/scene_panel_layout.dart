part of 'scene_details_page.dart';

/// Keeps the inline video fixed at the top while the scene panel rises over it.
///
/// The panel rests flush under the video, which is also its lowest position,
/// and expands to [_maxPanelFraction] of the available height. Vertical drags on
/// the video or the panel handle move the panel. Dragging the content scrolls it
/// first; only a drag that continues past either end of the content moves the
/// panel. Scroll flings that reach an end do not, but releasing a drag that
/// moved the panel faster than [_ScenePanelLayoutState._minFlingVelocity]
/// springs it to its highest or lowest position; a slower release stays put.
/// Pulling the video down while the panel is already at its lowest position
/// calls [onVideoPullDown] on release instead, after growing the video slightly
/// and naming the action. Tapping the handle raises or lowers the panel.
///
/// With [scrollMovesPanel], the wheel and trackpad treat the panel as part of
/// the page: scrolling down raises it before its content scrolls, and scrolling
/// up past the content's start lowers it.
class _ScenePanelLayout extends StatefulWidget {
  const _ScenePanelLayout({
    required this.video,
    required this.panel,
    required this.onVideoPullDown,
    this.scrollMovesPanel = false,
  });

  final bool scrollMovesPanel;
  final VoidCallback onVideoPullDown;

  /// Builds the video no taller than `maxHeight`, which keeps tall videos and
  /// their controls above the panel's lowest position.
  final Widget Function(ValueChanged<double> onVerticalDrag, double maxHeight)
  video;

  /// Builds the vertically scrollable panel content around the callback that
  /// moves the panel, for pinned headers; its top padding hosts the handle.
  final Widget Function(ValueChanged<double> onDrag) panel;

  @override
  State<_ScenePanelLayout> createState() => _ScenePanelLayoutState();
}

class _ScenePanelLayoutState extends State<_ScenePanelLayout>
    with SingleTickerProviderStateMixin {
  static const _maxPanelFraction = 0.88;

  /// Release speed in logical pixels per second, as Material bottom sheets use.
  static const _minFlingVelocity = 700.0;

  /// How far the video must be pulled down, as for a title swipe.
  static const _pullThreshold = 64.0;
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 500,
  );

  final _videoKey = GlobalKey();
  double? _videoHeight;
  double _height = 1;
  double _minSize = 0;

  /// Panel height fraction once the user moves it; null follows the video.
  ///
  /// Drags update only this notifier so the video and panel content keep their
  /// widget instances and skip rebuilding on every frame.
  final _size = ValueNotifier<double?>(null);

  double get _currentSize =>
      (_size.value ?? _minSize).clamp(_minSize, _maxPanelFraction);

  late final AnimationController _fling =
      AnimationController.unbounded(vsync: this)..addListener(
        () => _size.value = _fling.value.clamp(_minSize, _maxPanelFraction),
      );

  /// Tracks the first pointer of every gesture, whichever child handles it, so
  /// the release velocity is known for drags from the video, handle, headers,
  /// and content overscroll alike.
  int? _pointer;
  VelocityTracker? _tracker;
  bool _movedByPointer = false;

  /// Downward distance this gesture pulled the video without moving the panel.
  final _pull = ValueNotifier<double>(0);

  @override
  void dispose() {
    _fling.dispose();
    _size.dispose();
    _pull.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    _pull.value = 0;
    if (_pointer != null) return;
    _fling.stop();
    _pointer = event.pointer;
    _movedByPointer = false;
    _tracker = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, event.position);
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer == _pointer) {
      _tracker?.addPosition(event.timeStamp, event.position);
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    if (event.pointer != _pointer) return;
    final velocity = _tracker!.getVelocity().pixelsPerSecond.dy;
    final pulledDown =
        _pull.value >= _pullThreshold ||
        (_pull.value > 0 && velocity >= _minFlingVelocity);
    _onPointerCancel(null);
    if (pulledDown) {
      widget.onVideoPullDown();
      return;
    }
    if (_movedByPointer) _release(velocity);
  }

  /// Springs the panel to an end when released fast enough.
  void _release(double velocity) {
    if (velocity.abs() < _minFlingVelocity) return;
    _springTo(velocity < 0 ? _maxPanelFraction : _minSize, velocity);
  }

  void _springTo(double target, double velocity) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _size.value = target;
      return;
    }
    final from = _currentSize;
    _fling
      ..value = from
      ..animateWith(
        SpringSimulation(
          _spring,
          from,
          target,
          -velocity / _height,
          snapToEnd: true,
        ),
      );
  }

  void _onPointerCancel(PointerCancelEvent? event) {
    if (event != null && event.pointer != _pointer) return;
    _pointer = null;
    _tracker = null;
    _pull.value = 0;
  }

  void _measureVideo() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = _videoKey.currentContext?.findRenderObject() as RenderBox?;
      final height = box != null && box.hasSize ? box.size.height : null;
      if (height != null && height != _videoHeight) {
        setState(() => _videoHeight = height);
      }
    });
  }

  /// Moves the panel by a downward pixel [dy]; returns whether it moved.
  bool _dragPanel(double dy) {
    final current = _currentSize;
    final next = (current - dy / _height).clamp(_minSize, _maxPanelFraction);
    if (next == current) return false;
    _movedByPointer = true;
    _size.value = next;
    return true;
  }

  bool get _raised => _currentSize >= _maxPanelFraction;

  /// Moves the panel for a plain wheel event scrolling in direction [sign].
  void _onWheel(PointerSignalEvent event, int sign) {
    if (!widget.scrollMovesPanel ||
        event is! PointerScrollEvent ||
        event.scrollDelta.dy.sign != sign ||
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isAltPressed ||
        (sign > 0 ? _raised : _currentSize <= _minSize)) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      _fling.stop();
      _dragPanel(-event.scrollDelta.dy);
    });
  }

  /// Once the panel is raised, trackpad swipes over it scroll its content.
  bool _trackpadMovesPanel(PointerPanZoomStartEvent event) =>
      !_raised || event.localPosition.dy < _height * (1 - _currentSize);

  void _dragVideo(double dy) {
    final pull = _pull.value + dy;
    // A drag that lowered the panel ends there; pulling needs a new one.
    if (!_movedByPointer && _currentSize <= _minSize && pull >= 0) {
      if (_pull.value < _pullThreshold && pull >= _pullThreshold) {
        unawaited(HapticFeedback.lightImpact());
      }
      _pull.value = pull;
      return;
    }
    _pull.value = 0;
    _dragPanel(pull);
  }

  /// Shows that pulling [video] down leads to fullscreen.
  Widget _buildPullFeedback(BuildContext context, double pull, Widget? video) {
    final armed = pull >= _pullThreshold;
    return Stack(
      children: [
        AnimatedScale(
          scale: 1 + 0.06 * min(pull / _pullThreshold, 1),
          alignment: Alignment.topCenter,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 120),
          child: video,
        ),
        Positioned.fill(
          child: PlayerGestureFeedback(
            key: const Key('scene_pull_hint'),
            icon: armed
                ? Icons.fullscreen_rounded
                : Icons.keyboard_arrow_down_rounded,
            label: armed
                ? context.l10n.scene_details_release_fullscreen
                : context.l10n.scene_details_pull_fullscreen,
            visible: pull >= _pullThreshold / 4,
          ),
        ),
      ],
    );
  }

  bool _onOverscroll(OverscrollNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical ||
        notification.dragDetails == null) {
      return false;
    }
    // Past the end raises the panel; past the start lowers it. Unhandled
    // overscroll at the lowest position still reaches pull-to-refresh.
    return _dragPanel(-notification.overscroll);
  }

  @override
  Widget build(BuildContext context) {
    _measureVideo();
    return LayoutBuilder(
      builder: (context, constraints) {
        _height = max(constraints.maxHeight, 1);
        // Before the first measurement, assume the 16:9 inline container.
        final videoHeight = _videoHeight ?? constraints.maxWidth * 9 / 16;
        // Tall videos shrink to leave the handle, title, and byline below them.
        final peek = min(
          context.dimensions.buttonHeight * 2 / _height,
          _maxPanelFraction,
        );
        _minSize = (1 - videoHeight / _height).clamp(peek, _maxPanelFraction);
        // Clamping physics reports edge drags as overscroll on every platform;
        // always-scrollable lets short content reach its ends too.
        final scrollBehavior = ScrollConfiguration.of(context).copyWith(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          overscroll: false,
        );
        return Listener(
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerCancel,
          // Content that can still scroll up claims the event first.
          onPointerSignal: (event) => _onWheel(event, -1),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: NotificationListener<SizeChangedLayoutNotification>(
                  onNotification: (_) {
                    _measureVideo();
                    return true;
                  },
                  child: SizeChangedLayoutNotifier(
                    child: ValueListenableBuilder<double>(
                      valueListenable: _pull,
                      builder: _buildPullFeedback,
                      child: KeyedSubtree(
                        key: _videoKey,
                        child: widget.video(_dragVideo, _height * (1 - peek)),
                      ),
                    ),
                  ),
                ),
              ),
              ValueListenableBuilder<double?>(
                valueListenable: _size,
                builder: (context, _, panel) => Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: _currentSize * _height,
                  child: panel!,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NotificationListener<OverscrollNotification>(
                      onNotification: _onOverscroll,
                      child: ScrollConfiguration(
                        behavior: scrollBehavior,
                        child: widget.panel(_dragPanel),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: ValueListenableBuilder<double?>(
                        valueListenable: _size,
                        builder: (context, _, _) => _PanelDragHandle(
                          onDrag: _dragPanel,
                          raised: _raised,
                          onTap: () => _springTo(
                            _raised ? _minSize : _maxPanelFraction,
                            0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // In front, so it gets scrolls before the content and the video
              // do; everything else passes through.
              if (widget.scrollMovesPanel)
                Positioned.fill(
                  child: Listener(
                    behavior: HitTestBehavior.translucent,
                    onPointerSignal: (event) => _onWheel(event, 1),
                    child: RawGestureDetector(
                      behavior: HitTestBehavior.translucent,
                      excludeFromSemantics: true,
                      gestures: {
                        _PanelTrackpadRecognizer:
                            GestureRecognizerFactoryWithHandlers<
                              _PanelTrackpadRecognizer
                            >(
                              () =>
                                  _PanelTrackpadRecognizer(_trackpadMovesPanel),
                              (recognizer) => recognizer
                                ..onStart = ((_) => _fling.stop())
                                ..onUpdate = ((details) =>
                                    _dragPanel(details.delta.dy))
                                ..onEnd = ((details) =>
                                    _release(details.primaryVelocity ?? 0)),
                            ),
                      },
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Vertical trackpad swipes, accepted only where [canMove] allows them.
class _PanelTrackpadRecognizer extends VerticalDragGestureRecognizer {
  _PanelTrackpadRecognizer(this.canMove)
    : super(supportedDevices: const {PointerDeviceKind.trackpad});

  final bool Function(PointerPanZoomStartEvent event) canMove;

  @override
  bool isPointerPanZoomAllowed(PointerPanZoomStartEvent event) =>
      canMove(event) && super.isPointerPanZoomAllowed(event);
}

class _PanelDragHandle extends StatelessWidget {
  const _PanelDragHandle({
    required this.onDrag,
    required this.raised,
    required this.onTap,
  });

  final ValueChanged<double> onDrag;
  final bool raised;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final handle = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        key: const Key('scene_panel_handle'),
        behavior: HitTestBehavior.opaque,
        // Telling taps from drags must not make the panel trail the finger.
        dragStartBehavior: DragStartBehavior.down,
        onVerticalDragUpdate: (details) => onDrag(details.delta.dy),
        child: SizedBox(
          height: context.dimensions.spacingLarge,
          child: Center(
            child: Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: context.colors.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
    return Tooltip(
      message: raised
          ? context.l10n.details_show_less
          : context.l10n.details_show_more,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppTheme.radiusExtraLarge),
          ),
          child: handle,
        ),
      ),
    );
  }
}

/// Removes a collapsed tag chip from focus while it lies below the visible
/// rows: clipped chips still occupy layout over the following sections, where
/// D-pad traversal would otherwise land on them invisibly.
class _ClippedTagFocusGuard extends StatefulWidget {
  const _ClippedTagFocusGuard({required this.clipHeight, required this.child});

  /// Visible height of the enclosing clipped `Wrap`; null when expanded.
  final double? clipHeight;
  final Widget child;

  @override
  State<_ClippedTagFocusGuard> createState() => _ClippedTagFocusGuardState();
}

class _ClippedTagFocusGuardState extends State<_ClippedTagFocusGuard> {
  bool _clipped = false;

  void _measure() {
    final clipHeight = widget.clipHeight;
    final box = context.findRenderObject();
    final wrap = context.findAncestorRenderObjectOfType<RenderWrap>();
    if (!mounted || clipHeight == null || box is! RenderBox || wrap == null) {
      return;
    }
    final top = box.localToGlobal(Offset.zero, ancestor: wrap).dy;
    final clipped = top >= clipHeight;
    if (clipped != _clipped) setState(() => _clipped = clipped);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clipHeight != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    }
    return ExcludeFocus(
      excluding: widget.clipHeight != null && _clipped,
      child: widget.child,
    );
  }
}
