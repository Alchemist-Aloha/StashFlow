import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent, ScrollDirection;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/graphql/graphql_client.dart';
import '../../data/preferences/search_history_provider.dart';
import '../../tv/android_tv_provider.dart';
import '../../tv/tv_key_handler.dart';
import '../../tv/tv_quick_menu.dart';
import '../../utils/l10n_extensions.dart';
import '../../utils/pagination.dart';
import '../../utils/responsive.dart';
import '../providers/desktop_capabilities_provider.dart';
import '../providers/layout_settings_provider.dart';
import '../providers/navigation_customization_provider.dart';
import '../theme/app_theme.dart';
import 'error_state_view.dart';
import 'frosted_app_bar.dart';
import 'frosted_surface.dart';
import 'pagination_feedback.dart';
import 'section_header.dart';
import 'stats_floating_panel.dart';

part 'list_page_chrome.dart';
part 'list_page_results.dart';
part 'list_page_tv.dart';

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

  /// Opens the sort panel from the TV Quick Menu.
  final VoidCallback? onSortPressed;

  /// Opens the filter panel from the TV Quick Menu.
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

  @override
  void initState() {
    super.initState();
    _historyKey =
        widget.searchHistoryKey ??
        'search_history_${widget.title.toLowerCase().replaceAll(' ', '_')}';
    _syncSearchQuery(widget.searchQuery);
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
    _searchController.dispose();
    _topAppBarVisible.dispose();
    super.dispose();
  }

  void _openSearch() {
    _lastSubmittedText = _searchController.text;
    _searchController.openView();
  }

  void _submitSearch() {
    final text = _searchController.text;
    if (text == _lastSubmittedText) return;
    _lastSubmittedText = text;
    setState(() => _currentQuery = text.isEmpty ? null : text);
    widget.onSearchChanged(text);
    if (text.isNotEmpty) {
      unawaited(
        ref.read(searchHistoryProvider(_historyKey).notifier).addQuery(text),
      );
    }
  }

  void _clearSearch() {
    setState(() => _currentQuery = null);
    widget.onSearchChanged('');
  }

  bool _onScroll(ScrollNotification notification) {
    if (!shouldLoadNextPage(notification.metrics)) return false;
    final now = DateTime.now();
    if (_lastFetchTime == null ||
        now.difference(_lastFetchTime!) > _fetchThreshold) {
      _lastFetchTime = now;
      _fetchNextPage();
    }
    return false;
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    // Short pages never scroll. Let providers coalesce requests from layout
    // independently of the scroll throttle, including after viewport resizes.
    final metrics = notification.metrics;
    if (notification.depth == 0 &&
        (metrics.maxScrollExtent <= 0 || shouldLoadNextPage(metrics))) {
      _fetchNextPage();
    }
    return false;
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

  void _onPointerSignal(PointerSignalEvent event, bool isDesktop) {
    if (event is! PointerScrollEvent) return;
    if (isDesktop && event.scrollDelta.dx < -30) {
      final now = DateTime.now();
      if ((_lastHorizontalSwipeTime == null ||
              now.difference(_lastHorizontalSwipeTime!) >
                  _horizontalSwipeThreshold) &&
          context.canPop()) {
        _lastHorizontalSwipeTime = now;
        context.pop();
      }
    }

    final refresh = widget.onRefresh;
    final controller = widget.scrollController;
    if (refresh != null &&
        event.kind == PointerDeviceKind.trackpad &&
        event.scrollDelta.dy < -50 &&
        controller != null &&
        controller.hasClients &&
        controller.position.pixels <= 0) {
      unawaited(refresh());
    }
  }

  bool _onUserScroll(UserScrollNotification notification) {
    if (notification.metrics.axis == Axis.vertical &&
        notification.direction != ScrollDirection.idle) {
      _topAppBarVisible.value =
          notification.direction == ScrollDirection.forward;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ref.watch(desktopCapabilitiesProvider);
    final isAndroidTv = ref.watch(androidTvModeProvider);
    // The TV toolbar must stay reachable by D-pad, and custom feeds own
    // their vertical swipes.
    final autoHide =
        !isAndroidTv &&
        widget.customBody == null &&
        ref.watch(autoHideTopAppBarProvider);

    final appBar = widget.hideAppBar
        ? null
        : _buildListPageAppBar(
            context,
            page: widget,
            isDesktop: isDesktop,
            isAndroidTv: isAndroidTv,
            searchController: _searchController,
            historyKey: _historyKey,
            onOpenSearch: _openSearch,
            onCloseSearch: _submitSearch,
          );
    final topBar = appBar == null
        ? null
        : ValueListenableBuilder<bool>(
            valueListenable: _topAppBarVisible,
            builder: (context, visible, _) =>
                _AutoHideAppBar(bar: appBar.bar, visible: visible || !autoHide),
          );

    // A fixed scroll inset keeps the list out of the bar's animation.
    final topInset = isAndroidTv ? 0.0 : appBar?.topInset(context) ?? 0.0;
    Widget body = NotificationListener<UserScrollNotification>(
      onNotification: autoHide ? _onUserScroll : null,
      child: Listener(
        onPointerSignal: (event) => _onPointerSignal(event, isDesktop),
        child: _buildContent(topInset, isAndroidTv),
      ),
    );
    if (isAndroidTv) {
      body = _TvListPage(
        page: widget,
        onOpenSearch: _openSearch,
        topBar: topBar,
        body: body,
      );
    } else if (topBar != null) {
      body = Stack(
        children: [
          body,
          Positioned(top: 0, left: 0, right: 0, child: topBar),
        ],
      );
    }

    // Share ShellPage's backdrop readback with the mini player when possible.
    if (topBar != null &&
        context.findAncestorWidgetOfExactType<BackdropGroup>() == null) {
      body = BackdropGroup(child: body);
    }
    return Scaffold(
      body: body,
      floatingActionButton: isAndroidTv ? null : widget.floatingActionButton,
    );
  }

  Widget _buildContent(double topInset, bool isAndroidTv) {
    final query = _currentQuery;
    final hasLeadingBar = query != null || widget.sortBar != null;
    // Search and sort take the inset as a box offset. Otherwise rows scroll
    // behind the frosted app bar and the scroll view carries the inset.
    final scrollInset = hasLeadingBar ? 0.0 : topInset;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final showPill = !isAndroidTv && widget.actions.isNotEmpty;
    if (showPill) _measureActionPill();
    final gap = context.dimensions.spacingMedium;
    final padding = (widget.padding ?? EdgeInsets.zero).add(
      EdgeInsets.only(
        top: scrollInset,
        bottom: bottomInset + (showPill ? _actionPillHeight + gap : 0.0),
      ),
    );

    return Stack(
      children: [
        Column(
          children: [
            if (hasLeadingBar)
              Padding(
                padding: EdgeInsets.only(top: topInset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (query != null)
                      _ListSearchBanner(query: query, onClear: _clearSearch),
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
                    child: _ListPageResults(
                      page: widget,
                      padding: padding,
                      topInset: topInset,
                      refreshOffset: scrollInset,
                      onScroll: _onScroll,
                      onMetrics: _onMetrics,
                      onColumnScroll: _handleColumnScroll,
                    ),
                  ),
                  if (!isAndroidTv && widget.stickyHeader != null)
                    Positioned(
                      top: scrollInset,
                      left: 0,
                      right: 0,
                      child: widget.stickyHeader!,
                    ),
                ],
              ),
            ),
          ],
        ),
        if (showPill)
          Positioned(
            bottom: bottomInset + gap,
            left: 0,
            right: 0,
            child: _ListActionPill(
              surfaceKey: _actionPillKey,
              actions: widget.actions,
              onResize: _measureActionPill,
            ),
          ),
      ],
    );
  }
}
