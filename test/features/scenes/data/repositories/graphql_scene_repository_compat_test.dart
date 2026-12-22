import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';

final _operationName = RegExp(r'(?:query|mutation)\s+(\w+)');

/// Scene detail responses from a server with or without scene custom fields.
/// Servers without them (Stash before v0.31, Vexxx) reject the selection with
/// the HTTP 400 body they really send.
({GraphQLClient client, List<String> operations, List<String> queries})
_server({required bool legacy}) {
  final operations = <String>[];
  final queries = <String>[];
  final client = GraphQLClient(
    link: HttpLink(
      'http://localhost:9999/graphql',
      httpClient: MockClient((request) async {
        final query =
            (jsonDecode(request.body) as Map<String, dynamic>)['query']
                as String;
        queries.add(query);
        operations.add(_operationName.firstMatch(query)!.group(1)!);
        if (legacy && query.contains('custom_fields')) {
          return http.Response(
            r'{"errors":[{"message":"Cannot query field \"custom_fields\" '
            r'on type \"Scene\"."}],"data":null}',
            400,
          );
        }
        return http.Response(
          jsonEncode({
            'data': {
              '__typename': 'Query',
              'findScene': {
                ..._scene,
                if (!legacy) 'custom_fields': {'source': 'archive'},
              },
            },
          }),
          200,
        );
      }),
    ),
    cache: GraphQLCache(),
  );
  return (client: client, operations: operations, queries: queries);
}

const _scene = <String, dynamic>{
  '__typename': 'Scene',
  'id': 'scene-1',
  'title': 'Scene',
  'date': '2020-01-01',
  'rating100': null,
  'o_counter': 0,
  'organized': false,
  'interactive': false,
  'resume_time': null,
  'play_count': 0,
  'play_duration': null,
  'details': 'Details',
  'urls': <String>[],
  'director': null,
  'code': 'LS-1',
  'created_at': '2026-01-02T03:04:05Z',
  'updated_at': '2026-01-03T03:04:05Z',
  'last_played_at': null,
  'files': [
    {
      '__typename': 'VideoFile',
      'path': '/scene.mp4',
      'basename': 'scene.mp4',
      'format': 'mp4',
      'size': 1024,
      'video_codec': 'h264',
      'audio_codec': 'aac',
      'bit_rate': 5000000,
      'frame_rate': 30.0,
      'duration': 120.0,
      'width': 1920,
      'height': 1080,
      'fingerprints': <dynamic>[],
    },
  ],
  'paths': {
    '__typename': 'ScenePathsType',
    'screenshot': null,
    'preview': null,
    'stream': '/scene/scene-1/stream',
    'caption': null,
    'vtt': null,
    'sprite': null,
  },
  'captions': <dynamic>[],
  'studio': null,
  'performers': <dynamic>[],
  'tags': <dynamic>[],
  'scene_markers': [
    {
      '__typename': 'SceneMarker',
      'id': 'marker-1',
      'title': 'Intro',
      'seconds': 5.0,
      'end_seconds': null,
      'screenshot': '/marker.jpg',
      'preview': '/marker.webp',
      'stream': '/marker.mp4',
      'primary_tag': {'__typename': 'Tag', 'id': 'tag-1', 'name': 'Tag'},
      'tags': <dynamic>[],
    },
  ],
  'stash_ids': <dynamic>[],
  'groups': <dynamic>[],
};

void main() {
  test('scene details load from servers without scene custom fields', () async {
    final server = _server(legacy: true);
    final repository = GraphQLSceneRepository(server.client);

    final scene = await repository.getSceneById('scene-1');
    expect(scene.title, 'Scene');
    expect(scene.code, 'LS-1');
    expect(scene.paths.stream, endsWith('/scene/scene-1/stream'));
    expect(scene.customFields, isEmpty);
    expect(scene.markers.single.title, 'Intro');
    expect(server.operations, ['FindScene', 'FindSceneLegacy']);

    await repository.getSceneById('scene-1');
    expect(server.operations, [
      'FindScene',
      'FindSceneLegacy',
      'FindSceneLegacy',
    ]);
  });

  test('scene details keep custom fields on current servers', () async {
    final server = _server(legacy: false);

    final scene = await GraphQLSceneRepository(server.client)
        .getSceneById('scene-1');
    expect(scene.customFields, {'source': 'archive'});
    expect(server.operations, ['FindScene']);
    expect(scene.markers.single.primaryTagName, 'Tag');
  });

  test('scene lists do not request the markers they never show', () async {
    final server = _server(legacy: false);
    // The stub only answers details; the request itself is what matters.
    await expectLater(
      GraphQLSceneRepository(server.client).findScenes(),
      throwsA(anything),
    );
    expect(server.operations, ['FindScenes']);
    expect(server.queries.single, isNot(contains('scene_markers')));
  });
}
