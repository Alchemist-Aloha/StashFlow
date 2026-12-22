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
/// calls [onVideoPullDown] on release instead.
class _ScenePanelLayout extends StatefulWidget {
  const _ScenePanelLayout({
    required this.video,
    required this.panel,
    required this.onVideoPullDown,
  });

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
  double _videoPull = 0;

  @override
  void dispose() {
    _fling.dispose();
    _size.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    _videoPull = 0;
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
    final pulledDown = _videoPull >= _pullThreshold;
    _onPointerCancel(null);
    if (pulledDown) {
      widget.onVideoPullDown();
      return;
    }
    if (!_movedByPointer || velocity.abs() < _minFlingVelocity) return;
    final target = velocity < 0 ? _maxPanelFraction : _minSize;
    if (MediaQuery.disableAnimationsOf(context)) {
      _size.value = target;
      return;
    }
    final from = _currentSize;
    _fling
      ..value = from
      ..animateWith(
        SpringSimulation(_spring, from, target, -velocity / _height),
      );
  }

  void _onPointerCancel(PointerCancelEvent? event) {
    if (event != null && event.pointer != _pointer) return;
    _pointer = null;
    _tracker = null;
    _videoPull = 0;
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

  void _dragVideo(double dy) {
    final pull = _videoPull + dy;
    // A drag that lowered the panel ends there; pulling needs a new one.
    if (!_movedByPointer && _currentSize <= _minSize && pull >= 0) {
      _videoPull = pull;
      return;
    }
    _videoPull = 0;
    _dragPanel(pull);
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
        // Tall videos shrink to leave a handle strip below them.
        final peek = min(
          context.dimensions.buttonHeight * 1.5 / _height,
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
                    child: KeyedSubtree(
                      key: _videoKey,
                      child: widget.video(_dragVideo, _height * (1 - peek)),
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
                      child: _PanelDragHandle(onDrag: _dragPanel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PanelDragHandle extends StatelessWidget {
  const _PanelDragHandle({required this.onDrag});

  final ValueChanged<double> onDrag;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeUpDown,
      child: GestureDetector(
        key: const Key('scene_panel_handle'),
        behavior: HitTestBehavior.opaque,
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
