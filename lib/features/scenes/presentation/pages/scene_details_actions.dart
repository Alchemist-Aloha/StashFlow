part of 'scene_details_page.dart';

enum _SceneDeleteMode { metadataOnly, files }

extension _SceneDetailsActions on _SceneDetailsPageState {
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

      final headers = mediaHeadersForUrl(
        videoUrl,
        ref.read(serverUrlProvider),
        ref.read(mediaHeadersProvider),
      );

      // Determine base directory
      final bool isLinux = !kIsWeb && Platform.isLinux;
      final Directory baseDir = isLinux
          ? (await getDownloadsDirectory() ?? await getTemporaryDirectory())
          : await getTemporaryDirectory();

      final safeTitle = scene.title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final baseFileName =
          'stash_${scene.id}${safeTitle.isNotEmpty ? "_$safeTitle" : ""}';
      final tempPath = '${baseDir.path}/$baseFileName.tmp';

      final dio = mediaDio();
      final response = await dio
          .download(videoUrl, tempPath, options: Options(headers: headers))
          .whenComplete(dio.close);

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
