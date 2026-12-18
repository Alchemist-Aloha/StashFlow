import 'dart:async';

import 'package:graphql/client.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';

import '../../../../core/data/graphql/criterion_mapping.dart';
import '../../../../core/data/graphql/schema.graphql.dart';
import '../../../../core/data/graphql/url_resolver.dart';

import 'package:stash_app_flutter/core/domain/entities/criterion.dart'
    as domain;

import '../../domain/entities/scene.dart';
import '../../domain/entities/scene_filter.dart';
import '../graphql/scenes.graphql.dart';

import '../utils/scrape_normalizer.dart';

class GraphQLSceneRepository {
  final GraphQLClient _client;
  final _activityWrites = <String, Future<void>>{};
  GraphQLSceneRepository(this._client);

  Uri get _graphqlEndpoint => graphqlEndpointOf(_client);

  Future<List<Scene>> findScenes({
    int? page,
    int? perPage,
    String? filter,
    String? sort,
    bool descending = true,
    bool? organized,
    bool? performerFavorite,
    String? performerId,
    String? studioId,
    String? tagId,
    SceneFilter? sceneFilter,
  }) async {
    final result = await findScenesPage(
      page: page,
      perPage: perPage,
      filter: filter,
      sort: sort,
      descending: descending,
      organized: organized,
      performerFavorite: performerFavorite,
      performerId: performerId,
      studioId: studioId,
      tagId: tagId,
      sceneFilter: sceneFilter,
    );
    return result.scenes;
  }

  Future<({List<Scene> scenes, int totalCount})> findScenesPage({
    int? page,
    int? perPage,
    String? filter,
    String? sort,
    bool descending = true,
    bool? organized,
    bool? performerFavorite,
    String? performerId,
    String? studioId,
    String? tagId,
    SceneFilter? sceneFilter,
  }) async {
    String? effectiveSort = sort == 'rating100' ? 'rating' : sort;
    var result = await _runFindScenes(
      page: page,
      perPage: perPage,
      filter: filter,
      sort: effectiveSort,
      descending: descending,
      organized: organized,
      performerFavorite: performerFavorite,
      performerId: performerId,
      studioId: studioId,
      tagId: tagId,
      sceneFilter: sceneFilter,
    );

    if (result.hasException &&
        effectiveSort == 'rating' &&
        _isInvalidSort(result.exception!, 'rating')) {
      effectiveSort = 'rating100';
      result = await _runFindScenes(
        page: page,
        perPage: perPage,
        filter: filter,
        sort: effectiveSort,
        descending: descending,
        organized: organized,
        performerFavorite: performerFavorite,
        performerId: performerId,
        studioId: studioId,
        tagId: tagId,
        sceneFilter: sceneFilter,
      );
    }

    validateGraphQLResult(result);

    final data = result.parsedData!.findScenes;
    final scenes = data.scenes
        .map(
          (s) => Scene(
            id: s.id,
            title: s.title ?? '',
            details: null,
            path: s.files.isNotEmpty ? s.files.first.path : null,
            date: DateTime.tryParse(s.date ?? ''),
            rating100: s.rating100,
            oCounter: s.o_counter ?? 0,
            organized: s.organized,
            interactive: s.interactive,
            resumeTime: s.resume_time,
            playCount: s.play_count ?? 0,
            playDuration: s.play_duration,
            files: s.files
                .map(
                  (f) => SceneFile(
                    format: null,
                    size: f.size,
                    width: f.width,
                    height: f.height,
                    videoCodec: null,
                    audioCodec: null,
                    bitRate: null,
                    duration: f.duration,
                    frameRate: null,
                    fingerprints: f.fingerprints
                        .map(
                          (fp) => Fingerprint(type: fp.type, value: fp.value),
                        )
                        .toList(),
                  ),
                )
                .toList(),
            paths: ScenePaths(
              screenshot: resolveGraphqlMediaUrl(
                rawUrl: s.paths.screenshot,
                graphqlEndpoint: _graphqlEndpoint,
              ),
              preview: resolveGraphqlMediaUrl(
                rawUrl: s.paths.preview,
                graphqlEndpoint: _graphqlEndpoint,
              ),
              stream: resolveGraphqlMediaUrl(
                rawUrl: s.paths.stream,
                graphqlEndpoint: _graphqlEndpoint,
              ),
              caption: resolveGraphqlMediaUrl(
                rawUrl: s.paths.caption,
                graphqlEndpoint: _graphqlEndpoint,
              ),
              vtt: resolveGraphqlMediaUrl(
                rawUrl: s.paths.vtt,
                graphqlEndpoint: _graphqlEndpoint,
              ),
              sprite: resolveGraphqlMediaUrl(
                rawUrl: s.paths.sprite,
                graphqlEndpoint: _graphqlEndpoint,
              ),
            ),
            captions:
                s.captions
                    ?.map(
                      (c) => VideoCaption(
                        languageCode: c.language_code,
                        captionType: c.caption_type,
                      ),
                    )
                    .toList() ??
                [],
            urls: s.urls,
            studioId: s.studio?.id,
            studioName: s.studio?.name,
            studioImagePath: resolveGraphqlMediaUrl(
              rawUrl: s.studio?.image_path,
              graphqlEndpoint: _graphqlEndpoint,
            ),
            performerIds: s.performers.map((p) => p.id).toList(),
            performerNames: s.performers.map((p) => p.name).toList(),
            performerBirthdates: s.performers.map((p) => p.birthdate).toList(),
            performerImagePaths: s.performers
                .map(
                  (p) => resolveGraphqlMediaUrl(
                    rawUrl: p.image_path,
                    graphqlEndpoint: _graphqlEndpoint,
                  ),
                )
                .toList(),
            tagIds: s.tags.map((t) => t.id).toList(),
            tagNames: s.tags.map((t) => t.name).toList(),
            markers: const [],
          ),
        )
        .toList();
    return (scenes: scenes, totalCount: data.count);
  }

