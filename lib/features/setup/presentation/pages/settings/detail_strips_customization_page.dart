import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/presentation/providers/detail_strip_order.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/settings_page_shell.dart';

/// Lets users order the horizontal rows of each details page.
class DetailStripsCustomizationPage extends ConsumerWidget {
  const DetailStripsCustomizationPage({super.key});

  static String _pageLabel(BuildContext context, DetailStripPage page) =>
      switch (page) {
        DetailStripPage.scene => context.l10n.details_scene,
        DetailStripPage.performer => context.l10n.details_performer,
        DetailStripPage.studio => context.l10n.details_studio,
        DetailStripPage.tag => context.l10n.details_tag,
        DetailStripPage.gallery => context.l10n.details_gallery,
      };

  /// Matches the heading each row has on [page].
  static String _stripLabel(
    BuildContext context,
    DetailStripPage page,
    DetailStrip strip,
  ) => switch (strip) {
    DetailStrip.scenes =>
      page == DetailStripPage.gallery
          ? context.l10n.scenes_title
          : context.l10n.details_media,
    DetailStrip.galleries => context.l10n.details_galleries,
    DetailStrip.images => context.l10n.images_title,
    DetailStrip.chapters => context.l10n.gallery_chapters_title,
    DetailStrip.performers => context.l10n.performers_title,
    DetailStrip.moreFromStudio => context.l10n.details_more_from_studio,
    DetailStrip.moreFromPerformers => context.l10n.details_more_from_performers,
    DetailStrip.moreFromFolder => context.l10n.details_more_from_folder,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handleSize = context.dimensions.buttonHeight.clamp(
      48.0,
      double.infinity,
    );
    return SettingsPageShell(
      title: context.l10n.settings_interface_detail_strips,
      child: SettingsPageBody(
        padding: EdgeInsets.all(context.dimensions.spacingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.settings_interface_detail_strips_subtitle,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    for (final page in DetailStripPage.values) {
                      unawaited(
                        ref
                            .read(detailStripOrderProvider(page).notifier)
                            .reset(),
                      );
                    }
                  },
                  child: Text(context.l10n.common_reset),
                ),
              ],
            ),
            SizedBox(height: context.dimensions.spacingMedium),
            for (final page in DetailStripPage.values)
              SettingsSectionCard(
                key: ValueKey(page),
                title: _pageLabel(context, page),
                child: ReorderableListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  onReorderItem: (oldIndex, newIndex) => unawaited(
                    ref
                        .read(detailStripOrderProvider(page).notifier)
                        .reorder(oldIndex, newIndex),
                  ),
                  children: [
                    for (final (index, strip)
                        in ref.watch(detailStripOrderProvider(page)).indexed)
                      ListTile(
                        key: ValueKey(strip),
                        leading: ReorderableDragStartListener(
                          index: index,
                          child: SizedBox.square(
                            dimension: handleSize,
                            child: Icon(
                              Icons.drag_handle,
                              size: 24 * context.dimensions.fontSizeFactor,
                            ),
                          ),
                        ),
                        title: Text(_stripLabel(context, page, strip)),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
