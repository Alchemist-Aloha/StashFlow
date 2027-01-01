import 'package:flutter/gestures.dart'
    show
        DragStartBehavior,
        GestureBinding,
        PointerDeviceKind,
        PointerPanZoomStartEvent,
        PointerScrollEvent,
        PointerSignalEvent,
        VelocityTracker,
        VerticalDragGestureRecognizer;
import 'package:flutter/physics.dart' show SpringDescription, SpringSimulation;
import 'package:flutter/rendering.dart' show OverflowBoxFit, RenderWrap;
import 'package:flutter/services.dart' show HapticFeedback, HardwareKeyboard;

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

import '../../../../core/data/auth/media_download.dart';
import '../../../../core/data/graphql/graphql_client.dart';
import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/presentation/providers/desktop_capabilities_provider.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/bottom_sheet_panel_chrome.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../../../core/presentation/widgets/error_state_view.dart';
import '../../../../core/presentation/widgets/detail_page_scroll_view.dart';
import '../../../related_entities/presentation/widgets/related_entities.dart';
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
import '../../../playback/presentation/providers/playback_queue_provider.dart';
import '../../../playback/presentation/providers/player_controls_layout.dart';
import '../providers/scene_list_provider.dart';
import '../../../playback/presentation/providers/video_player_provider.dart';
import '../../../playback/presentation/widgets/video_controls/player_gesture_feedback.dart';
import 'scene_info_page.dart';
import '../../../../core/presentation/providers/detail_strip_order.dart';
import '../../../../core/presentation/providers/navigation_customization_provider.dart';
import '../../../../core/presentation/providers/layout_settings_provider.dart';
import '../../domain/entities/scene.dart';
import '../widgets/scene_performer_title.dart';
import '../scene_feedback.dart';
import '../widgets/scene_video_player.dart';
import '../widgets/scene_strip.dart';
import '../scene_navigation.dart';
import '../../../galleries/presentation/providers/gallery_details_provider.dart';
import '../../../galleries/presentation/widgets/gallery_strip.dart';
import '../../../../core/utils/gal_error_message.dart';

part 'scene_swipe_title.dart';
part 'scene_details_actions.dart';
part 'scene_panel_layout.dart';

/// A detailed view for a single scene,
///
/// This page displays:
/// * A video player ([SceneVideoPlayer]) at the top.
/// * Scene metadata (title, studio, date, performers, tags).
/// * Related media strips (scenes from the same studio, performers, etc.).
/// * Direct file information.
///
/// `ShellPage` replaces this page when playback moves on to another scene.
class SceneDetailsPage extends ConsumerStatefulWidget {
  final String sceneId;
  final bool autoPlayOnMount;

  /// Where playback starts, such as a marker, instead of the resume position.
  final Duration? startPosition;
  const SceneDetailsPage({
    required this.sceneId,
    this.autoPlayOnMount = false,
    this.startPosition,
    super.key,
  });

  @override
  ConsumerState<SceneDetailsPage> createState() => _SceneDetailsPageState();
}

class _SceneDetailsPageState extends ConsumerState<SceneDetailsPage> {
  static const _collapsedDetailsLines = 6;
  static const _collapsedTagRowsHeight = 84.0;
  static const _collapsedPerformerRows = 2;

  bool _detailsExpanded = false;
  bool _tagsExpanded = false;
  bool _performersExpanded = false;
  late bool _showTechnicalMetadata;

  final _playerKey = GlobalKey<SceneVideoPlayerState>();
  final _mainInfoKey = GlobalKey();

  /// Whether the scene panel shows scene info instead of the page sections.
  bool _showInfoPanel = false;
  VoidCallback? _unregisterTvLongBack;
  final FocusNode _tvInlineVideoFocusNode = FocusNode(
    debugLabel: 'tv_inline_video',
  );
  TvFocusScopeNode? _tvSceneFocusScopeNode;

  /// The copy of this page's scene that was already loaded elsewhere, shown
  /// until the details arrive. It lacks details, markers and groups.
  Scene? _listCopy;

  Scene? _findListCopy() {
    if (_listCopy?.id == widget.sceneId) return _listCopy;
    final active = ref.read(playerStateProvider).activeScene;
    return _listCopy = [
      ?active,
      for (final queue in ref.read(playbackQueueProvider).queues.values)
        ...queue.sequence,
      ?ref.read(sceneRandomNavigationProvider).lastOpened,
    ].where((scene) => scene.id == widget.sceneId).firstOrNull;
  }

