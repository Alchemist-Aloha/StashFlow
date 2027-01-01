import 'dart:async';
import 'dart:math';

import 'package:graphql/client.dart' show Context, HttpLinkHeaders;
import 'package:http/http.dart' as http;

// HttpLink carries per-operation context into the transport via headers.
// Consume this marker locally, before authentication or network I/O.
const _slowMutation = 'x-stashflow-slow-mutation';

/// Allows time for cover uploads, scene-update hooks and bulk file deletion.
final slowMutationContext = Context.fromList(const [
  HttpLinkHeaders(headers: {_slowMutation: '1'}),
]);

/// Applies one deadline to the request and response body, including session
/// recovery. The abort signal follows the request through any auth replay.
class GraphqlDeadlineClient extends http.BaseClient {
  GraphqlDeadlineClient(this._client, this._deadline);

  final http.Client _client;

  /// Read for each request, so a changed setting needs no new client.
  final Duration Function() _deadline;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final original = request as http.Request;
    final abort = Completer<void>();
    final deadline = original.headers.remove(_slowMutation) == '1'
        ? Duration(seconds: max(60, _deadline().inSeconds))
        : _deadline();
    final timer = Timer(deadline, abort.complete);
    TimeoutException timedOut() =>
        TimeoutException('GraphQL request timed out', deadline);
    final outgoing =
        http.AbortableRequest(
            original.method,
            original.url,
            abortTrigger: abort.future,
          )
          ..bodyBytes = original.bodyBytes
          ..headers.addAll(original.headers)
          ..followRedirects = original.followRedirects;

    try {
      final response = await Future.any([
        _client.send(outgoing).then((response) async {
          if (abort.isCompleted) {
            await response.stream.listen(null).cancel();
            throw timedOut();
          }
          return response;
        }),
        abort.future.then<http.StreamedResponse>((_) => throw timedOut()),
      ]);

      Stream<List<int>> body() async* {
        try {
          await for (final bytes in response.stream) {
            yield bytes;
          }
        } on Object {
          if (abort.isCompleted) throw timedOut();
          rethrow;
        } finally {
          timer.cancel();
        }
      }

      return http.StreamedResponse(
        body(),
        response.statusCode,
        headers: response.headers,
        request: response.request,
        contentLength: response.contentLength,
        reasonPhrase: response.reasonPhrase,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
      );
    } on Object {
      timer.cancel();
      if (abort.isCompleted) throw timedOut();
      rethrow;
    }
  }

  @override
  void close() => _client.close();
}
