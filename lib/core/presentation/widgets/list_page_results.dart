part of 'list_page_scaffold.dart';

/// Renders one snapshot of the list. The scaffold handles input and decides
/// when to request pages; only populated views participate in pagination.
class _ListPageResults<T> extends ConsumerWidget {
  const _ListPageResults({
    required this.page,
    required this.padding,
    required this.topInset,
    required this.refreshOffset,
    required this.onScroll,
    required this.onMetrics,
    required this.onColumnScroll,
  });

  final ListPageScaffold<T> page;
  final EdgeInsetsGeometry padding;
  final double topInset;
  final double refreshOffset;
  final bool Function(ScrollNotification) onScroll;
  final bool Function(ScrollMetricsNotification) onMetrics;
  final void Function(PointerSignalEvent, GridColumnSetting, int)
  onColumnScroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return page.provider.when(
      data: (items) => _buildData(context, items),
      loading: () => _buildLoading(context),
      error: (error, _) {
        // A fresh install has no server yet. Offer setup rather than Retry.
        if (ref.read(serverUrlProvider).isEmpty) {
          return ErrorStateView(
            message: context.l10n.to_get_started_configure_stash_server,
            retryLabel: context.l10n.common_configure_now,
            onRetry: () => unawaited(context.push('/settings/server')),
          );
        }
        return ErrorStateView(
          message: context.requestErrorMessage(error),
          onRetry: page.onRefresh,
        );
      },
    );
  }

  SliverGridDelegate? _gridDelegate(BuildContext context) {
    final delegate = page.gridDelegate;
    if (delegate is! SliverGridDelegateWithFixedCrossAxisCount) return delegate;
    // Explicit delegates own their count unless the page supplies a per-size
    // override. Desktop widths reuse the tablet override.
    final count = Responsive.isMobile(context)
        ? page.mobileCrossAxisCount
        : page.tabletCrossAxisCount;
    if (count == null || count == delegate.crossAxisCount) return delegate;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: count,
      mainAxisSpacing: delegate.mainAxisSpacing,
      crossAxisSpacing: delegate.crossAxisSpacing,
      childAspectRatio: delegate.childAspectRatio,
      mainAxisExtent: delegate.mainAxisExtent,
    );
  }

  Widget _buildData(BuildContext context, List<T> items) {
    final customBody = page.customBody;
    Widget body;
    if (customBody != null) {
      // A custom feed owns its scroll view and needs a box offset instead.
      body = Padding(
        padding: EdgeInsets.only(top: topInset),
        child: customBody,
      );
    } else if (items.isEmpty) {
      return _buildEmpty(context);
    } else {
      final delegate = _gridDelegate(context);
      final fixed = delegate is SliverGridDelegateWithFixedCrossAxisCount
          ? delegate
          : null;
      final size = MediaQuery.sizeOf(context);
      final widthBuilder = page.memCacheWidthBuilder;
      final width = widthBuilder != null
          ? widthBuilder(context, delegate != null)
          : fixed != null
          ? (size.width / fixed.crossAxisCount * 1.5).toInt()
          : size.width > 600
          ? 600
          : size.width.toInt();
      Widget itemBuilder(BuildContext context, int index) =>
          page.itemBuilder!(context, items[index], width, null);

      body = delegate == null
          ? ListView.builder(
              controller: page.scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding,
              scrollCacheExtent: const ScrollCacheExtent.viewport(2.0),
              itemCount: items.length,
              itemBuilder: itemBuilder,
            )
          : _buildGrid(context, delegate, fixed, items.length, itemBuilder);

      final setting = page.gridColumnSetting;
      if (fixed != null && setting != null) {
        body = Stack(
          fit: StackFit.expand,
          children: [
            body,
            // Hit-test before the scrollable so Ctrl+wheel can consume the
            // signal without scrolling the grid or zooming the platform.
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerSignal: (event) =>
                    onColumnScroll(event, setting, fixed.crossAxisCount),
              ),
            ),
          ],
        );
      }
    }

    if (page.onRefresh != null) {
      body = RefreshIndicator(
        onRefresh: page.onRefresh!,
        edgeOffset: refreshOffset,
        child: body,
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: onScroll,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: onMetrics,
        child: body,
      ),
    );
  }

  Widget _buildGrid(
    BuildContext context,
    SliverGridDelegate delegate,
    SliverGridDelegateWithFixedCrossAxisCount? fixed,
    int count,
    IndexedWidgetBuilder itemBuilder,
  ) {
    final horizontalPadding = padding
        .resolve(Directionality.of(context))
        .horizontal;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth ||
            constraints.maxWidth <= horizontalPadding) {
          return const SizedBox.shrink();
        }
        if (!page.useMasonry) {
          return GridView.builder(
            controller: page.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            scrollCacheExtent: const ScrollCacheExtent.viewport(2.0),
            gridDelegate: delegate,
            itemCount: count,
            itemBuilder: itemBuilder,
          );
        }
        if (page.scrollHeader != null) {
          return _headerScrollView(
            context,
            _masonrySliver(fixed, count, itemBuilder),
            controller: page.scrollController,
          );
        }
        return MasonryGridView.builder(
          controller: page.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          cacheExtent: MediaQuery.sizeOf(context).height * 3,
          gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: fixed?.crossAxisCount ?? 1,
          ),
          mainAxisSpacing: fixed?.mainAxisSpacing ?? 0.0,
          crossAxisSpacing: fixed?.crossAxisSpacing ?? 0.0,
          itemCount: count,
          itemBuilder: itemBuilder,
        );
      },
    );
  }

  Widget _masonrySliver(
    SliverGridDelegateWithFixedCrossAxisCount? fixed,
    int count,
    IndexedWidgetBuilder itemBuilder,
  ) => SliverMasonryGrid.count(
    crossAxisCount: fixed?.crossAxisCount ?? 1,
    mainAxisSpacing: fixed?.mainAxisSpacing ?? 0.0,
    crossAxisSpacing: fixed?.crossAxisSpacing ?? 0.0,
    childCount: count,
    itemBuilder: itemBuilder,
  );

  /// The header carries the app-bar inset. Keep the page's own top padding
  /// between the header and the first row, including while loading.
  Widget _headerScrollView(
    BuildContext context,
    Widget itemsSliver, {
    ScrollController? controller,
  }) {
    final direction = Directionality.of(context);
    final resolved = padding.resolve(direction);
    final itemsTop = page.padding?.resolve(direction).top ?? 0.0;
    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      scrollCacheExtent: ScrollCacheExtent.pixels(
        MediaQuery.sizeOf(context).height * 3,
      ),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(top: resolved.top - itemsTop),
          sliver: SliverToBoxAdapter(child: page.scrollHeader),
        ),
        SliverPadding(
          padding: resolved.copyWith(top: itemsTop),
          sliver: itemsSliver,
        ),
      ],
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final message = Center(
      child: Text(
        page.emptyMessage == 'No items found'
            ? context.l10n.common_no_items
            : page.emptyMessage,
        textAlign: TextAlign.center,
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
    final hasHeader = page.scrollHeader != null;
    return RefreshIndicator(
      onRefresh: page.onRefresh ?? () async {},
      edgeOffset: hasHeader ? refreshOffset : 0.0,
      child: hasHeader
          ? _headerScrollView(
              context,
              SliverFillRemaining(hasScrollBody: false, child: message),
              controller: page.scrollController,
            )
          : SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding,
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.7,
                child: message,
              ),
            ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    final delegate = _gridDelegate(context);
    Widget loadingItem(BuildContext context, int index) =>
        page.loadingItemBuilder?.call(context, delegate != null, index) ??
        const Card(child: AspectRatio(aspectRatio: 16 / 9));

    if (delegate == null) {
      return ListView.builder(
        padding: padding,
        scrollCacheExtent: const ScrollCacheExtent.viewport(1.0),
        itemCount: 5,
        itemBuilder: loadingItem,
      );
    }
    if (page.useMasonry) {
      final fixed = delegate is SliverGridDelegateWithFixedCrossAxisCount
          ? delegate
          : null;
      return _headerScrollView(context, _masonrySliver(fixed, 8, loadingItem));
    }
    if (page.scrollHeader != null) {
      return _headerScrollView(
        context,
        SliverGrid.builder(
          gridDelegate: delegate,
          itemCount: 8,
          itemBuilder: loadingItem,
        ),
      );
    }
    return GridView.builder(
      padding: padding,
      scrollCacheExtent: const ScrollCacheExtent.viewport(1.0),
      gridDelegate: delegate,
      itemCount: 8,
      itemBuilder: loadingItem,
    );
  }
}
