part of 'list_page_scaffold.dart';

FloatingActionButton? _tvRandomAction(Widget? fab) =>
    fab is FloatingActionButton && fab.onPressed != null ? fab : null;

/// Owns the remote handlers and focus nodes only while a TV layout is mounted.
class _TvListPage<T> extends StatefulWidget {
  const _TvListPage({
    required this.page,
    required this.onOpenSearch,
    required this.topBar,
    required this.body,
  });

  final ListPageScaffold<T> page;
  final VoidCallback onOpenSearch;
  final Widget? topBar;
  final Widget body;

  @override
  State<_TvListPage<T>> createState() => _TvListPageState<T>();
}

class _TvListPageState<T> extends State<_TvListPage<T>> {
  final _topBarFocus = FocusNode(
    debugLabel: 'tv_list_top_bar',
    skipTraversal: true,
    canRequestFocus: false,
  );
  Timer? _leftHoldTimer;
  late final VoidCallback _unregisterLongBack;

  @override
  void initState() {
    super.initState();
    _unregisterLongBack = AndroidTvPlatform.registerLongBackHandler(
      _handleLongBack,
    );
  }

  @override
  void dispose() {
    _leftHoldTimer?.cancel();
    _unregisterLongBack();
    _topBarFocus.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    unawaited(
      widget.page.scrollController!.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      ),
    );
    for (final node in _topBarFocus.traversalDescendants) {
      if (node.canRequestFocus) {
        node.requestFocus();
        break;
      }
    }
  }

  bool _handleLongBack() {
    if (!mounted || !TickerMode.valuesOf(context).enabled) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;

    final page = widget.page;
    final shell = TvShellController.maybeRead(context);
    final randomFab = _tvRandomAction(page.floatingActionButton);
    final controller = page.scrollController;
    final quickActions = <TvQuickAction>[
      if (controller != null && controller.hasClients && controller.offset > 16)
        TvQuickAction(
          icon: Icons.vertical_align_top_rounded,
          label: context.l10n.tv_scroll_to_top,
          onSelected: _scrollToTop,
        ),
      TvQuickAction(
        icon: Icons.search,
        label: context.l10n.common_search,
        onSelected: widget.onOpenSearch,
      ),
      if (page.onSortPressed != null)
        TvQuickAction(
          icon: Icons.sort,
          label: context.l10n.common_sort,
          onSelected: page.onSortPressed!,
        ),
      if (page.onFilterPressed != null)
        TvQuickAction(
          icon: Icons.filter_list,
          label: context.l10n.common_filter,
          onSelected: page.onFilterPressed!,
        ),
      if (randomFab != null)
        TvQuickAction(
          icon: Icons.casino_outlined,
          label: randomFab.tooltip ?? context.l10n.random_scene,
          onSelected: randomFab.onPressed!,
        ),
      if (page.onRefresh != null)
        TvQuickAction(
          icon: Icons.refresh_rounded,
          label: context.l10n.common_refresh,
          onSelected: () => unawaited(widget.page.onRefresh!()),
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
      if (!page.searchOnlyAppBar) ...[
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

  KeyEventResult _handleBodyKeyEvent(FocusNode node, KeyEvent event) {
    if (isTvEditingText() ||
        classifyTvRemoteKey(event.logicalKey) != TvRemoteButton.left) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent && _leftHoldTimer == null) {
      _leftHoldTimer = Timer(const Duration(milliseconds: 450), () {
        _leftHoldTimer = null;
        if (mounted) {
          TvShellController.maybeRead(context)?.focusNavigationRail();
        }
      });
    } else if (event is KeyUpEvent) {
      _leftHoldTimer?.cancel();
      _leftHoldTimer = null;
    }
    // Allow normal single-press Left traversal without waiting for the timer.
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final body = Focus(
      skipTraversal: true,
      canRequestFocus: false,
      onKeyEvent: _handleBodyKeyEvent,
      child: widget.body,
    );
    final topBar = widget.topBar;
    if (topBar == null) return body;
    // Dock above the viewport so ensureVisible never scrolls a focused card
    // underneath the toolbar.
    return Column(
      children: [
        Focus(
          focusNode: _topBarFocus,
          canRequestFocus: false,
          skipTraversal: true,
          child: topBar,
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: body,
          ),
        ),
      ],
    );
  }
}
