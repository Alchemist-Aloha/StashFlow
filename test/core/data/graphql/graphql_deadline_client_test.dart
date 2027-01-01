import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;
import 'package:stash_app_flutter/core/data/graphql/graphql_deadline_client.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/core/domain/entities/scraped/scraped_scene.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/graphql_scene_repository.dart';

class _Transport extends http.BaseClient {
  _Transport(this.handler);
  final Future<http.StreamedResponse> Function(http.AbortableRequest) handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      handler(request as http.AbortableRequest);
}

void main() {
  for (final slow in [false, true]) {
    test(
      slow
          ? 'scraped save aborts once at 60 seconds'
          : 'scraped save can finish after 15 seconds',
      () {
        fakeAsync((clock) {
          var sends = 0;
          var aborted = false;
          final transport = _Transport((request) async {
            sends++;
            expect(
              request.headers.keys.where(
                (key) => key.startsWith('x-stashflow'),
              ),
              isEmpty,
            );
            unawaited(request.abortTrigger!.then((_) => aborted = true));
            await Future<void>.delayed(Duration(seconds: slow ? 65 : 20));
            return http.StreamedResponse(
              Stream.value(
                '{"data":{"__typename":"Mutation","sceneUpdate":{"id":"1","__typename":"Scene"}}}'
                    .codeUnits,
              ),
              200,
            );
          });
          final repo = GraphQLSceneRepository(
            GraphQLClient(
              link: HttpLink(
                'http://localhost/graphql',
                httpClient: GraphqlDeadlineClient(
                  transport,
                  () => const Duration(seconds: 15),
                ),
              ),
              cache: GraphQLCache(),
              queryRequestTimeout: null,
            ),
          );
          var saved = false;
          Object? failure;
          unawaited(
            repo
                .saveScrapedScene(
                  sceneId: '1',
                  scraped: const ScrapedScene(title: 'Example'),
                )
                .then<void>(
                  (_) {
                    saved = true;
                  },
                  onError: (Object error) {
                    failure = error;
                  },
                ),
          );
          clock.elapse(const Duration(seconds: 19));
          expect(failure, isNull);
          expect(aborted, isFalse);
          expect(saved, isFalse);
          clock.elapse(const Duration(seconds: 40));
          expect(aborted, isFalse);
          clock.elapse(const Duration(seconds: 1));
          expect(aborted, slow);
          expect(saved, !slow);
          if (slow) {
            expect(
              (failure as GraphQLConnectionFailure).kind,
              GraphQLFailureKind.timeout,
            );
          } else {
            expect(failure, isNull);
          }
          expect(sends, 1);
        });
      },
    );
  }

  for (final sendHeaders in [false, true]) {
    test(
      'aborts at 15 seconds ${sendHeaders ? 'during transfer' : 'before headers'}',
      () {
        fakeAsync((clock) {
          var aborted = false;
          final transport = _Transport((request) async {
            final body = StreamController<List<int>>();
            unawaited(
              request.abortTrigger!.then((_) {
                aborted = true;
                if (sendHeaders) {
                  body.addError(http.RequestAbortedException(request.url));
                }
                unawaited(body.close());
              }),
            );
            if (sendHeaders) {
              body.add([123]);
            } else {
              await request.abortTrigger;
              throw http.RequestAbortedException(request.url);
            }
            return http.StreamedResponse(body.stream, 200);
          });
          final client = GraphQLClient(
            link: HttpLink(
              'http://localhost/graphql',
              httpClient: GraphqlDeadlineClient(
                transport,
                () => const Duration(seconds: 15),
              ),
            ),
            cache: GraphQLCache(),
            queryRequestTimeout: null,
          );
          QueryResult? result;
          unawaited(
            client.query(QueryOptions(document: gql('{ __typename }'))).then((
              value,
            ) {
              result = value;
            }),
          );
          clock.flushMicrotasks();
          clock.elapse(const Duration(seconds: 14));
          expect(aborted, isFalse);
          expect(result, isNull);
          clock.elapse(const Duration(seconds: 1));
          expect(aborted, isTrue);
          expect(
            normalizeGraphQLException(result!.exception!).kind,
            GraphQLFailureKind.timeout,
          );
        });
      },
    );
  }

  for (final (setting, headers, expected) in [
    (40, <String, String>{}, 40),
    (40, {'x-stashflow-slow-mutation': '1'}, 60),
    (90, {'x-stashflow-slow-mutation': '1'}, 90),
  ]) {
    test('a changed limit of $setting aborts after $expected seconds', () {
      fakeAsync((clock) {
        var seconds = 15;
        var aborted = false;
        final client = GraphqlDeadlineClient(
          _Transport((request) async {
            await request.abortTrigger;
            aborted = true;
            throw http.RequestAbortedException(request.url);
          }),
          () => Duration(seconds: seconds),
        );
        seconds = setting;
        client
            .send(
              http.Request('POST', Uri.parse('http://localhost/graphql'))
                ..headers.addAll(headers),
            )
            .ignore();
        clock.elapse(Duration(seconds: expected - 1));
        expect(aborted, isFalse);
        clock.elapse(const Duration(seconds: 1));
        expect(aborted, isTrue);
      });
    });
  }
}
