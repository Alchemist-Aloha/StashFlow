import '../../../../core/domain/entities/saved_filter_config.dart';
import 'group_filter.dart';

class GroupSavedFilterConfig extends SavedFilterConfig<GroupFilter> {
  const GroupSavedFilterConfig({
    super.id,
    required super.name,
    required super.searchQuery,
    required super.sort,
    required super.descending,
    required super.filter,
    super.perPage,
  }) : super(filterMode: 'GROUPS');

  GroupSavedFilterConfig.fromServerPayload({
    required String super.id,
    required super.name,
    Object? findFilter,
    Object? objectFilter,
  }) : super.fromPayload(
         filterMode: 'GROUPS',
         payload: savedFilterReadPayload(
           findFilter: findFilter,
           objectFilter: objectFilter,
           emptyFilter: GroupFilter.empty(),
           fromJson: GroupFilter.fromJson,
           serverToLocalKeys: _serverToLocalKeys,
           criterionTypes: _criterionTypes,
         ),
       );

  @override
  Map<String, dynamic> toSaveInput() => buildSaveInput(
    filterJson: filter.toJson(),
    localToServerKeys: _localToServerKeys,
    criterionTypes: _criterionTypes,
  );

  static const _localToServerKeys = {
    'rating100': 'rating100',
    'isMissingField': 'is_missing',
    'tagCount': 'tag_count',
    'createdAt': 'created_at',
    'updatedAt': 'updated_at',
    'oCounter': 'o_counter',
    'containingGroups': 'containing_groups',
    'subGroups': 'sub_groups',
    'containingGroupCount': 'containing_group_count',
    'subGroupCount': 'sub_group_count',
    'sceneCount': 'scene_count',
    'customFields': 'custom_fields',
  };

  static final _serverToLocalKeys = {
    for (final entry in _localToServerKeys.entries) entry.value: entry.key,
  };

  static const _criterionTypes = {
    'isMissingField': SavedFilterCriterionType.stringValue,
    'studios': SavedFilterCriterionType.hierarchical,
    'performers': SavedFilterCriterionType.labeledWithExclusions,
    'tags': SavedFilterCriterionType.hierarchical,
    'containingGroups': SavedFilterCriterionType.hierarchical,
    'subGroups': SavedFilterCriterionType.hierarchical,
    'customFields': SavedFilterCriterionType.customFields,
  };
}
