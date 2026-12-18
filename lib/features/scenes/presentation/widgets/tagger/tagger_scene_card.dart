import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/domain/entities/scraped/scraped_scene.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/utils/format_duration.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_tagger_controller.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/tagger/scene_preview_player.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/tagger/scraped_image_preview.dart';

/// Compares a local scene with the selected match and offers review actions.
class TaggerSceneCard extends StatelessWidget {
  const TaggerSceneCard({
    super.key,
    required this.scene,
    required this.result,
    required this.isPreviewActive,
    required this.onOpen,
    required this.openFocus,
    required this.saving,
    required this.onApply,
    required this.onSkip,
    required this.onSelectMatch,
    required this.onCreatePerformersChanged,
    required this.onToggleExpanded,
    required this.onPreviewActivate,
  });

  final Scene scene;
  final TaggerResult? result;
  final bool isPreviewActive;
  final VoidCallback onOpen;
  final FocusNode? openFocus;
  final bool saving;
  final ValueChanged<BuildContext> onApply;
  final ValueChanged<BuildContext> onSkip;
  final ValueChanged<int> onSelectMatch;
  final ValueChanged<bool> onCreatePerformersChanged;
  final VoidCallback onToggleExpanded;
  final VoidCallback onPreviewActivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final matches = result?.matches ?? const <ScrapedScene>[];
    final hasMatches = matches.isNotEmpty;
    final expanded = result?.expanded ?? false;
    final scraped = result?.selected;
    final dims = context.dimensions;
    final l10n = context.l10n;
    final image = scraped?.image;
    final unmatched = result?.unmatchedNames ?? '';
    final local = ScenePreviewPlayer(
      key: ValueKey('scene_preview_player_${scene.id}'),
      scene: scene,
      isActive: isPreviewActive,
      onActivate: onPreviewActivate,
    );
    final hasImage = image != null && image.trim().isNotEmpty;
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return Card(
      margin: EdgeInsets.only(bottom: dims.spacingMedium),
      elevation: 0,
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      ),
      child: Padding(
        padding: EdgeInsets.all(dims.spacingSmall * 1.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: dims.spacingMedium,
                    children: [
                      Text(
                        '- ${l10n.local_scene_title}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.error,
                        ),
                      ),
                      if (hasMatches)
                        Text(
                          '+ ${l10n.scraped_metadata_title}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  focusNode: openFocus,
                  tooltip: l10n.open_scene,
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new),
                ),
              ],
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = landscape || constraints.maxWidth >= 720;
                final gap = dims.spacingSmall;
                final width = horizontal && hasImage
                    ? (constraints.maxWidth - gap) / 2
                    : constraints.maxWidth;
                final height = (width * 9 / 16).clamp(
                  0.0,
                  200.0 * dims.fontSizeFactor,
                );
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    SizedBox(width: width, height: height, child: local),
                    if (hasImage)
                      SizedBox(
                        width: width,
                        child: ScrapedImagePreview(
                          key: ValueKey('selected_scraped_image_${scene.id}'),
                          image: image,
                          height: height,
                        ),
                      ),
                  ],
                );
              },
            ),
            if (result != null && !hasMatches)
              Padding(
                padding: EdgeInsets.only(top: dims.spacingSmall),
                child: Text(
                  result!.error == null
                      ? l10n.scene_tagger_no_match
                      : l10n.common_error(result!.error!),
                ),
              ),
            _MetadataDiff(scene: scene, scraped: scraped),
            if (matches.length > 1) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onToggleExpanded,
                  icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
                  label: Text(
                    expanded
                        ? 'Collapse results'
                        : 'Show ${matches.length - 1} more result${matches.length == 2 ? '' : 's'}',
                  ),
                ),
              ),
            ],
            if (expanded && matches.length > 1) ...[
              const SizedBox(height: 8),
              for (var index = 0; index < matches.length; index++) ...[
                _ExpandedScrapedMatchCard(
                  sceneId: scene.id,
                  index: index,
                  total: matches.length,
                  scraped: matches[index],
                  selected: index == result!.selectedIndex,
                  onSelect: saving ? null : () => onSelectMatch(index),
                ),
                if (index < matches.length - 1) const SizedBox(height: 8),
              ],
            ],
            if (unmatched.isNotEmpty)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  l10n.scene_tagger_create_performers(unmatched),
                  style: theme.textTheme.bodyMedium,
                ),
                value: result!.createPerformers,
                onChanged: saving
                    ? null
                    : (value) => onCreatePerformersChanged(value!),
              ),
            SizedBox(height: dims.spacingMedium),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: TextButton.icon(
                    onPressed: saving ? null : () => onSkip(context),
                    icon: const Icon(Icons.skip_next_rounded),
                    label: Text(context.l10n.skip),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FilledButton.icon(
                    onPressed: saving || scraped == null
                        ? null
                        : () => onApply(context),
                    icon: saving
                        ? SizedBox.square(
                            dimension: dims.spacingMedium,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(context.l10n.apply),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetadataDiff extends StatelessWidget {
  const _MetadataDiff({this.scene, required this.scraped});

  final Scene? scene;
  final ScrapedScene? scraped;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final local = scene;
    final remote = scraped;
    final file = local?.files.firstOrNull;
    final fields = [
      (l10n.common_title, local?.title, remote?.title),
      (
        l10n.duration_title,
        _formatDuration(file?.duration),
        _formatDuration(remote?.duration),
      ),
      (l10n.common_date, _date(local?.date), _date(remote?.date)),
      (l10n.scenes_field_studio, local?.studioName, remote?.studio?.name),
      (
        l10n.nav_performers,
        local?.performerNames.join(', '),
        remote?.performers.map((p) => p.name).join(', '),
      ),
      (
        l10n.nav_tags,
        local?.tagNames.join(', '),
        remote?.tags.map((t) => t.name).join(', '),
      ),
      (l10n.common_details, local?.details, remote?.details),
      (l10n.scenes_field_urls, local?.urls.join(', '), remote?.urls.join(', ')),
    ];
    final theme = Theme.of(context);
    final gap = context.dimensions.spacingSmall;
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final path = local?.path?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (path != null && path.isNotEmpty) ...[
          SizedBox(height: gap),
          Text(l10n.scenes_field_path, style: labelStyle),
          SelectableText(path, style: theme.textTheme.bodyMedium),
        ],
        for (final (label, before, after) in fields)
          if ((before?.trim().isNotEmpty ?? false) ||
              (after?.trim().isNotEmpty ?? false))
            Padding(
              padding: EdgeInsets.only(top: gap),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(label, style: labelStyle),
                  if (before != null && before.trim().isNotEmpty)
                    _DiffLine(
                      text: before,
                      added: false,
                      details: label == l10n.common_details,
                    ),
                  if (after != null && after.trim().isNotEmpty)
                    _DiffLine(
                      text: after,
                      added: true,
                      details: label == l10n.common_details,
                    ),
                ],
              ),
            ),
        if (file != null) ...[
          SizedBox(height: gap),
          Text(l10n.files, style: labelStyle),
          SelectableText(
            '${file.width ?? 0}×${file.height ?? 0}',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }

  static String? _date(DateTime? value) =>
      value?.toIso8601String().split('T').first;
  static String? _formatDuration(num? seconds) =>
      seconds != null && seconds.isFinite && seconds > 0
      ? formatClockDuration(seconds)
      : null;
}

class _DiffLine extends StatelessWidget {
  const _DiffLine({
    required this.text,
    required this.added,
    required this.details,
  });

  final String text;
  final bool added;
  final bool details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = added ? theme.colorScheme.primary : theme.colorScheme.error;
    final gap = context.dimensions.spacingSmall;
    return ColoredBox(
      color: color.withValues(alpha: 0.07),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gap, vertical: gap / 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: gap * 2,
              child: Text(
                added ? '+' : '-',
                semanticsLabel: added
                    ? context.l10n.scraped_metadata_title
                    : context.l10n.local_scene_title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: details
                  ? _DetailsText(key: ValueKey((added, text)), text: text)
                  : SelectableText(text, style: theme.textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsText extends StatefulWidget {
  const _DetailsText({super.key, required this.text});
  final String text;

  @override
  State<_DetailsText> createState() => _DetailsTextState();
}

class _DetailsTextState extends State<_DetailsText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 4,
        )..layout(maxWidth: constraints.maxWidth);
        final overflow = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (overflow && !_expanded)
              Text(
                widget.text,
                style: style,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              )
            else
              SelectableText(widget.text, style: style),
            if (overflow)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(
                  _expanded
                      ? context.l10n.details_show_less
                      : context.l10n.details_show_more,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ExpandedScrapedMatchCard extends StatelessWidget {
  const _ExpandedScrapedMatchCard({
    required this.sceneId,
    required this.index,
    required this.total,
    required this.scraped,
    required this.selected,
    required this.onSelect,
  });

  final String sceneId;
  final int index;
  final int total;
  final ScrapedScene scraped;
  final bool selected;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.scene_tagger_result_count(index + 1, total),
              ),
            ),
            if (selected)
              Chip(label: Text(context.l10n.selected))
            else
              Flexible(
                child: OutlinedButton(
                  key: ValueKey('select_scraped_${sceneId}_$index'),
                  onPressed: onSelect,
                  child: Text(context.l10n.select),
                ),
              ),
          ],
        ),
        if (scraped.image?.trim().isNotEmpty ?? false)
          ScrapedImagePreview(
            key: ValueKey('expanded_scraped_image_${sceneId}_$index'),
            image: scraped.image!,
            height: 140 * context.dimensions.fontSizeFactor,
          ),
        _MetadataDiff(scraped: scraped),
      ],
    );
  }
}
