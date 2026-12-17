import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/performers/presentation/providers/performer_details_provider.dart';
import '../../../features/tags/presentation/providers/tag_details_provider.dart';
import '../../../features/studios/presentation/providers/studio_details_provider.dart';
import '../../../features/groups/presentation/providers/group_details_provider.dart';
import '../../../features/scenes/presentation/providers/scene_details_provider.dart';
import '../../../features/galleries/presentation/providers/gallery_details_provider.dart';
import '../../../features/scenes/presentation/widgets/entity_picker.dart';
import '../../../core/presentation/theme/app_theme.dart';
import '../../../core/domain/entities/criterion.dart';
import '../../../core/presentation/widgets/filter_widgets.dart';

/// Picks entities for a multi-value ID criterion through [EntityPicker].
///
/// Emits `null` when the last entity is removed so the criterion is dropped.
class EntityCriterionInput<T> extends StatelessWidget {
  const EntityCriterionInput({
    required this.label,
    required this.providerType,
    required this.criterion,
    required this.onChanged,
    this.isHierarchical = false,
    super.key,
  });

  final String label;
  final String providerType;

  /// A [MultiCriterion], [HierarchicalMultiCriterion], or `null`.
  final Object? criterion;

  /// Receives a [HierarchicalMultiCriterion] when [isHierarchical], otherwise
  /// a [MultiCriterion]; `null` clears the criterion.
  final ValueChanged<Object?> onChanged;
  final bool isHierarchical;

  void _emit(List<String> ids, CriterionModifier modifier) => onChanged(
    ids.isEmpty
        ? null
        : isHierarchical
        ? HierarchicalMultiCriterion(value: ids, modifier: modifier)
        : MultiCriterion(value: ids, modifier: modifier),
  );

  @override
  Widget build(BuildContext context) {
    final (selectedIds, modifier) = switch (criterion) {
      MultiCriterion(:final value, :final modifier) => (value, modifier),
      HierarchicalMultiCriterion(:final value, :final modifier) => (
        value,
        modifier,
      ),
      null => (<String>[], CriterionModifier.includes),
      _ => throw ArgumentError.value(criterion, 'criterion'),
    };

    return SelectionCriterionInput(
      label: label,
      selectedIds: selectedIds,
      providerType: providerType,
      modifier: modifier,
      // Modifier changes keep an empty list so nullary modifiers still apply.
      onModifierChanged: (next) => onChanged(
        isHierarchical
            ? HierarchicalMultiCriterion(value: selectedIds, modifier: next)
            : MultiCriterion(value: selectedIds, modifier: next),
      ),
      onAddPressed: () async {
        final result = await showDialog<List<T>>(
          context: context,
          builder: (context) => EntityPicker<T>(
            title: context.l10n.common_select(label),
            providerType: providerType,
            multiSelect: true,
            initialSelection: selectedIds,
          ),
        );
        if (result == null) return;
        _emit(
          result.map((entity) {
            final id = entityPickerId(entity);
            if (id.isEmpty) {
              throw StateError(
                'Unsupported filter entity: ${entity.runtimeType}',
              );
            }
            return id;
          }).toList(),
          modifier,
        );
      },
      onRemoveId: (id) =>
          _emit(List<String>.from(selectedIds)..remove(id), modifier),
    );
  }
}

/// Displays entity names while retaining IDs as criterion and removal values.
class SelectionCriterionInput extends ConsumerWidget {
  const SelectionCriterionInput({
    required this.label,
    required this.selectedIds,
    required this.providerType,
    required this.modifier,
    required this.onModifierChanged,
    required this.onAddPressed,
    required this.onRemoveId,
    super.key,
  });

  final String label;
  final List<String> selectedIds;
  final String providerType;
  final CriterionModifier modifier;
  final ValueChanged<CriterionModifier> onModifierChanged;
  final VoidCallback onAddPressed;
  final ValueChanged<String> onRemoveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canPickValues = !isNullaryModifier(modifier);

    return FilterField(
      label: label,
      children: [
        FilterDropdown<CriterionModifier>(
          value: modifier,
          onChanged: (next) {
            if (next != null) onModifierChanged(next);
          },
          items: buildModifierItems(context, selectionCriterionModifiers),
        ),
        if (canPickValues)
          Wrap(
            spacing: context.dimensions.spacingSmall / 2,
            children: [
              IconButton(
                tooltip: context.l10n.common_add,
                icon: Icon(
                  Icons.add_circle_outline,
                  size: 24 * context.dimensions.fontSizeFactor,
                ),
                onPressed: onAddPressed,
              ),
              for (final id in selectedIds)
                Chip(
                  label: Text(_entityLabel(ref, id)),
                  onDeleted: () => onRemoveId(id),
                ),
            ],
          ),
      ],
    );
  }

  String _entityLabel(WidgetRef ref, String id) {
    final name = switch (providerType) {
      'performer' => ref.watch(performerDetailsProvider(id)).value?.name,
      'tag' => ref.watch(tagDetailsProvider(id)).value?.name,
      'studio' => ref.watch(studioDetailsProvider(id)).value?.name,
      'group' => ref.watch(groupDetailsProvider(id)).value?.name,
      'scene' => ref.watch(sceneDetailsProvider(id)).value?.title,
      'gallery' => ref.watch(galleryDetailsProvider(id)).value?.displayName,
      _ => null,
    };
    return name == null || name.trim().isEmpty ? id : name;
  }
}
