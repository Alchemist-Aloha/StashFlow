import '../../../../core/data/preferences/one_time_tips.dart';
import '../widgets/image_swipe_direction_dialog.dart';

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/presentation/providers/keybinds_provider.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/marquee_text.dart';
import '../../../../core/presentation/widgets/pagination_feedback.dart';
import '../../../../core/presentation/widgets/rating_control.dart';
import '../../../playback/presentation/widgets/video_controls/video_playback_controls.dart'
    show playerEdgeGradient, playerOverlayButtonStyle;
import '../../../playback/presentation/widgets/video_controls/video_progress_bar.dart'
    show PlayerCounterPill, playerProgressSliderTheme;
import '../../../../core/tv/android_tv_provider.dart';
import '../../../../core/tv/tv_directional_slider.dart';
import '../../../../core/tv/tv_key_handler.dart';
import '../../../../core/tv/tv_quick_menu.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/utils/desktop_fullscreen.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../galleries/presentation/providers/gallery_details_provider.dart';
import '../../../galleries/presentation/providers/gallery_list_provider.dart';
import '../../domain/entities/image.dart' as entity;
import '../providers/image_list_provider.dart';
import '../providers/image_browser_context.dart';
import '../widgets/image_details_bottom_sheet.dart';
import '../widgets/image_clip_player.dart';
import '../widgets/zoomable_image.dart';
import '../../../../core/presentation/widgets/stash_image.dart';
import '../../../../core/utils/gal_error_message.dart';

enum _SlideshowDirection { forward, backward }

enum _RatingTarget { image, gallery }

class ImageFullscreenPage extends ConsumerStatefulWidget {
  final String imageId;

  const ImageFullscreenPage({required this.imageId, super.key});

  @override
  ConsumerState<ImageFullscreenPage> createState() =>
      _ImageFullscreenPageState();
}

class _ImageFullscreenPageState extends ConsumerState<ImageFullscreenPage> {
  static const _ratingTargetGalleryKey = 'image_rating_target_gallery';
  static const _imageFullscreenVerticalSwipeKey =
      'image_fullscreen_vertical_swipe';
  static const _manualNavigationTransition = Duration(milliseconds: 180);

  late PageController _pageController;
  // Locks the pager while this image is zoomed; its edge drags page instead.
  String? _zoomedImageId;
  // Bumped by a failed image's retry so its provider and widget reload.
  final Map<String, int> _imageRetries = {};
  // Listeners pin the previous and next images decoded, beyond the image
  // cache's byte budget, so paging either way shows them without a decode.
  final Map<String, (ImageStream, ImageStreamListener)> _decodedNeighbours = {};

  /// RGBA bytes the pinned neighbours may hold together (about two 8 MP
  /// images); unknown dimensions count as zero.
  static const _neighbourDecodeBudgetBytes = 64 * 1024 * 1024;
  Timer? _slideshowTimer;
  final _keyboardFocusNode = FocusNode(debugLabel: 'image_keyboard_shortcuts');
  FocusNode? _tvHeaderFocusNode;
  FocusNode? _tvFooterFocusNode;
  Map<ShortcutActivator, VoidCallback> _keyBindings = const {};
  int _currentIndex = 0;
  String? _currentImageId;
  bool _standalone = false;
  // Repeated manual input advances from its destination while the page is moving.
  int? _manualNavigationTarget;
  int _manualNavigationRevision = 0;
  bool _initialPageSet = false;
  bool _showOverlays = true;
  int? _scrubIndex;
  final Set<String> _pendingOCounts = {};
  // Desktop opens windowed; the header button owns window fullscreen.
  bool _desktopFullscreen = false;
  bool _isSlideshowPlaying = false;
  Duration _slideshowInterval = const Duration(seconds: 3);
  Duration _slideshowTransition = const Duration(milliseconds: 380);
  bool _slideshowLoop = true;
  _SlideshowDirection _slideshowDirection = _SlideshowDirection.forward;
  Offset? _pointerDownPosition;
  DateTime? _pointerDownTime;
  bool _ignoreNextOverlayToggle = false;
  final _headerKey = GlobalKey();
  final _footerKey = GlobalKey();
  EdgeInsets _chromeInsets = EdgeInsets.zero;
  final TvKeyPressTracker _tvKeyTracker = TvKeyPressTracker();
  VoidCallback? _unregisterTvLongBack;
  entity.Image? _tvCurrentImage;
  int _tvItemCount = 0;

