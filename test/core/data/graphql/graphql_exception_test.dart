import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';

void main() {
  test('validateGraphQLResult does not throw when no exception', () {
    final result = QueryResult.unexecuted;

    expect(() => validateGraphQLResult(result), returnsNormally);
  });

  test('validateGraphQLResult normalizes GraphQL auth errors', () {
    final result = QueryResult.unexecuted.copyWith(
      exception: OperationException(
        graphqlErrors: [
          const GraphQLError(
            message: 'not authenticated',
            extensions: {'code': 'UNAUTHENTICATED'},
          ),
        ],
      ),
    );

    expect(
      () => validateGraphQLResult(result),
      throwsA(
        isA<AppGraphQLException>()
            .having((e) => e.kind, 'kind', GraphQLFailureKind.unauthorized)
            .having((e) => e.message, 'message', contains('not authenticated')),
      ),
    );
  });

  test('validateGraphQLResult normalizes network failures', () {
    final result = QueryResult.unexecuted.copyWith(
      exception: OperationException(
        linkException: NetworkException(
          originalException: Exception('host lookup failed'),
          uri: Uri.parse('http://server.lan/graphql'),
        ),
      ),
    );

    expect(
      () => validateGraphQLResult(result),
      throwsA(
        isA<AppGraphQLException>()
            .having((e) => e.kind, 'kind', GraphQLFailureKind.network)
            .having((e) => e.message, 'message', contains('connect')),
      ),
    );
  });

  test('validateGraphQLResult normalizes response format failures', () {
    final result = QueryResult.unexecuted.copyWith(
      exception: OperationException(
        linkException: const ResponseFormatException(
          originalException: FormatException('Unexpected end of input'),
        ),
      ),
    );

    expect(
      () => validateGraphQLResult(result),
      throwsA(
        isA<AppGraphQLException>()
            .having((e) => e.kind, 'kind', GraphQLFailureKind.schema)
            .having((e) => e.message, 'message', contains('response')),
      ),
    );
  });

  test('validateGraphQLResult normalizes HTTP auth failures', () {
    final result = QueryResult.unexecuted.copyWith(
      exception: OperationException(
        linkException: const ServerException(statusCode: 401),
      ),
    );

    expect(
      () => validateGraphQLResult(result),
      throwsA(
        isA<AppGraphQLException>().having(
          (e) => e.kind,
          'kind',
          GraphQLFailureKind.unauthorized,
        ),
      ),
    );
  });

  for (final (status, body, kind, detail) in [
    (401, '', GraphQLFailureKind.unauthorized, null),
    (503, '<h1>Proxy unavailable</h1>', GraphQLFailureKind.server, null),
    (
      400,
      '{"errors":[{"message":"Invalid sort field: rating"}]}',
      GraphQLFailureKind.server,
      'Invalid sort field: rating',
    ),
    (
      200,
      '{"errors":[{"message":"Could not open /private/library"}]}',
      GraphQLFailureKind.server,
      null,
    ),
  ]) {
    test(
      'classifies HTTP $status before formatting UI details: $body',
      () async {
        final client = GraphQLClient(
          link: HttpLink(
            'http://localhost/graphql',
            httpClient: MockClient((_) async => http.Response(body, status)),
          ),
          cache: GraphQLCache(),
        );
        final result = await client.query(
          QueryOptions(document: gql('{ __typename }')),
        );
        final failure = normalizeGraphQLException(result.exception!);
        expect(failure.kind, kind);
        expect(failure.serverDetail, detail);
      },
    );
  }

  group('isUnsupportedSchemaField', () {
    Future<OperationException> rejection(String body) async {
      final client = GraphQLClient(
        link: HttpLink(
          'http://localhost/graphql',
          httpClient: MockClient((_) async => http.Response(body, 400)),
        ),
        cache: GraphQLCache(),
      );
      final result = await client.query(
        QueryOptions(document: gql('{ __typename }')),
      );
      return result.exception!;
    }

    // Bodies as Vexxx and Stash before v0.31 send them, with HTTP 400.
    test('detects an unknown selected field', () async {
      final exception = await rejection(
        r'{"errors":[{"message":"Cannot query field \"career_start\" on type '
        r'\"Performer\". Did you mean \"career_length\"?"}],"data":null}',
      );
      expect(isUnsupportedSchemaField(exception, 'career_start'), isTrue);
      expect(
        isUnsupportedSchemaField(
          normalizeGraphQLException(exception),
          'career_start',
        ),
        isTrue,
      );
      expect(isUnsupportedSchemaField(exception, 'career_end'), isFalse);
      expect(isUnsupportedSchemaField(exception, 'career'), isFalse);
    });

    test('detects an unknown input variable field', () async {
      final exception = await rejection(
        '{"errors":[{"message":"unknown field",'
        '"path":["variable","input","career_start"]}],"data":null}',
      );
      expect(isUnsupportedSchemaField(exception, 'career_start'), isTrue);
      expect(isUnsupportedSchemaField(exception, 'input'), isFalse);
    });

    test('ignores unrelated failures', () async {
      final exception = await rejection(
        '{"errors":[{"message":"Invalid sort field: rating"}]}',
      );
      expect(isUnsupportedSchemaField(exception, 'rating'), isFalse);
      expect(isUnsupportedSchemaField(null, 'career_start'), isFalse);
      expect(
        isUnsupportedSchemaField(StateError('x'), 'career_start'),
        isFalse,
      );
    });
  });
}
