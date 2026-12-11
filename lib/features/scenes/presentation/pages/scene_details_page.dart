import 'package:flutter/gestures.dart' show VelocityTracker;
import 'package:flutter/physics.dart' show SpringDescription, SpringSimulation;
import 'package:flutter/rendering.dart' show RenderWrap;

import '../../../../core/data/preferences/one_time_tips.dart';
import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../widgets/scene_onboarding_dialogs.dart';

import 'dart:async';
import 'dart:io';
import 'dart:math' show max, min;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/utils/l10n_extensions.dart';
import '../../../../core/utils/format_duration.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../galleries/domain/entities/gallery.dart';
import '../../../galleries/presentation/gallery_location.dart';

import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/presentation/providers/desktop_capabilities_provider.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/bottom_sheet_panel_chrome.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/presentation/widgets/error_state_view.dart';
import '../../../../core/presentation/widgets/detail_page_scroll_view.dart';
import '../../../../core/presentation/widgets/related_entities.dart';
import '../../../../core/presentation/widgets/section_header.dart';
import '../../../../core/presentation/widgets/section_panel.dart';
import '../../../../core/presentation/widgets/rating_control.dart';
import '../../../../core/presentation/widgets/stash_image.dart';
import '../../../../core/tv/android_tv_provider.dart';
import '../../../../core/tv/tv_focus_widgets.dart';
import '../../../../core/tv/tv_quick_menu.dart';
import '../../../../core/utils/responsive.dart';
import '../../domain/entities/scene_title_utils.dart';
import '../providers/entity_media_filter_scope.dart';
import '../providers/scene_details_provider.dart';
import '../providers/playback_queue_provider.dart';
import '../providers/scene_list_provider.dart';
import '../providers/video_player_provider.dart';
import 'scene_info_page.dart';
import '../../data/repositories/stream_resolver.dart';
import '../../../setup/presentation/providers/navigation_customization_provider.dart';
import '../../../../core/presentation/providers/layout_settings_provider.dart';
import '../../domain/entities/scene.dart';
import '../widgets/scene_performer_title.dart';
import '../widgets/scene_video_player.dart';
import '../widgets/scene_strip.dart';
import '../../../galleries/presentation/providers/gallery_details_provider.dart';
import '../../../galleries/presentation/widgets/gallery_strip.dart';
import '../../../../core/utils/gal_error_message.dart';

/// A detailed view for a single scene,
///
/// This page displays:
/// * A video player ([SceneVideoPlayer]) at the top.
/// * Scene metadata (title, studio, date, performers, tags).
/// * Related media strips (scenes from the same studio, performers, etc.).
/// * Direct file information.
///
/// It also handles sophisticated navigation logic:
/// * Listens to [playerStateProvider] via top-level ShellPage to auto-navigate to the next scene when the current one ends.
/// Pops the immersive fullscreen view automatically when playback transitions to a new scene.

bool shouldRouteToNextScene(
  String currentPageSceneId,
  Scene? previousActiveScene,
  String? lastKnownActiveSceneId,
  Scene? nextScene,
) {
  final previousId = previousActiveScene?.id ?? lastKnownActiveSceneId;
  return nextScene != null &&
      nextScene.id != currentPageSceneId &&
      previousId == currentPageSceneId;
}

enum _SceneDeleteMode { metadataOnly, files }

class SceneDetailsPage extends ConsumerStatefulWidget {
  final String sceneId;
  final bool autoPlayOnMount;
  const SceneDetailsPage({
    required this.sceneId,
    this.autoPlayOnMount = false,
    super.key,
  });

  @override
  ConsumerState<SceneDetailsPage> createState() => _SceneDetailsPageState();
}

/// Gives the scene title a horizontal drag preview before changing scenes.
class SceneSwipeTitle extends StatefulWidget {
  const SceneSwipeTitle({
    required this.child,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final Widget child;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  State<SceneSwipeTitle> createState() => _SceneSwipeTitleState();
}

class _SceneSwipeTitleState extends State<SceneSwipeTitle> {
  static const _swipeThreshold = 64.0;
  static bool _hintShownThisLaunch = false;
  Timer? _hintTimer;
  double _drag = 0;
  double _hintOffset = 0;
  bool _dragging = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleHint();
  }

  @override
  void didUpdateWidget(SceneSwipeTitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleHint();
  }

  void _scheduleHint() {
    if (_hintShownThisLaunch ||
        _hintTimer != null ||
        (!widget.canGoNext && !widget.canGoPrevious) ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _hintTimer = Timer(const Duration(milliseconds: 700), () {
      _hintTimer = null;
      if (!mounted ||
          _dragging ||
          _hintShownThisLaunch ||
          (!widget.canGoNext && !widget.canGoPrevious) ||
          MediaQuery.disableAnimationsOf(context)) {
        return;
      }
      _hintShownThisLaunch = true;
      setState(() => _hintOffset = widget.canGoNext ? -12 : 12);
      _hintTimer = Timer(const Duration(milliseconds: 550), () {
        _hintTimer = null;
        if (mounted) setState(() => _hintOffset = 0);
      });
    });
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  void _finishDrag() {
    final direction = _drag >= _swipeThreshold && widget.canGoPrevious
        ? widget.onPrevious
        : _drag <= -_swipeThreshold && widget.canGoNext
        ? widget.onNext
        : null;
    setState(() {
      _drag = 0;
      _dragging = false;
    });
    direction?.call();
    _scheduleHint();
  }

  void _cancelDrag() {
    setState(() {
      _drag = 0;
      _dragging = false;
    });
    _scheduleHint();
  }

  @override
  Widget build(BuildContext context) {
    final canMove = _drag > 0 ? widget.canGoPrevious : widget.canGoNext;
    final travel = _hintOffset != 0
        ? _hintOffset
        : _drag.clamp(canMove ? -40.0 : -12.0, canMove ? 40.0 : 12.0);
    final indicatorOpacity = (_drag.abs() / _swipeThreshold).clamp(0.0, 1.0);
    final duration = _dragging || MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) {
        _hintTimer?.cancel();
        _hintTimer = null;
        setState(() {
          _hintOffset = 0;
          _dragging = true;
        });
      },
      onHorizontalDragUpdate: (details) =>
          setState(() => _drag += details.primaryDelta ?? 0),
      onHorizontalDragEnd: (_) => _finishDrag(),
      onHorizontalDragCancel: _cancelDrag,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (widget.canGoPrevious)
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Opacity(
                  opacity: _hintOffset > 0
                      ? 0.4
                      : _drag > 0
                      ? indicatorOpacity
                      : 0,
                  child: const Icon(
                    Icons.chevron_left,
                    key: Key('scene_swipe_previous'),
                  ),
                ),
              ),
            ),
          if (widget.canGoNext)
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: Opacity(
                  opacity: _hintOffset < 0
                      ? 0.4
                      : _drag < 0
                      ? indicatorOpacity
                      : 0,
                  child: const Icon(
                    Icons.chevron_right,
                    key: Key('scene_swipe_next'),
                  ),
                ),
              ),
            ),
          AnimatedContainer(
            duration: duration,
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(travel, 0, 0),
            child: SizedBox(width: double.infinity, child: widget.child),
          ),
        ],
      ),
    );
  }
}

