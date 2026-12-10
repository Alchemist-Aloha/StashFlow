import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:stash_app_flutter/core/data/graphql/schema.graphql.dart';
import 'package:stash_app_flutter/features/tags/data/repositories/graphql_tag_repository.dart';
import 'package:stash_app_flutter/features/tags/domain/entities/tag.dart';
import 'package:stash_app_flutter/features/tags/domain/entities/tag_filter.dart';
import 'package:stash_app_flutter/core/domain/entities/criterion.dart';
import 'package:stash_app_flutter/features/tags/data/graphql/tags.graphql.dart';

import 'graphql_tag_repository_test.mocks.dart';

@GenerateMocks([GraphQLClient])
void main() {
  late GraphQLTagRepository repository;
  late MockGraphQLClient mockClient;

  setUp(() {
    mockClient = MockGraphQLClient();
    repository = GraphQLTagRepository(mockClient);
    when(mockClient.link).thenReturn(HttpLink('http://localhost:9999/graphql'));
  });

  group('GraphQLTagRepository', () {
    test('findTags returns a list of tags on success', () async {
      final data = {
        'findTags': {
          'count': 1,
          'tags': [
            {
              'id': '1',
              'name': 'Test Tag',
              'description': 'Tag description',
              'image_path': 'http://localhost:9999/tag.jpg',
              'scene_count': 10,
              'image_count': 0,
              'gallery_count': 0,
              'performer_count': 0,
              'favorite': false,
              '__typename': 'Tag',
            },
          ],
          '__typename': 'TagQueryResult',
        },
        '__typename': 'Query',
      };

      final mockQueryResult = QueryResult<Query$FindTags>(
        source: QueryResultSource.network,
        data: data,
        options: Options$Query$FindTags(
          variables: Variables$Query$FindTags(
            filter: Input$FindFilterType(
              page: 1,
              per_page: 20,
              sort: null,
              direction: Enum$SortDirectionEnum.ASC,
            ),
          ),
        ),
      );

      when(mockClient.query<Query$FindTags>(any))
          .thenAnswer((_) async => mockQueryResult);

      final result = await repository.findTags(
        page: 1,
        perPage: 20,
        tagFilter: const TagFilter(
          name: StringCriterion(value: 'tag'),
          favorite: true,
          ignoreAutoTag: false,
          sceneCount: IntCriterion(value: 3),
          parents: HierarchicalMultiCriterion(value: ['parent-1']),
          createdAt: DateCriterion(value: '2026-01-01'),
        ),
      );

      expect(result, isA<List<Tag>>());
      expect(result.length, 1);
      expect(result.first.id, '1');
      expect(result.first.name, 'Test Tag');
      expect(result.first.sceneCount, 10);

      final captured =
          verify(mockClient.query<Query$FindTags>(captureAny)).captured.single
              as QueryOptions<Query$FindTags>;
      final tagFilter =
          captured.variables['tag_filter'] as Map<String, dynamic>;
      expect((tagFilter['name'] as Map<String, dynamic>)['value'], 'tag');
      expect(tagFilter['favorite'], isTrue);
      expect(tagFilter['ignore_auto_tag'], isFalse);
      expect((tagFilter['scene_count'] as Map<String, dynamic>)['value'], 3);
      expect((tagFilter['parents'] as Map<String, dynamic>)['value'], [
        'parent-1',
      ]);
      expect(
        (tagFilter['created_at'] as Map<String, dynamic>)['value'],
        '2026-01-01',
      );
    });
  });
}
