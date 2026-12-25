import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';

import '../../../../support/preferences_fixture.dart';

import 'package:stash_app_flutter/core/data/graphql/graphql_client.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/features/playback/domain/playback_source.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/stream_resolver.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';

Future<ProviderContainer> _container(Map<String, Object> prefs) async {
  seedPreferences(prefs);
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(await openPreferences()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('uses the scene direct stream without querying sceneStreams', () async {
    final container = await _container({});

    final choice = await container.read(streamResolverProvider)(
      _scene('https://stash.test/scene/1/stream'),
    );

    expect(choice?.url, 'https://stash.test/scene/1/stream');
    expect(choice?.label, 'Direct');
  });

  test('falls back to direct when sceneStreams cannot be fetched', () async {
    // No server is configured, so the preferred HLS lookup fails.
    final container = await _container({defaultStreamSourceKey: 'hls'});

    final choice = await container.read(streamResolverProvider)(
      _scene('https://stash.test/scene/1/stream'),
    );

    expect(choice?.url, 'https://stash.test/scene/1/stream');
  });

  test('reuses the last lookup but not a failed one', () async {
    seedPreferences({
      defaultStreamSourceKey: 'hls',
      'server_base_url': 'https://stash.test',
    });
    var requests = 0;
    var fail = true;
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await openPreferences()),
        graphqlClientProvider.overrideWithValue(
          GraphQLClient(
            cache: GraphQLCache(),
            link: Link.function((request, [forward]) async* {
              requests++;
              if (fail) throw Exception('offline');
              yield Response(
                response: const {},
                data: {
                  '__typename': 'Query',
                  'findScene': {
                    '__typename': 'Scene',
                    'sceneStreams': [
                      {
                        '__typename': 'SceneStreamEndpoint',
                        'url': 'https://stash.test/scene/1/stream.m3u8',
                        'mime_type': 'application/vnd.apple.mpegurl',
                        'label': 'HLS',
                      },
                    ],
                  },
                },
              );
            }),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final resolve = container.read(streamResolverProvider);
    final scene = _scene('https://stash.test/scene/1/stream');

    expect((await resolve(scene))?.label, 'Direct');
    fail = false;
    expect((await resolve(scene))?.label, 'HLS');
    expect((await resolve(scene))?.label, 'HLS');
    expect(requests, 2);
    for (final id in ['2', '3', '1', '2', '3']) {
      await resolve(scene.copyWith(id: id));
    }
    expect(requests, 4, reason: 'three neighbours stay looked up');
    await resolve(scene.copyWith(id: '4'));
    await resolve(scene.copyWith(id: '3'));
    expect(requests, 5);
    await resolve(scene);
    expect(requests, 6, reason: 'the oldest one was dropped');
  });

  test('classifies Stash stream URLs by source kind', () {
    const base = 'http://h:9999/scene/7';
    expect(streamSourceKind('$base/stream'), 'direct');
    expect(streamSourceKind('$base/stream.mp4?resolution=LOW'), 'mp4');
    expect(streamSourceKind('$base/stream.webm'), 'webm');
    expect(streamSourceKind('$base/stream.m3u8?apikey=x'), 'hls');
    expect(streamSourceKind('$base/stream.mpd'), 'dash');
  });

  group('pickStreamResolution', () {
    const base = 'http://h:9999/scene/7/stream.mp4';
    StreamChoice mp4(String? res) => StreamChoice(
      url: res == null ? base : '$base?resolution=$res',
      mimeType: 'video/mp4',
    );
    // A 720p file: Stash offers the original plus lower transcodes.
    final options = [
      mp4(null),
      mp4('STANDARD_HD'),
      mp4('STANDARD'),
      mp4('LOW'),
    ];
    String? pick(String preferred, {int? sourceHeight = 720}) =>
        streamResolution(
          pickStreamResolution(
            options,
            preferred,
            sourceHeight: sourceHeight,
          )!.url,
        );

    test('uses an exact match', () {
      expect(pick('STANDARD'), 'STANDARD');
      expect(pick('ORIGINAL'), 'ORIGINAL');
    });

    test('prefers the original over an equal-height transcode', () {
      expect(pick('STANDARD_HD'), 'ORIGINAL');
      expect(pick('FULL_HD'), 'ORIGINAL');
    });

    test('falls back to the next lower resolution', () {
      expect(pick('FULL_HD', sourceHeight: 2160), 'STANDARD_HD');
    });

    test('uses the lowest when every option is higher', () {
      expect(
        streamResolution(
          pickStreamResolution([
            mp4('STANDARD_HD'),
            mp4('STANDARD'),
          ], 'LOW')!.url,
        ),
        'STANDARD',
      );
      expect(pickStreamResolution(const [], 'LOW'), isNull);
    });
  });
}

Scene _scene(String stream) => Scene(
  id: '1',
  title: 'Scene',
  date: DateTime(2026),
  rating100: null,
  oCounter: 0,
  organized: false,
  interactive: false,
  resumeTime: null,
  playCount: 0,
  playDuration: 0,
  files: const [],
  paths: ScenePaths(screenshot: null, preview: null, stream: stream),
  urls: const [],
  studioId: null,
  studioName: null,
  studioImagePath: null,
  performerIds: const [],
  performerNames: const [],
  performerImagePaths: const [],
  tagIds: const [],
  tagNames: const [],
);
