import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'e2e_helpers.dart';

Future<Map<String, dynamic>> _stash(
  HttpClient client,
  String query,
  Map<String, Object?> variables,
) async {
  final request = await client.postUrl(Uri.parse(stashUrl).resolve('/graphql'));
  request.headers.set('ApiKey', stashApiKey);
  request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
  request.write(jsonEncode({'query': query, 'variables': variables}));
  final response = await request.close();
  final body = await utf8.decoder.bind(response).join();
  expect(response.statusCode, 200, reason: body);
  final result = jsonDecode(body) as Map<String, dynamic>;
  expect(result['errors'], isNull, reason: body);
  return result['data'] as Map<String, dynamic>;
}

/// Probes the fixture from the target device before exercising the app's
/// connection UI. A cold simulator can take longer than an app request allows
/// to complete its first exchange, so only this preflight has a longer budget.
Future<void> verifyStashFixture() async {
  const timeout = Duration(seconds: 45);
  final client = HttpClient();
  try {
    final data = await _stash(client, '{ version { version } }', const {})
        .timeout(
          timeout,
          onTimeout: () => throw TestFailure(
            'Seeded Stash did not answer a version query within '
            '${timeout.inSeconds} seconds.',
          ),
        );
    expect(data['version'], containsPair('version', isNotEmpty));
  } finally {
    client.close(force: true);
  }
}

/// Checks whether the server still returns the scene by ID.
Future<bool> stashSceneExists(HttpClient client, String id) async {
  final data = await _stash(
    client,
    r'query($id: ID!) { findScene(id: $id) { id } }',
    {'id': id},
  );
  return data['findScene'] != null;
}

/// Isolates playback from related-media strips on the disposable server.
Future<void> unlinkScenePreviews(HttpClient client, List<String> ids) async {
  final data = await _stash(
    client,
    r'''
    mutation UnlinkScenePreviews($input: BulkSceneUpdateInput!) {
      bulkSceneUpdate(input: $input) {
        studio { id }
        performers { id }
        galleries { id }
      }
    }
    ''',
    {
      'input': {
        'ids': ids,
        'studio_id': null,
        'performer_ids': {'mode': 'SET', 'ids': <String>[]},
        'gallery_ids': {'mode': 'SET', 'ids': <String>[]},
      },
    },
  );
  expect(
    data['bulkSceneUpdate'],
    everyElement({
      'studio': null,
      'performers': <Object>[],
      'galleries': <Object>[],
    }),
  );
}

/// Reads the mutable fields touched by the native scene E2E tests.
Future<Map<String, dynamic>> readStashScene(
  HttpClient client,
  String id,
) async {
  final data = await _stash(
    client,
    r'''
    query SceneState($id: ID!) {
      findScene(id: $id) { rating100 resume_time play_duration play_history }
    }
  ''',
    {'id': id},
  );
  return data['findScene'] as Map<String, dynamic>;
}

/// Restores and verifies a fixture snapshot after the test stops playback.
Future<void> restoreStashScene(
  HttpClient client,
  String id,
  Map<String, dynamic> original,
) async {
  final current = await readStashScene(client, id);
  if (current['rating100'] != original['rating100']) {
    await _stash(
      client,
      r'''
      mutation RestoreRating($input: SceneUpdateInput!) {
        sceneUpdate(input: $input) { rating100 }
      }
    ''',
      {
        'input': {'id': id, 'rating100': original['rating100']},
      },
    );
  }
  if (current['resume_time'] != original['resume_time'] ||
      current['play_duration'] != original['play_duration']) {
    await _stash(
      client,
      r'''
      mutation RestoreActivity($id: ID!, $resume: Float, $duration: Float) {
        sceneResetActivity(id: $id, reset_resume: true, reset_duration: true)
        sceneSaveActivity(id: $id, resume_time: $resume, playDuration: $duration)
      }
    ''',
      {
        'id': id,
        'resume': original['resume_time'],
        'duration': original['play_duration'],
      },
    );
  }
  final originalPlays = (original['play_history'] as List).toSet();
  final newPlays = (current['play_history'] as List)
      .where((time) => !originalPlays.contains(time))
      .toList();
  if (newPlays.isNotEmpty) {
    await _stash(
      client,
      r'''
      mutation RestorePlays($id: ID!, $times: [Timestamp!]) {
        sceneDeletePlay(id: $id, times: $times) { count }
      }
    ''',
      {'id': id, 'times': newPlays},
    );
  }
  expect(
    await readStashScene(client, id),
    original,
    reason: 'restore scene fixture',
  );
}
