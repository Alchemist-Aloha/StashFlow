import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent, ScrollDirection;
import 'package:flutter/services.dart';

import '../../../../core/utils/l10n_extensions.dart';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../providers/desktop_capabilities_provider.dart';
import '../providers/layout_settings_provider.dart';
import '../../tv/android_tv_provider.dart';
import '../../tv/tv_key_handler.dart';
import '../../tv/tv_quick_menu.dart';
import 'error_state_view.dart';
import 'pagination_feedback.dart';
import 'frosted_app_bar.dart';
import 'frosted_surface.dart';
import 'section_header.dart';
import '../../utils/pagination.dart';
import '../../data/graphql/graphql_client.dart';
import '../../data/preferences/search_history_provider.dart';
import '../../../features/scenes/presentation/widgets/scene_card.dart';
import '../../../features/setup/presentation/providers/navigation_customization_provider.dart';
import 'grid_utils.dart';
import 'stats_floating_panel.dart';

/// A standardized scaffold for all list and grid pages in StashFlow.
///
/// This widget provides a consistent layout for browsing content, including:
/// * An [AppBar] with integrated search and custom actions.
/// * An optional [sortBar] for filtering or ordering results.
/// * Automatic handling of [AsyncValue] states (loading, error, data).
/// * Built-in [RefreshIndicator] and pagination logic.
/// * Support for both [ListView] and [GridView] layouts.
class ListPageScaffold<T> extends ConsumerStatefulWidget {
  const ListPageScaffold({
    super.key,
    required this.title,
    this.leading,
    this.titleTextStyle,
    this.showAppBarTitle = true,
    this.searchOnlyAppBar = false,
    required this.searchHint,
    required this.onSearchChanged,
    this.searchQuery,
    required this.provider,
    this.searchHistoryKey,
    this.itemBuilder,
    this.customBody,
    this.gridDelegate,
    this.gridColumnSetting,
    this.actions = const [],
    this.sortBar,
    this.scrollHeader,
    this.stickyHeader,
    this.emptyMessage = 'No items found',
    this.onRefresh,
    this.onFetchNextPage,
    this.floatingActionButton,
    this.padding,
    this.hideAppBar = false,
    this.scrollController,
    this.useResponsiveGrid = true,
    this.useMasonry = false,
    this.mobileCrossAxisCount,
    this.tabletCrossAxisCount,
    this.onSortPressed,
    this.onFilterPressed,
    this.memCacheWidthBuilder,
    this.loadingItemBuilder,
  });

  /// Optional app-bar navigation control; null retains automatic leading behavior.
  final Widget? leading;

  /// Page identity used for the visible title and default search-history key.
  final String title;

  /// Hides the visible heading while retaining page identity and toolbar actions.
  final bool showAppBarTitle;

  /// Keeps search as the only app-bar action, retaining leading navigation.
  /// Bottom action-pill controls and pull-to-refresh remain available.
  final bool searchOnlyAppBar;

  /// Overrides the larger list title style when used by an embedded detail page.
  final TextStyle? titleTextStyle;

  /// Whether to use a dynamic height Masonry grid layout instead of fixed ratio.
  final bool useMasonry;

  /// The hint text shown in the search field.
  final String searchHint;

  /// Callback triggered when the search query changes.
  final ValueChanged<String> onSearchChanged;

  /// The page's current search query, when the page owns it.
  ///
  /// The search banner and field follow it, so a query set or cleared outside
  /// the search field (for example by loading a saved filter) is shown as-is.
  final String? searchQuery;

  /// Optional storage key for search history. Defaults to a sanitized title if null.
  final String? searchHistoryKey;

  /// Optional callback for the sort action in the AppBar.
  final VoidCallback? onSortPressed;

  /// Optional callback for the filter action in the AppBar.
  final VoidCallback? onFilterPressed;

  /// The [AsyncValue] provider supplying the list of items [T].
  final AsyncValue<List<T>> provider;

  /// Builder function for individual list/grid items.
  /// Receives the [item] and optional [memCacheWidth] / [memCacheHeight] for optimization.
  final Widget Function(
    BuildContext context,
    T item,
    int? memCacheWidth,
    int? memCacheHeight,
  )?
  itemBuilder;

  /// Optional custom body to replace the default list/grid view.
  final Widget? customBody;

  /// Delegate for grid layouts. If null, a [ListView] is used.
  final SliverGridDelegate? gridDelegate;

  /// Persisted column preference adjusted by Ctrl+mouse wheel in grid mode.
  final GridColumnSetting? gridColumnSetting;

  /// Controls displayed in the floating bottom action pill.
  final List<Widget> actions;

  /// Optional widget displayed between the AppBar and the list (e.g., a filter chip row).
  final Widget? sortBar;

  /// Optional content scrolled above the items within the same scroll view, so
  /// a tall header never shrinks the item viewport. Supported for masonry grids.
  final Widget? scrollHeader;