  void _measureChrome() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final header = _headerKey.currentContext?.findRenderObject();
      final footer = _footerKey.currentContext?.findRenderObject();
      if (header is! RenderBox ||
          !header.hasSize ||
          footer is! RenderBox ||
          !footer.hasSize) {
        return;
      }
      final insets = EdgeInsets.only(
        top: header.size.height,
        bottom: footer.size.height,
      );
      if (insets != _chromeInsets) {
        setState(() => _chromeInsets = insets);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    if (ref.read(androidTvModeProvider)) {
      _showOverlays = false;
      _tvHeaderFocusNode = FocusNode(debugLabel: 'image_header_rating');
      _tvFooterFocusNode = FocusNode(debugLabel: 'image_slideshow');
      _unregisterTvLongBack = AndroidTvPlatform.registerLongBackHandler(
        _handleTvLongBack,
      );
    } else {
      FocusManager.instance.addEarlyKeyEventHandler(_handleKeyboardShortcuts);
    }
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Mobile stays non-immersive; desktop waits for the header toggle.
      if (mounted && kIsWeb) unawaited(_enterFullScreen());
      unawaited(_maybeAskSwipeDirection());
    });
  }

  /// Asks for the swipe direction the first time the viewer opens.
  Future<void> _maybeAskSwipeDirection() async {
    if (ref.read(androidTvModeProvider)) return;
    final prefs = ref.read(sharedPreferencesProvider);
    if (!mounted || !OneTimeTip.imageViewer.consume(prefs)) return;
    final vertical = await showImageSwipeDirectionDialog(context);
    if (vertical == null || !mounted) return;
    await prefs.setBool(_imageFullscreenVerticalSwipeKey, vertical);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_handleKeyboardShortcuts);
    _unregisterTvLongBack?.call();
    _tvKeyTracker.dispose();
    _stopSlideshow();
    _keyboardFocusNode.dispose();
    _tvHeaderFocusNode?.dispose();
    _tvFooterFocusNode?.dispose();
    _pageController.dispose();
    _releaseDecodedNeighbours((_) => true);
    _exitFullScreen();
    super.dispose();
  }

  void _jumpRelativeImages(int delta) {
    if (!_pageController.hasClients || _tvItemCount <= 0) return;
    final current = _manualNavigationTarget ?? _currentIndex;
    final target = (current + delta).clamp(0, _tvItemCount - 1);
    if (target == current) return;
    unawaited(_animateManualNavigation(target));
  }

  bool _handleTvLongBack() {
    if (!mounted || !_keyboardFocusNode.hasFocus) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    _openTvImageQuickMenu();
    return true;
  }

  void _openTvImageQuickMenu() {
    _tvKeyTracker.cancelAll();
    final image = _tvCurrentImage;
    final itemCount = _tvItemCount;
    unawaited(
      showTvQuickMenu(
        context,
        title: image == null
            ? context.l10n.tv_quick_menu
            : ImageDetailsContent.displayTitle(image),
        actions: [
          TvQuickAction(
            icon: _isSlideshowPlaying
                ? Icons.stop_rounded
                : Icons.slideshow_rounded,
            label: context.l10n.tv_toggle_slideshow,
            highlighted: _isSlideshowPlaying,
            onSelected: () => unawaited(_toggleSlideshow(itemCount)),
          ),
          if (image != null) ...[
            TvQuickAction(
              icon: Icons.star_rounded,
              label: context.l10n.common_rate,
              onSelected: () => unawaited(_showRatingDialog(image)),
            ),
            TvQuickAction(
              icon: Icons.water_drop_outlined,
              label: '${context.l10n.sort_o_count} (${image.oCounter})',
              onSelected: () => unawaited(_incrementOCount(image)),
            ),
            TvQuickAction(
              icon: Icons.info_outline_rounded,
              label: context.l10n.common_details,
              onSelected: () =>
                  unawaited(ImageDetailsBottomSheet.show(context, image)),
            ),
          ],
          TvQuickAction(
            icon: Icons.close_rounded,
            label: context.l10n.common_close,
            onSelected: () {
              if (context.canPop()) context.pop();
            },
          ),
        ],
      ),
    );
  }

  KeyEventResult _handleKeyboardShortcuts(KeyEvent event) =>
      dispatchKeybindEvent(event, _keyBindings);

  late final _tvBindings = {
    TvRemoteButton.left: TvButtonBinding(
      onShortPress: _goToPreviousImage,
      onLongPress: () => _jumpRelativeImages(-5),
      onLongPressTick: (_) => _jumpRelativeImages(-5),
    ),
    TvRemoteButton.right: TvButtonBinding(
      onShortPress: () => _goToNextImage(_tvItemCount),
      onLongPress: () => _jumpRelativeImages(5),
      onLongPressTick: (_) => _jumpRelativeImages(5),
    ),
    TvRemoteButton.up: TvButtonBinding(
      onShortPress: () => _setOverlaysVisible(true, focusHeader: true),
      onLongPressEnd: () {
        final image = _tvCurrentImage;
        if (image != null) {
          _tvKeyTracker.cancelAll();
          unawaited(ImageDetailsBottomSheet.show(context, image));
        }
      },
    ),
    TvRemoteButton.down: TvButtonBinding(
      onShortPress: () => _setOverlaysVisible(true),
      onLongPressEnd: () => unawaited(_toggleSlideshow(_tvItemCount)),
    ),
    TvRemoteButton.confirm: TvButtonBinding(
      onShortPress: () => _setOverlaysVisible(true),
      // Release before moving focus to the menu so repeats cannot select it.
      onLongPressEnd: _openTvImageQuickMenu,
    ),
  };

  KeyEventResult _handleTvKeyEvent(FocusNode node, KeyEvent event) {
    if (_showOverlays) return KeyEventResult.ignored;
    return _tvKeyTracker.handleKeyEvent(event, _tvBindings);
  }

  static bool get _isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> _enterFullScreen() async {
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'enterFullScreen',
        error,
        stackTrace,
        source: 'image_fullscreen_page',
      );
    }
  }

  Future<void> _toggleDesktopFullscreen() async {
    final enter = !_desktopFullscreen;
    setState(() => _desktopFullscreen = enter);
    try {
      if (enter) {
        await DesktopFullscreen.instance.enter();
      } else {
        await DesktopFullscreen.instance.exit();
      }
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'toggleDesktopFullscreen',
        error,
        stackTrace,
        source: 'image_fullscreen_page',
      );
    }
  }

  void _exitFullScreen() {
    unawaited(_performExitFullScreen(exitDesktop: _desktopFullscreen));
  }

  Future<void> _performExitFullScreen({required bool exitDesktop}) async {
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.add(
        'ImageFullscreenPage: error restoring system UI: '
        '$error\n$stackTrace',
        source: 'ImageFullscreenPage',
      );
    }

    if (exitDesktop) {
      try {
        await DesktopFullscreen.instance.exit();
      } on Exception catch (error, stackTrace) {
        AppLogStore.instance.add(
          'ImageFullscreenPage: error exiting fullscreen: '
          '$error\n$stackTrace',
          source: 'ImageFullscreenPage',
        );
      }
    }
  }

  void _toggleOverlays() => _setOverlaysVisible(!_showOverlays);

  void _setOverlaysVisible(bool visible, {bool focusHeader = false}) {
    setState(() => _showOverlays = visible);
    if (_tvFooterFocusNode == null) return;

    _tvKeyTracker.cancelAll();
    final target = !visible
        ? _keyboardFocusNode
        : focusHeader
        ? _tvHeaderFocusNode
        : _tvFooterFocusNode;
    // FocusNode defers the request until the newly shown control is attached.
    target?.requestFocus();
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_tvFooterFocusNode == null || !_showOverlays) {
      _keyboardFocusNode.requestFocus();
    }
    _pointerDownPosition = event.position;
    _pointerDownTime = DateTime.now();
  }

  void _onPointerUp(PointerUpEvent event) {
    if (_ignoreNextOverlayToggle) {
      _ignoreNextOverlayToggle = false;
      return;
    }

    final downPos = _pointerDownPosition;
    final downTime = _pointerDownTime;
    _pointerDownPosition = null;
    _pointerDownTime = null;

    if (downPos == null || downTime == null) return;

    final movedDistance = (event.position - downPos).distance;
    final elapsed = DateTime.now().difference(downTime);

    // Use pointer events instead of a GestureDetector so swipe gestures
    // are not forced to compete with an extra tap recognizer.
    if (elapsed <= const Duration(milliseconds: 220) && movedDistance < 10) {
      _toggleOverlays();
    }
  }

  void _onOverlayPointerDown(PointerDownEvent event) {
    // Mark the next pointer-up as consumed so overlay control taps do not
    // toggle UI chrome visibility.
    _ignoreNextOverlayToggle = true;
    _pointerDownPosition = null;
    _pointerDownTime = null;
  }

  void _handlePageChanged(
    int index,
    List<entity.Image> items,
    Map<String, String> headers,
  ) {
    if (index < 0 || index >= items.length) return;
    _currentImageId = items[index].id;
    _zoomedImageId = null;
    ref
        .read(imageFullscreenCurrentIdProvider.notifier)
        .setCurrent(items[index].id);
    setState(() => _currentIndex = index);
    _warmAdjacentFiles(items, index, headers);

    if (!_standalone && index >= items.length - 5) {
      unawaited(
        loadNextPageWithFeedback(
          context,
          () => ref.read(imageListProvider.notifier).fetchNextPage(),
        ),
      );
    }
  }

  void _stopSlideshow() {
    _slideshowTimer?.cancel();
    _slideshowTimer = null;
    if (_isSlideshowPlaying && mounted) {
      setState(() => _isSlideshowPlaying = false);
    }
  }

  void _advanceSlideshow(int itemCount) {
    if (!_isSlideshowPlaying || !_pageController.hasClients || !mounted) return;
    // Let an in-flight manual transition finish before the next slideshow tick.
    if (_manualNavigationTarget != null) return;
    if (itemCount <= 1) {
      _stopSlideshow();
      return;
    }

    final delta = _slideshowDirection == _SlideshowDirection.forward ? 1 : -1;
    var targetIndex = _currentIndex + delta;

    if (targetIndex < 0 || targetIndex >= itemCount) {
      if (!_slideshowLoop) {
        _stopSlideshow();
        return;
      }
      targetIndex = _slideshowDirection == _SlideshowDirection.forward
          ? 0
          : itemCount - 1;
    }

    unawaited(
      _pageController.animateToPage(
        targetIndex,
        duration: _slideshowTransition,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  void _startSlideshow(int itemCount) {
    if (itemCount <= 1) return;

    _slideshowTimer?.cancel();
    setState(() => _isSlideshowPlaying = true);
    _slideshowTimer = Timer.periodic(_slideshowInterval, (_) {
      _advanceSlideshow(itemCount);
    });
  }

  void _clearManualNavigationTarget() {
    _manualNavigationTarget = null;
    _manualNavigationRevision++;
  }

  Future<void> _animateManualNavigation(int targetIndex) async {
    _manualNavigationTarget = targetIndex;
    final revision = ++_manualNavigationRevision;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(targetIndex);
      _clearManualNavigationTarget();
      return;
    }
    await _pageController.animateToPage(
      targetIndex,
      duration: _manualNavigationTransition,
      curve: Curves.easeOutCubic,
    );
    // A superseded animation also completes; it must not clear a newer target.
    if (mounted && revision == _manualNavigationRevision) {
      _clearManualNavigationTarget();
    }
  }

  void _goToPreviousImage() {
    if (!_pageController.hasClients) return;
    final index = _manualNavigationTarget ?? _currentIndex;
    if (index <= 0) return;
    unawaited(_animateManualNavigation(index - 1));
  }

  void _goToNextImage(int itemCount) {
    if (!_pageController.hasClients || itemCount <= 0) return;
    final index = _manualNavigationTarget ?? _currentIndex;
    if (index >= itemCount - 1) return;
    unawaited(_animateManualNavigation(index + 1));
  }

  void _goToFirstImage() {
    if (!_pageController.hasClients) return;
    _clearManualNavigationTarget();
    _pageController.jumpToPage(0);
  }

  void _goToLastImage(int itemCount) {
    if (!_pageController.hasClients || itemCount <= 0) return;
    final lastIndex = itemCount - 1;
    _clearManualNavigationTarget();
    _pageController.jumpToPage(lastIndex);
  }

  Future<void> _saveImageToGallery(entity.Image? image) async {
    if (image == null) return;

    final imageUrl = image.paths.image ?? image.paths.preview;
    if (imageUrl == null || imageUrl.isEmpty) return;

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.saving_image),
        duration: const Duration(seconds: 1),
      ),
    );

    try {
      if (kIsWeb) return;
      final headers = ref.read(mediaHeadersProvider);

      final bool isLinux = Platform.isLinux;
      final Directory baseDir = isLinux
          ? (await getDownloadsDirectory() ?? await getTemporaryDirectory())
          : await getTemporaryDirectory();

      debugPrint('Saving image from URL: $imageUrl');
      final response = await Dio().get<List<int>>(
        imageUrl,
        options: Options(headers: headers, responseType: ResponseType.bytes),
      );

      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw Exception('Failed to download image bytes: empty response');
      }
      final contentType = response.headers.value('content-type');
      debugPrint(
        'Downloaded ${bytes.length} bytes, Content-Type: $contentType',
      );

      // Determine extension from Content-Type
      String extension = image.isClip
          ? image.files.first.path.split('.').last.toLowerCase()
          : (image.isGif ? 'gif' : 'jpg');
      if (!RegExp(r'^[a-z0-9]{1,10}$').hasMatch(extension)) {
        extension = image.isClip ? 'mp4' : 'jpg';
      }
      if (contentType != null) {
        if (contentType.contains('video/mp4')) {
          extension = 'mp4';
        } else if (contentType.contains('video/webm')) {
          extension = 'webm';
        } else if (contentType.contains('webp')) {
          extension = 'webp';
        } else if (contentType.contains('png')) {
          extension = 'png';
        } else if (contentType.contains('gif')) {
          extension = 'gif';
        } else if (contentType.contains('jpeg') ||
            contentType.contains('jpg')) {
          extension = 'jpg';
        }
      }

      final name = 'stash_${image.id}.$extension';
      final savePath = '${baseDir.path}/$name';
      final file = File(savePath);
      await file.writeAsBytes(bytes);

      if (isLinux) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.common_saved_to(savePath)),
              action: SnackBarAction(
                label: context.l10n.common_show,
                onPressed: () => launchUrl(Uri.file(baseDir.path)),
              ),
            ),
          );
        }
        return;
      }

      // Check photo-library permission on platforms supported by Gal.
      bool hasPermission = await Gal.hasPermission(toAlbum: true);
      debugPrint('Gal.hasPermission(toAlbum: true): $hasPermission');
      if (!hasPermission) {
        hasPermission = await Gal.requestPermission(toAlbum: true);
        debugPrint('Gal.requestPermission(toAlbum: true): $hasPermission');
      }

      if (!hasPermission) {
        throw Exception('Gallery access denied');
      }

      try {
        debugPrint('Saving to gallery via putImage: $savePath');
        if (image.isClip) {
          await Gal.putVideo(savePath, album: 'StashFlow');
        } else {
          await Gal.putImage(savePath, album: 'StashFlow');
        }
      } finally {
        if (await file.exists()) {
          await file.delete();
          debugPrint('Cleaned up temporary file: $savePath');
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.saved_to_album)));
      }
    } on GalException catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'saveImageToGallery',
        e,
        stackTrace,
        source: 'image_fullscreen_page',
      );
      final message = galErrorMessage(e.type);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.gallery_error(message))),
        );
      }
    } on Exception catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'saveImageToGallery',
        e,
        stackTrace,
        source: 'image_fullscreen_page',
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

  Future<void> _toggleSlideshow(int itemCount) async {
    if (_isSlideshowPlaying) {
      _stopSlideshow();
      return;
    }

    if (itemCount <= 1) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.images_slideshow_need_two)),
      );
      return;
    }

    double intervalSeconds = _slideshowInterval.inMilliseconds / 1000;
    double transitionMs = _slideshowTransition.inMilliseconds.toDouble();
    bool loop = _slideshowLoop;
    _SlideshowDirection direction = _slideshowDirection;

    final shouldStart = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(context.l10n.images_slideshow_start_title),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.images_slideshow_interval(intervalSeconds),
                    ),
                    TvDirectionalSlider(
                      child: Slider(
                        value: intervalSeconds,
                        min: 1,
                        max: 15,
                        divisions: 28,
                        label: context.l10n.images_slideshow_interval(
                          intervalSeconds,
                        ),
                        onChanged: (v) {
                          setDialogState(() => intervalSeconds = v);
                        },
                      ),
                    ),
                    SizedBox(height: context.dimensions.spacingSmall),
                    Text(
                      context.l10n.images_slideshow_transition_ms(
                        transitionMs.round(),
                      ),
                    ),
                    TvDirectionalSlider(
                      child: Slider(
                        value: transitionMs,
                        min: 120,
                        max: 1400,
                        divisions: 32,
                        label: context.l10n.images_slideshow_transition_ms(
                          transitionMs.round(),
                        ),
                        onChanged: (v) {
                          setDialogState(() => transitionMs = v);
                        },
                      ),
                    ),
                    SizedBox(height: context.dimensions.spacingSmall),
                    SegmentedButton<_SlideshowDirection>(
                      segments: [
                        ButtonSegment<_SlideshowDirection>(
                          value: _SlideshowDirection.forward,
                          label: Text(context.l10n.common_forward),
                          icon: Icon(Icons.arrow_downward_rounded),
                        ),
                        ButtonSegment<_SlideshowDirection>(
                          value: _SlideshowDirection.backward,
                          label: Text(context.l10n.common_backward),
                          icon: Icon(Icons.arrow_upward_rounded),
                        ),
                      ],
                      selected: <_SlideshowDirection>{direction},
                      onSelectionChanged: (selection) {
                        setDialogState(() => direction = selection.first);
                      },
                    ),
                    SizedBox(height: context.dimensions.spacingSmall),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.l10n.images_slideshow_loop_title),
                      value: loop,
                      onChanged: (v) {
                        setDialogState(() => loop = v);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(context.l10n.common_cancel),
                ),
                FilledButton.icon(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(context.l10n.common_start),
                ),
              ],
            );
          },
        );
      },
    );

    if (shouldStart != true || !mounted) return;

    setState(() {
      _slideshowInterval = Duration(
        milliseconds: (intervalSeconds * 1000).round(),
      );
      _slideshowTransition = Duration(milliseconds: transitionMs.round());
      _slideshowLoop = loop;
      _slideshowDirection = direction;
    });
    _startSlideshow(itemCount);
  }

  Future<void> _showRatingDialog(entity.Image image) async {
    // Rating dialog supports both image-level and gallery-level rating updates.
    // The last chosen target is persisted so repeated rating workflows are fast.
    final prefs = ref.read(sharedPreferencesProvider);
    final galleryId = ref.read(imageFilterStateProvider).galleryId;
    final canRateGallery = galleryId != null;

    var target =
        (prefs.getBool(_ratingTargetGalleryKey) ?? false) && canRateGallery
        ? _RatingTarget.gallery
        : _RatingTarget.image;
    var rating = image.rating100 ?? 0;

    if (target == _RatingTarget.gallery && galleryId != null) {
      try {
        final gallery = await ref
            .read(galleryRepositoryProvider)
            .getGalleryById(galleryId, refresh: true);
        rating = gallery.rating100 ?? 0;
      } on Exception catch (error, stackTrace) {
        AppLogStore.instance.addError(
          'showRatingDialog',
          error,
          stackTrace,
          source: 'image_fullscreen_page',
        );
        rating = 0;
      }
    }

    if (!mounted) return;

    final result = await showDialog<(_RatingTarget, int)>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              scrollable: true,
              title: Text(context.l10n.common_rate),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<_RatingTarget>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment<_RatingTarget>(
                        value: _RatingTarget.image,
                        icon: Icon(Icons.image_outlined),
                        label: Text(context.l10n.common_image),
                      ),
                      ButtonSegment<_RatingTarget>(
                        value: _RatingTarget.gallery,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(context.l10n.common_gallery),
                        enabled: canRateGallery,
                      ),
                    ],
                    selected: <_RatingTarget>{target},
                    onSelectionChanged: (selection) async {
                      final nextTarget = selection.first;
                      var nextRating = image.rating100 ?? 0;

                      if (nextTarget == _RatingTarget.gallery &&
                          galleryId != null) {
                        try {
                          final gallery = await ref
                              .read(galleryRepositoryProvider)
                              .getGalleryById(galleryId, refresh: true);
                          nextRating = gallery.rating100 ?? 0;
                        } on Exception catch (error, stackTrace) {
                          AppLogStore.instance.addError(
                            'showRatingDialog',
                            error,
                            stackTrace,
                            source: 'image_fullscreen_page',
                          );
                          nextRating = 0;
                        }
                      }

                      if (!dialogContext.mounted) return;
                      setDialogState(() {
                        target = nextTarget;
                        rating = nextRating;
                      });
                    },
                  ),
                  if (!canRateGallery) ...[
                    SizedBox(height: context.dimensions.spacingSmall),
                    Text(
                      context.l10n.images_gallery_rating_unavailable,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  SizedBox(height: context.dimensions.spacingMedium),
                  RatingPicker(
                    rating100: rating,
                    onChanged: (value) {
                      setDialogState(() => rating = value);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(context.l10n.common_cancel),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop((target, rating));
                  },
                  child: Text(context.l10n.common_apply),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null || !mounted) return;

    final selectedTarget = result.$1;
    final selectedRating = result.$2;
    await prefs.setBool(
      _ratingTargetGalleryKey,
      selectedTarget == _RatingTarget.gallery,
    );

    try {
      if (selectedTarget == _RatingTarget.image) {
        await ref
            .read(imageChangedProvider.notifier)
            .updateRating(image, selectedRating);
      } else {
        if (galleryId == null) {
          throw Exception('No gallery context available.');
        }
        final repository = ref.read(galleryRepositoryProvider);
        await repository.updateGalleryRating(galleryId, selectedRating);
        final updatedGallery = await repository.getGalleryById(
          galleryId,
          refresh: true,
        );
        if (!mounted) return;
        ref
            .read(galleryListProvider.notifier)
            .updateGalleryInList(updatedGallery);
        ref.invalidate(galleryDetailsProvider(galleryId));
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            selectedTarget == _RatingTarget.image
                ? context.l10n.image_rating_updated
                : context.l10n.gallery_rating_updated,
          ),
        ),
      );
    } on Exception catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'showRatingDialog',
        e,
        stackTrace,
        source: 'image_fullscreen_page',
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

  Future<void> _incrementOCount(entity.Image image) async {
    if (!_pendingOCounts.add(image.id)) return;
    setState(() {});
    try {
      await ref.read(imageChangedProvider.notifier).incrementOCounter(image);
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'incrementImageOCounter',
        error,
        stackTrace,
        source: 'image_fullscreen_page',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.details_failed_increment_o_count(error.toString()),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _pendingOCounts.remove(image.id));
    }
  }

  void _warmAdjacentFiles(
    List<entity.Image> items,
    int index,
    Map<String, String> headers,
  ) {
    _keepNeighboursDecoded(items, index, headers);
    if (kIsWeb) return;

    // Warm raw files on disk; only the direct neighbours are decoded.
    for (final i in [index + 1, index + 2, index - 1]) {
      if (i < 0 || i >= items.length || items[i].isClip) continue;
      final url = items[i].paths.image ?? items[i].paths.preview;
      if (url == null || url.isEmpty) continue;
      StashImage.cacheManager
          .getFileStream(url, headers: headers)
          .drain<void>()
          .ignore();
    }
  }

  void _keepNeighboursDecoded(
    List<entity.Image> items,
    int index,
    Map<String, String> headers,
  ) {
    // Next before previous, so forward paging wins when the budget is tight.
    // Neighbours that do not fit stay warm on disk and decode on arrival.
    var budget = _neighbourDecodeBudgetBytes;
    final wanted = <String>{};
    for (final i in [index + 1, index - 1]) {
      if (i < 0 || i >= items.length || items[i].isClip) continue;
      final url = items[i].paths.image ?? items[i].paths.preview;
      if (url == null || url.isEmpty) continue;
      final file = items[i].files.firstOrNull;
      final bytes = file == null ? 0 : file.width * file.height * 4;
      if (bytes > budget) continue;
      budget -= bytes;
      wanted.add(url);
    }
    // Pin new neighbours before releasing old ones: the page just left is
    // still mounted, so its decoded image is reused as the new previous.
    final configuration = createLocalImageConfiguration(context);
    for (final url in wanted) {
      if (_decodedNeighbours.containsKey(url)) continue;
      final stream = StashImage.provider(
        ref,
        url,
        headers: headers,
      ).resolve(configuration);
      // The visible page reports load errors; this listener only pins.
      final listener = ImageStreamListener((_, _) {}, onError: (_, _) {});
      stream.addListener(listener);
      _decodedNeighbours[url] = (stream, listener);
    }
    _releaseDecodedNeighbours((url) => !wanted.contains(url));
  }

  void _releaseDecodedNeighbours(bool Function(String url) test) {
    _decodedNeighbours.removeWhere((url, entry) {
      if (!test(url)) return false;
      entry.$1.removeListener(entry.$2);
      return true;
    });
  }

  Future<void> _retryImage(
    String imageId,
    String url,
    Map<String, String> headers,
  ) async {
    // Drop the failed entry from memory and any partial file from disk.
    await StashImage.provider(ref, url, headers: headers).evict();
    if (!kIsWeb) {
      await StashImage.cacheManager.removeFile(url).catchError((_) {});
    }
    if (!mounted) return;
    setState(() => _imageRetries[imageId] = (_imageRetries[imageId] ?? 0) + 1);
  }

  Widget _buildImageError(BuildContext context, VoidCallback onRetry) {
    return Center(
      child: Semantics(
        button: true,
        label: context.l10n.failed_to_load_tap_to_retry,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onRetry,
            borderRadius: BorderRadius.circular(
              context.dimensions.spacingMedium,
            ),
            child: Padding(
              padding: EdgeInsets.all(context.dimensions.spacingLarge),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.broken_image,
                    color: Colors.white54,
                    size: 64 * context.dimensions.fontSizeFactor,
                  ),
                  SizedBox(height: context.dimensions.spacingMedium),
                  Text(
                    context.l10n.failed_to_load_tap_to_retry,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Lays media chrome over the shared player scrim. The scrim ignores
  /// pointers so swipes that start on it still reach the pager.
  Widget _overScrim({
    required Key key,
    required bool atBottom,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    // The fade paints past the chrome so measured clip insets stay tight.
    const fade = 32.0;
    return Stack(
      key: key,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: atBottom ? -fade : 0,
          bottom: atBottom ? 0 : -fade,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: playerEdgeGradient(atBottom: atBottom),
              ),
            ),
          ),
        ),
        // Chrome sits on the dark scrim in every theme, so text stays white.
        Theme(
          data: theme.copyWith(
            textTheme: theme.textTheme.apply(
              bodyColor: Colors.white,
              displayColor: Colors.white,
            ),
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildOverlayHeader(
    BuildContext context,
    entity.Image? currentImage,
    String displayTitle,
  ) {
    final dims = context.dimensions;
    final buttonStyle = playerOverlayButtonStyle(context);

    return _overScrim(
      key: const Key('image_viewer_header'),
      atBottom: false,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.all(dims.spacingSmall),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _onOverlayPointerDown,
            child: Row(
              children: [
                IconButton(
                  style: buttonStyle,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.pop(),
                  tooltip: context.l10n.common_back,
                ),
                SizedBox(width: dims.spacingSmall),
                Expanded(
                  child: MarqueeText(
                    text: displayTitle,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontSize: context.fontSizes.body,
                      fontWeight: FontWeight.bold,
                      shadows: const [
                        Shadow(
                          blurRadius: 4,
                          color: Colors.black54,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: dims.spacingSmall),
                RatingButton(
                  key: const Key('image_rate_button'),
                  focusNode: _tvHeaderFocusNode,
                  rating100: currentImage?.rating100,
                  style: buttonStyle,
                  onPressed: currentImage == null
                      ? null
                      : () => _showRatingDialog(currentImage),
                ),
                IconButton(
                  key: const Key('image_o_count_button'),
                  tooltip: context.l10n.sort_o_count,
                  style: buttonStyle,
                  onPressed:
                      currentImage == null ||
                          _pendingOCounts.contains(currentImage.id)
                      ? null
                      : () => _incrementOCount(currentImage),
                  icon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.water_drop_outlined,
                        size: 24 * dims.fontSizeFactor,
                      ),
                      SizedBox(width: dims.spacingSmall / 2),
                      Text(
                        (currentImage?.oCounter ?? 0).toString(),
                        style: context.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Jumps straight to a scrubbed position, clamped to the loaded items.
  // shortcut: positions past the loaded page land on the last loaded image,
  // whose arrival fetches the next page; jump further once pages load on demand.
  void _jumpToImage(int index, int loadedItemCount) {
    if (!_pageController.hasClients || loadedItemCount <= 0) return;
    _clearManualNavigationTarget();
    _pageController.jumpToPage(index.clamp(0, loadedItemCount - 1));
  }

  Widget _buildOverlayFooter(
    BuildContext context,
    entity.Image? currentImage,
    int loadedItemCount,
    int totalItemCount,
  ) {
    final canGoPrevious = _currentIndex > 0;
    final canGoNext = _currentIndex < loadedItemCount - 1;
    final canScrub = totalItemCount > 1;
    final maxIndex = canScrub ? totalItemCount - 1 : 1;
    final shownIndex = (_scrubIndex ?? _currentIndex).clamp(0, maxIndex);
    final buttonStyle = playerOverlayButtonStyle(context);
    // Short, wide screens fold everything into one row to leave room for the
    // media; other screens stack pills, bar and buttons like the video player.
    final viewport = MediaQuery.sizeOf(context);
    final compactFooter = viewport.height < 480 && viewport.width >= 600;
    void scrub(double value) => setState(() => _scrubIndex = value.round());

    final position = PlayerCounterPill(
      '${shownIndex + 1}',
      key: const Key('image_position_pill'),
      compact: compactFooter,
    );
    final total = PlayerCounterPill(
      '$totalItemCount',
      key: const Key('image_total_pill'),
      compact: compactFooter,
    );
    final bar = SliderTheme(
      data: playerProgressSliderTheme(context).copyWith(
        // One division per image; thousands of ticks would be noise.
        tickMarkShape: SliderTickMarkShape.noTickMark,
        showValueIndicator: ShowValueIndicator.never,
      ),
      child: TvDirectionalSlider(
        child: Slider(
          key: const Key('image_progress_bar'),
          max: maxIndex.toDouble(),
          value: shownIndex.toDouble(),
          divisions: canScrub ? maxIndex : null,
          semanticFormatterCallback: (value) =>
              '${value.round() + 1} / $totalItemCount',
          onChangeStart: canScrub ? scrub : null,
          onChanged: canScrub ? scrub : null,
          onChangeEnd: canScrub
              ? (value) {
                  setState(() => _scrubIndex = null);
                  _jumpToImage(value.round(), loadedItemCount);
                }
              : null,
        ),
      ),
    );

    final transport = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const Key('image_previous_button'),
          style: buttonStyle,
          icon: const Icon(Icons.skip_previous_rounded),
          tooltip: context.l10n.common_previous,
          onPressed: canGoPrevious ? _goToPreviousImage : null,
        ),
        IconButton(
          key: const Key('image_slideshow_button'),
          focusNode: _tvFooterFocusNode,
          style: buttonStyle,
          icon: Icon(
            _isSlideshowPlaying ? Icons.pause_rounded : Icons.slideshow_rounded,
          ),
          onPressed: () => _toggleSlideshow(loadedItemCount),
          tooltip: _isSlideshowPlaying
              ? context.l10n.common_pause
              : context.l10n.images_slideshow_start_title,
        ),
        IconButton(
          key: const Key('image_next_button'),
          style: buttonStyle,
          icon: const Icon(Icons.skip_next_rounded),
          tooltip: context.l10n.common_next,
          onPressed: canGoNext ? () => _goToNextImage(loadedItemCount) : null,
        ),
      ],
    );
    final utilities = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!kIsWeb)
          IconButton(
            key: const Key('image_download_button'),
            style: buttonStyle,
            icon: const Icon(Icons.download_rounded),
            onPressed: currentImage == null
                ? null
                : () => _saveImageToGallery(currentImage),
            tooltip: context.l10n.common_download,
          ),
        IconButton(
          key: const Key('image_info_button'),
          style: buttonStyle,
          icon: const Icon(Icons.info_outline_rounded),
          onPressed: currentImage == null
              ? null
              : () => ImageDetailsBottomSheet.show(context, currentImage),
          tooltip: context.l10n.common_details,
        ),
        if (_isDesktop)
          IconButton(
            key: const Key('image_fullscreen_toggle_button'),
            style: buttonStyle,
            icon: Icon(
              _desktopFullscreen
                  ? Icons.fullscreen_exit_rounded
                  : Icons.fullscreen_rounded,
            ),
            onPressed: _toggleDesktopFullscreen,
            tooltip: _desktopFullscreen
                ? context.l10n.common_exit_fullscreen
                : context.l10n.common_toggle_fullscreen,
          ),
      ],
    );

    final Widget content;
    if (compactFooter) {
      content = Row(
        children: [
          transport,
          position,
          Expanded(child: bar),
          total,
          utilities,
        ],
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(children: [position, const Spacer(), total]),
          ),
          const SizedBox(height: 4),
          bar,
          const SizedBox(height: 2),
          // Like the video player: transport leads, utilities trail, and the
          // row scrolls instead of overflowing at large text scales.
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [transport, utilities],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return _overScrim(
      key: const Key('image_viewer_footer'),
      atBottom: true,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _onOverlayPointerDown,
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _statusPage(String message) {
    _slideshowTimer?.cancel();
    _isSlideshowPlaying = false;
    final close = ref.read(keybindsProvider).binds[KeybindAction.closeImage];
    void closeViewer() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/galleries/images');
      }
    }

    _keyBindings = {if (close != null) close.toActivator(): closeViewer};
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: CloseButton(onPressed: closeViewer),
      ),
      body: Center(
        child: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var imagesAsync = ref.watch(imageListProvider);
    if (ref.watch(imageBrowserContextProvider) == null &&
        (_standalone ||
            (!_initialPageSet &&
                imagesAsync.hasValue &&
                !imagesAsync.value!.any(
                  (image) => image.id == widget.imageId,
                )))) {
      _standalone = true;
      imagesAsync = ref
          .watch(imageByIdProvider(widget.imageId))
          .whenData((image) => [image]);
    }
    final headers = ref.watch(mediaHeadersProvider);
    final galleryId = ref.watch(
      imageFilterStateProvider.select((value) => value.galleryId),
    );
    final galleryDetailsAsync = galleryId == null
        ? null
        : ref.watch(galleryDetailsProvider(galleryId));
    final prefs = ref.watch(sharedPreferencesProvider);
    final useVerticalSwipe =
        prefs.getBool(_imageFullscreenVerticalSwipeKey) ?? true;
    final keybinds = ref.watch(keybindsProvider);

    return imagesAsync.when(
      loading: () => const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, s) => _statusPage(context.requestErrorMessage(e)),
      data: (items) {
        final Map<ShortcutActivator, VoidCallback> bindings = {};
        for (var entry in keybinds.binds.entries) {
          final action = entry.key;
          final bind = entry.value;

          VoidCallback? callback;
          switch (action) {
            case KeybindAction.previousImage:
              callback = _goToPreviousImage;
              break;
            case KeybindAction.nextImage:
              callback = () => _goToNextImage(items.length);
              break;
            case KeybindAction.firstImage:
              callback = _goToFirstImage;
              break;
            case KeybindAction.lastImage:
              callback = () => _goToLastImage(items.length);
              break;
            case KeybindAction.closeImage:
              callback = () => context.pop();
              break;
            case KeybindAction.toggleImageFullscreen:
              if (_isDesktop) callback = _toggleDesktopFullscreen;
              break;
            default:
              break;
          }

          if (callback != null) {
            bindings[bind.toActivator()] = callback;
          }
        }

        final selectedId = _currentImageId ?? widget.imageId;
        final selectedIndex = items.indexWhere(
          (image) => image.id == selectedId,
        );
        if (selectedIndex == -1) {
          return _statusPage(
            context.l10n.common_not_found(context.l10n.images_title),
          );
        }
        if (!_initialPageSet || selectedIndex != _currentIndex) {
          _currentIndex = selectedIndex;
          _currentImageId = selectedId;
          _pageController.dispose();
          _pageController = PageController(initialPage: _currentIndex);
          _initialPageSet = true;

          // Warm initial adjacent image files.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ref
                .read(imageFullscreenCurrentIdProvider.notifier)
                .setCurrent(items[_currentIndex].id);
            _warmAdjacentFiles(items, _currentIndex, headers);
          });
        }

        _keyBindings = bindings;

        final isAndroidTv = ref.watch(androidTvModeProvider);
        final currentImage = items.isNotEmpty ? items[_currentIndex] : null;
        _tvCurrentImage = currentImage;
        _tvItemCount = items.length;
        final displayTitle = currentImage == null
            ? ''
            : ImageDetailsContent.displayTitle(currentImage);
        final totalItemCount =
            galleryDetailsAsync?.maybeWhen(
              data: (gallery) => gallery.imageCount ?? items.length,
              orElse: () => items.length,
            ) ??
            items.length;

        final scaffold = Scaffold(
          backgroundColor: Colors.black,
          body: Focus(
            key: const Key('image_keyboard_shortcuts'),
            focusNode: _keyboardFocusNode,
            autofocus: true,
            skipTraversal: isAndroidTv,
            descendantsAreTraversable: !isAndroidTv || _showOverlays,
            onKeyEvent: isAndroidTv ? _handleTvKeyEvent : null,
            onFocusChange: isAndroidTv
                ? (hasFocus) {
                    if (!hasFocus) _tvKeyTracker.cancelAll();
                  }
                : null,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final scrollDirection = useVerticalSwipe
                    ? Axis.vertical
                    : Axis.horizontal;
                if (_showOverlays) _measureChrome();
                final header = _buildOverlayHeader(
                  context,
                  currentImage,
                  displayTitle,
                );
                final footer = _buildOverlayFooter(
                  context,
                  currentImage,
                  items.length,
                  totalItemCount,
                );
                return Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: _onPointerDown,
                  onPointerUp: _onPointerUp,
                  child: NotificationListener<SizeChangedLayoutNotification>(
                    onNotification: (_) {
                      _measureChrome();
                      return false;
                    },
                    child: Stack(
                      children: [
                        Positioned.fill(
                          key: const Key('image_viewer_media'),
                          child: NotificationListener<ScrollStartNotification>(
                            onNotification: (notification) {
                              if (notification.depth == 0 &&
                                  notification.dragDetails != null) {
                                _clearManualNavigationTarget();
                              }
                              return false;
                            },
                            child: ZoomablePagerPinch(
                              child: PageView.builder(
                                controller: _pageController,
                                scrollDirection: scrollDirection,
                                itemCount: items.length,
                                physics:
                                    _zoomedImageId != null &&
                                        _zoomedImageId == _currentImageId
                                    ? const NeverScrollableScrollPhysics(
                                        parent: BouncingScrollPhysics(),
                                      )
                                    : const BouncingScrollPhysics(),
                                onPageChanged: (index) {
                                  _handlePageChanged(index, items, headers);
                                },
                                itemBuilder: (context, index) {
                                  final image = items[index];
                                  final imageUrl =
                                      image.paths.image ?? image.paths.preview;

                                  if (imageUrl == null || imageUrl.isEmpty) {
                                    return const Center(
                                      child: Icon(
                                        Icons.broken_image,
                                        color: Colors.white54,
                                        size: 64,
                                      ),
                                    );
                                  }

                                  if (image.isClip) {
                                    return index == _currentIndex
                                        ? Listener(
                                            onPointerDown:
                                                _onOverlayPointerDown,
                                            child: ImageClipPlayer(
                                              key: ValueKey((
                                                image.id,
                                                imageUrl,
                                                headers,
                                              )),
                                              url: imageUrl,
                                              onTap: _toggleOverlays,
                                              controlsInsets: _showOverlays
                                                  ? _chromeInsets
                                                  : EdgeInsets.zero,
                                            ),
                                          )
                                        : StashImage(
                                            imageUrl: image.paths.thumbnail,
                                            fit: BoxFit.contain,
                                          );
                                  }

                                  final file = image.files.firstOrNull;
                                  final retry = _imageRetries[image.id] ?? 0;
                                  return RepaintBoundary(
                                    child: ZoomableImage(
                                      key: ValueKey((image.id, retry)),
                                      pageController: _pageController,
                                      axis: scrollDirection,
                                      contentSize:
                                          file == null ||
                                              file.width <= 0 ||
                                              file.height <= 0
                                          ? null
                                          : Size(
                                              file.width.toDouble(),
                                              file.height.toDouble(),
                                            ),
                                      onZoomChanged: (zoomed) {
                                        final id = zoomed ? image.id : null;
                                        if (!zoomed &&
                                            _zoomedImageId != image.id) {
                                          return;
                                        }
                                        setState(() => _zoomedImageId = id);
                                      },
                                      child: Image(
                                        image: StashImage.provider(
                                          ref,
                                          imageUrl,
                                          headers: headers,
                                        ),
                                        excludeFromSemantics: true,
                                        fit: BoxFit.contain,
                                        gaplessPlayback: true,
                                        frameBuilder:
                                            (context, child, frame, sync) {
                                              if (frame != null || sync) {
                                                return child;
                                              }
                                              return const Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              );
                                            },
                                        errorBuilder: (context, error, stack) =>
                                            _buildImageError(
                                              context,
                                              () => _retryImage(
                                                image.id,
                                                imageUrl,
                                                headers,
                                              ),
                                            ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        if (_showOverlays) ...[
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: SizeChangedLayoutNotifier(
                              key: _headerKey,
                              child: header,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: SizeChangedLayoutNotifier(
                              key: _footerKey,
                              child: footer,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
        if (!isAndroidTv) return scaffold;
        return PopScope(
          canPop: !_showOverlays,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && _showOverlays) {
              _setOverlaysVisible(false);
            }
          },
          child: scaffold,
        );
      },
    );
  }
}
