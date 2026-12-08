import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/core/data/graphql/schema.graphql.dart';
import 'package:stash_app_flutter/features/galleries/data/repositories/graphql_gallery_repository.dart';
import 'package:stash_app_flutter/features/galleries/domain/entities/gallery_filter.dart';
import 'package:stash_app_flutter/features/galleries/data/graphql/galleries.graphql.dart';
import 'package:stash_app_flutter/core/domain/entities/criterion.dart';

import 'graphql_gallery_repository_test.mocks.dart';

@GenerateMocks([GraphQLClient])
void main() {
  late GraphQLGalleryRepository repository;
  late MockGraphQLClient mockClient;

  setUp(() {
    mockClient = MockGraphQLClient();
    repository = GraphQLGalleryRepository(mockClient);
    when(mockClient.link).thenReturn(HttpLink('http://localhost:9999/graphql'));
  });

  group('GraphQLGalleryRepository', () {
    test('findGalleries awaits the filtered network response', () async {
      final options = Options$Query$FindGalleries(
        variables: Variables$Query$FindGalleries(
          filter: Input$FindFilterType(),
          gallery_filter: Input$GalleryFilterType(),
        ),
      );
      final mockQueryResult = QueryResult<Query$FindGalleries>(
        source: QueryResultSource.network,
        data: const {
          'findGalleries': {
            'count': 0,
            'galleries': <dynamic>[],
            '__typename': 'GalleryQueryResult',
          },
          '__typename': 'Query',
        },
        options: options,
      );
      when(mockClient.query<Query$FindGalleries>(any))
          .thenAnswer((_) async => mockQueryResult);

      await repository.findGalleries(
        galleryFilter: const GalleryFilter(
          code: StringCriterion(value: 'GAL-1'),
          photographer: StringCriterion(value: 'Alice'),
          parentFolder: HierarchicalMultiCriterion(value: ['folder-1']),
          isMissing: 'rating',
          customFields: [
            CustomFieldCriterion(field: 'source', value: ['archive']),
          ],
          performers: MultiCriterion(value: ['performer-1']),
        ),
      );

      final request =
          verify(mockClient.query<Query$FindGalleries>(captureAny))
                  .captured
                  .single
              as Options$Query$FindGalleries;
      expect(request.fetchPolicy, FetchPolicy.networkOnly);
      expect(
        (request.variables['gallery_filter'] as Map<String, dynamic>)
            .cast<String, dynamic>()['performers'],
        {
          'value': ['performer-1'],
          'modifier': 'INCLUDES',
        },
      );
      final filter =
          request.variables['gallery_filter'] as Map<String, dynamic>;
      expect((filter['code'] as Map<String, dynamic>)['value'], 'GAL-1');
      expect(
        (filter['photographer'] as Map<String, dynamic>)['value'],
        'Alice',
      );
      expect((filter['parent_folder'] as Map<String, dynamic>)['value'], [
        'folder-1',
      ]);
      expect(filter['is_missing'], 'rating');
      expect(
        (filter['custom_fields'] as List)
            .cast<Map<String, dynamic>>()
            .single['field'],
        'source',
      );
      expect(
        ((request.variables['gallery_filter'] as Map<String, dynamic>)
                .cast<String, dynamic>()['performers']
            as Map<String, dynamic>)['value'],
        ['performer-1'],
      );
    });

    test('findGalleries throws exception on GraphQL error', () async {
      final options = Options$Query$FindGalleries(
        variables: Variables$Query$FindGalleries(
          filter: Input$FindFilterType(),
          gallery_filter: Input$GalleryFilterType(),
        ),
      );

      final mockQueryResult = QueryResult<Query$FindGalleries>(
        source: QueryResultSource.network,
        options: options,
        exception: OperationException(
          graphqlErrors: [const GraphQLError(message: 'Error')],
        ),
      );

      when(mockClient.query<Query$FindGalleries>(any))
          .thenAnswer((_) async => mockQueryResult);

      expect(
        () => repository.findGalleries(),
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