  /// Optional overlay pinned over the top of the items without taking layout
  /// space, such as a compact summary shown once [scrollHeader] scrolls away.
  final Widget? stickyHeader;

  /// Message displayed when the data list is empty.
  final String emptyMessage;

  /// Callback for the [RefreshIndicator].
  final Future<void> Function()? onRefresh;

  /// Callback triggered when scrolling near the bottom (infinite scroll).
  /// Failures retain loaded items and show a retry snackbar.
  final Future<void> Function()? onFetchNextPage;

  /// Optional FAB for the page.
  final Widget? floatingActionButton;

  /// Padding applied to the list/grid.
  final EdgeInsetsGeometry? padding;

  /// If true, the AppBar is omitted.
  final bool hideAppBar;

  /// Custom [ScrollController] for tracking scroll position externally.
  final ScrollController? scrollController;

  /// Whether to automatically adapt the grid column count for larger screens.
  final bool useResponsiveGrid;

  /// Optional override for the number of columns on mobile.
  final int? mobileCrossAxisCount;

  /// Optional override for the number of columns on tablet.
  final int? tabletCrossAxisCount;

  /// Optional callback to get the memCacheWidth for prefetching.
  final int? Function(BuildContext context, bool isGrid)? memCacheWidthBuilder;

  /// Optional builder used for loading placeholders.
  final Widget Function(BuildContext context, bool isGrid, int index)?
  loadingItemBuilder;

  @override
  ConsumerState<ListPageScaffold<T>> createState() =>
      _ListPageScaffoldState<T>();
}

class _ListPageScaffoldState<T> extends ConsumerState<ListPageScaffold<T>> {
  late final String _historyKey;
  final _searchController = SearchController();
  String? _currentQuery;
  String? _lastSubmittedText;
  // A notifier, not state: toggling the bar must not rebuild the list.
  final _topAppBarVisible = ValueNotifier(true);
  final _actionPillKey = GlobalKey();
  double _actionPillHeight = 0;

