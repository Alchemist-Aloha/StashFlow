import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/scene.dart';
import '../../../playback/presentation/providers/player_view_mode.dart';
import '../../../playback/presentation/providers/player_settings.dart';
import '../../../playback/presentation/providers/video_player_provider.dart';
import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/data/services/cast_service.dart';
import '../../../../core/presentation/providers/keybinds_provider.dart';
import '../scene_navigation.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../../core/utils/web_helpers.dart';
import '../../../../core/presentation/widgets/stash_image.dart';

import 'package:media_kit_video/media_kit_video.dart';

import '../../../playback/presentation/widgets/player_surface.dart';

/// The page that hosts [context], or null without a router.
Uri? _currentLocation(BuildContext context) =>
    GoRouter.maybeOf(context) == null ? null : GoRouterState.of(context).uri;

/// A comprehensive video player for Stash scenes.
///
/// This widget handles both inline and immersive fullscreen playback.
/// It uses the global [PlayerState] to maintain session continuity during
/// navigation.
class SceneVideoPlayer extends ConsumerStatefulWidget {
  const SceneVideoPlayer({
    required this.scene,
    this.autoPlayOnMount = false,
    this.startPosition,
    this.maxHeight,
    this.onVerticalDrag,
    this.onTheaterToggle,
    super.key,
  });

  /// The scene to be played.
  final Scene scene;

  /// Whether this mount should force playback even if another scene is active.
  final bool autoPlayOnMount;

  /// Where the first start begins, instead of the saved resume position.
  final Duration? startPosition;

  /// Optional maximum height for the video player container.
  final double? maxHeight;

  /// Receives one-finger vertical drag deltas on the inline player, including
  /// its placeholder, so the host can move a panel instead.
  final ValueChanged<double>? onVerticalDrag;

  /// Switches the host's theater layout; null when it has none.
  final VoidCallback? onTheaterToggle;

  @override
  ConsumerState<SceneVideoPlayer> createState() => SceneVideoPlayerState();
}

class SceneVideoPlayerState extends ConsumerState<SceneVideoPlayer> {
  /// Local state to track initial player startup for UI feedback.
  bool _isStarting = false;
  bool _preferredFullscreenHandled = false;

  /// The requested start position until playback has used it.
  late Duration? _pendingStart = widget.startPosition;