  Future<QueryResult<Query$FindScenes>> _runFindScenes({
    int? page,
    int? perPage,
    String? filter,
    String? sort,
    required bool descending,
    bool? organized,
    bool? performerFavorite,
    String? performerId,
    String? studioId,
    String? tagId,
    SceneFilter? sceneFilter,
  }) {
    return _client.query$FindScenes(
      Options$Query$FindScenes(
        fetchPolicy: FetchPolicy.networkOnly,
        variables: Variables$Query$FindScenes(
          filter: Input$FindFilterType(
            q: filter ?? sceneFilter?.searchQuery,
            page: page,
            per_page: perPage,
            sort: sort,
            direction: descending
                ? Enum$SortDirectionEnum.DESC
                : Enum$SortDirectionEnum.ASC,
          ),
          scene_filter: Input$SceneFilterType(
            title: mapStringCriterion(sceneFilter?.title),
            id: mapIntCriterion(sceneFilter?.id),
            code: mapStringCriterion(sceneFilter?.code),
            details: mapStringCriterion(sceneFilter?.details),
            director: mapStringCriterion(sceneFilter?.director),
            path: mapStringCriterion(sceneFilter?.path),
            url: mapStringCriterion(sceneFilter?.url),
            captions: mapStringCriterion(sceneFilter?.captions),
            organized: organized ?? sceneFilter?.organized,
            performer_favorite:
                performerFavorite ?? sceneFilter?.performerFavorite,
            files_filter: sceneFilter?.folder == null
                ? null
                : Input$FileFilterType(
                    parent_folder: mapHierarchicalMultiCriterion(
                      sceneFilter?.folder,
                    ),
                  ),
            galleries: mapMultiCriterion(sceneFilter?.galleries),
            performer_tags: mapHierarchicalMultiCriterion(
              sceneFilter?.performerTags,
            ),
            groups: mapHierarchicalMultiCriterion(sceneFilter?.groups),
            duplicated: mapDuplicationCriterion(sceneFilter?.duplicated),
            performers: (performerId != null || sceneFilter?.performers != null)
                ? mapMultiCriterion(
                    performerId != null
                        ? domain.MultiCriterion(value: [performerId])
                        : sceneFilter?.performers,
                  )
                : null,
            studios: (studioId != null || sceneFilter?.studios != null)
                ? mapHierarchicalMultiCriterion(
                    studioId != null
                        ? domain.HierarchicalMultiCriterion(value: [studioId])
                        : sceneFilter?.studios,
                  )
                : null,
            tags: (tagId != null || sceneFilter?.tags != null)
                ? mapHierarchicalMultiCriterion(
                    tagId != null
                        ? domain.HierarchicalMultiCriterion(value: [tagId])
                        : sceneFilter?.tags,
                  )
                : null,
            rating100: mapIntCriterion(sceneFilter?.rating100),
            date: mapDateCriterion(sceneFilter?.date),
            production_date: mapDateCriterion(sceneFilter?.productionDate),
            resolution: (sceneFilter?.resolutions != null)
                ? Input$ResolutionCriterionInput(
                    value: fromJson$Enum$ResolutionEnum(
                      sceneFilter!.resolutions!.value.first,
                    ),
                    modifier: mapModifier(sceneFilter.resolutions!.modifier),
                  )
                : null,
            orientation: (sceneFilter?.orientations != null)
                ? Input$OrientationCriterionInput(
                    value: sceneFilter!.orientations!.value
                        .map(fromJson$Enum$OrientationEnum)
                        .toList(),
                  )
                : null,
            duration: mapIntCriterion(sceneFilter?.duration),
            play_duration: mapIntCriterion(sceneFilter?.playDuration),
            resume_time: mapIntCriterion(sceneFilter?.resumeTime),
            o_counter: mapIntCriterion(sceneFilter?.oCounter),
            last_played_at: mapTimestampCriterion(sceneFilter?.lastPlayedAt),
            interactive: sceneFilter?.interactive,
            interactive_speed: mapIntCriterion(sceneFilter?.interactiveSpeed),
            performer_age: mapIntCriterion(sceneFilter?.performerAge),
            performer_count: mapIntCriterion(sceneFilter?.performerCount),
            tag_count: mapIntCriterion(sceneFilter?.tagCount),
            stash_id_count: mapIntCriterion(sceneFilter?.stashIdCount),
            stash_id_endpoint: mapStashIdCriterion(
              sceneFilter?.stashIdEndpoint,
            ),
            bitrate: mapIntCriterion(sceneFilter?.bitrate),
            framerate: mapIntCriterion(sceneFilter?.framerate),
            video_codec: mapStringCriterion(sceneFilter?.videoCodec),
            audio_codec: mapStringCriterion(sceneFilter?.audioCodec),
            oshash: mapStringCriterion(sceneFilter?.oshash),
            checksum: mapStringCriterion(sceneFilter?.checksum),
            phash_distance: mapPhashCriterion(sceneFilter?.phashDistance),
            has_markers: sceneFilter?.hasMarkers?.toString(),
            is_missing: sceneFilter?.isMissing,
            file_count: mapIntCriterion(sceneFilter?.fileCount),
            play_count: mapIntCriterion(sceneFilter?.playCount),
            created_at: mapTimestampCriterion(sceneFilter?.createdAt),
            updated_at: mapTimestampCriterion(sceneFilter?.updatedAt),
            custom_fields: mapCustomFieldCriteria(
              sceneFilter?.customFields ?? const [],
            ),
          ),
        ),
      ),
    );
  }

