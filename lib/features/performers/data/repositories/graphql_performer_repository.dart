import 'dart:async';

import 'package:graphql/client.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';

import '../../../../core/data/graphql/criterion_mapping.dart';
import '../../../../core/data/graphql/schema.graphql.dart';
import '../../../../core/data/graphql/url_resolver.dart';
import '../../domain/entities/performer.dart';
import '../../domain/entities/performer_filter.dart';
import '../career_length.dart';
import '../graphql/performers.graphql.dart';

import 'package:stash_app_flutter/core/domain/entities/scraped/scraped_performer.dart';

class GraphQLPerformerRepository {
  final GraphQLClient _client;
  GraphQLPerformerRepository(this._client);

  final _pendingCreates = <(String, String, String), Future<String>>{};

  /// Set once this server rejects `career_start` (Stash before v0.31, Vexxx);
  /// later requests use the legacy `career_length` documents directly.
  bool _legacyCareerDates = false;

  /// Resolves an explicit tagger creation request. Recheck the identity on
  /// retries: a previous create may have committed before the scene save failed.
  Future<String> resolveOrCreateScrapedPerformer(
    ScrapedPerformer performer, {
    required String endpoint,
  }) {
    final name = performer.name?.trim() ?? '';
    if (name.isEmpty) throw ArgumentError('A performer name is required');
    final qualifier = performer.disambiguation?.trim() ?? '';
    final remoteId = performer.remoteSiteId?.trim() ?? '';
    final key = remoteId.isEmpty
        ? ('', name.toLowerCase(), qualifier.toLowerCase())
        : (endpoint, remoteId, '');
    return _pendingCreates.putIfAbsent(key, () async {
      try {
        final criteria = remoteId.isNotEmpty
            ? Input$PerformerFilterType(
                stash_ids_endpoint: Input$StashIDsCriterionInput(
                  endpoint: endpoint,
                  stash_ids: [remoteId],
                  modifier: Enum$CriterionModifier.EQUALS,
                ),
              )
            : Input$PerformerFilterType(
                name: Input$StringCriterionInput(
                  value: name,
                  modifier: Enum$CriterionModifier.EQUALS,
                ),
                disambiguation: Input$StringCriterionInput(
                  value: qualifier,
                  modifier: qualifier.isEmpty
                      ? Enum$CriterionModifier.IS_NULL
                      : Enum$CriterionModifier.EQUALS,
                ),
              );
        final lookup = await _client.query$PerformerIdentity(
          Options$Query$PerformerIdentity(
            fetchPolicy: FetchPolicy.noCache,
            variables: Variables$Query$PerformerIdentity(criteria: criteria),
          ),
        );
        validateGraphQLResult(lookup);
        final matches = lookup.parsedData?.findPerformers.performers;
        if (matches == null || matches.length > 1) {
          throw const GraphQLConnectionFailure(GraphQLFailureKind.server);
        }
        if (matches.isNotEmpty) return matches.single.id;

        final result = await _client.mutate$CreatePerformer(
          Options$Mutation$CreatePerformer(
            variables: Variables$Mutation$CreatePerformer(
              input: Input$PerformerCreateInput(
                name: name,
                disambiguation: qualifier.isEmpty ? null : qualifier,
                urls: performer.urls,
                stash_ids: remoteId.isEmpty
                    ? null
                    : [
                        Input$StashIDInput(
                          endpoint: endpoint,
                          stash_id: remoteId,
                        ),
                      ],
              ),
            ),
          ),
        );
        validateGraphQLResult(result);
        final id = result.parsedData?.performerCreate?.id;
        if (id == null) {
          throw const GraphQLConnectionFailure(GraphQLFailureKind.schema);
        }
        return id;
      } finally {
        unawaited(_pendingCreates.remove(key));
      }
    });
  }