  @override
  void initState() {
    super.initState();
    // Prewarm the stream if this scene is not yet active.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_startPlaybackIfNeeded(force: widget.autoPlayOnMount));
    });
  }

  @override
  void didUpdateWidget(covariant SceneVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.scene.id != widget.scene.id ||
        oldWidget.startPosition != widget.startPosition) {
      _pendingStart = widget.startPosition;
      _isStarting = false;
      _preferredFullscreenHandled = false;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_startPlaybackIfNeeded(force: widget.autoPlayOnMount));
      });
      return;
    }

    if (!oldWidget.autoPlayOnMount && widget.autoPlayOnMount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_startPlaybackIfNeeded(force: true));
      });
    }
  }

  /// Automatically start playback if this scene is designated as active,
  /// or if requested by the user.
  Future<void> _startPlaybackIfNeeded({bool force = false}) async {
    if (!mounted) return;

    final scene = widget.scene;
    final playerState = ref.read(playerStateProvider);
    final location = _currentLocation(context);
    final isOwningSceneRoute =
        location != null && SceneNavigation.sceneIdOf(location) == scene.id;

    AppLogStore.instance.add(
      'SceneVideoPlayer._startPlaybackIfNeeded: scene=${widget.scene.id}, force=$force, autoPlayOnMount=${widget.autoPlayOnMount}, activeScene=${playerState.activeScene?.id}, location=$location, isOwningSceneRoute=$isOwningSceneRoute',
      source: 'scene_video_player',
    );

    // If we're already active, just resume or stay as-is.
    if (playerState.activeScene?.id == widget.scene.id) {
      AppLogStore.instance.add(
        'SceneVideoPlayer: Scene ${widget.scene.id} already active, resuming if paused',
        source: 'scene_video_player',
      );
      if (_pendingStart case final start?) {
        _pendingStart = null;
        await ref.read(playerStateProvider.notifier).seek(start);
        if (!mounted) return;
      }
      if (!ref.read(castServiceProvider).isCasting &&
          playerState.player != null &&
          !playerState.player!.state.playing) {
        final notifier = ref.read(playerStateProvider.notifier);
        if (force) {
          notifier.play();
        } else {
          await notifier.resumePlayer(playerState.player!);
        }
        if (!mounted) return;
      }
      _enterPreferredFullscreenIfNeeded();
      return;
    }

    if (!force && playerState.viewMode != PlayerViewMode.inline) {
      AppLogStore.instance.add(
        'SceneVideoPlayer: Skipping playback - viewMode is ${playerState.viewMode}',
        source: 'scene_video_player',
      );
      return;
    }

    if (!force && !isOwningSceneRoute) {
      return;
    }

    // Do not let a background scene claim the shared player while fullscreen
    // is active for another scene. That would replace the active scene under
    // the fullscreen route and break fullscreen lifecycle validation.
    if (!force && playerState.isFullScreen) {
      AppLogStore.instance.add(
        'SceneVideoPlayer: Skipping playback - fullscreen is active',
        source: 'scene_video_player',
      );
      return;
    }

    AppLogStore.instance.add(
      'SceneVideoPlayer: Starting playback for scene ${widget.scene.id}',
      source: 'scene_video_player',
    );

    setState(() => _isStarting = true);
    try {
      final started = await ref
          .read(playerStateProvider.notifier)
          .startScene(
            scene,
            source: force ? 'manual-start' : 'auto-start',
            // This player may have been given another scene while resolving.
            isWanted: () => mounted && widget.scene.id == scene.id,
            initialPosition: _pendingStart,
          );
      if (started && mounted && widget.scene.id == scene.id) {
        _pendingStart = null;
        _enterPreferredFullscreenIfNeeded();
      }
    } finally {
      if (mounted && widget.scene.id == scene.id) {
        setState(() => _isStarting = false);
      }
    }
  }

  void _enterPreferredFullscreenIfNeeded() {
    if (_preferredFullscreenHandled || !widget.autoPlayOnMount || !mounted) {
      return;
    }

    final playerState = ref.read(playerStateProvider);
    if (playerState.activeScene?.id != widget.scene.id) return;

    final location = _currentLocation(context);
    if (location == null ||
        SceneNavigation.sceneIdOf(location) != widget.scene.id) {
      return;
    }

    final prefs = ref.read(sharedPreferencesProvider);
    final enterFullscreen =
        prefs.getBool(PlayerSettingsStore.enterFullscreenOnNavigationKey) ??
        false;
    if (!enterFullscreen) return;

    _preferredFullscreenHandled = true;
    if (playerState.isFullScreen) return;

    final notifier = ref.read(playerStateProvider.notifier);
    notifier.setViewMode(PlayerViewMode.fullscreen);
    notifier.requestEnterFullscreen();
  }

  /// Returns the intended aspect ratio for the video container.
  /// Falls back to 16/9 if metadata is unavailable.
  double _effectiveAspectRatio(VideoController? controller) {
    // 1. Try using the provider's video dimensions first as they are updated via streams.
    final playerState = ref.read(playerStateProvider);
    // The shared player may be showing another scene.
    final isActive = playerState.activeScene?.id == widget.scene.id;
    if (isActive &&
        playerState.videoWidth != null &&
        playerState.videoHeight != null &&
        playerState.videoHeight! > 0) {
      final ratio = playerState.videoWidth! / playerState.videoHeight!;
      // Force square videos to 9/16 portrait on mobile to avoid the "fat" look.
      if ((ratio - 1.0).abs() < 0.01 &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        return 9 / 16;
      }
      return ratio;
    }

    // 2. Fallback to the raw controller state if available.
    if (isActive &&
        controller != null &&
        controller.player.state.width != null &&
        controller.player.state.height != null &&
        controller.player.state.height! > 0) {
      final ratio =
          controller.player.state.width! / controller.player.state.height!;
      if ((ratio - 1.0).abs() < 0.01 &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        return 9 / 16;
      }
      return ratio;
    }

    // 3. Fallback to scene file metadata if the controller is still loading.
    if (widget.scene.files.isNotEmpty) {
      final f = widget.scene.files.first;
      if (f.width != null && f.height != null && f.height! > 0) {
        final ratio = f.width! / f.height!;
        if ((ratio - 1.0).abs() < 0.01 &&
            (defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS)) {
          return 9 / 16;
        }
        return ratio;
      }
    }

    return 16 / 9;
  }

  /// Enters fullscreen with this scene, starting it first if needed.
  Future<void> enterFullscreen() async {
    if (!ref.read(playerStateProvider).isFullScreen) await _toggleFullScreen();
  }

  /// Toggles between inline and immersive fullscreen mode.
  Future<void> _toggleFullScreen() async {
    if (!mounted) return;

    var playerState = ref.read(playerStateProvider);

    AppLogStore.instance.add(
      'SceneVideoPlayer [${widget.scene.id}] _toggleFullScreen: fullscreen=${playerState.isFullScreen}',
      source: 'SceneVideoPlayer',
    );

    if (kIsWeb) {
      if (playerState.isFullScreen) {
        unawaited(exitWebFullScreen());
      } else {
        unawaited(enterWebFullScreen());
      }
    }

    if (playerState.isFullScreen) {
      AppLogStore.instance.add(
        'SceneVideoPlayer [${widget.scene.id}] exiting fullscreen via global state',
        source: 'SceneVideoPlayer',
      );
      ref
          .read(playerStateProvider.notifier)
          .syncBackgroundToActiveScene(context);
      ref.read(playerStateProvider.notifier).requestExitFullscreen();
    } else {
      // Fullscreen overlay always renders the global active scene.
      // Ensure the scene details page owns the global player before entering
      // fullscreen, otherwise a previously active scene can be shown.
      if (playerState.activeScene?.id != widget.scene.id) {
        await _startPlaybackIfNeeded(force: true);
        if (!mounted) return;
        playerState = ref.read(playerStateProvider);
        if (playerState.activeScene?.id != widget.scene.id) {
          AppLogStore.instance.add(
            'SceneVideoPlayer [${widget.scene.id}] fullscreen aborted: active scene remains ${playerState.activeScene?.id}',
            source: 'SceneVideoPlayer',
          );
          return;
        }
      }

      AppLogStore.instance.add(
        'SceneVideoPlayer [${widget.scene.id}] entering fullscreen via global state',
        source: 'SceneVideoPlayer',
      );
      final notifier = ref.read(playerStateProvider.notifier);
      notifier.setViewMode(PlayerViewMode.fullscreen);
      notifier.requestEnterFullscreen();
    }
  }

  Future<void> _openRandomScene() => ref
      .read(sceneRandomNavigationProvider)
      .open(context, excludeSceneId: widget.scene.id);

  void _goBack() => SceneNavigation.back(context);

  /// Sizes inline content to [aspectRatio], capped at
  /// [SceneVideoPlayer.maxHeight]. A capped box keeps the full available width
  /// so controls are not squeezed; [PlayerSurface] letterboxes the video.
  Widget _inlineBox(double aspectRatio, Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = widget.maxHeight;
        if (maxHeight != null &&
            constraints.maxWidth / aspectRatio > maxHeight) {
          return SizedBox(
            width: constraints.maxWidth,
            height: maxHeight,
            child: child,
          );
        }
        return Center(
          child: AspectRatio(aspectRatio: aspectRatio, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(
      playerStateProvider.select((state) => state.activeScene?.id),
      (previous, next) {
        if (next == widget.scene.id) _enterPreferredFullscreenIfNeeded();
      },
    );

    final playerState = ref.watch(playerStateProvider);
    final controller = playerState.videoController;

    final aspectRatio = math.min(_effectiveAspectRatio(controller), 16 / 9);

    // If this player isn't active, show a placeholder with a play button.
    if (playerState.activeScene?.id != widget.scene.id) {
      final colorScheme = Theme.of(context).colorScheme;
      final keybinds = ref.watch(keybindsProvider);
      final playPauseBind = keybinds.binds[KeybindAction.playPause];

      return _inlineBox(
        aspectRatio,
        GestureDetector(
          onVerticalDragUpdate: widget.onVerticalDrag == null
              ? null
              : (details) => widget.onVerticalDrag!(details.delta.dy),
          child: CallbackShortcuts(
            bindings: {
              if (playPauseBind != null)
                playPauseBind.toActivator(): () =>
                    _startPlaybackIfNeeded(force: true),
            },
            child: Focus(
              autofocus: false,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Colors.black),
                  StashImage(
                    imageUrl: widget.scene.paths.screenshot,
                    fit: BoxFit.contain,
                  ),
                  const ColoredBox(color: Color(0x99000000)),
                  Center(
                    child: _isStarting
                        ? const CircularProgressIndicator()
                        : IconButton.filledTonal(
                            tooltip: context.l10n.common_play,
                            style: IconButton.styleFrom(
                              backgroundColor: colorScheme.surfaceContainerHigh
                                  .withValues(alpha: 0.92),
                              foregroundColor: colorScheme.onSurface,
                              padding: const EdgeInsets.all(16),
                            ),
                            icon: const Icon(
                              Icons.play_arrow_rounded,
                              size: 32,
                            ),
                            onPressed: () =>
                                _startPlaybackIfNeeded(force: true),
                          ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: SafeArea(
                      child: IconButton(
                        key: const Key('inline_video_back_button'),
                        tooltip: context.l10n.common_back,
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.transparent,
                          padding: const EdgeInsets.all(4),
                          minimumSize: const Size(26, 26),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: _goBack,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Show loading indicator while the global controller initializes.
    if (controller == null) {
      return _inlineBox(
        aspectRatio,
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragUpdate: widget.onVerticalDrag == null
              ? null
              : (details) => widget.onVerticalDrag!(details.delta.dy),
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    // Main playback surface.
    return _inlineBox(
      aspectRatio,
      Hero(
        tag: 'scene_player_${widget.scene.id}',
        child: PlayerSurface(
          scene: widget.scene,
          controller: controller,
          onFullScreenToggle: _toggleFullScreen,
          onRandomScene: _openRandomScene,
          onTheaterToggle: widget.onTheaterToggle,
          onInlineBack: _goBack,
          onInlineVerticalDrag: widget.onVerticalDrag,
          fit: BoxFit.contain,
          squareFit: BoxFit.contain,
        ),
      ),
    );
  }
}