  void _measureActionPill() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = _actionPillKey.currentContext?.findRenderObject();
      // Covered routes can build their pill without laying it out yet.
      if (box is! RenderBox || !box.hasSize) return;
      final height = box.size.height;
      if (height != _actionPillHeight) {
        setState(() => _actionPillHeight = height);
      }
    });
  }

  DateTime? _lastHorizontalSwipeTime;
  static const _horizontalSwipeThreshold = Duration(milliseconds: 500);

  DateTime? _lastFetchTime;
  static const _fetchThreshold = Duration(milliseconds: 500);
  final FocusNode _tvTopBarFocusNode = FocusNode(
    debugLabel: 'tv_list_top_bar',
    skipTraversal: true,
    canRequestFocus: false,
  );
  Timer? _tvLeftHoldTimer;
  VoidCallback? _unregisterTvLongBack;

  @override
  void initState() {
    super.initState();
    _historyKey =
        widget.searchHistoryKey ??
        'search_history_${widget.title.toLowerCase().replaceAll(' ', '_')}';
    _syncSearchQuery(widget.searchQuery);
    if (ref.read(androidTvModeProvider)) {
      _unregisterTvLongBack = AndroidTvPlatform.registerLongBackHandler(
        _handleTvLongBack,
      );
    }
  }

  @override
  void didUpdateWidget(covariant ListPageScaffold<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery) {
      _syncSearchQuery(widget.searchQuery);
    }
  }

  void _syncSearchQuery(String? query) {
    if (query == null) return;
    final text = query.trim();
    _currentQuery = text.isEmpty ? null : text;
    _lastSubmittedText = text;
    // The controller notifies other widgets, so it must not change mid-build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _searchController.text != text) {
        _searchController.text = text;
      }
    });
  }

  @override
  void dispose() {
    _tvLeftHoldTimer?.cancel();
    _unregisterTvLongBack?.call();
    _tvTopBarFocusNode.dispose();
    _searchController.dispose();
    _topAppBarVisible.dispose();
    super.dispose();
  }

  bool _handleTvLongBack() {
    if (!mounted) return false;
    if (!TickerMode.valuesOf(context).enabled) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;

    final shell = TvShellController.maybeRead(context);
    final fab = widget.floatingActionButton;
    final randomFab = fab is FloatingActionButton && fab.onPressed != null
        ? fab
        : null;
    final canScrollToTop =
        widget.scrollController != null &&
        widget.scrollController!.hasClients &&
        widget.scrollController!.offset > 16;

    final quickActions = <TvQuickAction>[
      if (canScrollToTop)
        TvQuickAction(
          icon: Icons.vertical_align_top_rounded,
          label: context.l10n.tv_scroll_to_top,
          onSelected: () {
            unawaited(
              widget.scrollController!.animateTo(
                0,
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
              ),
            );
            final firstTopAction = _tvTopBarFocusNode.traversalDescendants
                .cast<FocusNode?>()
                .firstWhere(
                  (node) => node != null && node.canRequestFocus,
                  orElse: () => null,
                );
            firstTopAction?.requestFocus();
          },
        ),
      TvQuickAction(
        icon: Icons.search,
        label: context.l10n.common_search,
        onSelected: () {
          _lastSubmittedText = _searchController.text;
          _searchController.openView();
        },
      ),
      if (widget.onSortPressed != null)
        TvQuickAction(
          icon: Icons.sort,
          label: context.l10n.common_sort,
          onSelected: widget.onSortPressed!,
        ),
      if (widget.onFilterPressed != null)
        TvQuickAction(
          icon: Icons.filter_list,
          label: context.l10n.common_filter,
          onSelected: widget.onFilterPressed!,
        ),
      if (randomFab != null)
        TvQuickAction(
          icon: Icons.casino_outlined,
          label: randomFab.tooltip ?? context.l10n.random_scene,
          onSelected: randomFab.onPressed!,
        ),
      if (widget.onRefresh != null)
        TvQuickAction(
          icon: Icons.refresh_rounded,
          label: context.l10n.common_refresh,
          onSelected: () => unawaited(widget.onRefresh!()),
        ),
      if (shell != null)
        TvQuickAction(
          icon: Icons.menu_rounded,
          label: context.l10n.tv_navigation_menu,
          onSelected: shell.focusNavigationRail,
        ),
      if (shell?.openNowPlaying != null)
        TvQuickAction(
          icon: Icons.play_circle_outline_rounded,
          label: context.l10n.tv_now_playing,
          highlighted: true,
          onSelected: shell!.openNowPlaying!,
        ),
      if (!widget.searchOnlyAppBar) ...[
        TvQuickAction(
          icon: Icons.construction,
          label: context.l10n.tools,
          onSelected: () => unawaited(context.push('/tools')),
        ),
        TvQuickAction(
          icon: Icons.settings,
          label: context.l10n.common_settings,
          onSelected: () => unawaited(context.push('/settings')),
        ),
      ],
    ];

    unawaited(
      showTvQuickMenu(
        context,
        title: context.l10n.tv_quick_menu,
        hintText: context.l10n.tv_quick_menu_hint,
        actions: quickActions,
      ),
    );
    return true;
  }

  KeyEventResult _handleTvBodyKeyEvent(FocusNode node, KeyEvent event) {
    if (isTvEditingText()) return KeyEventResult.ignored;
    final button = classifyTvRemoteKey(event.logicalKey);
    if (button != TvRemoteButton.left) return KeyEventResult.ignored;

    if (event is KeyDownEvent && _tvLeftHoldTimer == null) {
      _tvLeftHoldTimer = Timer(const Duration(milliseconds: 450), () {
        _tvLeftHoldTimer = null;
        if (!mounted) return;
        TvShellController.maybeRead(context)?.focusNavigationRail();
      });
    } else if (event is KeyUpEvent) {
      _tvLeftHoldTimer?.cancel();
      _tvLeftHoldTimer = null;
    }
    // Always return ignored so normal single-press Left traversal has 0 latency.
    return KeyEventResult.ignored;
  }

  void _fetchNextPage() {
    final fetch = widget.onFetchNextPage;
    if (fetch != null) unawaited(loadNextPageWithFeedback(context, fetch));
  }

  void _handleColumnScroll(
    PointerSignalEvent event,
    GridColumnSetting setting,
    int displayedColumns,
  ) {
    if (event is! PointerScrollEvent ||
        event.kind != PointerDeviceKind.mouse ||
        event.scrollDelta.dy == 0 ||
        !HardwareKeyboard.instance.isControlPressed) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      final current =
          ref.read(gridColumnSettingProvider(setting)) ?? displayedColumns;
      final next = (current + (event.scrollDelta.dy > 0 ? 1 : -1)).clamp(1, 10);
      unawaited(
        ref.read(gridColumnSettingProvider(setting).notifier).set(next),
      );
      event.respond(allowPlatformDefault: false);
    });
  }

  SliverGridDelegate _getResponsiveGridDelegate(BuildContext context) {
    final delegate =
        widget.gridDelegate ??
        GridUtils.createDelegate(context, crossAxisCount: 1);
    if (delegate is! SliverGridDelegateWithFixedCrossAxisCount) {
      return delegate;
    }

    final isMobile = Responsive.isMobile(context);

    int count = delegate.crossAxisCount;

    if (isMobile && widget.mobileCrossAxisCount != null) {
      count = widget.mobileCrossAxisCount!;
    } else if (!isMobile && widget.tabletCrossAxisCount != null) {
      // Desktop widths reuse the tablet count.
      count = widget.tabletCrossAxisCount!;
    } else if (widget.useResponsiveGrid &&
        !isMobile &&
        widget.gridDelegate == null) {
      // Only apply default responsive override (3 columns) if NO explicit gridDelegate was provided.
      // If a gridDelegate was provided (e.g., from a user setting), we respect its count.
      count = 3;
    }

    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: count,
      mainAxisSpacing: delegate.mainAxisSpacing,
      crossAxisSpacing: delegate.crossAxisSpacing,
      childAspectRatio: delegate.childAspectRatio,
      mainAxisExtent: delegate.mainAxisExtent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ref.watch(desktopCapabilitiesProvider);
    final isAndroidTv = ref.watch(androidTvModeProvider);
    // Custom bodies (the scene feed) page with their own vertical swipes,
    // which must not toggle the bar. On TV, keep the bar pinned so D-pad Up
    // can always reach it.
    final autoHideTopAppBar =
        !isAndroidTv &&
        ref.watch(autoHideTopAppBarProvider) &&
        widget.customBody == null;
    final showFloatingActionPill = !isAndroidTv && widget.actions.isNotEmpty;
    if (showFloatingActionPill) _measureActionPill();
    final actionPillGap = context.dimensions.spacingMedium;
    final tvPromotedFab =
        isAndroidTv &&
            widget.floatingActionButton is FloatingActionButton &&
            (widget.floatingActionButton as FloatingActionButton).onPressed !=
                null
        ? widget.floatingActionButton as FloatingActionButton
        : null;

    // Hoist layout values out of the build sub-trees.
    // Why: Previously, MediaQuery.sizeOf and _getResponsiveGridDelegate were queried repeatedly
    // during layout and scroll operations.
    // Impact: Avoids multiple O(1) inherited widget lookups and redundant layout mathematics per frame.
    final screenWidth = MediaQuery.sizeOf(context).width;
    final masonryCacheExtent = MediaQuery.sizeOf(context).height * 3;
    final isGrid = widget.gridDelegate != null;
    final responsiveDelegate = isGrid
        ? _getResponsiveGridDelegate(context)
        : null;
    final fixedDelegate =
        responsiveDelegate is SliverGridDelegateWithFixedCrossAxisCount
        ? responsiveDelegate
        : null;

    final appBar = FrostedAppBar(
      bar: AppBar(
        leading: widget.leading,
        // The frosted layer behind the bar is the elevation: no surface tint
        // and no scroll lift, so the header carries one depth signal.
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: widget.showAppBarTitle
            ? Tooltip(
                message: context.l10n.stats_library_stats_tooltip,
                child: Material(
                  color: Colors.transparent,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  child: InkWell(
                    canRequestFocus: !isAndroidTv,
                    onLongPress: () {
                      unawaited(HapticFeedback.lightImpact());
                      StatsFloatingPanel.show(context);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.dimensions.spacingSmall,
                        vertical: context.dimensions.spacingSmall / 2,
                      ),
                      child: Text(
                        widget.title,
                        style:
                            widget.titleTextStyle ??
                            context.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
        actions: [
          if (isAndroidTv && widget.actions.isNotEmpty) ...widget.actions,
          if (tvPromotedFab != null)
            IconButton(
              key: const Key('tv_toolbar_random'),
              icon: tvPromotedFab.child ?? const Icon(Icons.casino_outlined),
              onPressed: tvPromotedFab.onPressed,
              tooltip: tvPromotedFab.tooltip ?? context.l10n.random_scene,
            ),
          if (!widget.searchOnlyAppBar && widget.onSortPressed != null)
            IconButton(
              icon: const Icon(Icons.sort),
              onPressed: widget.onSortPressed,
              tooltip: context.l10n.common_sort,
            ),
          if (!widget.searchOnlyAppBar && widget.onFilterPressed != null)
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: widget.onFilterPressed,
              tooltip: context.l10n.common_filter,
            ),
          if (!widget.searchOnlyAppBar &&
              (isDesktop || isAndroidTv) &&
              widget.onRefresh != null)
            IconButton(
              key: const Key('list_page_refresh'),
              icon: const Icon(Icons.refresh_rounded),
              onPressed: widget.onRefresh,
              tooltip: context.l10n.common_refresh,
            ),
          SearchAnchor(
            searchController: _searchController,
            viewOnClose: () {
              final text = _searchController.text;
              if (text != _lastSubmittedText) {
                _lastSubmittedText = text;
                setState(() {
                  _currentQuery = text.isEmpty ? null : text;
                });
                widget.onSearchChanged(text);
                if (text.isNotEmpty) {
                  unawaited(
                    ref
                        .read(searchHistoryProvider(_historyKey).notifier)
                        .addQuery(text),
                  );
                }
              }
            },
            builder: (BuildContext context, SearchController controller) {
              return IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  _lastSubmittedText = _searchController.text;
                  controller.openView();
                },
                tooltip: context.l10n.common_search,
              );
            },
            viewHintText: widget.searchHint,
            viewOnSubmitted: _searchController.closeView,
            suggestionsBuilder:
                (BuildContext context, SearchController controller) {
                  return [
                    Consumer(
                      builder: (context, ref, _) {
                        final history = ref.watch(
                          searchHistoryProvider(_historyKey),
                        );
                        return Column(
                          children: [
                            if (history.isNotEmpty)
                              SectionHeader(
                                title: context.l10n.recent_searches,
                                actionLabel: context.l10n.common_clear_history,
                                onViewAll: () {
                                  unawaited(
                                    ref
                                        .read(
                                          searchHistoryProvider(_historyKey)
                                              .notifier,
                                        )
                                        .clearAll(),
                                  );
                                },
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.dimensions.spacingMedium,
                                  vertical: context.dimensions.spacingSmall,
                                ),
                              ),
                            ...history.map((item) {
                              return ListTile(
                                leading: const Icon(Icons.history),
                                title: Text(item),
                                trailing: IconButton(
                                  tooltip: context.l10n.common_close,
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    unawaited(
                                      ref
                                          .read(
                                            searchHistoryProvider(_historyKey)
                                                .notifier,
                                          )
                                          .removeQuery(item),
                                    );
                                  },
                                ),
                                onTap: () {
                                  controller.closeView(item);
                                },
                              );
                            }),
                          ],
                        );
                      },
                    ),
                  ];
                },
          ),
          if (!widget.searchOnlyAppBar) ...[
            IconButton(
              icon: const Icon(Icons.construction),
              onPressed: () => context.push('/tools'),
              tooltip: context.l10n.tools,
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => context.push('/settings'),
              tooltip: context.l10n.common_settings,
            ),
          ],
        ],
      ),
    );
    // Rows pass behind the frosted app bar, which is what gives the blur a job.
    // The list therefore carries the bar height as *scroll* padding instead of
    // the whole body being pushed down: the viewport reaches the screen edge and
    // artwork scrolls under the glass. When a search or sort bar is present it
    // keeps the inset as a box offset, because that bar is opaque and must stay
    // clear of the header.
    Widget buildContent(double topInset) {
      final topInsetPadding = EdgeInsets.only(top: topInset);
      final hasLeadingBar = _currentQuery != null || widget.sortBar != null;
      final bottomInset = MediaQuery.paddingOf(context).bottom;
      // The shell reserves the mini player; reserve the pill above it separately.
      final actionPillInset = !showFloatingActionPill
          ? 0.0
          : _actionPillHeight + actionPillGap;
      final listPadding = (widget.padding ?? EdgeInsets.zero)
          .add(hasLeadingBar ? EdgeInsets.zero : topInsetPadding)
          .add(EdgeInsets.only(bottom: bottomInset + actionPillInset));

      // The header carries the top inset so items start right below it.
      Widget headerScrollView(
        Widget itemsSliver, {
        ScrollController? controller,
      }) {
        final direction = Directionality.of(context);
        final resolved = listPadding.resolve(direction);
        final itemsTop = widget.padding?.resolve(direction).top ?? 0.0;
        return CustomScrollView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          scrollCacheExtent: ScrollCacheExtent.pixels(masonryCacheExtent),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.only(top: resolved.top - itemsTop),
              sliver: SliverToBoxAdapter(child: widget.scrollHeader),
            ),
            SliverPadding(
              padding: resolved.copyWith(top: itemsTop),
              sliver: itemsSliver,
            ),
          ],
        );
      }

      return NotificationListener<UserScrollNotification>(
        onNotification: (notification) {
          if (!autoHideTopAppBar ||
              notification.metrics.axis != Axis.vertical) {
            return false;
          }
          if (notification.direction == ScrollDirection.idle) return false;
          _topAppBarVisible.value =
              notification.direction == ScrollDirection.forward;
          return false;
        },
        child: Listener(
          onPointerSignal: (pointerSignal) {
            if (pointerSignal is PointerScrollEvent) {
              // Horizontal swipe for navigation (Back)
              if (isDesktop && pointerSignal.scrollDelta.dx.abs() > 30) {
                final now = DateTime.now();
                if (_lastHorizontalSwipeTime == null ||
                    now.difference(_lastHorizontalSwipeTime!) >
                        _horizontalSwipeThreshold) {
                  if (pointerSignal.scrollDelta.dx < -30) {
                    // Swipe right (negative dx) -> Go Back
                    if (context.canPop()) {
                      _lastHorizontalSwipeTime = now;
                      context.pop();
                    }
                  }
                }
              }

              // Vertical scroll for refresh (Pull to refresh on trackpad)
              if (widget.onRefresh != null &&
                  widget.scrollController != null &&
                  widget.scrollController!.hasClients &&
                  widget.scrollController!.position.pixels <= 0 &&
                  pointerSignal.kind == PointerDeviceKind.trackpad &&
                  pointerSignal.scrollDelta.dy < -50) {
                unawaited(widget.onRefresh!());
              }
            }
          },
          child: Stack(
            children: [
              Column(
                children: [
                  if (_currentQuery != null || widget.sortBar != null)
                    Padding(
                      padding: topInsetPadding,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_currentQuery != null)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.dimensions.spacingMedium,
                                vertical: context.dimensions.spacingSmall,
                              ),
                              color: context.colors.surfaceVariant,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.search,
                                    size:
                                        16 * context.dimensions.fontSizeFactor,
                                  ),
                                  SizedBox(
                                    width: context.dimensions.spacingSmall,
                                  ),
                                  Expanded(
                                    child: Text(
                                      context.l10n.common_searching_for(
                                        _currentQuery ?? '',
                                      ),
                                      style: context.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: context.l10n.common_close,
                                    icon: Icon(
                                      Icons.close,
                                      size:
                                          20 *
                                          context.dimensions.fontSizeFactor,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _currentQuery = null;
                                      });
                                      widget.onSearchChanged('');
                                    },
                                  ),
                                ],
                              ),
                            ),
                          if (widget.sortBar != null) widget.sortBar!,
                        ],
                      ),
                    ),
                  if (isAndroidTv && widget.stickyHeader != null)
                    widget.stickyHeader!,
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: widget.provider.when(
                            data: (items) {
                              if (items.isEmpty && widget.customBody == null) {
                                final emptyText = Text(
                                  widget.emptyMessage == 'No items found'
                                      ? context.l10n.common_no_items
                                      : widget.emptyMessage,
                                  textAlign: TextAlign.center,
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                );
                                if (widget.scrollHeader != null) {
                                  return RefreshIndicator(
                                    onRefresh: widget.onRefresh ?? () async {},
                                    edgeOffset: hasLeadingBar ? 0.0 : topInset,
                                    child: headerScrollView(
                                      SliverFillRemaining(
                                        hasScrollBody: false,
                                        child: Center(child: emptyText),
                                      ),
                                      controller: widget.scrollController,
                                    ),
                                  );
                                }
                                return RefreshIndicator(
                                  onRefresh: widget.onRefresh ?? () async {},
                                  child: SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: listPadding,
                                    child: SizedBox(
                                      height:
                                          MediaQuery.sizeOf(context).height *
                                          0.7,
                                      child: Center(child: emptyText),
                                    ),
                                  ),
                                );
                              }

                              int? memCacheWidth;
                              if (widget.itemBuilder != null) {
                                if (widget.memCacheWidthBuilder != null) {
                                  memCacheWidth = widget.memCacheWidthBuilder!(
                                    context,
                                    isGrid,
                                  );
                                } else {
                                  if (fixedDelegate != null) {
                                    memCacheWidth =
                                        (screenWidth /
                                                fixedDelegate.crossAxisCount *
                                                1.5)
                                            .toInt();
                                  } else {
                                    memCacheWidth = screenWidth > 600
                                        ? 600
                                        : screenWidth.toInt();
                                  }
                                }
                              }

                              Widget body =
                                  widget.customBody ??
                                  (isGrid
                                      ? LayoutBuilder(
                                          builder: (context, constraints) {
                                            final horizontalPadding =
                                                widget.padding
                                                    ?.resolve(
                                                      Directionality.of(
                                                        context,
                                                      ),
                                                    )
                                                    .horizontal ??
                                                0.0;
                                            if (!constraints.hasBoundedWidth ||
                                                constraints.maxWidth -
                                                        horizontalPadding <=
                                                    0) {
                                              return const SizedBox.shrink();
                                            }

                                            if (widget.useMasonry &&
                                                widget.scrollHeader != null) {
                                              return headerScrollView(
                                                SliverMasonryGrid.count(
                                                  crossAxisCount:
                                                      fixedDelegate
                                                          ?.crossAxisCount ??
                                                      1,
                                                  mainAxisSpacing:
                                                      fixedDelegate
                                                          ?.mainAxisSpacing ??
                                                      0.0,
                                                  crossAxisSpacing:
                                                      fixedDelegate
                                                          ?.crossAxisSpacing ??
                                                      0.0,
                                                  childCount: items.length,
                                                  itemBuilder:
                                                      (context, index) =>
                                                          widget.itemBuilder!(
                                                            context,
                                                            items[index],
                                                            memCacheWidth,
                                                            null,
                                                          ),
                                                ),
                                                controller:
                                                    widget.scrollController,
                                              );
                                            }

                                            if (widget.useMasonry) {
                                              return MasonryGridView.builder(
                                                controller:
                                                    widget.scrollController,
                                                physics:
                                                    const AlwaysScrollableScrollPhysics(),
                                                padding: listPadding,
                                                cacheExtent: masonryCacheExtent,
                                                gridDelegate:
                                                    SliverSimpleGridDelegateWithFixedCrossAxisCount(
                                                      crossAxisCount:
                                                          fixedDelegate
                                                              ?.crossAxisCount ??
                                                          1,
                                                    ),
                                                mainAxisSpacing:
                                                    fixedDelegate
                                                        ?.mainAxisSpacing ??
                                                    0.0,
                                                crossAxisSpacing:
                                                    fixedDelegate
                                                        ?.crossAxisSpacing ??
                                                    0.0,
                                                itemCount: items.length,
                                                itemBuilder: (context, index) =>
                                                    widget.itemBuilder!(
                                                      context,
                                                      items[index],
                                                      memCacheWidth,
                                                      null,
                                                    ),
                                              );
                                            }

                                            return GridView.builder(
                                              controller:
                                                  widget.scrollController,
                                              physics:
                                                  const AlwaysScrollableScrollPhysics(),
                                              padding: listPadding,
                                              scrollCacheExtent:
                                                  const ScrollCacheExtent.viewport(
                                                    2.0,
                                                  ),
                                              gridDelegate: responsiveDelegate!,
                                              itemCount: items.length,
                                              itemBuilder: (context, index) =>
                                                  widget.itemBuilder!(
                                                    context,
                                                    items[index],
                                                    memCacheWidth,
                                                    null,
                                                  ),
                                            );
                                          },
                                        )
                                      : ListView.builder(
                                          controller: widget.scrollController,
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
                                          padding: listPadding,
                                          scrollCacheExtent:
                                              const ScrollCacheExtent.viewport(
                                                2.0,
                                              ),
                                          itemCount: items.length,
                                          itemBuilder: (context, index) =>
                                              widget.itemBuilder!(
                                                context,
                                                items[index],
                                                memCacheWidth,
                                                null,
                                              ),
                                        ));

                              // A custom body owns its own scroll view, so it keeps the
                              // bar height as a box offset rather than scroll padding.
                              if (widget.customBody != null) {
                                body = Padding(
                                  padding: topInsetPadding,
                                  child: body,
                                );
                              }

                              final columnSetting = widget.gridColumnSetting;
                              if (isGrid &&
                                  fixedDelegate != null &&
                                  columnSetting != null &&
                                  widget.customBody == null) {
                                body = Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    body,
                                    // Hit-test before the scrollable so the resolver
                                    // consumes Ctrl+wheel without scrolling or zooming.
                                    Positioned.fill(
                                      child: Listener(
                                        behavior: HitTestBehavior.translucent,
                                        onPointerSignal: (event) =>
                                            _handleColumnScroll(
                                              event,
                                              columnSetting,
                                              fixedDelegate.crossAxisCount,
                                            ),
                                      ),
                                    ),
                                  ],
                                );
                              }

                              if (widget.onRefresh != null) {
                                body = RefreshIndicator(
                                  onRefresh: widget.onRefresh!,
                                  // Keep the spinner clear of the frosted header.
                                  edgeOffset: hasLeadingBar ? 0.0 : topInset,
                                  child: body,
                                );
                              }

                              body =
                                  NotificationListener<
                                    ScrollMetricsNotification
                                  >(
                                    // A page that fits without scrolling never emits a
                                    // scroll event, so layout changes also ask for the
                                    // next page. Unthrottled: providers drop duplicates.
                                    onNotification: (notification) {
                                      final metrics = notification.metrics;
                                      if (notification.depth == 0 &&
                                          (metrics.maxScrollExtent <= 0 ||
                                              shouldLoadNextPage(metrics))) {
                                        _fetchNextPage();
                                      }
                                      return false;
                                    },
                                    child: body,
                                  );

                              return NotificationListener<ScrollNotification>(
                                onNotification:
                                    (ScrollNotification scrollInfo) {
                                      if (shouldLoadNextPage(
                                        scrollInfo.metrics,
                                      )) {
                                        final now = DateTime.now();
                                        if (_lastFetchTime == null ||
                                            now.difference(_lastFetchTime!) >
                                                _fetchThreshold) {
                                          _lastFetchTime = now;
                                          _fetchNextPage();
                                        }
                                      }
                                      return false;
                                    },
                                child: body,
                              );
                            },
                            loading: () {
                              Widget loadingItem(
                                BuildContext context,
                                int index,
                              ) =>
                                  widget.loadingItemBuilder?.call(
                                    context,
                                    isGrid,
                                    index,
                                  ) ??
                                  SceneCard.skeleton();

                              if (isGrid && widget.useMasonry) {
                                return headerScrollView(
                                  SliverMasonryGrid.count(
                                    crossAxisCount:
                                        fixedDelegate?.crossAxisCount ?? 1,
                                    mainAxisSpacing:
                                        fixedDelegate?.mainAxisSpacing ?? 0.0,
                                    crossAxisSpacing:
                                        fixedDelegate?.crossAxisSpacing ?? 0.0,
                                    childCount: 8,
                                    itemBuilder: loadingItem,
                                  ),
                                );
                              }
                              if (isGrid && widget.scrollHeader != null) {
                                return headerScrollView(
                                  SliverGrid.builder(
                                    gridDelegate: responsiveDelegate!,
                                    itemCount: 8,
                                    itemBuilder: loadingItem,
                                  ),
                                );
                              }
                              if (isGrid) {
                                return GridView.builder(
                                  padding: listPadding,
                                  scrollCacheExtent:
                                      const ScrollCacheExtent.viewport(1.0),
                                  gridDelegate: responsiveDelegate!,
                                  itemCount: 8,
                                  itemBuilder: loadingItem,
                                );
                              }
                              return ListView.builder(
                                padding: listPadding,
                                scrollCacheExtent:
                                    const ScrollCacheExtent.viewport(1.0),
                                itemCount: 5,
                                itemBuilder: loadingItem,
                              );
                            },
                            // A fresh install has no server yet; guide to setup
                            // instead of surfacing the client's exception.
                            error: (err, stack) =>
                                ref.read(serverUrlProvider).isEmpty
                                ? ErrorStateView(
                                    message: context
                                        .l10n
                                        .to_get_started_configure_stash_server,
                                    retryLabel:
                                        context.l10n.common_configure_now,
                                    onRetry: () => unawaited(
                                      context.push('/settings/server'),
                                    ),
                                  )
                                : ErrorStateView(
                                    message: context.l10n.common_error(
                                      err.toString(),
                                    ),
                                    onRetry: widget.onRefresh,
                                  ),
                          ),
                        ),
                        if (!isAndroidTv && widget.stickyHeader != null)
                          Positioned(
                            top: hasLeadingBar ? 0.0 : topInset,
                            left: 0,
                            right: 0,
                            child: widget.stickyHeader!,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (showFloatingActionPill)
                Positioned(
                  bottom: bottomInset + actionPillGap,
                  left: 0,
                  right: 0,
                  child: NotificationListener<SizeChangedLayoutNotification>(
                    onNotification: (_) {
                      _measureActionPill();
                      return false;
                    },
                    child: SizeChangedLayoutNotifier(
                      child: Center(
                        child: FrostedSurface(
                          key: _actionPillKey,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          borderRadius: BorderRadius.circular(32),
                          tint: context.colors.surfaceVariant.withValues(
                            alpha: AppTheme.frostedChromeAlpha,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.shadow
                                  .withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: widget.actions,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    Widget wrapTvBody(Widget child) {
      if (!isAndroidTv) return child;
      return Focus(
        skipTraversal: true,
        canRequestFocus: false,
        onKeyEvent: _handleTvBodyKeyEvent,
        child: child,
      );
    }

    if (widget.hideAppBar) {
      return Scaffold(
        body: wrapTvBody(buildContent(0)),
        floatingActionButton: isAndroidTv ? null : widget.floatingActionButton,
      );
    }

    // The frosted bar always overlays the content, so rows scroll under the
    // glass; the content reserves the bar's full height as fixed scroll
    // padding. With auto-hide the bar slides away, and the inset stays fixed
    // because animating it re-laid out the whole list on every frame.
    final Widget topBarWidget = ValueListenableBuilder<bool>(
      valueListenable: _topAppBarVisible,
      builder: (context, visible, _) => _AutoHideAppBar(
        bar: appBar.bar,
        visible: visible || !autoHideTopAppBar,
      ),
    );

    // On Android TV, dock the top bar above the scrollable viewport instead of
    // overlaying it in a Stack so D-pad focus scrolling (`ensureVisible`) never
    // tucks the top row of cards behind the app bar.
    final scaffoldBody = isAndroidTv
        ? Column(
            children: [
              Focus(
                focusNode: _tvTopBarFocusNode,
                canRequestFocus: false,
                skipTraversal: true,
                child: topBarWidget,
              ),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: wrapTvBody(buildContent(0)),
                ),
              ),
            ],
          )
        : Stack(
            children: [
              wrapTvBody(buildContent(appBar.topInset(context))),
              Positioned(top: 0, left: 0, right: 0, child: topBarWidget),
            ],
          );
    final hasBackdropGroup =
        context.findAncestorWidgetOfExactType<BackdropGroup>() != null;

    return Scaffold(
      // Join ShellPage's BackdropGroup when present so the bar, action pill,
      // and mini player share one backdrop readback; otherwise own a local one.
      body: hasBackdropGroup
          ? scaffoldBody
          : BackdropGroup(child: scaffoldBody),
      floatingActionButton: isAndroidTv ? null : widget.floatingActionButton,
    );
  }
}

/// The auto-hiding top bar: frosted while on screen, sliding out of view on
/// downward scrolls.
///
/// The blur is dropped once the bar has fully slid away, so a hidden bar
/// costs nothing, and restored as soon as it starts sliding back in.
class _AutoHideAppBar extends StatefulWidget {
  const _AutoHideAppBar({required this.bar, required this.visible});

  final AppBar bar;
  final bool visible;

  @override
  State<_AutoHideAppBar> createState() => _AutoHideAppBarState();
}

class _AutoHideAppBarState extends State<_AutoHideAppBar> {
  late bool _blur = widget.visible;

  @override
  void didUpdateWidget(_AutoHideAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible) _blur = true;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      key: const Key('top-app-bar-slide'),
      duration: kThemeAnimationDuration,
      curve: Curves.easeOutCubic,
      offset: widget.visible ? Offset.zero : const Offset(0, -1),
      onEnd: () {
        if (!widget.visible && _blur) setState(() => _blur = false);
      },
      child: FrostedAppBar(
        bar: widget.bar,
        tintAlpha: AppTheme.frostedFloatingChromeAlpha,
        blur: _blur,
      ),
    );
  }
}