  /// Edits the loaded scene: saving the list's copy would clear what it lacks.
  Future<void> _openEditor() async {
    final Scene scene;
    try {
      scene = await ref.read(sceneDetailsProvider(widget.sceneId).future);
    } on Object {
      return; // The page itself shows the failed load.
    }
    if (!mounted) return;
    unawaited(context.push('/scenes/scene/${scene.id}/edit', extra: scene));
  }

  void _swipeToScene(String sceneId, int delta) => unawaited(
    ref.read(playerStateProvider.notifier).playAdjacentTo(sceneId, delta),
  );

  Future<void> _openRandomScene(BuildContext context) => ref
      .read(sceneRandomNavigationProvider)
      .open(context, excludeSceneId: widget.sceneId);

  void _showSceneDetailsSheet(Scene scene) {
    setState(() => _showInfoPanel = true);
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
        final started = await notifier.startScene(
          scene,
          source: 'tv-manual-fullscreen',
          isWanted: () => mounted,
        );
        if (started && mounted) notifier.requestEnterFullscreen();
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
                onRatingSelected: (rating) =>
                    unawaited(rateScene(context, scene.id, rating)),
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
            onSelected: () => unawaited(_openEditor()),
          ),
        ],
      ),
    );
    return true;
  }

  /// Shows the first-run details tip.
  void _maybeShowDetailsTip() {
    if (ref.read(androidTvModeProvider)) return;
    if (!OneTimeTip.sceneDetails.consume(ref.read(sharedPreferencesProvider))) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(showSceneDetailsTip(context));
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAndroidTv = ref.watch(androidTvModeProvider);
    final sceneAsync = ref.watch(sceneDetailsProvider(widget.sceneId));
    final listCopy = sceneAsync.isLoading ? _findListCopy() : null;
    final randomNavigationEnabled = ref.watch(randomNavigationEnabledProvider);
    final theaterMode = ref.watch(theaterModeProvider);
    final stripOrder = ref.watch(
      detailStripOrderProvider(DetailStripPage.scene),
    );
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
      floatingActionButton:
          !isAndroidTv &&
              randomNavigationEnabled &&
              (sceneAsync.hasValue || listCopy != null)
          ? FloatingActionButton.small(
              onPressed: () => _openRandomScene(context),
              tooltip: context.l10n.random_scene,
              child: const Icon(Icons.casino_outlined),
            )
          : null,
      body: SafeArea(
        top: true,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            Widget buildScene(Scene scene) {
              // Same 768 breakpoint as the header; portrait tablets stay single-column.
              final isWide = constraints.maxWidth >= 768;
              final useTheater = isWide && theaterMode && !isAndroidTv;
              final useTwoColumns = isAndroidTv || (isWide && !useTheater);
              final relatedSections = [
                _buildTagsSection(context, scene),
                _buildMarkersSection(context, scene),
                _buildPerformersSection(context, scene),
                _buildGroupsSection(context, scene),
                for (final strip in stripOrder)
                  ...switch (strip) {
                    DetailStrip.galleries => [
                      _buildLinkedGalleriesSection(context, scene),
                    ],
                    DetailStrip.moreFromStudio => [
                      _buildMoreFromStudioSection(context, scene),
                    ],
                    DetailStrip.moreFromPerformers =>
                      _buildMoreFromPerformersSections(context, scene),
                    DetailStrip.moreFromFolder => [
                      _buildMoreFromFolderSection(context, scene),
                    ],
                    _ => const <Widget>[],
                  },
              ];
              final panelSections = [
                _buildMainInfo(context, scene, showByline: isAndroidTv),
                if (!useTwoColumns) ...relatedSections,
              ];
              final bottomInset = MediaQuery.paddingOf(context).bottom;

              if (isAndroidTv) {
                final tvLeftColumn = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(context.dimensions.spacingSmall),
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
                              startPosition: widget.startPosition,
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
              Widget buildPlayer(
                double maxHeight, {
                ValueChanged<double>? onVerticalDrag,
              }) => SceneVideoPlayer(
                key: _playerKey,
                scene: scene,
                autoPlayOnMount: widget.autoPlayOnMount,
                startPosition: widget.startPosition,
                maxHeight: maxHeight,
                onVerticalDrag: onVerticalDrag,
                onTheaterToggle: isWide
                    ? () => unawaited(
                        ref.read(theaterModeProvider.notifier).toggle(),
                      )
                    : null,
              );

              final panelLayout = _ScenePanelLayout(
                scrollMovesPanel: useTheater,
                onVideoPullDown: () =>
                    unawaited(_playerKey.currentState?.enterFullscreen()),
                video: (onVerticalDrag, maxHeight) =>
                    buildPlayer(maxHeight, onVerticalDrag: onVerticalDrag),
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
                        child: LayoutBuilder(
                          builder: (context, panel) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // The title and byline stay put while the rest
                              // scrolls and, like the handle in their top padding,
                              // move the panel. A low panel clips them.
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight: panel.maxHeight,
                                ),
                                child: ClipRect(
                                  child: OverflowBox(
                                    fit: OverflowBoxFit.deferToChild,
                                    alignment: Alignment.topCenter,
                                    maxHeight: double.infinity,
                                    child: GestureDetector(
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
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                children: [
                                                  _buildTitle(
                                                    context,
                                                    scene,
                                                    isWide:
                                                        constraints.maxWidth >=
                                                        768,
                                                  ),
                                                  _buildPinnedByline(
                                                    context,
                                                    scene,
                                                  ),
                                                ],
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: DetailPageScrollView(
                                  topSpacing: false,
                                  padding: EdgeInsets.only(bottom: bottomInset),
                                  children: panelSections,
                                ),
                              ),
                            ],
                          ),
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
                        child: DetailPageScrollView(children: relatedSections),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: _refreshScene,
                child: panelLayout,
              );
            }

            return sceneAsync.when(
              data: buildScene,
              loading: () => listCopy == null
                  ? const Center(child: CircularProgressIndicator())
                  : buildScene(listCopy),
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
    // Fetch first so a failed refresh keeps the page.
    final scene = await ref
        .read(sceneRepositoryProvider)
        .getSceneById(widget.sceneId, refresh: true);
    if (!mounted) return;
    ref.read(applySceneChangeProvider)(widget.sceneId, (_) => scene);
    ref.invalidate(sceneGalleriesProvider(widget.sceneId));
    if (sceneParentFolder(scene.path) case final folder?) {
      ref.invalidate(
        entityMediaPreviewProvider(EntityMediaFilterKind.folder, folder),
      );
    }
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

  /// [showByline] is for Android TV, which pins only the title.
  Widget _buildMainInfo(
    BuildContext context,
    Scene scene, {
    required bool showByline,
  }) {
    final dims = context.dimensions;
    final showMetadata = ref.watch(showSceneMetadataSectionProvider);
    return Column(
      key: _mainInfoKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showByline)
          _buildByline(
            context,
            scene,
            key: const Key('scene_header_identity'),
            showMetadata: showMetadata,
          ),
        if (showMetadata && _showTechnicalMetadata)
          _buildTechnicalMetadata(context, scene),
        if (showByline || (showMetadata && _showTechnicalMetadata))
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
    final queue = ref.watch(playbackQueueProvider).activeQueue;
    final index = queue.indexOf(scene.id);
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

  /// The byline sits close under the title. The space below its text matches the
  /// gap under the action row and belongs to its touch targets.
  Widget _buildPinnedByline(BuildContext context, Scene scene) {
    final dims = context.dimensions;
    final showMetadata = ref.watch(showSceneMetadataSectionProvider);
    if ((scene.studioName?.trim() ?? '').isEmpty &&
        scene.date == null &&
        !showMetadata) {
      return SizedBox(height: dims.spacingMedium);
    }
    return _buildByline(
      context,
      scene,
      key: const Key('scene_header_identity'),
      showMetadata: showMetadata,
      pinned: true,
    );
  }

  void _toggleTechnicalMetadata() {
    setState(() => _showTechnicalMetadata = !_showTechnicalMetadata);
    final content = _mainInfoKey.currentContext;
    // The facts open at the top of content that may be scrolled away.
    if (_showTechnicalMetadata && content != null) {
      Scrollable.maybeOf(content)?.position.jumpTo(0);
    }
  }

  Widget _buildByline(
    BuildContext context,
    Scene scene, {
    Key? key,
    required bool showMetadata,
    bool pinned = false,
  }) {
    final studio = scene.studioName?.trim() ?? '';
    final year = scene.date?.year;
    final dims = context.dimensions;
    final style = context.textTheme.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final textPadding = pinned
        ? EdgeInsets.only(
            top: dims.spacingSmall / 2,
            bottom: dims.spacingMedium,
          )
        : EdgeInsets.zero;
    Widget plain(String text) => Padding(
      padding: textPadding,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
    // Text near the top of its target; a highlight would look off-center there,
    // so hover and focus underline it instead.
    ButtonStyle linkStyle(ButtonStyle base) => !pinned
        ? base
        : base.copyWith(
            minimumSize: const WidgetStatePropertyAll(Size(48, 0)),
            alignment: AlignmentDirectional.topStart,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.standard,
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            textStyle: WidgetStateProperty.resolveWith(
              (states) => context.textTheme.labelLarge?.copyWith(
                decoration:
                    states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.focused)
                    ? TextDecoration.underline
                    : null,
              ),
            ),
          );
    final parts = [
      if (studio.isNotEmpty || year != null)
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: pinned
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            if (studio.isNotEmpty)
              Flexible(
                child: scene.studioId == null
                    ? plain(studio)
                    : TextButton(
                        style: linkStyle(
                          TextButton.styleFrom(
                            padding: textPadding,
                            minimumSize: Size(48, dims.buttonHeight),
                            alignment: AlignmentDirectional.centerStart,
                          ),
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
            if (studio.isNotEmpty && year != null) plain(' · '),
            if (year != null) plain('$year'),
          ],
        ),
      if (showMetadata)
        Semantics(
          expanded: _showTechnicalMetadata,
          child: TextButton.icon(
            key: const Key('scene_metadata_toggle'),
            style: linkStyle(
              TextButton.styleFrom(
                foregroundColor: context.colors.onSurfaceVariant,
                padding: EdgeInsetsDirectional.only(end: dims.spacingSmall)
                    .add(textPadding),
              ),
            ),
            iconAlignment: IconAlignment.end,
            icon: Icon(
              _showTechnicalMetadata ? Icons.expand_less : Icons.expand_more,
            ),
            label: Text(
              context.l10n.filter_group_metadata,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onPressed: _toggleTechnicalMetadata,
          ),
        ),
    ];
    // A second line would push the panel's content down.
    if (pinned) {
      return LayoutBuilder(
        key: key,
        builder: (context, constraints) => Row(
          spacing: dims.spacingMedium,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(child: parts.first),
            for (final part in parts.skip(1))
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.5,
                ),
                child: part,
              ),
          ],
        ),
      );
    }
    return Wrap(
      key: key,
      spacing: dims.spacingMedium,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: parts,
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
        await _openEditor();
      case 'delete':
        await _showDeleteSceneDialog(scene);
      case 'refresh':
        await ref.read(sceneDetailsProvider(scene.id).notifier).refresh();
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
          onRatingSelected: (rating) =>
              unawaited(rateScene(context, scene.id, rating)),
        ),
        Tooltip(
          message: context.l10n.sort_o_count,
          child: TextButton.icon(
            key: const Key('scene_action_add_o'),
            onPressed: () async {
              if (await addSceneO(context, scene.id) && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.l10n.details_o_count_incremented),
                  ),
                );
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
            onPressed: _openEditor,
          ),
          IconButton(
            key: const Key('scene_action_refresh'),
            tooltip: context.l10n.common_refresh,
            icon: Icon(Icons.refresh_rounded, size: 24 * dims.fontSizeFactor),
            onPressed: () async {
              await ref.read(sceneDetailsProvider(scene.id).notifier).refresh();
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
        final started = await notifier.startScene(
          scene,
          source: 'manual-start',
          isWanted: () => mounted,
          initialPosition: position,
        );
        if (!mounted) return;
        // A page opened meanwhile took over; that is no failure here.
        if (!started && ModalRoute.of(context)?.isCurrent != false) {
          throw StateError('Playback did not start');
        }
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
                      onTap: (selectedScene) =>
                          SceneNavigation.open(context, selectedScene.id),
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
                          onTap: (selectedScene) =>
                              SceneNavigation.open(context, selectedScene.id),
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

  Widget _buildMoreFromFolderSection(BuildContext context, Scene scene) {
    final folder = sceneParentFolder(scene.path);
    if (folder == null) return const SizedBox.shrink();

    return Consumer(
      key: const ValueKey('scene_more_from_folder'),
      builder: (context, ref, _) {
        final scenes = ref
            .watch(
              entityMediaPreviewProvider(EntityMediaFilterKind.folder, folder),
            )
            .value
            ?.where((item) => item.id != scene.id)
            .toList();
        if (scenes == null || scenes.isEmpty) return const SizedBox.shrink();

        return _buildSectionContainer(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: context.l10n.details_more_from_folder,
                onViewAll: () =>
                    context.push(SceneNavigation.folderPath(folder)),
                padding: EdgeInsets.zero,
              ),
              SizedBox(height: context.dimensions.spacingMedium),
              SceneStrip(
                scenes: scenes,
                queueId: PlaybackQueueIds.sceneMoreFromFolder(scene.id),
                onTap: (selectedScene) =>
                    SceneNavigation.open(context, selectedScene.id),
              ),
            ],
          ),
        );
      },
    );
  }
}
