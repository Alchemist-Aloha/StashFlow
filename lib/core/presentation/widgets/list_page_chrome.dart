part of 'list_page_scaffold.dart';

/// Build the actual bar here so the scaffold can reserve its preferred height
/// before laying out the scrolling content.
FrostedAppBar _buildListPageAppBar<T>(
  BuildContext context, {
  required ListPageScaffold<T> page,
  required bool isDesktop,
  required bool isAndroidTv,
  required SearchController searchController,
  required String historyKey,
  required VoidCallback onOpenSearch,
  required VoidCallback onCloseSearch,
}) {
  final randomFab = isAndroidTv
      ? _tvRandomAction(page.floatingActionButton)
      : null;
  return FrostedAppBar(
    bar: AppBar(
      leading: page.leading,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: page.showAppBarTitle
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
                      page.title,
                      style:
                          page.titleTextStyle ??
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
        if (isAndroidTv) ...page.actions,
        if (randomFab != null)
          IconButton(
            key: const Key('tv_toolbar_random'),
            icon: randomFab.child ?? const Icon(Icons.casino_outlined),
            onPressed: randomFab.onPressed,
            tooltip: randomFab.tooltip ?? context.l10n.random_scene,
          ),
        if (!page.searchOnlyAppBar &&
            (isDesktop || isAndroidTv) &&
            page.onRefresh != null)
          IconButton(
            key: const Key('list_page_refresh'),
            icon: const Icon(Icons.refresh_rounded),
            onPressed: page.onRefresh,
            tooltip: context.l10n.common_refresh,
          ),
        SearchAnchor(
          searchController: searchController,
          viewOnClose: onCloseSearch,
          builder: (context, _) => IconButton(
            icon: const Icon(Icons.search),
            onPressed: onOpenSearch,
            tooltip: context.l10n.common_search,
          ),
          viewHintText: page.searchHint,
          viewOnSubmitted: searchController.closeView,
          suggestionsBuilder: (context, controller) => [
            _ListSearchHistory(
              historyKey: historyKey,
              onSelected: controller.closeView,
            ),
          ],
        ),
        if (!page.searchOnlyAppBar) ...[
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
}

class _ListSearchHistory extends ConsumerWidget {
  const _ListSearchHistory({
    required this.historyKey,
    required this.onSelected,
  });

  final String historyKey;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = searchHistoryProvider(historyKey);
    final history = ref.watch(provider);
    return Column(
      children: [
        if (history.isNotEmpty)
          SectionHeader(
            title: context.l10n.recent_searches,
            actionLabel: context.l10n.common_clear_history,
            onViewAll: () => unawaited(ref.read(provider.notifier).clearAll()),
            padding: EdgeInsets.symmetric(
              horizontal: context.dimensions.spacingMedium,
              vertical: context.dimensions.spacingSmall,
            ),
          ),
        for (final item in history)
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(item),
            trailing: IconButton(
              tooltip: context.l10n.common_close,
              icon: const Icon(Icons.close),
              onPressed: () =>
                  unawaited(ref.read(provider.notifier).removeQuery(item)),
            ),
            onTap: () => onSelected(item),
          ),
      ],
    );
  }
}

class _ListSearchBanner extends StatelessWidget {
  const _ListSearchBanner({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final dimensions = context.dimensions;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dimensions.spacingMedium,
        vertical: dimensions.spacingSmall,
      ),
      color: context.colors.surfaceVariant,
      child: Row(
        children: [
          Icon(Icons.search, size: 16 * dimensions.fontSizeFactor),
          SizedBox(width: dimensions.spacingSmall),
          Expanded(
            child: Text(
              context.l10n.common_searching_for(query),
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            tooltip: context.l10n.common_close,
            icon: Icon(Icons.close, size: 20 * dimensions.fontSizeFactor),
            onPressed: onClear,
          ),
        ],
      ),
    );
  }
}

class _ListActionPill extends StatelessWidget {
  const _ListActionPill({
    required this.surfaceKey,
    required this.actions,
    required this.onResize,
  });

  final GlobalKey surfaceKey;
  final List<Widget> actions;
  final VoidCallback onResize;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<SizeChangedLayoutNotification>(
      onNotification: (_) {
        onResize();
        return false;
      },
      child: SizeChangedLayoutNotifier(
        child: Center(
          child: FrostedSurface(
            key: surfaceKey,
            padding: const EdgeInsets.all(4),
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
            child: Row(mainAxisSize: MainAxisSize.min, children: actions),
          ),
        ),
      ),
    );
  }
}

/// Drop the blur only once the bar is offscreen, and restore it as soon as
/// it starts sliding back in.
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
      child: ExcludeFocus(
        excluding: !widget.visible,
        child: FrostedAppBar(
          bar: widget.bar,
          tintAlpha: AppTheme.frostedFloatingChromeAlpha,
          blur: _blur,
        ),
      ),
    );
  }
}
