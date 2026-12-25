import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene_saved_filter_config.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_tagger_controller.dart';
import 'package:stash_app_flutter/features/scenes/presentation/scene_sort.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_filter_panel.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_tool_layout.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/stashbox_provider.dart';

/// Search, filtering and run controls shared by compact and wide tagger layouts.
class TaggerControls extends StatelessWidget {
  const TaggerControls({
    super.key,
    required this.tagger,
    required this.searchController,
    required this.presets,
    required this.stashBoxesAsync,
    required this.showHeading,
  });

  final SceneTaggerController tagger;
  final TextEditingController searchController;
  final Future<List<SceneSavedFilterConfig>>? presets;
  final AsyncValue<List<StashBoxEndpoint>> stashBoxesAsync;
  final bool showHeading;

  static const _sortOptions = [
    SceneSortField.date,
    SceneSortField.title,
    SceneSortField.createdAt,
    SceneSortField.updatedAt,
    SceneSortField.duration,
    SceneSortField.random,
  ];

  Future<void> _openFilterPanel(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => SceneFilterPanel(
          initialFilter: tagger.filter,
          initialOrganized: tagger.organized,
          onApply: tagger.applyFilter,
          onSaveDefault: tagger.applyFilter,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dims = context.dimensions;
    final random = tagger.mode == TaggerMode.randomUnorganized;
    final canEditPageOptions = !random && !tagger.scraping;
    final gap = SizedBox(height: dims.spacingSmall * 1.5);
    final menuTheme = theme.inputDecorationTheme.copyWith(
      contentPadding: EdgeInsets.all(dims.spacingSmall),
    );
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppTheme.radiusExtraLarge),
      child: Padding(
        padding: EdgeInsets.symmetric(
          // The compact scroll view already supplies a horizontal gutter.
          horizontal: showHeading ? dims.spacingMedium : dims.spacingSmall,
          vertical: dims.spacingMedium,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHeading) ...[
              SceneToolPanelHeading(
                icon: Icons.tune_rounded,
                title: context.l10n.configuration,
              ),
              SizedBox(height: dims.spacingMedium),
            ],
            DropdownMenu<TaggerMode>(
              expandedInsets: EdgeInsets.zero,
              inputDecorationTheme: menuTheme,
              selectOnly: true,
              maxLines: null,
              enabled: !tagger.scraping,
              initialSelection: tagger.mode,
              label: Text(context.l10n.mode),
              dropdownMenuEntries: [
                DropdownMenuEntry(
                  value: TaggerMode.currentPage,
                  label: context.l10n.scene_tagger_current_page,
                ),
                DropdownMenuEntry(
                  value: TaggerMode.randomUnorganized,
                  label: context.l10n.scene_tagger_random_unorganized,
                ),
              ],
              onSelected: (value) {
                if (value == null || value == tagger.mode) return;
                tagger.setMode(value);
              },
            ),
            if (random)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.scene_tagger_hide_unmatched),
                value: tagger.hideUnmatched,
                onChanged: tagger.setHideUnmatched,
              )
            else ...[
              gap,
              TextField(
                enabled: !tagger.scraping,
                controller: searchController,
                decoration: InputDecoration(
                  labelText: context.l10n.common_search,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: const OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => tagger.reload(),
              ),
            ],
            gap,
            Row(
              children: [
                Expanded(
                  flex: 4,
                  child: DropdownMenu<int>(
                    inputDecorationTheme: menuTheme,
                    selectOnly: true,
                    enabled: canEditPageOptions,
                    showTrailingIcon: !random,
                    expandedInsets: EdgeInsets.zero,
                    initialSelection: tagger.pageSize,
                    label: Text(context.l10n.page_size),
                    dropdownMenuEntries: SceneTaggerController.pageSizeOptions
                        .map(
                          (size) =>
                              DropdownMenuEntry(value: size, label: '$size'),
                        )
                        .toList(growable: false),
                    onSelected: (value) {
                      if (value == null) return;
                      tagger.setPageSize(value);
                    },
                  ),
                ),
                SizedBox(width: dims.spacingSmall),
                Expanded(
                  flex: 5,
                  child: DropdownMenu<String>(
                    inputDecorationTheme: menuTheme,
                    selectOnly: true,
                    maxLines: null,
                    expandedInsets: EdgeInsets.zero,
                    enabled: canEditPageOptions,
                    showTrailingIcon: !random,
                    initialSelection: random
                        ? SceneSortField.random.key
                        : tagger.sort,
                    label: Text(context.l10n.sort),
                    dropdownMenuEntries: [
                      for (final field in _sortOptions)
                        DropdownMenuEntry(
                          value: field.key,
                          label: field.label(context),
                        ),
                    ],
                    onSelected: tagger.setSort,
                  ),
                ),
              ],
            ),
            gap,
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: true, label: Text(context.l10n.desc)),
                ButtonSegment(value: false, label: Text(context.l10n.asc)),
              ],
              selected: {random || tagger.descending},
              onSelectionChanged: !canEditPageOptions
                  ? null
                  : (selection) => tagger.setDescending(selection.first),
            ),
            if (!random) ...[
              gap,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: tagger.scraping
                          ? null
                          : () => _openFilterPanel(context),
                      icon: const Icon(Icons.filter_list_rounded),
                      label: Text(context.l10n.filter),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FutureBuilder<List<SceneSavedFilterConfig>>(
                      future: presets,
                      builder: (context, snapshot) {
                        final presets = snapshot.data ?? const [];
                        return PopupMenuButton<SceneSavedFilterConfig>(
                          tooltip: context.l10n.load_preset,
                          enabled: !tagger.scraping && presets.isNotEmpty,
                          onSelected: (preset) {
                            searchController.text = preset.searchQuery;
                            tagger.applyPreset(preset);
                          },
                          itemBuilder: (context) => [
                            for (final preset in presets)
                              PopupMenuItem(
                                value: preset,
                                child: Text(preset.name),
                              ),
                          ],
                          child: IgnorePointer(
                            child: OutlinedButton.icon(
                              onPressed: tagger.scraping || presets.isEmpty
                                  ? null
                                  : () {},
                              icon: const Icon(Icons.bookmark_rounded),
                              label: Text(context.l10n.preset),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
            Padding(
              padding: EdgeInsets.symmetric(vertical: dims.spacingMedium),
              child: const Divider(height: 1),
            ),
            stashBoxesAsync.when(
              data: (stashBoxes) {
                final endpoint =
                    stashBoxes.any((box) => box.endpoint == tagger.endpoint)
                    ? tagger.endpoint
                    : stashBoxes.firstOrNull?.endpoint;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownMenu<String>(
                      expandedInsets: EdgeInsets.zero,
                      enabled: !tagger.scraping,
                      inputDecorationTheme: menuTheme,
                      selectOnly: true,
                      leadingIcon: const Icon(Icons.cloud_sync_rounded),
                      initialSelection: endpoint,
                      label: Text(context.l10n.stash_box_scraper),
                      dropdownMenuEntries: stashBoxes
                          .map(
                            (box) => DropdownMenuEntry(
                              value: box.endpoint,
                              label: box.name.isEmpty ? box.endpoint : box.name,
                            ),
                          )
                          .toList(growable: false),
                      onSelected: tagger.setEndpoint,
                    ),
                    gap,
                    FilledButton.icon(
                      onPressed:
                          endpoint == null ||
                              tagger.scraping ||
                              tagger.loadingScenes ||
                              (!random && tagger.sceneCount == 0)
                          ? null
                          : () => tagger.startTagging(endpoint),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      icon: tagger.scraping
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sell_rounded),
                      label: Text(context.l10n.start_tagging),
                    ),
                    if (tagger.scraping)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: OutlinedButton.icon(
                          onPressed: tagger.requestStop,
                          icon: const Icon(Icons.stop_circle_outlined),
                          label: Text(context.l10n.stop),
                        ),
                      ),
                    gap,
                    Material(
                      color: colors.primaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.query_stats_rounded,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                random
                                    ? context.l10n.scene_tagger_checked_count(
                                        tagger.scrapedCount,
                                      )
                                    : context.l10n.scene_tagger_progress(
                                        tagger.scrapedCount,
                                        tagger.sceneCount,
                                      ),
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(
                context.l10n.unable_to_load_stash_boxes(
                  context.requestErrorMessage(error),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
