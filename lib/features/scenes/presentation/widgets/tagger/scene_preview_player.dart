import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_client.dart';
import 'package:stash_app_flutter/core/data/graphql/media_headers_provider.dart';
import 'package:stash_app_flutter/core/data/graphql/url_resolver.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/presentation/widgets/stash_image.dart';
import 'package:stash_app_flutter/core/utils/app_log_store.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/playback/data/repositories/playback_media.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/player_settings.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/preview_video_controls_theme.dart';

/// Owns the inline player only while its scene is the active review preview.
class ScenePreviewPlayer extends ConsumerStatefulWidget {
  const ScenePreviewPlayer({
    required this.scene,
    required this.isActive,
    required this.onActivate,
    super.key,
  });

  final Scene scene;
  final bool isActive;
  final VoidCallback onActivate;

  @override
  ConsumerState<ScenePreviewPlayer> createState() => _ScenePreviewPlayerState();
}

class _ScenePreviewPlayerState extends ConsumerState<ScenePreviewPlayer> {
  Player? _player;
  VideoController? _controller;
  StreamSubscription<Object>? _errorSubscription;
  bool _initializing = false;
  String? _error;

  String? get _thumbnailUrl {
    final screenshot = widget.scene.paths.screenshot?.trim();
    if (screenshot != null && screenshot.isNotEmpty) {
      return screenshot;
    }
    final preview = widget.scene.paths.preview?.trim();
    if (preview != null && preview.isNotEmpty) {
      return preview;
    }
    return null;
  }

  String? get _streamUrl {
    final raw = widget.scene.paths.stream?.trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final graphqlEndpoint = Uri.tryParse(ref.read(serverUrlProvider));
    if (graphqlEndpoint == null) {
      return raw;
    }
    return resolveGraphqlMediaUrl(
      rawUrl: raw,
      graphqlEndpoint: graphqlEndpoint,
    );
  }

  @override
  void didUpdateWidget(covariant ScenePreviewPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene.id != widget.scene.id) {
      unawaited(_disposePlayer());
      return;
    }
    if (oldWidget.isActive && !widget.isActive) {
      unawaited(_disposePlayer());
      return;
    }
    if (!oldWidget.isActive && widget.isActive) {
      unawaited(_ensurePlayerAndPlay());
    }
  }

  @override
  void dispose() {
    unawaited(_disposePlayer());
    super.dispose();
  }

  Future<void> _ensurePlayerAndPlay() async {
    if (_initializing) return;
    final streamUrl = _streamUrl;
    if (streamUrl == null || streamUrl.isEmpty) {
      setState(() {
        _error = 'Preview unavailable';
      });
      return;
    }

    if (_player != null && _controller != null) {
      setState(() {
        _error = null;
      });
      await _player!.play();
      return;
    }

    setState(() {
      _initializing = true;
      _error = null;
    });

    final player = Player();
    final controller = VideoController(
      player,
      configuration: PlayerSettingsStore(ref.read(sharedPreferencesProvider))
          .loadVideoConfiguration(),
    );
    _player = player;
    _controller = controller;

    _errorSubscription = player.stream.error.listen((error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
    });

    try {
      final request = await ref.read(preparePlaybackRequestProvider)(streamUrl);
      if (!mounted || _player != player) return;

      await PlayerSettingsStore(ref.read(sharedPreferencesProvider))
          .applyMpvProperties(player);
      await player.open(
        createPlaybackMedia(request.url, httpHeaders: request.headers),
        play: true,
      );
    } on Object catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'ensurePlayerAndPlay',
        error,
        stackTrace,
        source: 'scene_tagger_page',
      );
      // Playback recovery must also handle non-Exception plugin failures.
      _error = error.toString();
    } finally {
      if (mounted) {
        setState(() {
          _initializing = false;
        });
      }
    }
  }

  Future<void> _disposePlayer() async {
    await _errorSubscription?.cancel();
    _errorSubscription = null;

    final player = _player;
    _player = null;
    _controller = null;
    if (player != null) {
      await player.dispose();
    }

    if (!mounted) return;
    setState(() {
      _initializing = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final hasActiveVideo = widget.isActive && controller != null;
    final thumbnailUrl = _thumbnailUrl;
    final dims = context.dimensions;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: Colors.black,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: hasActiveVideo
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    PreviewVideoControlsTheme(
                      child: Video(
                        controller: controller,
                        controls: taggerVideoControls,
                      ),
                    ),
                    if (_initializing)
                      const IgnorePointer(
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    if (_error != null && _error!.isNotEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    if (thumbnailUrl != null)
                      StashImage(
                        key: ValueKey(
                          'scene_preview_thumbnail_${widget.scene.id}',
                        ),
                        imageUrl: thumbnailUrl,
                        fit: BoxFit.cover,
                      )
                    else
                      const Center(
                        child: Icon(
                          Icons.movie_outlined,
                          color: Colors.white54,
                          size: 40,
                        ),
                      ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                      ),
                    ),
                    Center(
                      child: Container(
                        key: ValueKey(
                          'scene_preview_activate_${widget.scene.id}',
                        ),
                        width: dims.buttonHeight + dims.spacingSmall,
                        height: dims.buttonHeight + dims.spacingSmall,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24, width: 1.5),
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 36 * dims.fontSizeFactor,
                        ),
                      ),
                    ),
                    if (_error != null && _error!.isNotEmpty)
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 8,
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: Colors.white70),
                        ),
                      ),
                    // Topmost so the focus highlight and ripple show over
                    // the artwork; also gives the control a spoken name.
                    Positioned.fill(
                      child: Semantics(
                        button: true,
                        enabled: _streamUrl != null,
                        label: context.l10n.common_play,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            key: ValueKey(
                              'scene_preview_play_${widget.scene.id}',
                            ),
                            onTap: _streamUrl == null
                                ? null
                                : widget.onActivate,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
