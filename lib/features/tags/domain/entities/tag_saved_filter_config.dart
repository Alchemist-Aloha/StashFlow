import '../../../../core/domain/entities/saved_filter_config.dart';
import 'tag_filter.dart';

class TagSavedFilterConfig extends SavedFilterConfig<TagFilter> {
  const TagSavedFilterConfig({
    super.id,
    required super.name,
    required super.searchQuery,
    required super.sort,
    required super.descending,
    required super.filter,
    super.perPage,
  }) : super(filterMode: 'TAGS');

  TagSavedFilterConfig.fromServerPayload({
    required String super.id,
    required super.name,
    Object? findFilter,
    Object? objectFilter,
  }) : super.fromPayload(
         filterMode: 'TAGS',
         payload: savedFilterReadPayload(
           findFilter: findFilter,
           objectFilter: objectFilter,
           emptyFilter: TagFilter.empty(),
           fromJson: TagFilter.fromJson,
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
    'sortName': 'sort_name',
    'isMissingField': 'is_missing',
    'ignoreAutoTag': 'ignore_auto_tag',
    'sceneCount': 'scene_count',
    'imageCount': 'image_count',
    'galleryCount': 'gallery_count',
    'performerCount': 'performer_count',
    'studioCount': 'studio_count',
    'groupCount': 'group_count',
    'markerCount': 'marker_count',
    'parentCount': 'parent_count',
    'childCount': 'child_count',
    'createdAt': 'created_at',
    'updatedAt': 'updated_at',
    'stashIdEndpoint': 'stash_id_endpoint',
    'customFields': 'custom_fields',
  };

  static final _serverToLocalKeys = {
    for (final entry in _localToServerKeys.entries) entry.value: entry.key,
  };

  static const _criterionTypes = {
    'favorite': SavedFilterCriterionType.boolean,
    'ignoreAutoTag': SavedFilterCriterionType.boolean,
    'isMissingField': SavedFilterCriterionType.stringValue,
    'parents': SavedFilterCriterionType.hierarchical,
    'children': SavedFilterCriterionType.hierarchical,
    'stashIdEndpoint': SavedFilterCriterionType.stashId,
    'customFields': SavedFilterCriterionType.customFields,
  };
}
