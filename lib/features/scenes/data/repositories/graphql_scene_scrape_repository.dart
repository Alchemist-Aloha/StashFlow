import 'dart:async';

import 'package:graphql/client.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';

import '../../../../core/data/graphql/graphql_deadline_client.dart';
import '../../../../core/data/graphql/schema.graphql.dart';

import '../../domain/entities/scraper.dart';
import '../graphql/scenes.graphql.dart';

import 'package:stash_app_flutter/features/scenes/domain/entities/scraped_scene.dart';

import '../utils/scrape_normalizer.dart';

import 'graphql_scene_repository.dart';

/// Scraper listing, scene scraping and saving scraped results.
class GraphQLSceneScrapeRepository {
  GraphQLSceneScrapeRepository(this._client);
  final GraphQLClient _client;

  Future<List<Scraper>> listScrapers({required List<String> types}) async {
    final result = await _client.query$ListScrapers(
      Options$Query$ListScrapers(
        variables: Variables$Query$ListScrapers(
          types: types.map(fromJson$Enum$ScrapeContentType).toList(),
        ),
      ),
    );

    validateGraphQLResult(result);

    final List<Query$ListScrapers$listScrapers> raw =
        result.parsedData?.listScrapers ?? [];

    return raw.map((e) => Scraper.fromJson(e.toJson())).toList();
  }

  Future<List<ScrapedScene>> scrapeSingleScene({
    String? scraperId,
    String? stashBoxEndpoint,
    String? sceneId,
    String? query,
  }) async {
    final result = await _client.query$ScrapeSingleScene(
      Options$Query$ScrapeSingleScene(
        fetchPolicy: FetchPolicy.noCache,
        variables: Variables$Query$ScrapeSingleScene(
          source: Input$ScraperSourceInput(
            scraper_id: scraperId,
            stash_box_endpoint: stashBoxEndpoint,
          ),
          input: Input$ScrapeSingleSceneInput(scene_id: sceneId, query: query),
        ),
      ),
    );

    validateGraphQLResult(result);

    final List<Query$ScrapeSingleScene$scrapeSingleScene> raw =
        result.parsedData?.scrapeSingleScene ?? [];

    return raw
        .map((e) => ScrapedScene.fromJson(e.toJson()))
        .map(_stripScrapedImages)
        .toList();
  }

  Future<ScrapedScene?> scrapeSceneURL(String url) async {
    final result = await _client.query$ScrapeSceneURL(
      Options$Query$ScrapeSceneURL(
        fetchPolicy: FetchPolicy.noCache,
        variables: Variables$Query$ScrapeSceneURL(url: url),
      ),
    );

    validateGraphQLResult(result);

    final raw = result.parsedData?.scrapeSceneURL;
    if (raw == null) return null;
    return _stripScrapedImages(ScrapedScene.fromJson(raw.toJson()));
  }

  Future<void> generatePhash(String sceneId) async {
    final result = await _client.mutate$MetadataGenerate(
      Options$Mutation$MetadataGenerate(
        variables: Variables$Mutation$MetadataGenerate(
          input: Input$GenerateMetadataInput(
            phashes: true,
            sceneIDs: [sceneId],
          ),
        ),
      ),
    );

    validateGraphQLResult(result);
  }

  /// With [mergeValues], add performer and tag links to the server's current
  /// set, not the potentially stale snapshot from the start of a tagging run.
  Future<void> saveScrapedScene({
    required String sceneId,
    required ScrapedScene scraped,
    bool mergeValues = false,
    List<String>? performerIds,
    List<String>? tagIds,
    String? studioId,
  }) async {
    final inputJson = buildSceneUpdateInputFromScraped(scraped)
      ..['id'] = sceneId
      ..['organized'] = true;
    final resolvedStudioId =
        studioId ?? scraped.studioId ?? scraped.studio?.storedId;
    if (resolvedStudioId != null) inputJson['studio_id'] = resolvedStudioId;
    if (mergeValues) {
      if ((performerIds?.isNotEmpty ?? false) ||
          (tagIds?.isNotEmpty ?? false)) {
        final result = await _client.query$SceneAssociations(
          Options$Query$SceneAssociations(
            fetchPolicy: FetchPolicy.noCache,
            variables: Variables$Query$SceneAssociations(id: sceneId),
          ),
        );
        validateGraphQLResult(result);
        final current = result.parsedData?.findScene;
        if (current == null) {
          throw const GraphQLConnectionFailure(GraphQLFailureKind.server);
        }

        void merge(
          String field,
          Iterable<String> existing,
          List<String>? additions,
        ) {
          if (additions == null || additions.isEmpty) return;
          final ids = existing.toSet();
          final before = ids.length;
          ids.addAll(additions);
          if (ids.length > before) {
            inputJson[field] = ids.toList(growable: false);
          }
        }

        merge(
          'performer_ids',
          current.performers.map((p) => p.id),
          performerIds,
        );
        merge('tag_ids', current.tags.map((t) => t.id), tagIds);
      }
    } else {
      if (performerIds != null) inputJson['performer_ids'] = performerIds;
      if (tagIds != null) inputJson['tag_ids'] = tagIds;
    }
    await runSceneUpdate(
      _client,
      Input$SceneUpdateInput.fromJson(inputJson),
      context: scrapedSaveContext,
    );
  }

  /// Strip only embedded image payloads from scraped entities to avoid
  /// caching large binary payloads in the Hive GraphQL cache.
  /// The scene cover is preserved because scrape queries use noCache and the
  /// tagger needs that image for the current review result.
  ScrapedScene _stripScrapedImages(ScrapedScene scene) {
    return scene.copyWith(
      image: scene.image,
      studio: scene.studio?.copyWith(
        image: isScrapedImageEmbeddedData(scene.studio?.image)
            ? null
            : scene.studio?.image,
      ),
      performers: scene.performers
          .map(
            (p) => p.copyWith(
              image: isScrapedImageEmbeddedData(p.image) ? null : p.image,
              images: p.images
                  .where((image) => !isScrapedImageEmbeddedData(image))
                  .toList(growable: false),
            ),
          )
          .toList(),
    );
  }
}
