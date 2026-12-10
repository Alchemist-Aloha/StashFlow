import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/core/data/graphql/schema.graphql.dart';
import 'package:stash_app_flutter/features/images/data/repositories/graphql_image_repository.dart';
import 'package:stash_app_flutter/features/images/domain/entities/image_filter.dart';
import 'package:stash_app_flutter/features/images/data/graphql/images.graphql.dart';
import 'package:stash_app_flutter/features/galleries/domain/entities/gallery_filter.dart';
import 'package:stash_app_flutter/core/domain/entities/criterion.dart';

import 'graphql_image_repository_test.mocks.dart';

@GenerateMocks([GraphQLClient])
void main() {
  late GraphQLImageRepository repository;
  late MockGraphQLClient mockClient;

  setUp(() {
    mockClient = MockGraphQLClient();
    repository = GraphQLImageRepository(mockClient);
    when(mockClient.link).thenReturn(HttpLink('http://localhost:9999/graphql'));
  });

  group('GraphQLImageRepository', () {
    test('increments O-count using the server response', () async {
      when(mockClient.mutate<Object?>(any)).thenAnswer((invocation) async {
        final options =
            invocation.positionalArguments.single as MutationOptions;
        expect(options.variables, {'id': 'image-1'});
        expect(options.document.definitions, isNotEmpty);
        return QueryResult(
          options: options,
          source: QueryResultSource.network,
          data: {'imageIncrementO': 12},
        );
      });
      expect(await repository.incrementImageOCounter('image-1'), 12);
    });

    for (final value in [null, '12', -1]) {
      test('rejects invalid O-count response: $value', () async {
        when(mockClient.mutate<Object?>(any)).thenAnswer(
          (invocation) async => QueryResult(
            options: invocation.positionalArguments.single as MutationOptions,
            source: QueryResultSource.network,
            data: {'imageIncrementO': value},
          ),
        );
        await expectLater(
          repository.incrementImageOCounter('1'),
          throwsFormatException,
        );
      });
    }

    test('normalizes O-count mutation errors', () async {
      when(mockClient.mutate<Object?>(any)).thenAnswer(
        (invocation) async => QueryResult(
          options: invocation.positionalArguments.single as MutationOptions,
          source: QueryResultSource.network,
          exception: OperationException(
            graphqlErrors: [const GraphQLError(message: 'denied')],
          ),
        ),
      );
      await expectLater(
        repository.incrementImageOCounter('1'),
        throwsA(isA<AppGraphQLException>()),
      );
    });
    test('findImages sends related gallery criteria', () async {
      final options = Options$Query$FindImages(
        variables: Variables$Query$FindImages(
          filter: Input$FindFilterType(),
          image_filter: Input$ImageFilterType(),
        ),
      );
      final mockQueryResult = QueryResult<Query$FindImages>(
        source: QueryResultSource.network,
        data: const {
          'findImages': {
            'count': 0,
            'images': <dynamic>[],
            '__typename': 'ImageQueryResult',
          },
          '__typename': 'Query',
        },
        options: options,
      );
      when(mockClient.query<Query$FindImages>(any))
          .thenAnswer((_) async => mockQueryResult);

      await repository.findImages(
        imageFilter: const ImageFilter(
          code: StringCriterion(value: 'IMG-1'),
          photographer: StringCriterion(value: 'Alice'),
          phashDistance: PhashCriterion(value: 'abc', distance: 3),
          folder: HierarchicalMultiCriterion(value: ['folder-1']),
          isMissing: 'rating',
          customFields: [
            CustomFieldCriterion(field: 'source', value: ['archive']),
          ],
          galleriesFilter: GalleryFilter(
            performers: MultiCriterion(value: ['performer-1']),
            studios: HierarchicalMultiCriterion(value: ['studio-1']),
            tags: HierarchicalMultiCriterion(value: ['tag-1']),
          ),
        ),
      );

      final request =
          verify(mockClient.query<Query$FindImages>(captureAny)).captured.single
              as Options$Query$FindImages;
      expect(
        request.variables['image_filter'],
        containsPair('galleries_filter', {
          'performers': {
            'value': ['performer-1'],
            'modifier': 'INCLUDES',
          },
          'studios': {
            'value': ['studio-1'],
            'modifier': 'INCLUDES',
          },
          'tags': {
            'value': ['tag-1'],
            'modifier': 'INCLUDES',
          },
        }),
      );
      final filter = request.variables['image_filter'] as Map<String, dynamic>;
      expect((filter['code'] as Map<String, dynamic>)['value'], 'IMG-1');
      expect(
        (filter['photographer'] as Map<String, dynamic>)['value'],
        'Alice',
      );
      expect((filter['phash_distance'] as Map<String, dynamic>)['distance'], 3);
      expect(
        ((filter['files_filter'] as Map<String, dynamic>)['parent_folder']
            as Map<String, dynamic>)['value'],
        ['folder-1'],
      );
      expect(filter['is_missing'], 'rating');
      expect(
        (filter['custom_fields'] as List)
            .cast<Map<String, dynamic>>()
            .single['field'],
        'source',
      );
    });

    test('findImages throws exception on GraphQL error', () async {
      final options = Options$Query$FindImages(
        variables: Variables$Query$FindImages(
          filter: Input$FindFilterType(),
          image_filter: Input$ImageFilterType(),
        ),
      );

      final mockQueryResult = QueryResult<Query$FindImages>(
        source: QueryResultSource.network,
        options: options,
        exception: OperationException(
          graphqlErrors: [const GraphQLError(message: 'Error')],
        ),
      );

      when(mockClient.query<Query$FindImages>(any))
          .thenAnswer((_) async => mockQueryResult);

      expect(
        () => repository.findImages(),
        throwsA(
          isA<AppGraphQLException>().having(
            (e) => e.kind,
            'kind',
            GraphQLFailureKind.server,
          ),
        ),
      );
    });
  });
}
