import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/presentation/theme/app_theme.dart';

/// Uses a single local tap target for the inset Android tagger player.
Widget taggerVideoControls(VideoState state) => Builder(
  builder: (context) =>
      Theme.of(context).platform == TargetPlatform.android &&
          !isFullscreen(context)
      ? const _CompactPreviewControls()
      : AdaptiveVideoControls(state),
);

class _CompactPreviewControls extends StatefulWidget {
  const _CompactPreviewControls();

  @override
  State<_CompactPreviewControls> createState() =>
      _CompactPreviewControlsState();
}

class _CompactPreviewControlsState extends State<_CompactPreviewControls> {
  Timer? _hideTimer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _scheduleHide();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gap = context.dimensions.spacingSmall;
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            _hideTimer?.cancel();
            setState(() => _visible = !_visible);
            if (_visible) _scheduleHide();
          },
          child: ColoredBox(
            color: _visible ? Colors.black54 : Colors.transparent,
          ),
        ),
        if (_visible)
          Listener(
            onPointerDown: (_) => _hideTimer?.cancel(),
            onPointerUp: (_) => _scheduleHide(),
            onPointerCancel: (_) => _scheduleHide(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: gap),
                    child: const Row(
                      children: [
                        MaterialPlayOrPauseButton(),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: MaterialPositionIndicator(),
                          ),
                        ),
                        MaterialFullscreenButton(),
                      ],
                    ),
                  ),
                ),
                const MaterialSeekBar(),
              ],
            ),
          ),
      ],
    );
  }
}

/// Shared inset recipe for scene-info and tagger preview controls.
///
/// Only controls layout is shared; each preview retains ownership of its player.
class PreviewVideoControlsTheme extends StatelessWidget {
  const PreviewVideoControlsTheme({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dims = context.dimensions;
    final seekMargin = EdgeInsets.fromLTRB(
      dims.spacingSmall * 1.5,
      0,
      dims.spacingSmall * 1.5,
      dims.spacingSmall,
    );
    final mobileControls = MaterialVideoControlsThemeData(
      bottomButtonBarMargin: seekMargin.copyWith(right: dims.spacingSmall / 2),
      seekBarMargin: seekMargin,
    );
    final desktopControls = MaterialDesktopVideoControlsThemeData(
      bottomButtonBarMargin: seekMargin,
      seekBarMargin: seekMargin,
    );

    return MaterialVideoControlsTheme(
      normal: mobileControls,
      fullscreen: mobileControls,
      child: MaterialDesktopVideoControlsTheme(
        normal: desktopControls,
        fullscreen: desktopControls,
        child: child,
      ),
    );
  }
}