class _SceneDetailsPageState extends ConsumerState<SceneDetailsPage> {
  static const _collapsedDetailsLines = 6;
  static const _collapsedTagRowsHeight = 84.0;
  static const _collapsedPerformerRows = 2;

  bool _detailsExpanded = false;
  bool _tagsExpanded = false;
  bool _performersExpanded = false;
  late bool _showTechnicalMetadata;

  final GlobalKey _playerKey = GlobalKey();

  /// Whether the scene panel shows scene info instead of the page sections.
  bool _showInfoPanel = false;
  VoidCallback? _unregisterTvLongBack;
  final FocusNode _tvInlineVideoFocusNode = FocusNode(
    debugLabel: 'tv_inline_video',
  );
  TvFocusScopeNode? _tvSceneFocusScopeNode;

  bool _isRandomSortActive() {
    return ref.read(sceneSortProvider).sort == 'random';
  }

  void _invalidateSceneListUnlessRandom() {
    if (_isRandomSortActive()) {
      AppLogStore.instance.add(
        'SceneDetailsPage [${widget.sceneId}] preserving random list order (skip scene list invalidation)',
        source: 'SceneDetailsPage',
      );
      return;
    }
    ref.invalidate(sceneListProvider);
  }

  void _swipeToScene(String sceneId, int delta) {
    final queue = ref.read(playbackQueueProvider);
    final index = queue.sequence.indexWhere((scene) => scene.id == sceneId);
    final targetIndex = index + delta;
    if (index < 0 || targetIndex < 0 || targetIndex >= queue.sequence.length) {
      return;
    }
    if (queue.currentIndex != index) {
      ref.read(playbackQueueProvider.notifier).setIndex(index);
    }
    if (delta > 0) {
      unawaited(ref.read(playerStateProvider.notifier).playNext());
    } else {
      unawaited(ref.read(playerStateProvider.notifier).playPrevious());
    }
  }

