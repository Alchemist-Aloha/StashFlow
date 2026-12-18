import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:webvtt_sprites/webvtt_sprites.dart';

import '../../../../core/data/auth/media_download.dart';
import '../../../../core/data/graphql/graphql_client.dart';
import '../../../../core/data/graphql/url_resolver.dart';
import '../../../../core/data/server_profiles/server_profiles_provider.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../domain/entities/sprite_info.dart';

final vttServiceProvider = Provider<VttService>((ref) {
  // Two profiles may share an endpoint even when no API key is configured.
  ref.watch(activeProfileProvider.select((profile) => profile?.id));
  final apiKey = ref.watch(serverApiKeyProvider);
  return VttService(
    apiKey: apiKey,
    server: Uri.parse(ref.watch(serverUrlProvider)),
  );
});

/// Loads sprite tracks for one server. Completed tracks and recent misses
/// share a bounded LRU; outstanding requests are never evicted mid-flight.
class VttService {
  VttService({
    required this._server,
    this.apiKey,
    this._client,
    int maxCacheEntries = 64,
    DateTime Function()? now,
  }) : assert(maxCacheEntries > 0),
       _maxCacheEntries = maxCacheEntries,
       _now = now ?? DateTime.now;

  static const _missingTtl = Duration(minutes: 1);
  final Uri _server;
  final int _maxCacheEntries;
  final DateTime Function() _now;

  bool _trusted(Uri uri) {
    if (isServerOrigin(uri, _server)) return true;
    // Reverse proxies that rewrite only the Host header can surface here.
    AppLogStore.instance.add(
      'Skipping VTT URL outside the server origin: ${redactUrl(uri.toString())}',
      source: 'VttService',
    );
    return false;
  }

  final String? apiKey;
  final http.Client? _client;
  final Map<String, ({List<SpriteInfo> sprites, DateTime? expiresAt})> _cache =
      {};
  final Map<String, Future<List<SpriteInfo>?>> _inFlight = {};

  List<SpriteInfo> _remember(
    String url,
    List<SpriteInfo> sprites, {
    DateTime? expiresAt,
  }) {
    if (_cache.length >= _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
    _cache[url] = (sprites: sprites, expiresAt: expiresAt);
    return sprites;
  }

  Future<List<SpriteInfo>?> fetchSpriteInfo(
    String vttUrl,
    Map<String, String>? headers,
  ) async {
    final uri = Uri.tryParse(vttUrl);
    if (uri == null || !_trusted(uri)) return null;
    final cached = _cache.remove(vttUrl);
    if (cached != null &&
        (cached.expiresAt == null || _now().isBefore(cached.expiresAt!))) {
      _cache[vttUrl] = cached;
      return cached.sprites;
    }

    final inFlight = _inFlight[vttUrl];
    if (inFlight != null) {
      return inFlight;
    }

    final request = _fetchSpriteInfo(vttUrl, headers);
    _inFlight[vttUrl] = request;
    try {
      return await request;
    } finally {
      final _ = _inFlight.remove(vttUrl);
    }
  }

  Future<List<SpriteInfo>?> _fetchSpriteInfo(
    String vttUrl,
    Map<String, String>? headers,
  ) async {
    AppLogStore.instance.add('Fetching VTT', source: 'VttService');

    try {
      final effectiveUrl = appendApiKey(vttUrl, apiKey ?? '', server: _server);
      final (:uri, :response) = await getMedia(
        Uri.parse(effectiveUrl),
        client: _client,
        headers: headers,
      );
      if (response.statusCode != 200) {
        if (response.statusCode == 404) {
          return _remember(
            vttUrl,
            const [],
            expiresAt: _now().add(_missingTtl),
          );
        }

        AppLogStore.instance.add(
          'Failed to fetch VTT: ${response.statusCode}',
          source: 'VttService',
        );
        return null;
      }

      final spriteInfoList = _parseVtt(response.body, uri);
      AppLogStore.instance.add(
        'Parsed ${spriteInfoList.length} sprites from VTT',
        source: 'VttService',
      );
      return _remember(vttUrl, spriteInfoList);
    } on Exception catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'fetchSpriteInfo',
        e,
        stackTrace,
        source: 'VttService',
      );
      return null;
    }
  }

  List<SpriteInfo> _parseVtt(String body, Uri uri) => [
    for (final cue in parseSprites(body, baseUri: uri))
      if (_trusted(cue.uri))
        SpriteInfo(
          url: appendApiKey(cue.uri.toString(), apiKey ?? '', server: _server),
          start: cue.start,
          end: cue.end,
          x: cue.x,
          y: cue.y,
          w: cue.w,
          h: cue.h,
        ),
  ];
}