  bool _isInvalidSort(OperationException exception, String sort) {
    for (final error in exception.graphqlErrors) {
      if (error.message.contains('Invalid sort field: $sort')) {
        return true;
      }
    }
    return false;
  }

  /// Set once this server rejects scene `custom_fields` (Stash before v0.31,
  /// Vexxx); later detail loads use the compatible document directly.
  bool _legacySceneDetails = false;

  Future<Scene> getSceneById(String id, {bool refresh = false}) async {
    if (!_legacySceneDetails) {
      final result = await _client.query$FindScene(
        Options$Query$FindScene(
          fetchPolicy: FetchPolicy.networkOnly,
          variables: Variables$Query$FindScene(id: id),
        ),
      );
      if (!isUnsupportedSchemaField(result.exception, 'custom_fields')) {
        validateGraphQLResult(result);
        final s = result.parsedData?.findScene;
        if (s == null) throw Exception('Scene not found');
        return _mapSceneDetail(
          s,
          result.data?['findScene'] as Map<String, dynamic>?,
          customFields: s.custom_fields,
        );
      }
      _legacySceneDetails = true;
    }

    final result = await _client.query$FindSceneLegacy(
      Options$Query$FindSceneLegacy(
        fetchPolicy: FetchPolicy.networkOnly,
        variables: Variables$Query$FindSceneLegacy(id: id),
      ),
    );
    validateGraphQLResult(result);
    final s = result.parsedData?.findScene;
    if (s == null) throw Exception('Scene not found');
    return _mapSceneDetail(
      s,
      result.data?['findScene'] as Map<String, dynamic>?,
      customFields: const {},
    );
  }

