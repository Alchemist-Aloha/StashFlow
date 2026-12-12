import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/features/performers/data/repositories/graphql_performer_repository.dart';

/// A server that answers like Stash before v0.31 or Vexxx when [legacy], and
/// like current Stash otherwise. Rejections use the real HTTP 400 bodies.
class _Server {
  _Server({required this.legacy});

  final bool legacy;
  final requests = <Map<String, dynamic>>[];

  GraphQLClient get client => GraphQLClient(
    link: HttpLink(
      'http://localhost:9999/graphql',
      httpClient: MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        requests.add(body);
        return _respond(body);
      }),
    ),
    cache: GraphQLCache(),
  );

  List<String> get operations => requests.map(_operation).toList();

  http.Response _respond(Map<String, dynamic> body) {
    final query = body['query'] as String;
    final variables = body['variables'] as Map<String, dynamic>? ?? const {};
    if (legacy && query.contains('career_start')) {
      return _error(
        'Cannot query field \\"career_start\\" on type \\"Performer\\". '
        'Did you mean \\"career_length\\"?',
      );
    }
    final input = variables['input'];
    if (legacy && input is Map && input.containsKey('career_start')) {
      return http.Response(
        '{"errors":[{"message":"unknown field",'
        '"path":["variable","input","career_start"]}],"data":null}',
        400,
      );
    }
    final data = switch (_operation(body)) {
      'FindPerformer' ||
      'FindPerformerLegacy' => {'findPerformer': _performer()},
      'ScrapePerformerURL' ||
      'ScrapePerformerURLLegacy' => {'scrapePerformerURL': _scraped()},
      'PerformerUpdate' => {
        'performerUpdate': {'__typename': 'Performer', 'id': '1'},
      },
      final name => throw StateError('Unexpected operation $name'),
    };
    return http.Response(
      jsonEncode({
        'data': {'__typename': 'Query', ...data},
      }),
      200,
    );
  }

  http.Response _error(String message) =>
      http.Response('{"errors":[{"message":"$message"}],"data":null}', 400);

  Map<String, dynamic> get _career => legacy
      ? {'career_length': '2005 - 2010'}
      : {'career_start': '2005', 'career_end': '2010'};

  Map<String, dynamic> _performer() => {
    '__typename': 'Performer',
    'id': '1',
    'name': 'Alice',
    'disambiguation': null,
    'url': null,
    'urls': const <String>[],
    'gender': null,
    'birthdate': null,
    'ethnicity': null,
    'country': null,
    'eye_color': null,
    'height_cm': null,
    'measurements': null,
    'fake_tits': null,
    'penis_length': null,
    'circumcised': null,
    'tattoos': null,
    'piercings': null,
    'alias_list': const <String>[],
    'favorite': false,
    'image_path': null,
    'details': null,
    'death_date': null,
    'hair_color': null,
    'weight': null,
    'rating100': null,
    'scene_count': 0,
    'image_count': 0,
    'gallery_count': 0,
    'group_count': 0,
    'tags': const <dynamic>[],
    'o_counter': 0,
    'custom_fields': const <String, dynamic>{},
    'stash_ids': const <dynamic>[],
    ..._career,
  };

  Map<String, dynamic> _scraped() => {
    '__typename': 'ScrapedPerformer',
    'name': 'Alice',
    for (final field in _unscrapedFields) field: null,
    ..._career,
  };
}

const _unscrapedFields = [
  'disambiguation',
  'gender',
  'birthdate',
  'ethnicity',
  'country',
  'eye_color',
  'height',
  'measurements',
  'fake_tits',
  'penis_length',
  'circumcised',
  'tattoos',
  'piercings',
  'aliases',
  'image',
  'details',
  'death_date',
  'hair_color',
  'weight',
  'remote_site_id',
  'urls',
  'images',
  'stored_id',
];

final _operationName = RegExp(r'(?:query|mutation)\s+(\w+)');

/// The client does not send `operationName`, so read it from the document.
String _operation(Map<String, dynamic> body) =>
    _operationName.firstMatch(body['query'] as String)!.group(1)!;

void main() {
  group('GraphQLPerformerRepository on servers without career dates', () {
    test('loads details from career_length and remembers the server', () async {
      final server = _Server(legacy: true);
      final repository = GraphQLPerformerRepository(server.client);

      final performer = await repository.getPerformerById('1', refresh: true);
      expect(performer.name, 'Alice');
      expect(performer.careerStart, '2005');
      expect(performer.careerEnd, '2010');
      expect(server.operations, ['FindPerformer', 'FindPerformerLegacy']);

      await repository.getPerformerById('1', refresh: true);
      expect(server.operations.last, 'FindPerformerLegacy');
      expect(server.operations, hasLength(3));
    });

    test('saves career dates as career_length', () async {
      final server = _Server(legacy: true);
      final repository = GraphQLPerformerRepository(server.client);

      await repository.updatePerformer(
        id: '1',
        input: {'name': 'Alice', 'career_start': '2005', 'career_end': '2010'},
      );

      expect(server.requests, hasLength(2));
      final saved = (server.requests.last['variables'] as Map)['input'] as Map;
      expect(saved, isNot(contains('career_start')));
      expect(saved, isNot(contains('career_end')));
      expect(saved['career_length'], '2005 - 2010');
      expect(saved['name'], 'Alice');
      expect(saved['id'], '1');
    });

    test('maps scraped career_length to career dates', () async {
      final server = _Server(legacy: true);
      final scraped = await GraphQLPerformerRepository(server.client)
          .scrapePerformerURL('https://example.com/alice');

      expect(scraped?.name, 'Alice');
      expect(scraped?.careerStart, '2005');
      expect(scraped?.careerEnd, '2010');
      expect(server.operations, [
        'ScrapePerformerURL',
        'ScrapePerformerURLLegacy',
      ]);
    });
  });

  group('GraphQLPerformerRepository on current servers', () {
    test('uses career dates without a fallback request', () async {
      final server = _Server(legacy: false);
      final repository = GraphQLPerformerRepository(server.client);

      final performer = await repository.getPerformerById('1', refresh: true);
      expect(performer.careerStart, '2005');
      expect(performer.careerEnd, '2010');

      await repository.updatePerformer(
        id: '1',
        input: {'career_start': '2005', 'career_end': ''},
      );
      final saved = (server.requests.last['variables'] as Map)['input'] as Map;
      expect(saved['career_start'], '2005');
      expect(saved, isNot(contains('career_length')));
      expect(server.operations, ['FindPerformer', 'PerformerUpdate']);
    });

    test('reports other failures without retrying', () async {
      final server = _Server(legacy: false);
      final client = GraphQLClient(
        link: HttpLink(
          'http://localhost:9999/graphql',
          httpClient: MockClient((request) async {
            server.requests.add(
              jsonDecode(request.body) as Map<String, dynamic>,
            );
            return http.Response(
              '{"errors":[{"message":"performer not found"}],"data":null}',
              200,
            );
          }),
        ),
        cache: GraphQLCache(),
      );

      await expectLater(
        GraphQLPerformerRepository(client).getPerformerById('1', refresh: true),
        throwsA(isA<AppGraphQLException>()),
      );
      expect(server.operations, ['FindPerformer']);
    });
  });
}
