import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/data/preferences/one_time_tips.dart';
import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/presentation/providers/keybinds_provider.dart';
import '../../../../core/presentation/widgets/pagination_feedback.dart';
import '../../../../core/tv/android_tv_provider.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/utils/desktop_fullscreen.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../galleries/presentation/providers/gallery_details_provider.dart';
import '../../domain/entities/image.dart' as entity;
import '../providers/image_browser_context.dart';
import '../providers/image_list_provider.dart';
import '../widgets/image_neighbour_cache.dart';
import '../widgets/image_swipe_direction_dialog.dart';
import '../widgets/image_viewer_gestures.dart';
import '../widgets/image_viewer_navigation.dart';
import '../widgets/image_viewer_pager.dart';

/// Opens an image within its source browser or as a standalone deep link.
class ImageFullscreenPage extends ConsumerStatefulWidget {
  final String imageId;

  const ImageFullscreenPage({required this.imageId, super.key});

  @override
  ConsumerState<ImageFullscreenPage> createState() =>
      _ImageFullscreenPageState();
}

class _ImageFullscreenPageState extends ConsumerState<ImageFullscreenPage> {
  static const _imageFullscreenVerticalSwipeKey =
      'image_fullscreen_vertical_swipe';

  late final _navigation = ImageViewerNavigation(
    onSlideshowChanged: () => setState(() {}),
  );
  final _neighbours = ImageNeighbourCache();
  final Set<String> _pendingOCounts = {};
  Map<ShortcutActivator, VoidCallback> _keyBindings = const {};
  String? _currentImageId;
  bool _standalone = false;
  bool _desktopFullscreen = false;

  @override
  void initState() {
    super.initState();
    if (!ref.read(androidTvModeProvider)) {
      FocusManager.instance.addEarlyKeyEventHandler(_handleKeyboardShortcuts);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Mobile stays non-immersive; desktop waits for the footer toggle.
      if (mounted && kIsWeb) unawaited(_enterFullScreen());
      if (mounted) unawaited(_maybeAskSwipeDirection());
    });
  }

  /// Asks for the swipe direction the first time the viewer opens.
  Future<void> _maybeAskSwipeDirection() async {
    if (ref.read(androidTvModeProvider)) return;
    final prefs = ref.read(sharedPreferencesProvider);
    if (!OneTimeTip.imageViewer.consume(prefs)) return;
    final vertical = await showImageSwipeDirectionDialog(context);
    if (vertical == null || !mounted) return;
    await prefs.setBool(_imageFullscreenVerticalSwipeKey, vertical);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_handleKeyboardShortcuts);
    _navigation.dispose();
    _neighbours.dispose();
    _exitFullScreen();
    super.dispose();
  }

  KeyEventResult _handleKeyboardShortcuts(KeyEvent event) =>
      dispatchKeybindEvent(event, _keyBindings);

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

  void _publishSelection(
    List<entity.Image> items,
    int index,
    Map<String, String> headers,
  ) {
    ref
        .read(imageFullscreenCurrentIdProvider.notifier)
        .setCurrent(items[index].id);
    _neighbours.update(context, ref, items, index, headers);
  }

  void _handlePageChanged(
    int index,
    List<entity.Image> items,
    Map<String, String> headers,
  ) {
    if (index < 0 || index >= items.length) return;
    setState(() {
      _currentImageId = items[index].id;
      _navigation.pageChanged(index);
    });
    _publishSelection(items, index, headers);

    if (!_standalone && index >= items.length - 5) {
      unawaited(
        loadNextPageWithFeedback(
          context,
          () => ref.read(imageListProvider.notifier).fetchNextPage(),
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

  Widget _statusPage(String message) {
    _navigation.stopSlideshow();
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
            (!_navigation.initialized &&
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
        final selectedId = _currentImageId ?? widget.imageId;
        final index = _navigation.index;
        final selectedIndex =
            index < items.length && items[index].id == selectedId
            ? index
            : items.indexWhere((image) => image.id == selectedId);
        if (selectedIndex == -1) {
          return _statusPage(
            context.l10n.common_not_found(context.l10n.images_title),
          );
        }
        if (_navigation.sync(
          selectedIndex,
          items.length,
          disableAnimations: MediaQuery.disableAnimationsOf(context),
        )) {
          _currentImageId = selectedId;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted ||
                _currentImageId != selectedId ||
                _navigation.index != selectedIndex) {
              return;
            }
            _publishSelection(items, selectedIndex, headers);
          });
        }

        final toggleFullscreen = _isDesktop ? _toggleDesktopFullscreen : null;
        _keyBindings = _navigation.shortcuts(
          keybinds,
          close: () => context.pop(),
          toggleFullscreen: toggleFullscreen,
        );

        final image = items[selectedIndex];
        final totalItemCount =
            galleryDetailsAsync?.maybeWhen(
              data: (gallery) => gallery.imageCount ?? items.length,
              orElse: () => items.length,
            ) ??
            items.length;
        return Scaffold(
          backgroundColor: Colors.black,
          body: ImageViewerGestures(
            image: image,
            navigation: _navigation,
            totalItemCount: totalItemCount,
            incrementingOCount: _pendingOCounts.contains(image.id),
            onIncrementOCount: () => _incrementOCount(image),
            desktopFullscreen: _desktopFullscreen,
            onToggleFullscreen: toggleFullscreen,
            mediaBuilder: (insets, toggleOverlays, onControlPointerDown) =>
                ImageViewerPager(
                  items: items,
                  headers: headers,
                  navigation: _navigation,
                  scrollDirection: useVerticalSwipe
                      ? Axis.vertical
                      : Axis.horizontal,
                  controlsInsets: insets,
                  onPageChanged: (index) =>
                      _handlePageChanged(index, items, headers),
                  onToggleOverlays: toggleOverlays,
                  onControlPointerDown: onControlPointerDown,
                ),
          ),
        );
      },
    );
  }
}