  Scene _mapSceneDetail(
    Fragment$SceneDetailCore s,
    Map<String, dynamic>? rawScene, {
    required Map<String, dynamic> customFields,
  }) {
    return Scene(
      id: s.id,
      title: s.title ?? '',
      details: s.details,
      path: s.files.isNotEmpty ? s.files.first.path : null,
      date: DateTime.tryParse(s.date ?? ''),
      rating100: s.rating100,
      oCounter: s.o_counter ?? 0,
      organized: s.organized,
      interactive: s.interactive,
      resumeTime: s.resume_time,
      playCount: s.play_count ?? 0,
      playDuration: s.play_duration,
      files: s.files
          .map(
            (f) => SceneFile(
              format: f.format,
              size: f.size,
              width: f.width,
              height: f.height,
              videoCodec: f.video_codec,
              audioCodec: f.audio_codec,
              bitRate: f.bit_rate,
              duration: f.duration,
              frameRate: f.frame_rate,
              fingerprints: f.fingerprints
                  .map((fp) => Fingerprint(type: fp.type, value: fp.value))
                  .toList(),
            ),
          )
          .toList(),
      paths: ScenePaths(
        screenshot: resolveGraphqlMediaUrl(
          rawUrl: s.paths.screenshot,
          graphqlEndpoint: _graphqlEndpoint,
        ),
        preview: resolveGraphqlMediaUrl(
          rawUrl: s.paths.preview,
          graphqlEndpoint: _graphqlEndpoint,
        ),
        stream: resolveGraphqlMediaUrl(
          rawUrl: s.paths.stream,
          graphqlEndpoint: _graphqlEndpoint,
        ),
        caption: resolveGraphqlMediaUrl(
          rawUrl: s.paths.caption,
          graphqlEndpoint: _graphqlEndpoint,
        ),
        vtt: resolveGraphqlMediaUrl(
          rawUrl: s.paths.vtt,
          graphqlEndpoint: _graphqlEndpoint,
        ),
        sprite: resolveGraphqlMediaUrl(
          rawUrl: s.paths.sprite,
          graphqlEndpoint: _graphqlEndpoint,
        ),
      ),
      captions:
          s.captions
              ?.map(
                (c) => VideoCaption(
                  languageCode: c.language_code,
                  captionType: c.caption_type,
                ),
              )
              .toList() ??
          [],
      urls: s.urls,
      studioId: s.studio?.id,
      studioName: s.studio?.name,
      studioImagePath: resolveGraphqlMediaUrl(
        rawUrl: s.studio?.image_path,
        graphqlEndpoint: _graphqlEndpoint,
      ),
      performerIds: s.performers.map((p) => p.id).toList(),
      performerNames: s.performers.map((p) => p.name).toList(),
      performerBirthdates: s.performers.map((p) => p.birthdate).toList(),
      performerImagePaths: s.performers
          .map(
            (p) => resolveGraphqlMediaUrl(
              rawUrl: p.image_path,
              graphqlEndpoint: _graphqlEndpoint,
            ),
          )
          .toList(),
      tagIds: s.tags.map((t) => t.id).toList(),
      tagNames: s.tags.map((t) => t.name).toList(),
      markers: _mapSceneMarkers(rawScene?['scene_markers']),
      code: s.code,
      director: s.director,
      createdAt: s.created_at,
      updatedAt: s.updated_at,
      lastPlayedAt: s.last_played_at,
      customFields: customFields,
      stashIds: s.stash_ids
          .map(
            (id) => SceneStashId(endpoint: id.endpoint, stashId: id.stash_id),
          )
          .toList(),
      groups: s.groups
          .map(
            (membership) => SceneGroupMembership(
              id: membership.group.id,
              name: membership.group.name,
              imagePath: resolveGraphqlMediaUrl(
                rawUrl: membership.group.front_image_path,
                graphqlEndpoint: _graphqlEndpoint,
              ),
              sceneIndex: membership.scene_index,
            ),
          )
          .toList(),
    );
  }

