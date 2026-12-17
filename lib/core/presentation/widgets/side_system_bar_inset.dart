import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';

/// Keeps every route clear of system UI on the screen's left and right edges.
///
/// In landscape Android moves 3-button navigation to a side, and display
/// cutouts sit on a side too. Top and bottom insets stay with each page
/// (frosted app bars, bottom navigation and scroll insets draw behind them on
/// purpose), so only the horizontal insets are consumed here. Fullscreen
/// video keeps the whole screen; it hides the system bars itself.
class SideSystemBarInset extends ConsumerWidget {
  const SideSystemBarInset({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFullScreen = ref.watch(
      playerStateProvider.select((s) => s.isFullScreen),
    );
    // Toggle the insets rather than the wrappers: changing the tree depth here
    // would remount the whole router when fullscreen starts or ends.
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        left: !isFullScreen,
        top: false,
        right: !isFullScreen,
        bottom: false,
        child: child,
      ),
    );
  }
}
