import '../../../../core/domain/entities/saved_filter_config.dart';
import 'studio_filter.dart';

class StudioSavedFilterConfig extends SavedFilterConfig<StudioFilter> {
  const StudioSavedFilterConfig({
    super.id,
    required super.name,
    required super.searchQuery,
    required super.sort,
    required super.descending,
    required super.filter,
    super.perPage,
  }) : super(filterMode: 'STUDIOS');

  StudioSavedFilterConfig.fromServerPayload({
    required String super.id,
    required super.name,
    Object? findFilter,
    Object? objectFilter,
  }) : super.fromPayload(
         filterMode: 'STUDIOS',
         payload: savedFilterReadPayload(
           findFilter: findFilter,
           objectFilter: objectFilter,
           emptyFilter: StudioFilter.empty(),
           fromJson: StudioFilter.fromJson,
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
    'parentStudios': 'parents',
    'isMissing': 'is_missing',
    'sceneCount': 'scene_count',
    'imageCount': 'image_count',
    'galleryCount': 'gallery_count',
    'groupCount': 'group_count',
    'tagCount': 'tag_count',
    'ignoreAutoTag': 'ignore_auto_tag',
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
    'organized': SavedFilterCriterionType.boolean,
    'isMissing': SavedFilterCriterionType.stringValue,
    'parentStudios': SavedFilterCriterionType.labeled,
    'tags': SavedFilterCriterionType.hierarchical,
    'stashIdEndpoint': SavedFilterCriterionType.stashId,
    'customFields': SavedFilterCriterionType.customFields,
  };
}
