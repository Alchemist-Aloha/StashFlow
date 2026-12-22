import '../../../../core/domain/entities/saved_filter_config.dart';
import 'image_filter.dart';

class ImageSavedFilterConfig extends SavedFilterConfig<ImageFilter> {
  const ImageSavedFilterConfig({
    super.id,
    required super.name,
    required super.searchQuery,
    required super.sort,
    required super.descending,
    required super.filter,
    super.perPage,
  }) : super(filterMode: 'IMAGES');

  ImageSavedFilterConfig.fromServerPayload({
    required String super.id,
    required super.name,
    Object? findFilter,
    Object? objectFilter,
  }) : super.fromPayload(
         filterMode: 'IMAGES',
         payload: savedFilterReadPayload(
           findFilter: findFilter,
           objectFilter: objectFilter,
           emptyFilter: ImageFilter.empty(),
           fromJson: ImageFilter.fromJson,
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
    'fileCount': 'file_count',
    'oCounter': 'o_counter',
    'isMissing': 'is_missing',
    'tagCount': 'tag_count',
    'performerTags': 'performer_tags',
    'performerCount': 'performer_count',
    'performerFavorite': 'performer_favorite',
    'performerAge': 'performer_age',
    'createdAt': 'created_at',
    'updatedAt': 'updated_at',
    'phashDistance': 'phash_distance',
    'customFields': 'custom_fields',
  };

  static final _serverToLocalKeys = {
    for (final entry in _localToServerKeys.entries) entry.value: entry.key,
  };

  static const _criterionTypes = {
    'organized': SavedFilterCriterionType.boolean,
    'performerFavorite': SavedFilterCriterionType.boolean,
    'isMissing': SavedFilterCriterionType.stringValue,
    'folder': SavedFilterCriterionType.hierarchical,
    'studios': SavedFilterCriterionType.hierarchical,
    'tags': SavedFilterCriterionType.hierarchical,
    'performerTags': SavedFilterCriterionType.hierarchical,
    'performers': SavedFilterCriterionType.labeledWithExclusions,
    'galleries': SavedFilterCriterionType.labeled,
    'phashDistance': SavedFilterCriterionType.phash,
    'customFields': SavedFilterCriterionType.customFields,
  };
}
