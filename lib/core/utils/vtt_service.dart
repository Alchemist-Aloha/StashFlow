import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:webvtt_sprites/webvtt_sprites.dart';

import '../../features/scenes/domain/entities/sprite_info.dart';
import '../data/graphql/url_resolver.dart';
import '../data/graphql/graphql_client.dart';
import 'app_log_store.dart';

final vttServiceProvider = Provider<VttService>((ref) {
  final apiKey = ref.watch(serverApiKeyProvider);
  return VttService(
    apiKey: apiKey,
    server: Uri.parse(ref.watch(serverUrlProvider)),
  );
});

class VttService {
  VttService({required this._server, this.apiKey, this._client});
  final Uri _server;
  bool _trusted(Uri uri) =>
      _server.host.isNotEmpty &&
      uri.host == _server.host &&
      uri.scheme == _server.scheme &&
      uri.port == _server.port &&
      (uri.scheme == 'https' || uri.scheme == 'http');

  final String? apiKey;
  final http.Client? _client;
  final Map<String, List<SpriteInfo>> _cache = {};
  final Map<String, Future<List<SpriteInfo>?>> _inFlight = {};

  Future<List<SpriteInfo>?> fetchSpriteInfo(
    String vttUrl,
    Map<String, String>? headers,
  ) async {
    final uri = Uri.tryParse(vttUrl);
    if (uri == null || !_trusted(uri)) return null;
    var effectiveUrl = vttUrl;
    if (apiKey != null && apiKey!.isNotEmpty) {
      effectiveUrl = appendApiKey(vttUrl, apiKey!);
    }

    if (_cache.containsKey(effectiveUrl)) {
      return _cache[effectiveUrl];
    }

    final inFlight = _inFlight[effectiveUrl];
    if (inFlight != null) {
      return inFlight;
    }

    final request = _fetchSpriteInfo(effectiveUrl, headers);
    _inFlight[effectiveUrl] = request;
    try {
      return await request;
    } finally {
      if (identical(_inFlight[effectiveUrl], request)) {
        final _ = _inFlight.remove(effectiveUrl);
      }
    }
  }

  Future<List<SpriteInfo>?> _fetchSpriteInfo(
    String effectiveUrl,
    Map<String, String>? headers,
  ) async {
    AppLogStore.instance.add('Fetching VTT', source: 'VttService');

    try {
      final uri = Uri.parse(effectiveUrl);
      final response = _client != null
          ? await _client.get(uri, headers: headers)
          : await http.get(uri, headers: headers);
      if (response.statusCode != 200) {
        if (response.statusCode == 404) {
          _cache[effectiveUrl] = [];
          return [];
        }

        AppLogStore.instance.add(
          'Failed to fetch VTT: ${response.statusCode}',
          source: 'VttService',
        );
        return null;
      }

      final spriteInfoList = _parseVtt(response.body, effectiveUrl);
      AppLogStore.instance.add(
        'Parsed ${spriteInfoList.length} sprites from VTT',
        source: 'VttService',
      );
      _cache[effectiveUrl] = spriteInfoList;
      return spriteInfoList;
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

  List<SpriteInfo> _parseVtt(String body, String url) => [
    for (final cue in parseSprites(body, baseUri: Uri.parse(url)))
      if (_trusted(cue.uri))
        SpriteInfo(
          url: appendApiKey(cue.uri.toString(), apiKey ?? ''),
          start: cue.start,
          end: cue.end,
          x: cue.x,
          y: cue.y,
          w: cue.w,
          h: cue.h,
        ),
  ];
}