  Future<SceneMarker> createSceneMarker({
    required String sceneId,
    required String title,
    double seconds = 0,
    double? endSeconds,
    String? primaryTagId,
    List<String> tagIds = const [],
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Marker title cannot be empty');
    }

    final resolvedPrimaryTagId = await _resolveMarkerPrimaryTagId(
      explicitPrimaryTagId: primaryTagId,
      fallbackName: trimmedTitle,
    );
    final resolvedTagIds = {
      resolvedPrimaryTagId,
      ...tagIds.where((id) => id.trim().isNotEmpty),
    }.toList(growable: false);
    final input = <String, dynamic>{
      'scene_id': sceneId,
      'title': trimmedTitle,
      'seconds': seconds,
      'primary_tag_id': resolvedPrimaryTagId,
      'tag_ids': resolvedTagIds,
    };
    if (endSeconds != null) {
      input['end_seconds'] = endSeconds;
    }

    final result = await _client.mutate<Map<String, dynamic>>(
      MutationOptions<Map<String, dynamic>>(
        document: gql(r'''
          mutation CreateSceneMarker($input: SceneMarkerCreateInput!) {
            sceneMarkerCreate(input: $input) {
              id
              title
              seconds
              end_seconds
              screenshot
              preview
              stream
              primary_tag {
                id
                name
              }
              tags {
                id
                name
              }
            }
          }
        '''),
        variables: {'input': input},
        fetchPolicy: FetchPolicy.noCache,
      ),
    );
    validateGraphQLResult(result);

    final rawMarker = result.data?['sceneMarkerCreate'];
    if (rawMarker is! Map<String, dynamic>) {
      throw StateError('Scene marker was not created');
    }
    return _mapSceneMarker(rawMarker);
  }

  Future<void> deleteSceneMarker(String markerId) async {
    final result = await _client.mutate<Map<String, dynamic>>(
      MutationOptions<Map<String, dynamic>>(
        document: gql(r'''
          mutation DeleteSceneMarker($id: ID!) {
            sceneMarkerDestroy(id: $id)
          }
        '''),
        variables: {'id': markerId},
        fetchPolicy: FetchPolicy.noCache,
      ),
    );
    validateGraphQLResult(result);

    if (result.data?['sceneMarkerDestroy'] != true) {
      throw StateError('Scene marker was not deleted');
    }
  }

  Future<String> _resolveMarkerPrimaryTagId({
    required String? explicitPrimaryTagId,
    required String fallbackName,
  }) async {
    final explicit = explicitPrimaryTagId?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;

    final findResult = await _client.query<Map<String, dynamic>>(
      QueryOptions<Map<String, dynamic>>(
        document: gql(r'''
          query FindMarkerPrimaryTag($filter: FindFilterType) {
            findTags(filter: $filter) {
              tags {
                id
                name
              }
            }
          }
        '''),
        variables: {
          'filter': {'q': fallbackName, 'per_page': 20},
        },
        fetchPolicy: FetchPolicy.networkOnly,
      ),
    );
    validateGraphQLResult(findResult);

    final rawTags =
        (findResult.data?['findTags'] as Map<String, dynamic>?)?['tags'];
    if (rawTags is List) {
      for (final rawTag in rawTags) {
        if (rawTag is Map<String, dynamic> &&
            (rawTag['name'] as String?)?.toLowerCase() ==
                fallbackName.toLowerCase()) {
          final id = rawTag['id'] as String?;
          if (id != null && id.isNotEmpty) return id;
        }
      }
    }

    final createResult = await _client.mutate<Map<String, dynamic>>(
      MutationOptions<Map<String, dynamic>>(
        document: gql(r'''
          mutation CreateMarkerPrimaryTag($input: TagCreateInput!) {
            tagCreate(input: $input) {
              id
            }
          }
        '''),
        variables: {
          'input': {'name': fallbackName},
        },
        fetchPolicy: FetchPolicy.noCache,
      ),
    );
    validateGraphQLResult(createResult);

    final id =
        (createResult.data?['tagCreate'] as Map<String, dynamic>?)?['id']
            as String?;
    if (id == null || id.isEmpty) {
      throw StateError('Primary marker tag was not created');
    }
    return id;
  }

  List<SceneMarker> _mapSceneMarkers(Object? rawMarkers) {
    if (rawMarkers is! List) return const [];
    return rawMarkers
        .whereType<Map<String, dynamic>>()
        .map(_mapSceneMarker)
        .toList(growable: false);
  }

