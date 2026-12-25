import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'video_player_provider.dart';

/// Whether the app is in the background and whether the miniplayer stands in
/// for the full player. Only the player notifier writes it, from its app
/// lifecycle observer and the miniplayer's mount reports.
class PlayerVisibility {
  const PlayerVisibility({this.background = false, this.miniPlayer = false});
  final bool background, miniPlayer;
}

final playerVisibilityProvider =
    NotifierProvider<PlayerVisibilityNotifier, PlayerVisibility>(
      PlayerVisibilityNotifier.new,
    );

class PlayerVisibilityNotifier extends Notifier<PlayerVisibility> {
  @override
  PlayerVisibility build() => const PlayerVisibility();

  void setBackground(bool value) {
    if (value != state.background) {
      state = PlayerVisibility(background: value, miniPlayer: state.miniPlayer);
    }
  }

  void setMiniPlayer(bool value) {
    if (value != state.miniPlayer) {
      state = PlayerVisibility(background: state.background, miniPlayer: value);
    }
  }
}

/// True while the full inline or fullscreen player is on screen: not in the
/// background, not in picture-in-picture, and not reduced to the miniplayer.
/// Generated captions pause otherwise to save energy.
final playerFocusedProvider = Provider<bool>((ref) {
  final visibility = ref.watch(playerVisibilityProvider);
  final pip = ref.watch(playerStateProvider.select((s) => s.isInPipMode));
  return !visibility.background && !visibility.miniPlayer && !pip;
});