  Uri get _graphqlEndpoint => _client.link is HttpLink
      ? (_client.link as HttpLink).uri
      : Uri.parse('https://localhost/graphql');
  Future<List<Performer>> findPerformers({
    int? page,
    int? perPage,
    String? filter,
    String? sort,
    bool descending = true,
    PerformerFilter? performerFilter,
  }) async {
    QueryResult<Query$FindPerformers>? result;
    String? effectiveSort = sort == 'scene_count' ? 'scenes_count' : sort;

    result = await _runFindPerformers(
      page: page,
      perPage: perPage,
      filter: filter,
      sort: effectiveSort,
      descending: descending,
      performerFilter: performerFilter,
    );

    // Some servers may still use scene_count; retry if scenes_count is rejected.
    if (result.hasException &&
        effectiveSort == 'scenes_count' &&
        _isInvalidSort(result.exception!, 'scenes_count')) {
      effectiveSort = 'scene_count';
      result = await _runFindPerformers(
        page: page,
        perPage: perPage,
        filter: filter,
        sort: effectiveSort,
        descending: descending,
        performerFilter: performerFilter,
      );
    }

    final shouldLocalSortBySceneCount =
        (sort == 'scene_count' || sort == 'scenes_count') &&
        result.hasException &&
        (_isInvalidSort(result.exception!, 'scenes_count') ||
            _isInvalidSort(result.exception!, 'scene_count'));

    if (shouldLocalSortBySceneCount) {
      result = await _runFindPerformers(
        page: page,
        perPage: perPage,
        filter: filter,
        sort: null,
        descending: descending,
        performerFilter: performerFilter,
      );
    }

    validateGraphQLResult(result);

    final performers = result.parsedData!.findPerformers.performers
        .map(
          (p) => Performer(
            id: p.id,
            name: p.name,
            disambiguation: p.disambiguation,
            urls: p.urls ?? [],
            gender: p.gender?.name,
            birthdate: p.birthdate,
            ethnicity: p.ethnicity,
            country: p.country,
            eyeColor: p.eye_color,
            heightCm: p.height_cm,
            measurements: p.measurements,
            fakeTits: p.fake_tits,
            penisLength: p.penis_length,
            circumcised: p.circumcised?.name,
            careerStart: null,
            careerEnd: null,
            tattoos: p.tattoos,
            piercings: p.piercings,
            aliasList: p.alias_list,
            favorite: p.favorite,
            imagePath: resolveGraphqlMediaUrl(
              rawUrl: p.image_path,
              graphqlEndpoint: _graphqlEndpoint,
            ),
            sceneCount: p.scene_count,
            imageCount: p.image_count,
            galleryCount: p.gallery_count,
            groupCount: p.group_count,
            rating100: p.rating100,
            details: p.details,
            deathDate: p.death_date,
            hairColor: p.hair_color,
            weight: p.weight,
            tagIds: p.tags.map((t) => t.id).toList(),
            tagNames: p.tags.map((t) => t.name).toList(),
          ),
        )
        .toList();

    if ((sort == 'scene_count' || sort == 'scenes_count') &&
        shouldLocalSortBySceneCount) {
      performers.sort(
        (a, b) => descending
            ? b.sceneCount.compareTo(a.sceneCount)
            : a.sceneCount.compareTo(b.sceneCount),
      );
    }

    return performers;
  }

  Future<QueryResult<Query$FindPerformers>> _runFindPerformers({
    int? page,
    int? perPage,
    String? filter,
    String? sort,
    required bool descending,
    PerformerFilter? performerFilter,
  }) {
    final inputFilter = Input$PerformerFilterType(
      filter_favorites: performerFilter?.favorite == true ? true : null,
      gender: mapGenderCriterion(performerFilter?.gender),
      circumcised: mapCircumcisionCriterion(performerFilter?.circumcised),
      tags: mapHierarchicalMultiCriterion(performerFilter?.tags),
      groups: mapHierarchicalMultiCriterion(performerFilter?.groups),
      studios: mapHierarchicalMultiCriterion(performerFilter?.studios),
      performers: mapMultiCriterion(performerFilter?.performers),
      url: mapStringCriterion(performerFilter?.url),
      rating100: mapIntCriterion(performerFilter?.rating100),
      tag_count: mapIntCriterion(performerFilter?.tagCount),
      scene_count: mapIntCriterion(performerFilter?.sceneCount),
      image_count: mapIntCriterion(performerFilter?.imageCount),
      gallery_count: mapIntCriterion(performerFilter?.galleryCount),
      play_count: mapIntCriterion(performerFilter?.playCount),
      o_counter: mapIntCriterion(performerFilter?.oCounter),
      ignore_auto_tag: performerFilter?.ignoreAutoTag,
      country: mapStringCriterion(performerFilter?.country),
      height_cm: mapIntCriterion(performerFilter?.heightCm),
      birth_year: mapIntCriterion(performerFilter?.birthYear),
      death_year: mapIntCriterion(performerFilter?.deathYear),
      age: mapIntCriterion(performerFilter?.age),
      weight: mapIntCriterion(performerFilter?.weight),
      penis_length: mapFloatCriterion(performerFilter?.penisLength),
      name: mapStringCriterion(performerFilter?.name),
      disambiguation: mapStringCriterion(performerFilter?.disambiguation),
      details: mapStringCriterion(performerFilter?.details),
      ethnicity: mapStringCriterion(performerFilter?.ethnicity),
      hair_color: mapStringCriterion(performerFilter?.hairColor),
      eye_color: mapStringCriterion(performerFilter?.eyeColor),
      measurements: mapStringCriterion(performerFilter?.measurements),
      fake_tits: mapStringCriterion(performerFilter?.fakeTits),
      tattoos: mapStringCriterion(performerFilter?.tattoos),
      piercings: mapStringCriterion(performerFilter?.piercings),
      aliases: mapStringCriterion(performerFilter?.aliases),
      birthdate: mapDateCriterion(performerFilter?.birthdate),
      death_date: mapDateCriterion(performerFilter?.deathDate),
      career_start: mapDateCriterion(performerFilter?.careerStart),
      career_end: mapDateCriterion(performerFilter?.careerEnd),
      is_missing: performerFilter?.isMissing,
      stash_id_endpoint: mapStashIdCriterion(performerFilter?.stashIdEndpoint),
      created_at: mapTimestampCriterion(performerFilter?.createdAt),
      updated_at: mapTimestampCriterion(performerFilter?.updatedAt),
      custom_fields: mapCustomFieldCriteria(
        performerFilter?.customFields ?? const [],
      ),
    );

    return _client.query$FindPerformers(
      Options$Query$FindPerformers(
        fetchPolicy: sort == 'random'
            ? FetchPolicy.noCache
            : FetchPolicy.networkOnly,
        variables: Variables$Query$FindPerformers(
          filter: Input$FindFilterType(
            q: filter ?? performerFilter?.searchQuery,
            page: page,
            per_page: perPage,
            sort: sort,
            direction: descending
                ? Enum$SortDirectionEnum.DESC
                : Enum$SortDirectionEnum.ASC,
          ),
          performer_filter: inputFilter,
        ),
      ),
    );
  }

