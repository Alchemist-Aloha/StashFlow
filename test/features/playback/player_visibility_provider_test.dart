import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_visibility_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';

class _Player extends PlayerState {
  @override
  GlobalPlayerState build() => GlobalPlayerState();

  void setPip(bool value) => state = state.copyWith(isInPipMode: value);
}

void main() {
  test(
    'player is focused only outside PiP, background and miniplayer',
    () async {
      final container = ProviderContainer(
        overrides: [playerStateProvider.overrideWith(_Player.new)],
      );
      addTearDown(container.dispose);
      final focus = <bool>[];
      container.listen(
        playerFocusedProvider,
        (_, next) => focus.add(next),
        fireImmediately: true,
      );
      final player = container.read(playerStateProvider.notifier) as _Player;
      final visibility = container.read(playerVisibilityProvider.notifier);

      Future<void> settle() => Future<void>.delayed(Duration.zero);
      player.setPip(true);
      await settle();
      player.setPip(false);
      await settle();
      visibility.setBackground(true);
      await settle();
      visibility.setBackground(false);
      await settle();
      // Mount reports are deferred out of the widget build phase.
      player.setMiniPlayerVisible(true);
      expect(container.read(playerFocusedProvider), isTrue);
      await settle();
      expect(container.read(playerFocusedProvider), isFalse);
      // A quick unmount/remount settles on the latest report.
      player
        ..setMiniPlayerVisible(false)
        ..setMiniPlayerVisible(true)
        ..setMiniPlayerVisible(false);
      await settle();

      expect(focus, [true, false, true, false, true, false, true]);
    },
  );
}