  Future<void> _openRandomScene(BuildContext context) async {
    final randomScene = await ref
        .read(sceneListProvider.notifier)
        .getRandomScene(excludeSceneId: widget.sceneId);
    if (!context.mounted) return;

    if (randomScene == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.scenes_no_random)));
      return;
    }

    unawaited(context.push('/scenes/scene/${randomScene.id}', extra: true));
  }

  void _showSceneDetailsSheet(Scene scene) {
    setState(() => _showInfoPanel = true);
  }

  Future<void> _showDeleteSceneDialog(Scene scene) async {
    final player = ref.read(playerStateProvider.notifier);
    var mode = _SceneDeleteMode.metadataOnly;
    var isDeleting = false;

    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              icon: Icon(
                Icons.delete_outline,
                color: dialogContext.colors.error,
              ),
              title: Text(dialogContext.l10n.delete_scene),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dialogContext.l10n.delete_scenes_help,
                    style: dialogContext.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppTheme.spacingSmall),
                  Wrap(
                    spacing: AppTheme.spacingSmall,
                    runSpacing: AppTheme.spacingSmall,
                    children: [
                      ChoiceChip(
                        avatar: const Icon(Icons.storage_outlined, size: 18),
                        label: Text(dialogContext.l10n.metadata_only),
                        selected: mode == _SceneDeleteMode.metadataOnly,
                        onSelected: isDeleting
                            ? null
                            : (selected) {
                                if (selected) {
                                  setDialogState(
                                    () => mode = _SceneDeleteMode.metadataOnly,
                                  );
                                }
                              },
                      ),
                      ChoiceChip(
                        avatar: const Icon(
                          Icons.folder_delete_outlined,
                          size: 18,
                        ),
                        label: Text(dialogContext.l10n.files),
                        selected: mode == _SceneDeleteMode.files,
                        onSelected: isDeleting
                            ? null
                            : (selected) {
                                if (selected) {
                                  setDialogState(
                                    () => mode = _SceneDeleteMode.files,
                                  );
                                }
                              },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingSmall),
                  Text(
                    mode == _SceneDeleteMode.metadataOnly
                        ? 'Delete metadata only: remove the scene from the database and keep the media file.'
                        : 'Delete files: remove the scene and delete its media file from storage.',
                    style: dialogContext.textTheme.bodySmall?.copyWith(
                      color: dialogContext.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isDeleting
                      ? null
                      : () => Navigator.of(dialogContext).pop(false),
                  child: Text(dialogContext.l10n.common_cancel),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: dialogContext.colors.error,
                    foregroundColor: dialogContext.colors.onError,
                  ),
                  onPressed: isDeleting
                      ? null
                      : () async {
                          setDialogState(() => isDeleting = true);
                          try {
                            await ref
                                .read(sceneRepositoryProvider)
                                .deleteScene(
                                  scene.id,
                                  deleteFile: mode == _SceneDeleteMode.files,
                                  deleteGenerated: true,
                                );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop(true);
                            }
                          } on Exception catch (e, stackTrace) {
                            AppLogStore.instance.addError(
                              'showDeleteSceneDialog',
                              e,
                              stackTrace,
                              source: 'scene_details_page',
                            );
                            setDialogState(() => isDeleting = false);
                            if (dialogContext.mounted) {
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    dialogContext.requestErrorMessage(e),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                  icon: isDeleting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline),
                  label: Text(dialogContext.l10n.common_delete),
                ),
              ],
            );
          },
        );
      },
    );

    if (deleted != true) return;
    final advanced = await player.reconcileDeletedScenes({
      scene.id,
    }, replaceDetails: true);
    if (!mounted) return;
    ref.invalidate(sceneDetailsProvider(scene.id));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.scene_deleted)));
    if (advanced || ModalRoute.of(context)?.isCurrent != true) return;

    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
      return;
    }

    final currentPath = GoRouterState.of(context).uri.path;
    if (currentPath != '/') {
      context.go('/scenes');
    }
  }

  Future<void> _showAddMarkerDialog(
    Scene scene, {
    required double markerSeconds,
  }) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _AddMarkerDialog(cancelLabel: context.l10n.common_cancel),
    );
    if (title == null) return;

    final markerTitle = title.trim().isEmpty
        ? '${scene.displayTitle} - ${_formatDuration(markerSeconds)}'
        : title.trim();

    try {
      await ref
          .read(sceneRepositoryProvider)
          .createSceneMarker(
            sceneId: scene.id,
            title: markerTitle,
            seconds: markerSeconds,
            primaryTagId: scene.tagIds.isNotEmpty ? scene.tagIds.first : null,
            tagIds: scene.tagIds.isNotEmpty ? [scene.tagIds.first] : const [],
          );
      await ref.read(sceneDetailsProvider(scene.id).notifier).refresh();
      _invalidateSceneListUnlessRandom();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.scene_details_marker_created)),
        );
      }
    } on Object catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'showAddMarkerDialog',
        e,
        stackTrace,
        source: 'scene_details_page',
      );
      // This operation also reports invalid results through StateError.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.scene_details_failed_to_create_marker(
                context.requestErrorMessage(e),
              ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _showDeleteMarkerDialog({
    required Scene scene,
    required SceneMarker marker,
  }) async {
    final deleted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline, color: dialogContext.colors.error),
          title: Text(context.l10n.scene_details_delete_marker_title),
          content: Text(
            context.l10n.scene_details_delete_marker_content(marker.title),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.common_cancel),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: dialogContext.colors.error,
                foregroundColor: dialogContext.colors.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              icon: const Icon(Icons.delete_outline),
              label: Text(context.l10n.common_delete),
            ),
          ],
        );
      },
    );

    if (deleted != true) return;

    try {
      await ref.read(sceneRepositoryProvider).deleteSceneMarker(marker.id);
      await ref.read(sceneDetailsProvider(scene.id).notifier).refresh();
      _invalidateSceneListUnlessRandom();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.scene_details_marker_deleted)),
        );
      }
    } on Object catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'showDeleteMarkerDialog',
        e,
        stackTrace,
        source: 'scene_details_page',
      );
      // This operation also reports invalid results through StateError.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.scene_details_failed_to_delete_marker(
                context.requestErrorMessage(e),
              ),
            ),
          ),
        );
      }
    }
  }

  double _currentMarkerSeconds(Scene scene) {
    final playerState = ref.read(playerStateProvider);
    if (playerState.activeScene?.id != scene.id) return 0;
    final position = playerState.player?.state.position ?? Duration.zero;
    return position.inMilliseconds / 1000.0;
  }

  Future<void> _saveVideoToGallery(Scene scene) async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.saving_video),
        duration: const Duration(seconds: 1),
      ),
    );

    try {
      // Always download the original file, never a transcoded source.
      final videoUrl = scene.paths.stream?.trim();

      if (videoUrl == null || videoUrl.isEmpty) {
        throw Exception('No stream URL found');
      }

      if (kIsWeb) return;

      final headers = ref.read(mediaHeadersProvider);

      // Determine base directory
      final bool isLinux = !kIsWeb && Platform.isLinux;
      final Directory baseDir = isLinux
          ? (await getDownloadsDirectory() ?? await getTemporaryDirectory())
          : await getTemporaryDirectory();

      final safeTitle = scene.title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final baseFileName =
          'stash_${scene.id}${safeTitle.isNotEmpty ? "_$safeTitle" : ""}';
      final tempPath = '${baseDir.path}/$baseFileName.tmp';

      final response = await Dio().download(
        videoUrl,
        tempPath,
        options: Options(headers: headers),
      );

      final contentType = response.headers.value('content-type');
      String extension = 'mp4';
      if (contentType != null) {
        if (contentType.contains('webm')) {
          extension = 'webm';
        } else if (contentType.contains('mkv') ||
            contentType.contains('x-matroska')) {
          extension = 'mkv';
        } else if (contentType.contains('avi')) {
          extension = 'avi';
        }
      }

      final finalPath = '${baseDir.path}/$baseFileName.$extension';
      final file = File(tempPath);
      if (await file.exists()) {
        final finalFile = File(finalPath);
        if (await finalFile.exists()) {
          await finalFile.delete();
        }
        await file.rename(finalPath);
      }

      // 'gal' only supports Android, iOS, Windows, and macOS.
      if (isLinux) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.common_saved_to(finalPath)),
              action: SnackBarAction(
                label: context.l10n.common_show,
                onPressed: () => launchUrl(Uri.file(baseDir.path)),
              ),
            ),
          );
        }
        return;
      }

      bool hasPermission = await Gal.hasPermission(toAlbum: true);
      if (!hasPermission) {
        hasPermission = await Gal.requestPermission(toAlbum: true);
      }
      if (!hasPermission) {
        throw Exception('Gallery access denied');
      }

      try {
        await Gal.putVideo(finalPath, album: 'StashFlow');
      } finally {
        final finalFile = File(finalPath);
        if (await finalFile.exists()) {
          await finalFile.delete();
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.saved_to_album)));
      }
    } on GalException catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'saveVideoToGallery',
        e,
        stackTrace,
        source: 'scene_details_page',
      );
      final message = galErrorMessage(e.type);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.gallery_error(message))),
        );
      }
    } on Exception catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'saveVideoToGallery',
        e,
        stackTrace,
        source: 'scene_details_page',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.failed_to_save(context.requestErrorMessage(e)),
            ),
          ),
        );
      }
    }
  }

  String _formatDuration(double? seconds) =>
      seconds == null ? '00:00' : formatClockDuration(seconds);

  @override
  void initState() {
    super.initState();
    _showTechnicalMetadata = !ref.read(hideSceneTechnicalMetadataProvider);
    if (ref.read(androidTvModeProvider)) {
      _unregisterTvLongBack = AndroidTvPlatform.registerLongBackHandler(
        _handleTvLongBack,
      );
    }
  }

  @override
  void dispose() {
    _unregisterTvLongBack?.call();
    _tvInlineVideoFocusNode.dispose();
    _tvSceneFocusScopeNode?.dispose();
    super.dispose();
  }

  void _enterFullscreenForScene(Scene scene) {
    final notifier = ref.read(playerStateProvider.notifier);
    if (ref.read(playerStateProvider).activeScene?.id == scene.id) {
      notifier.requestEnterFullscreen();
      return;
    }
    unawaited(() async {
      try {
        final choice = await ref.read(streamResolverProvider)(scene);
        if (!mounted || choice == null) return;
        await notifier.playScene(
          scene,
          choice.url,
          mimeType: choice.mimeType,
          streamLabel: choice.label,
          streamSource: 'tv-manual-fullscreen',
          httpHeaders: ref.read(mediaPlaybackHeadersProvider),
        );
        if (mounted) notifier.requestEnterFullscreen();
      } on Object catch (e, stackTrace) {
        AppLogStore.instance.addError(
          'enterFullscreenForScene',
          e,
          stackTrace,
          source: 'scene_details_page',
        );
      }
    }());
  }

  void _toggleInlinePlayPause(Scene scene) {
    final state = ref.read(playerStateProvider);
    if (state.activeScene?.id == scene.id) {
      ref.read(playerStateProvider.notifier).togglePlayPause();
    } else {
      _enterFullscreenForScene(scene);
    }
  }

  bool _handleTvLongBack() {
    if (!mounted) return false;
    if (!TickerMode.valuesOf(context).enabled) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    if (ref.read(playerStateProvider).isFullScreen) return false;
    final scene = ref.read(sceneDetailsProvider(widget.sceneId)).value;
    if (scene == null) return false;

    unawaited(
      showTvQuickMenu(
        context,
        title: scene.displayTitle,
        hintText: context.l10n.tv_quick_menu_hint,
        actions: [
          TvQuickAction(
            icon: Icons.fullscreen_rounded,
            label: context.l10n.tv_watch_fullscreen,
            highlighted: true,
            onSelected: () => _enterFullscreenForScene(scene),
          ),
          TvQuickAction(
            icon: Icons.star_rounded,
            label: context.l10n.common_rate,
            onSelected: () => unawaited(
              RatingDialog.show(
                context,
                initialRating: scene.rating100 ?? 0,
                onRatingSelected: (rating) => _updateRating(scene, rating),
              ),
            ),
          ),
          TvQuickAction(
            icon: Icons.info_outline_rounded,
            label: context.l10n.common_details,
            onSelected: () => _showSceneDetailsSheet(scene),
          ),
          TvQuickAction(
            icon: Icons.add_location_alt_rounded,
            label: context.l10n.scene_details_add_marker,
            onSelected: () => unawaited(
              _showAddMarkerDialog(
                scene,
                markerSeconds: _currentMarkerSeconds(scene),
              ),
            ),
          ),
          TvQuickAction(
            icon: Icons.casino_outlined,
            label: context.l10n.random_scene,
            onSelected: () => unawaited(_openRandomScene(context)),
          ),
          TvQuickAction(
            icon: Icons.refresh_rounded,
            label: context.l10n.common_refresh,
            onSelected: () => unawaited(_refreshScene()),
          ),
          TvQuickAction(
            icon: Icons.edit_outlined,
            label: context.l10n.common_edit,
            onSelected: () => unawaited(
              context.push('/scenes/scene/${scene.id}/edit', extra: scene),
            ),
          ),
        ],
      ),
    );
    return true;
  }

  /// Shows the first-run details tip and applies the chosen seek method.
  void _maybeShowDetailsTip() {
    if (ref.read(androidTvModeProvider)) return;
    if (!OneTimeTip.sceneDetails.consume(ref.read(sharedPreferencesProvider))) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final useDoubleTap = await showSceneDetailsTip(context);
      if (useDoubleTap != null && mounted) {
        ref
            .read(playerStateProvider.notifier)
            .setUseDoubleTapSeek(useDoubleTap);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAndroidTv = ref.watch(androidTvModeProvider);
    final sceneAsync = ref.watch(sceneDetailsProvider(widget.sceneId));
    final randomNavigationEnabled = ref.watch(randomNavigationEnabledProvider);
    if (sceneAsync.hasValue) _maybeShowDetailsTip();
    final isVideoFullScreen = ref.watch(
      playerStateProvider.select((state) => state.isFullScreen),
    );
    if (isAndroidTv) {
      ref.listen<bool>(playerStateProvider.select((s) => s.isFullScreen), (
        previous,
        next,
      ) {
        if (previous == true && !next && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _tvInlineVideoFocusNode.canRequestFocus) {
              _tvInlineVideoFocusNode.requestFocus();
            }
          });
        }
      });
    }

    final page = Scaffold(
      floatingActionButton: !isAndroidTv && randomNavigationEnabled
          ? sceneAsync.maybeWhen(
              data: (_) => FloatingActionButton.small(
                onPressed: () => _openRandomScene(context),
                tooltip: context.l10n.random_scene,
                child: const Icon(Icons.casino_outlined),
              ),
              orElse: () => null,
            )
          : null,
      body: SafeArea(
        top: true,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return sceneAsync.when(
              data: (scene) {
                // Same 768 breakpoint as the header; portrait tablets stay single-column.
                final useTwoColumns =
                    isAndroidTv || constraints.maxWidth >= 768;
                final relatedSections = [
                  _buildTagsSection(context, scene),
                  _buildMarkersSection(context, scene),
                  _buildPerformersSection(context, scene),
                  _buildGroupsSection(context, scene),
                  _buildLinkedGalleriesSection(context, scene),
                  _buildMoreFromStudioSection(context, scene),
                  ..._buildMoreFromPerformersSections(context, scene),
                ];
                final panelSections = [
                  _buildMainInfo(context, scene),
                  if (!useTwoColumns) ...relatedSections,
                ];
                final bottomInset = MediaQuery.paddingOf(context).bottom;

                if (isAndroidTv) {
                  final tvLeftColumn = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(
                          context.dimensions.spacingSmall,
                        ),
                        child: TvFocusHighlight(
                          key: const Key('tv_inline_video_focus'),
                          focusNode: _tvInlineVideoFocusNode,
                          autofocus: true,
                          scaleOnFocus: 1.01,
                          onTap: () => _enterFullscreenForScene(scene),
                          onLongPress: () => _toggleInlinePlayPause(scene),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusMedium,
                            ),
                            child: ExcludeFocus(
                              child: SceneVideoPlayer(
                                key: _playerKey,
                                scene: scene,
                                autoPlayOnMount: widget.autoPlayOnMount,
                                maxHeight: constraints.maxHeight * 0.56,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _showInfoPanel
                            ? SceneInfoPage(
                                key: const Key('scene_info_panel'),
                                scene: scene,
                                onClose: () =>
                                    setState(() => _showInfoPanel = false),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Padding(
                                    key: const Key('scene_header_title'),
                                    padding: EdgeInsets.fromLTRB(
                                      context.dimensions.spacingMedium,
                                      context.dimensions.spacingSmall,
                                      context.dimensions.spacingMedium,
                                      0,
                                    ),
                                    child: Text(
                                      scene.displayTitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.textTheme.headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: context.colors.onSurface,
                                          ),
                                    ),
                                  ),
                                  Expanded(
                                    child: DetailPageScrollView(
                                      padding: EdgeInsets.only(
                                        bottom: bottomInset,
                                      ),
                                      children: panelSections,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  );

                  return FocusScope(
                    node: _tvSceneFocusScopeNode ??= TvFocusScopeNode(
                      debugLabel: 'tv_scene_details',
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 618,
                          child: FocusTraversalGroup(child: tvLeftColumn),
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: context.colors.outline.withValues(alpha: 0.1),
                        ),
                        Expanded(
                          flex: 382,
                          child: FocusTraversalGroup(
                            child: DetailPageScrollView(
                              children: relatedSections,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final panelLayout = _ScenePanelLayout(
                  video: (onVerticalDrag, maxHeight) => SceneVideoPlayer(
                    key: _playerKey,
                    scene: scene,
                    autoPlayOnMount: widget.autoPlayOnMount,
                    maxHeight: maxHeight,
                    onVerticalDrag: onVerticalDrag,
                  ),
                  // The layout's handle overlays each panel's top padding.
                  panel: (onDrag) => _showInfoPanel
                      ? SceneInfoPage(
                          key: const Key('scene_info_panel'),
                          scene: scene,
                          onClose: () => setState(() => _showInfoPanel = false),
                          onHeaderVerticalDrag: onDrag,
                        )
                      : FrostedPanel(
                          key: const Key('scene_details_panel'),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppTheme.radiusExtraLarge),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // The title stays put while the rest scrolls and,
                              // like the handle in its top padding, moves the panel.
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onVerticalDragUpdate: (details) =>
                                    onDrag(details.delta.dy),
                                child: Padding(
                                  key: const Key('scene_header_title'),
                                  padding: EdgeInsets.fromLTRB(
                                    context.dimensions.spacingMedium,
                                    context.dimensions.spacingLarge,
                                    context.dimensions.spacingMedium,
                                    0,
                                  ),
                                  child: LayoutBuilder(
                                    builder: (context, constraints) =>
                                        _buildTitle(
                                          context,
                                          scene,
                                          isWide: constraints.maxWidth >= 768,
                                        ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: DetailPageScrollView(
                                  padding: EdgeInsets.only(bottom: bottomInset),
                                  children: panelSections,
                                ),
                              ),
                            ],
                          ),
                        ),
                );

                if (useTwoColumns) {
                  return RefreshIndicator(
                    onRefresh: _refreshScene,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Column: fixed video under the scene panel (61.8%)
                        Expanded(flex: 618, child: panelLayout),
                        // Divider
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: context.colors.outline.withValues(alpha: 0.1),
                        ),
                        // Right Column: Tags, Performers, Related Scenes (38.2%)
                        Expanded(
                          flex: 382,
                          child: DetailPageScrollView(
                            children: relatedSections,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refreshScene,
                  child: panelLayout,
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => ErrorStateView(
                message: context.requestErrorMessage(err),
                onRetry: () =>
                    ref.refresh(sceneDetailsProvider(widget.sceneId)),
              ),
            );
          },
        ),
      ),
    );

    return PopScope(
      canPop: !isVideoFullScreen && !_showInfoPanel,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (!isVideoFullScreen) {
          if (_showInfoPanel) setState(() => _showInfoPanel = false);
          return;
        }
        if (isAndroidTv && AndroidTvPlatform.dispatchBackInterceptor()) {
          return;
        }
        final notifier = ref.read(playerStateProvider.notifier);
        notifier.requestExitFullscreen();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          notifier.syncBackgroundToActiveScene(context);
        });
      },
      child: page,
    );
  }

  Future<void> _refreshScene() async {
    await ref
        .read(sceneRepositoryProvider)
        .getSceneById(widget.sceneId, refresh: true);
    ref.invalidate(sceneDetailsProvider(widget.sceneId));
    ref.invalidate(sceneGalleriesProvider(widget.sceneId));
    await ref.read(sceneDetailsProvider(widget.sceneId).future);
  }

  Widget _buildSectionContainer(
    BuildContext context,
    Widget child, {
    Key? key,
  }) {
    return SectionPanel(
      key: key,
      margin: EdgeInsets.only(bottom: context.dimensions.spacingMedium),
      child: child,
    );
  }

  Widget _buildMainInfo(BuildContext context, Scene scene) {
    final dims = context.dimensions;
    final showMetadata = ref.watch(showSceneMetadataSectionProvider);
    // The title is pinned above the panel's scrolling content.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          key: const Key('scene_header_identity'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildByline(context, scene, showMetadata: showMetadata),
            if (showMetadata && _showTechnicalMetadata)
              _buildTechnicalMetadata(context, scene),
          ],
        ),
        SizedBox(height: dims.spacingSmall),
        _buildActions(context, scene),
        SizedBox(height: dims.spacingMedium),
        _buildDetails(context, scene),
      ],
    );
  }

  Widget _buildTitle(
    BuildContext context,
    Scene scene, {
    required bool isWide,
  }) {
    final style = isWide
        ? context.textTheme.headlineMedium
        : context.textTheme.headlineSmall;
    final queue = ref.watch(playbackQueueProvider);
    final index = queue.sequence.indexWhere((item) => item.id == scene.id);
    return SceneSwipeTitle(
      canGoPrevious: index > 0,
      canGoNext: index >= 0 && index < queue.sequence.length - 1,
      onPrevious: () => _swipeToScene(scene.id, -1),
      onNext: () => _swipeToScene(scene.id, 1),
      child: Text(
        scene.displayTitle,
        // Pinned above the panel content, so long titles must not crowd it.
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: style?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: isWide ? -0.5 : -0.3,
          color: context.colors.onSurface,
        ),
      ),
    );
  }

  Widget _buildByline(
    BuildContext context,
    Scene scene, {
    required bool showMetadata,
  }) {
    final studio = scene.studioName?.trim() ?? '';
    final year = scene.date?.year;
    final dims = context.dimensions;
    final style = context.textTheme.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Wrap(
      spacing: dims.spacingMedium,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (studio.isNotEmpty || year != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (studio.isNotEmpty)
                Flexible(
                  child: scene.studioId == null
                      ? Text(studio, style: style)
                      : TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size(48, dims.buttonHeight),
                            alignment: AlignmentDirectional.centerStart,
                          ),
                          onPressed: () =>
                              context.push('/studios/studio/${scene.studioId}'),
                          child: Text(
                            studio,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                ),
              if (studio.isNotEmpty && year != null) Text(' · ', style: style),
              if (year != null) Text('$year', style: style),
            ],
          ),
        if (showMetadata)
          Semantics(
            expanded: _showTechnicalMetadata,
            child: TextButton.icon(
              key: const Key('scene_metadata_toggle'),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.onSurfaceVariant,
                padding: EdgeInsetsDirectional.only(end: dims.spacingSmall),
              ),
              iconAlignment: IconAlignment.end,
              icon: Icon(
                _showTechnicalMetadata ? Icons.expand_less : Icons.expand_more,
              ),
              label: Text(context.l10n.filter_group_metadata),
              onPressed: () => setState(
                () => _showTechnicalMetadata = !_showTechnicalMetadata,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTechnicalMetadata(BuildContext context, Scene scene) {
    final file = scene.files.firstOrNull;
    final dims = context.dimensions;
    final l10n = context.l10n;
    Widget fact(String label, String value) => MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Text(value, style: context.textTheme.bodyMedium),
        ],
      ),
    );
    return Padding(
      key: const Key('scene_header_metadata'),
      padding: EdgeInsets.symmetric(vertical: dims.spacingSmall),
      child: Wrap(
        spacing: dims.spacingLarge,
        runSpacing: dims.spacingSmall,
        children: [
          if (file?.duration case final duration?)
            fact(l10n.duration_title, _formatDuration(duration)),
          if (file?.width != null && file?.height != null)
            fact(l10n.common_resolution, '${file!.width} × ${file.height}'),
          if (file?.frameRate case final rate?)
            fact(l10n.scene_info_frame_rate, '${rate.toStringAsFixed(2)} fps'),
          if (file?.bitRate case final rate?)
            fact(
              l10n.scene_info_bitrate,
              '${(rate / 1000000).toStringAsFixed(2)} Mbps',
            ),
          fact(l10n.sort_play_count, '${scene.playCount}'),
          if (scene.playDuration != null && scene.playDuration! > 0)
            fact(
              l10n.scene_info_play_duration,
              _formatDuration(scene.playDuration),
            ),
        ],
      ),
    );
  }

  Future<void> _updateRating(Scene scene, int rating) async {
    try {
      await ref
          .read(sceneRepositoryProvider)
          .updateSceneRating(scene.id, rating);
      await ref
          .read(sceneRepositoryProvider)
          .getSceneById(scene.id, refresh: true);
      if (!mounted) return;
      ref.invalidate(sceneDetailsProvider(scene.id));
      _invalidateSceneListUnlessRandom();
    } on Exception catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'updateRating',
        e,
        stackTrace,
        source: 'scene_details_page',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.details_failed_update_rating(
              context.requestErrorMessage(e),
            ),
          ),
        ),
      );
    }
  }

  Future<void> _showActionMenu(Scene scene) async {
    final isDesktop = ref.read(desktopCapabilitiesProvider);
    final action = await showFrostedPanelBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: FrostedPanel(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppTheme.radiusExtraLarge),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BottomSheetPanelHeader(title: context.l10n.common_more),
                ListTile(
                  key: const Key('scene_action_add_marker'),
                  leading: const Icon(Icons.add_location_alt_rounded),
                  title: Text(context.l10n.scene_details_add_marker),
                  onTap: () => Navigator.of(sheetContext).pop('marker'),
                ),
                ListTile(
                  key: const Key('scene_action_edit'),
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(context.l10n.common_edit),
                  onTap: () => Navigator.of(sheetContext).pop('edit'),
                ),
                if (isDesktop)
                  ListTile(
                    key: const Key('scene_action_refresh'),
                    leading: const Icon(Icons.refresh_rounded),
                    title: Text(context.l10n.common_refresh),
                    onTap: () => Navigator.of(sheetContext).pop('refresh'),
                  ),
                ListTile(
                  key: const Key('scene_action_delete'),
                  iconColor: context.colors.error,
                  textColor: context.colors.error,
                  leading: const Icon(Icons.delete_outline),
                  title: Text(context.l10n.delete_scene),
                  onTap: () => Navigator.of(sheetContext).pop('delete'),
                ),
                SizedBox(height: context.dimensions.spacingSmall),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'marker':
        await _showAddMarkerDialog(
          scene,
          markerSeconds: _currentMarkerSeconds(scene),
        );
      case 'edit':
        unawaited(context.push('/scenes/scene/${scene.id}/edit', extra: scene));
      case 'delete':
        await _showDeleteSceneDialog(scene);
      case 'refresh':
        await ref.read(sceneDetailsProvider(scene.id).notifier).refresh();
        if (mounted) _invalidateSceneListUnlessRandom();
    }
  }

  Widget _buildActions(BuildContext context, Scene scene) {
    final dims = context.dimensions;
    final isAndroidTv = ref.watch(androidTvModeProvider);
    final showAllActions =
        isAndroidTv ||
        (ref.watch(desktopCapabilitiesProvider) &&
            !Responsive.isMobile(context));
    final actions = Row(
      key: const Key('scene_action_buttons'),
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      spacing: dims.spacingSmall,
      children: [
        if (isAndroidTv)
          IconButton(
            key: const Key('tv_scene_action_fullscreen'),
            tooltip: context.l10n.tv_watch_fullscreen,
            icon: Icon(
              Icons.fullscreen_rounded,
              size: 24 * dims.fontSizeFactor,
            ),
            onPressed: () => _enterFullscreenForScene(scene),
          ),
        RatingButton(
          key: const Key('scene_rating_controls'),
          rating100: scene.rating100,
          onRatingSelected: (rating) => _updateRating(scene, rating),
        ),
        Tooltip(
          message: context.l10n.sort_o_count,
          child: TextButton.icon(
            key: const Key('scene_action_add_o'),
            onPressed: () async {
              try {
                await ref
                    .read(sceneRepositoryProvider)
                    .incrementSceneOCounter(scene.id);
                await ref
                    .read(sceneRepositoryProvider)
                    .getSceneById(scene.id, refresh: true);
                if (!mounted) return;
                ref.invalidate(sceneDetailsProvider(scene.id));
                _invalidateSceneListUnlessRandom();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.l10n.details_o_count_incremented),
                    ),
                  );
                }
              } on Exception catch (e, stackTrace) {
                AppLogStore.instance.addError(
                  'buildActions',
                  e,
                  stackTrace,
                  source: 'scene_details_page',
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        context.l10n.details_failed_increment_o_count(
                          context.requestErrorMessage(e),
                        ),
                      ),
                    ),
                  );
                }
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: context.colors.onSurface,
              minimumSize: Size(dims.buttonHeight, dims.buttonHeight),
              padding: EdgeInsets.symmetric(horizontal: dims.spacingSmall),
            ),
            icon: Icon(
              Icons.water_drop_outlined,
              size: 24 * dims.fontSizeFactor,
            ),
            label: Text('${scene.oCounter}'),
          ),
        ),
        IconButton(
          key: const Key('scene_action_info'),
          tooltip: context.l10n.common_details,
          icon: Icon(
            Icons.info_outline_rounded,
            size: 24 * dims.fontSizeFactor,
          ),
          onPressed: () => _showSceneDetailsSheet(scene),
        ),
        if (!kIsWeb && !isAndroidTv) ...[
          IconButton(
            key: const Key('scene_action_download'),
            tooltip: context.l10n.common_download,
            icon: Icon(Icons.download_outlined, size: 24 * dims.fontSizeFactor),
            onPressed: () => _saveVideoToGallery(scene),
          ),
        ],
        if (isAndroidTv && ref.watch(randomNavigationEnabledProvider))
          IconButton(
            key: const Key('tv_scene_action_random'),
            tooltip: context.l10n.random_scene,
            icon: Icon(Icons.casino_outlined, size: 24 * dims.fontSizeFactor),
            onPressed: () => _openRandomScene(context),
          ),
        if (showAllActions) ...[
          IconButton(
            key: const Key('scene_action_add_marker'),
            tooltip: context.l10n.scene_details_add_marker,
            icon: Icon(
              Icons.add_location_alt_rounded,
              size: 24 * dims.fontSizeFactor,
            ),
            onPressed: () => _showAddMarkerDialog(
              scene,
              markerSeconds: _currentMarkerSeconds(scene),
            ),
          ),
          IconButton(
            key: const Key('scene_action_edit'),
            tooltip: context.l10n.common_edit,
            icon: Icon(Icons.edit_outlined, size: 24 * dims.fontSizeFactor),
            onPressed: () =>
                context.push('/scenes/scene/${scene.id}/edit', extra: scene),
          ),
          IconButton(
            key: const Key('scene_action_refresh'),
            tooltip: context.l10n.common_refresh,
            icon: Icon(Icons.refresh_rounded, size: 24 * dims.fontSizeFactor),
            onPressed: () async {
              await ref.read(sceneDetailsProvider(scene.id).notifier).refresh();
              if (mounted) _invalidateSceneListUnlessRandom();
            },
          ),
          IconButton(
            key: const Key('scene_action_delete'),
            tooltip: context.l10n.delete_scene,
            icon: Icon(
              Icons.delete_outline,
              color: context.colors.error,
              size: 24 * dims.fontSizeFactor,
            ),
            onPressed: () => _showDeleteSceneDialog(scene),
          ),
        ] else ...[
          IconButton(
            key: const Key('scene_action_more'),
            tooltip: context.l10n.common_more,
            icon: Icon(
              Icons.more_horiz_rounded,
              size: 24 * dims.fontSizeFactor,
            ),
            onPressed: () => _showActionMenu(scene),
          ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        key: const Key('scene_header_controls'),
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: actions,
        ),
      ),
    );
  }

  Widget _buildDetails(BuildContext context, Scene scene) {
    final detailsText = (scene.details ?? '').trim();
    if (detailsText.isEmpty) return const SizedBox.shrink();

    final canExpandDetails =
        detailsText.length > 260 || detailsText.contains('\n');

    return _buildSectionContainer(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: context.l10n.common_details,
            actionLabel: _detailsExpanded
                ? context.l10n.details_show_less
                : context.l10n.details_show_more,
            onViewAll: canExpandDetails
                ? () {
                    setState(() => _detailsExpanded = !_detailsExpanded);
                  }
                : null,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppTheme.spacingSmall),
          TvReadableBlock(
            onTap: canExpandDetails
                ? () => setState(() => _detailsExpanded = !_detailsExpanded)
                : null,
            child: Text(
              detailsText,
              maxLines: _detailsExpanded ? null : _collapsedDetailsLines,
              overflow: _detailsExpanded ? null : TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      key: const Key('scene_details_section'),
    );
  }

  /// Groups the scene belongs to, each with the scene's number in it.
  Widget _buildGroupsSection(BuildContext context, Scene scene) {
    if (scene.groups.isEmpty) return const SizedBox.shrink();
    return _buildSectionContainer(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: context.l10n.groups_title,
            padding: EdgeInsets.zero,
          ),
          for (final group in scene.groups)
            RelatedEntityTile(
              title: group.name.isEmpty
                  ? context.l10n.groups_untitled
                  : group.name,
              subtitle: group.sceneIndex == null
                  ? null
                  : '#${group.sceneIndex}',
              route: '/groups/group/${group.id}',
              imagePath: group.imagePath,
              fallbackIcon: Icons.group_work,
            ),
        ],
      ),
    );
  }

  Widget _buildTagsSection(BuildContext context, Scene scene) {
    final tagIndexes = <int>[];
    for (var i = 0; i < scene.tagNames.length; i++) {
      if (scene.tagNames[i].trim().isNotEmpty) {
        tagIndexes.add(i);
      }
    }
    final hasTags = tagIndexes.isNotEmpty;
    final canExpandTags = tagIndexes.length > 6;

    if (!hasTags) return const SizedBox.shrink();

    return _buildSectionContainer(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: context.l10n.details_tags,
            actionLabel: _tagsExpanded
                ? context.l10n.details_show_less
                : context.l10n.details_show_more,
            onViewAll: canExpandTags
                ? () {
                    setState(() => _tagsExpanded = !_tagsExpanded);
                  }
                : null,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppTheme.spacingSmall),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            child: ConstrainedBox(
              constraints: _tagsExpanded
                  ? const BoxConstraints()
                  : const BoxConstraints(maxHeight: _collapsedTagRowsHeight),
              child: ClipRect(
                child: Wrap(
                  spacing: AppTheme.spacingSmall,
                  runSpacing: AppTheme.spacingSmall,
                  children: [
                    for (final index in tagIndexes)
                      _ClippedTagFocusGuard(
                        clipHeight: _tagsExpanded
                            ? null
                            : _collapsedTagRowsHeight,
                        child: ActionChip(
                          label: Text(
                            scene.tagNames[index],
                            style: context.textTheme.bodySmall,
                          ),
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            if (index < scene.tagIds.length) {
                              unawaited(
                                context.push(
                                  '/tags/tag/${scene.tagIds[index]}',
                                ),
                              );
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarkersSection(BuildContext context, Scene scene) {
    if (scene.markers.isEmpty) return const SizedBox.shrink();

    final markers = [...scene.markers]
      ..sort((a, b) => a.seconds.compareTo(b.seconds));

    return _buildSectionContainer(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: context.l10n.scenes_page_markers_tooltip,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppTheme.spacingSmall),
          Column(
            children: [
              for (var i = 0; i < markers.length; i++) ...[
                _buildMarkerTile(context, scene, markers[i]),
                if (i != markers.length - 1)
                  const SizedBox(height: AppTheme.spacingSmall),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMarkerTile(
    BuildContext context,
    Scene scene,
    SceneMarker marker,
  ) {
    final imageUrl = marker.screenshot?.isNotEmpty == true
        ? marker.screenshot
        : marker.preview;

    return InkWell(
      onTap: () => _jumpToMarker(scene, marker),
      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            child: SizedBox(
              width: 96,
              height: 54,
              child: imageUrl?.isNotEmpty == true
                  ? StashImage(imageUrl: imageUrl, fit: BoxFit.cover)
                  : ColoredBox(
                      color: context.colors.surfaceVariant,
                      child: Icon(
                        Icons.place_rounded,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: AppTheme.spacingSmall),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  marker.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatMarkerRange(marker),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.scene_details_delete_marker_tooltip(
              marker.title,
            ),
            icon: const Icon(Icons.delete_outline),
            color: context.colors.error,
            onPressed: () =>
                _showDeleteMarkerDialog(scene: scene, marker: marker),
          ),
        ],
      ),
    );
  }

  Future<void> _jumpToMarker(Scene scene, SceneMarker marker) async {
    final position = Duration(milliseconds: (marker.seconds * 1000).round());
    try {
      final notifier = ref.read(playerStateProvider.notifier);
      if (ref.read(playerStateProvider).activeScene?.id == scene.id) {
        await notifier.seek(position);
      } else {
        final choice = await ref.read(streamResolverProvider)(scene);
        if (!mounted) return;
        if (choice == null) throw StateError('No stream URL found');
        await notifier.playScene(
          scene,
          choice.url,
          mimeType: choice.mimeType,
          streamLabel: choice.label,
          streamSource: 'manual-start',
          httpHeaders: ref.read(mediaPlaybackHeadersProvider),
          initialPosition: position,
        );
      }
    } on Object catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'jumpToMarker',
        e,
        stackTrace,
        source: 'scene_details_page',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.requestErrorMessage(e))));
    }
  }

  String _formatMarkerRange(SceneMarker marker) {
    final start = _formatDuration(marker.seconds);
    final endSeconds = marker.endSeconds;
    if (endSeconds == null) return start;
    return '$start - ${_formatDuration(endSeconds)}';
  }

  Widget _buildPerformersSection(BuildContext context, Scene scene) {
    final performerIndexes = <int>[];
    for (var i = 0; i < scene.performerNames.length; i++) {
      if (scene.performerNames[i].trim().isNotEmpty) {
        performerIndexes.add(i);
      }
    }
    final hasPerformers = performerIndexes.isNotEmpty;
    final canExpandPerformers =
        performerIndexes.length > _collapsedPerformerRows;

    if (!hasPerformers) return const SizedBox.shrink();

    final mediaHeaders = ref.watch(mediaHeadersProvider);

    return _buildSectionContainer(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: context.l10n.performers_title,
            actionLabel: _performersExpanded
                ? context.l10n.details_show_less
                : context.l10n.details_show_more,
            onViewAll: canExpandPerformers
                ? () {
                    setState(() => _performersExpanded = !_performersExpanded);
                  }
                : null,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppTheme.spacingSmall),
          // A Column, not a nested ListView: while the page can scroll, D-pad
          // focus only moves between nodes of the same Scrollable.
          Column(
            spacing: AppTheme.spacingSmall,
            children: performerIndexes
                .take(
                  _performersExpanded
                      ? performerIndexes.length
                      : _collapsedPerformerRows,
                )
                .map((performerIndex) {
                  final performerName = scene.performerNames[performerIndex]
                      .trim();
                  final performerImagePath =
                      performerIndex < scene.performerImagePaths.length
                      ? scene.performerImagePaths[performerIndex]
                      : null;
                  final performerBirthdate =
                      performerIndex < scene.performerBirthdates.length
                      ? scene.performerBirthdates[performerIndex]
                      : null;
                  final hasImage =
                      performerImagePath != null &&
                      performerImagePath.trim().isNotEmpty &&
                      !performerImagePath.contains('default=true');

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: hasImage
                        ? CircleAvatar(
                            backgroundColor: context.colors.surfaceVariant,
                            foregroundImage: StashImage.provider(
                              ref,
                              performerImagePath,
                              headers: mediaHeaders,
                            ),
                            child: const Icon(Icons.person),
                          )
                        : const CircleAvatar(child: Icon(Icons.person)),
                    title: ScenePerformerTitle(
                      performerName: performerName,
                      sceneDate: scene.date,
                      birthdate: performerBirthdate,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      if (performerIndex < scene.performerIds.length) {
                        unawaited(
                          context.push(
                            '/performers/performer/${scene.performerIds[performerIndex]}',
                          ),
                        );
                      }
                    },
                  );
                })
                .toList(),
          ),
        ],
      ),
    );
  }

  // Related sections watch their own queries in a Consumer so a late result
  // rebuilds only that section, not the page and its player.
  Widget _buildLinkedGalleriesSection(BuildContext context, Scene scene) {
    return Consumer(
      builder: (context, ref, _) {
        final galleries = ref.watch(sceneGalleriesProvider(scene.id)).value;
        if (galleries == null || galleries.isEmpty) {
          return const SizedBox.shrink();
        }
        return _buildLinkedGalleries(context, galleries);
      },
    );
  }

  Widget _buildLinkedGalleries(BuildContext context, List<Gallery> galleries) {
    return _buildSectionContainer(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: context.l10n.details_galleries,
            padding: EdgeInsets.zero,
          ),
          SizedBox(height: context.dimensions.spacingMedium),
          GalleryStrip(
            galleries: galleries,
            onTap: (gallery) =>
                context.push(galleryLocation(context, gallery.id)),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreFromStudioSection(BuildContext context, Scene scene) {
    if (scene.studioId == null) return const SizedBox.shrink();

    final canOpenStudio =
        scene.studioId != null && (scene.studioName ?? '').trim().isNotEmpty;
    return Consumer(
      builder: (context, ref, _) => ref
          .watch(
            entityMediaPreviewProvider(
              EntityMediaFilterKind.studio,
              scene.studioId!,
            ),
          )
          .when(
            data: (scenes) {
              final List<Scene> sceneList = scenes;
              final filtered = sceneList
                  .where((item) => item.id != scene.id)
                  .toList();

              if (filtered.isEmpty) {
                return const SizedBox.shrink();
              }

              return _buildSectionContainer(
                context,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: context.l10n.details_more_from_studio,
                      onViewAll: canOpenStudio
                          ? () => context.push(
                              '/studios/studio/${scene.studioId}/media',
                            )
                          : null,
                      padding: EdgeInsets.zero,
                    ),
                    SizedBox(height: context.dimensions.spacingMedium),
                    SceneStrip(
                      scenes: filtered,
                      queueId: PlaybackQueueIds.sceneMoreFromStudio(
                        sceneId: scene.id,
                        studioId: scene.studioId!,
                      ),
                      onTap: (selectedScene) => context.push(
                        '/scenes/scene/${selectedScene.id}',
                        extra: true,
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (err, stack) => const SizedBox.shrink(),
          ),
    );
  }

  List<Widget> _buildMoreFromPerformersSections(
    BuildContext context,
    Scene scene,
  ) {
    final sections = <Widget>[];

    for (var index = 0; index < scene.performerIds.length; index++) {
      if (index >= scene.performerNames.length) break;
      final performerId = scene.performerIds[index].trim();
      final performerName = scene.performerNames[index].trim();
      if (performerId.isEmpty || performerName.isEmpty) continue;

      sections.add(
        Consumer(
          key: ValueKey('scene_more_from_performer_$performerId'),
          builder: (context, ref, _) => ref
              .watch(
                entityMediaPreviewProvider(
                  EntityMediaFilterKind.performer,
                  performerId,
                ),
              )
              .maybeWhen(
                data: (scenes) {
                  final relatedScenes = scenes
                      .where((relatedScene) => relatedScene.id != scene.id)
                      .toList();
                  if (relatedScenes.isEmpty) return const SizedBox.shrink();

                  return _buildSectionContainer(
                    context,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: context.l10n.details_more_from_performer(
                            performerName,
                          ),
                          onViewAll: () => context.push(
                            '/performers/performer/$performerId/media',
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        SizedBox(height: context.dimensions.spacingMedium),
                        SceneStrip(
                          scenes: relatedScenes,
                          queueId: PlaybackQueueIds.sceneMoreFromPerformer(
                            sceneId: scene.id,
                            performerId: performerId,
                          ),
                          onTap: (selectedScene) => context.push(
                            '/scenes/scene/${selectedScene.id}',
                            extra: true,
                          ),
                        ),
                      ],
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
        ),
      );
    }

    return sections;
  }
}

class _AddMarkerDialog extends StatefulWidget {
  const _AddMarkerDialog({required this.cancelLabel});

  final String cancelLabel;

  @override
  State<_AddMarkerDialog> createState() => _AddMarkerDialogState();
}

class _AddMarkerDialogState extends State<_AddMarkerDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.add_location_alt_rounded),
      title: Text(context.l10n.scene_details_add_marker),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(labelText: context.l10n.auto_marker_name),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(context.l10n.scene_details_create_marker),
        ),
      ],
    );
  }
}

/// Keeps the inline video fixed at the top while the scene panel rises over it.
///
/// The panel rests flush under the video, which is also its lowest position,
/// and expands to [_maxPanelFraction] of the available height. Vertical drags on
/// the video or the panel handle move the panel. Dragging the content scrolls it
/// first; only a drag that continues past either end of the content moves the
/// panel. Scroll flings that reach an end do not, but releasing a drag that
/// moved the panel faster than [_ScenePanelLayoutState._minFlingVelocity]
/// springs it to its highest or lowest position; a slower release stays put.
class _ScenePanelLayout extends StatefulWidget {
  const _ScenePanelLayout({required this.video, required this.panel});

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

  @override
  void dispose() {
    _fling.dispose();
    _size.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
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
    _onPointerCancel(null);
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
                      child: widget.video(_dragPanel, _height * (1 - peek)),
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