  bool _isInvalidSort(OperationException exception, String attemptedSort) {
    return exception.graphqlErrors.any(
      (e) =>
          e.message.contains('invalid sort') &&
          e.message.contains(attemptedSort),
    );
  }

  Future<Performer> getPerformerById(String id, {bool refresh = false}) async {
    final fetchPolicy = refresh
        ? FetchPolicy.networkOnly
        : FetchPolicy.cacheFirst;
    if (!_legacyCareerDates) {
      final result = await _client.query$FindPerformer(
        Options$Query$FindPerformer(
          fetchPolicy: fetchPolicy,
          variables: Variables$Query$FindPerformer(id: id),
        ),
      );
      if (!isUnsupportedSchemaField(result.exception, 'career_start')) {
        validateGraphQLResult(result);
        final p = result.parsedData!.findPerformer;
        if (p == null) throw StateError('Performer not found');
        return _mapPerformerDetail(
          p,
          careerStart: p.career_start,
          careerEnd: p.career_end,
        );
      }
      _legacyCareerDates = true;
    }

    final result = await _client.query$FindPerformerLegacy(
      Options$Query$FindPerformerLegacy(
        fetchPolicy: fetchPolicy,
        variables: Variables$Query$FindPerformerLegacy(id: id),
      ),
    );
    validateGraphQLResult(result);
    final p = result.parsedData!.findPerformer;
    if (p == null) throw StateError('Performer not found');
    final career = parseCareerLength(p.career_length);
    return _mapPerformerDetail(
      p,
      careerStart: career.start,
      careerEnd: career.end,
    );
  }

  Performer _mapPerformerDetail(
    Fragment$PerformerDetailCore p, {
    required String? careerStart,
    required String? careerEnd,
  }) {
    return Performer(
      id: p.id,
      name: p.name,
      disambiguation: p.disambiguation,
      urls: p.urls ?? [],
      gender: p.gender?.name,
      birthdate: p.birthdate,
      ethnicity: p.ethnicity,
      country: p.country,
      eyeColor: p.eye_color,
      heightCm: p.height_cm,
      measurements: p.measurements,
      fakeTits: p.fake_tits,
      penisLength: p.penis_length,
      circumcised: p.circumcised?.name,
      careerStart: careerStart,
      careerEnd: careerEnd,
      tattoos: p.tattoos,
      piercings: p.piercings,
      aliasList: p.alias_list,
      favorite: p.favorite,
      imagePath: resolveGraphqlMediaUrl(
        rawUrl: p.image_path,
        graphqlEndpoint: _graphqlEndpoint,
      ),
      sceneCount: p.scene_count,
      imageCount: p.image_count,
      galleryCount: p.gallery_count,
      groupCount: p.group_count,
      rating100: p.rating100,
      details: p.details,
      deathDate: p.death_date,
      hairColor: p.hair_color,
      weight: p.weight,
      tagIds: p.tags.map((t) => t.id).toList(),
      tagNames: p.tags.map((t) => t.name).toList(),
      oCounter: p.o_counter,
      customFields: p.custom_fields,
      stashIds: [
        for (final id in p.stash_ids)
          PerformerStashId(endpoint: id.endpoint, stashId: id.stash_id),
      ],
    );
  }

