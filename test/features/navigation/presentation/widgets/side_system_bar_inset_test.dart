import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/features/navigation/presentation/widgets/side_system_bar_inset.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';

import '../../../../helpers/test_helpers.dart';

class _PlayerState extends PlayerState {
  _PlayerState({required this.isFullScreen});

  final bool isFullScreen;

  @override
  GlobalPlayerState build() => GlobalPlayerState(isFullScreen: isFullScreen);
}

void main() {
  const childKey = Key('content');

  Future<void> pumpLandscape(WidgetTester tester, {required bool fullscreen}) {
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1;
    // Landscape: cutout on the left, 3-button navigation on the right.
    tester.view.padding = const FakeViewPadding(left: 32, right: 48, top: 24);
    addTearDown(tester.view.reset);
    return pumpTestWidget(
      tester,
      overrides: [
        playerStateProvider.overrideWith(
          () => _PlayerState(isFullScreen: fullscreen),
        ),
      ],
      child: const SideSystemBarInset(child: SizedBox.expand(key: childKey)),
    ).then((_) => tester.pump());
  }

  testWidgets('keeps content clear of side system bars', (tester) async {
    await pumpLandscape(tester, fullscreen: false);

    final rect = tester.getRect(find.byKey(childKey));
    expect(rect.left, 32);
    expect(rect.right, 800 - 48);
    final padding = MediaQuery.paddingOf(tester.element(find.byKey(childKey)));
    expect(padding.left, 0);
    expect(padding.right, 0);
    // Pages still draw their own chrome behind the top and bottom bars.
    expect(padding.top, 24);
  });

  testWidgets('fullscreen video keeps the whole screen and child state', (
    tester,
  ) async {
    await pumpLandscape(tester, fullscreen: false);
    final before = tester.element(find.byKey(childKey));

    ProviderScope.containerOf(before)
        .read(playerStateProvider.notifier)
        .state = GlobalPlayerState(
      isFullScreen: true,
    );
    await tester.pump();

    expect(
      tester.getRect(find.byKey(childKey)),
      const Rect.fromLTWH(0, 0, 800, 400),
    );
    // Entering fullscreen must not remount the app below the inset.
    expect(tester.element(find.byKey(childKey)), same(before));
  });
}