  SceneMarker _mapSceneMarker(Map<String, dynamic> marker) {
    final primaryTag = marker['primary_tag'] as Map<String, dynamic>?;
    final rawTags = marker['tags'];
    final tags = rawTags is List
        ? rawTags.whereType<Map<String, dynamic>>().toList(growable: false)
        : const <Map<String, dynamic>>[];
    final primaryTagId = primaryTag?['id'] as String?;

    return SceneMarker(
      id: marker['id'] as String,
      title: marker['title'] as String? ?? '',
      seconds: (marker['seconds'] as num?)?.toDouble() ?? 0,
      endSeconds: (marker['end_seconds'] as num?)?.toDouble(),
      screenshot: resolveGraphqlMediaUrl(
        rawUrl: marker['screenshot'] as String?,
        graphqlEndpoint: _graphqlEndpoint,
      ),
      preview: resolveGraphqlMediaUrl(
        rawUrl: marker['preview'] as String?,
        graphqlEndpoint: _graphqlEndpoint,
      ),
      stream: resolveGraphqlMediaUrl(
        rawUrl: marker['stream'] as String?,
        graphqlEndpoint: _graphqlEndpoint,
      ),
      primaryTagId: primaryTagId,
      primaryTagName: primaryTag?['name'] as String?,
      tagIds: tags
          .map((tag) => tag['id'] as String?)
          .whereType<String>()
          .toList(growable: false),
      tagNames: tags
          .map((tag) => tag['name'] as String?)
          .whereType<String>()
          .toList(growable: false),
    );
  }

  /// Saves the editor's values, including explicit clears, without changing
  /// organized status. Missing fields in scraper results have different semantics.
  Future<void> saveSceneEdits({
    required String sceneId,
    required String title,
    required String details,
    required DateTime? date,
    required Iterable<String> urls,
    required List<String> tagIds,
    required List<String> performerIds,
    required String? studioId,
    String? coverImage,
  }) => runSceneUpdate(
    _client,
    Input$SceneUpdateInput.fromJson({
      'id': sceneId,
      'title': title.trim(),
      'details': details.trim(),
      if (date != null) 'date': date.toIso8601String().split('T').first,
      'urls': normalizeSceneUrls(urls),
      'tag_ids': tagIds,
      'performer_ids': performerIds,
      'studio_id': studioId,
      'cover_image': ?normalizedSceneCoverImage(coverImage),
    }),
  );

  Future<void> updateSceneRating(String id, int rating100) async {
    final result = await _client.mutate$SceneUpdate(
      Options$Mutation$SceneUpdate(
        variables: Variables$Mutation$SceneUpdate(
          input: Input$SceneUpdateInput(id: id, rating100: rating100),
        ),
      ),
    );
    validateGraphQLResult(result);
  }

  Future<void> incrementSceneOCounter(String id) async {
    final result = await _client.mutate$SceneAddO(
      Options$Mutation$SceneAddO(
        variables: Variables$Mutation$SceneAddO(id: id),
      ),
    );
    validateGraphQLResult(result);
  }

  Future<void> incrementScenePlayCount(String id) async {
    final result = await _client.mutate$SceneIncrementPlayCount(
      Options$Mutation$SceneIncrementPlayCount(
        variables: Variables$Mutation$SceneIncrementPlayCount(id: id),
      ),
    );
    validateGraphQLResult(result);
  }

  /// Writes checkpoints for one scene in order. Stash replaces resume time
  /// and adds elapsed time on each call, so neither reordering nor dropping a
  /// pending write is safe.
  Future<void> saveSceneActivity(
    String id, {
    double? resumeTime,
    double? playDuration,
  }) async {
    Future<void> write() async {
      final result = await _client.mutate$SceneSaveActivity(
        Options$Mutation$SceneSaveActivity(
          variables: Variables$Mutation$SceneSaveActivity(
            id: id,
            resume_time: resumeTime,
            play_duration: playDuration,
          ),
        ),
      );
      validateGraphQLResult(result);
    }

    final previous = _activityWrites[id];
    final pending = previous == null
        ? write()
        : previous.then((_) => write(), onError: (Object _) => write());
    _activityWrites[id] = pending;
    try {
      await pending;
    } finally {
      if (identical(_activityWrites[id], pending)) {
        unawaited(_activityWrites.remove(id));
      }
    }
  }

  Future<void> deleteScene(
    String id, {
    required bool deleteFile,
    bool deleteGenerated = true,
  }) async {
    final result = await _client.mutate$SceneDestroy(
      Options$Mutation$SceneDestroy(
        variables: Variables$Mutation$SceneDestroy(
          id: id,
          delete_file: deleteFile,
          delete_generated: deleteGenerated,
        ),
      ),
    );
    validateGraphQLResult(result);
  }
}

/// Runs a scene update mutation; shared by the scene and scrape repositories.
Future<void> runSceneUpdate(
  GraphQLClient client,
  Input$SceneUpdateInput input, {
  Context? context,
}) async {
  final result = await client.mutate$SceneUpdate(
    Options$Mutation$SceneUpdate(
      context: context,
      variables: Variables$Mutation$SceneUpdate(input: input),
    ),
  );

  validateGraphQLResult(result);
}