  Future<void> setPerformerFavorite(String id, bool favorite) async {
    final result = await _client.mutate$UpdatePerformerFavorite(
      Options$Mutation$UpdatePerformerFavorite(
        variables: Variables$Mutation$UpdatePerformerFavorite(
          id: id,
          favorite: favorite,
        ),
      ),
    );

    validateGraphQLResult(result);
  }

  Future<List<ScrapedPerformer>> scrapePerformer({
    String? scraperId,
    String? stashBoxEndpoint,
    String? performerId,
    String? query,
  }) async {
    final source = Input$ScraperSourceInput(
      scraper_id: scraperId,
      stash_box_endpoint: stashBoxEndpoint,
    );
    final input = Input$ScrapeSinglePerformerInput(
      performer_id: performerId,
      query: query,
    );
    if (!_legacyCareerDates) {
      final result = await _client.query$ScrapeSinglePerformer(
        Options$Query$ScrapeSinglePerformer(
          variables: Variables$Query$ScrapeSinglePerformer(
            source: source,
            input: input,
          ),
        ),
      );
      if (!isUnsupportedSchemaField(result.exception, 'career_start')) {
        validateGraphQLResult(result);
        final raw = result.parsedData?.scrapeSinglePerformer ?? const [];
        return raw.map((e) => ScrapedPerformer.fromJson(e.toJson())).toList();
      }
      _legacyCareerDates = true;
    }

    final result = await _client.query$ScrapeSinglePerformerLegacy(
      Options$Query$ScrapeSinglePerformerLegacy(
        variables: Variables$Query$ScrapeSinglePerformerLegacy(
          source: source,
          input: input,
        ),
      ),
    );
    validateGraphQLResult(result);
    final raw = result.parsedData?.scrapeSinglePerformer ?? const [];
    return raw.map((e) => _scrapedFromLegacy(e.toJson())).toList();
  }

  Future<ScrapedPerformer?> scrapePerformerURL(String url) async {
    if (!_legacyCareerDates) {
      final result = await _client.query$ScrapePerformerURL(
        Options$Query$ScrapePerformerURL(
          variables: Variables$Query$ScrapePerformerURL(url: url),
        ),
      );
      if (!isUnsupportedSchemaField(result.exception, 'career_start')) {
        validateGraphQLResult(result);
        final raw = result.parsedData?.scrapePerformerURL;
        return raw != null ? ScrapedPerformer.fromJson(raw.toJson()) : null;
      }
      _legacyCareerDates = true;
    }

    final result = await _client.query$ScrapePerformerURLLegacy(
      Options$Query$ScrapePerformerURLLegacy(
        variables: Variables$Query$ScrapePerformerURLLegacy(url: url),
      ),
    );
    validateGraphQLResult(result);
    final raw = result.parsedData?.scrapePerformerURL;
    return raw != null ? _scrapedFromLegacy(raw.toJson()) : null;
  }

  ScrapedPerformer _scrapedFromLegacy(Map<String, dynamic> json) {
    final career = parseCareerLength(json.remove('career_length') as String?);
    return ScrapedPerformer.fromJson({
      ...json,
      'career_start': career.start,
      'career_end': career.end,
    });
  }

  Future<void> updatePerformer({
    required String id,
    required Map<String, dynamic> input,
  }) async {
    Future<QueryResult<Mutation$PerformerUpdate>> send(
      Map<String, dynamic> fields,
    ) => _client.mutate$PerformerUpdate(
      Options$Mutation$PerformerUpdate(
        variables: Variables$Mutation$PerformerUpdate(
          input: Input$PerformerUpdateInput.fromJson({...fields, 'id': id}),
        ),
      ),
    );

    if (!_legacyCareerDates) {
      final result = await send(input);
      if (!isUnsupportedSchemaField(result.exception, 'career_start') &&
          !isUnsupportedSchemaField(result.exception, 'career_end')) {
        validateGraphQLResult(result);
        return;
      }
      _legacyCareerDates = true;
    }

    // The rejected request failed validation, so nothing was saved yet.
    validateGraphQLResult(await send(_legacyCareerInput(input)));
  }

  /// Replaces career dates with the equivalent legacy `career_length`.
  static Map<String, dynamic> _legacyCareerInput(Map<String, dynamic> input) {
    if (!input.containsKey('career_start') &&
        !input.containsKey('career_end')) {
      return input;
    }
    final legacy = {...input};
    final start = legacy.remove('career_start') as String?;
    final end = legacy.remove('career_end') as String?;
    legacy['career_length'] = formatCareerLength(start, end);
    return legacy;
  }
}
