import 'dart:async';

import 'package:dio/dio.dart';
import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;

import '../../utils/app_log_store.dart';
import '../services/server_error_logs.dart';

enum GraphQLFailureKind {
  timeout,
  network,
  unauthorized,
  configuration,
  server,
  schema,
  cache,
  unknown,
}

/// A connection or session failure before a GraphQL response is available.
class GraphQLConnectionFailure implements Exception {
  const GraphQLConnectionFailure(this.kind);

  final GraphQLFailureKind kind;
}

class AppGraphQLException extends GraphQLConnectionFailure {
  AppGraphQLException({
    required GraphQLFailureKind kind,
    required this.message,
    required this.operationException,
    this.serverDetail,
    this.statusCode,
  }) : super(kind);

  final String message;
  final OperationException operationException;

  /// A short validation message suitable for display, not a transport dump.
  final String? serverDetail;

  /// The HTTP status of the failed response, or null if none was received.
  final int? statusCode;

  @override
  String toString() => 'AppGraphQLException($kind): $message';
}

/// Classifies password-login transport failures before a query can be sent.
GraphQLFailureKind graphqlLoginFailureKind(DioException error) =>
    switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => GraphQLFailureKind.timeout,
      DioExceptionType.badResponse => switch (error.response?.statusCode) {
        401 || 403 => GraphQLFailureKind.unauthorized,
        408 || 504 => GraphQLFailureKind.timeout,
        _ => GraphQLFailureKind.server,
      },
      _ => GraphQLFailureKind.network,
    };

final _serverFailures = StreamController<void>.broadcast();

/// Fires after a failed server request has been written to the debug log.
Stream<void> get serverFailures => _serverFailures.stream;

void validateGraphQLResult(QueryResult result) {
  if (result.exception case final exception?) {
    final failure = normalizeGraphQLException(exception);
    // serverDetail is already screened for secrets, unlike the raw message.
    final details = [
      failure.kind.name,
      if (failure.statusCode case final status?) 'HTTP $status',
      ?failure.serverDetail,
    ].join(', ');
    AppLogStore.instance.addError(
      'GraphQL request ($details)',
      exception,
      StackTrace.current,
      source: 'graphql',
    );
    // These two never reached for the server.
    if (failure.kind != GraphQLFailureKind.cache &&
        failure.kind != GraphQLFailureKind.configuration) {
      ServerErrorLogs.instance?.save();
      _serverFailures.add(null);
    }
    throw failure;
  }
}

AppGraphQLException normalizeGraphQLException(OperationException exception) {
  final link = exception.linkException;
  final status = switch (link) {
    HttpLinkParserException(:final response) => response.statusCode,
    ServerException(:final statusCode) => statusCode,
    _ => null,
  };
  final errors = _graphqlErrorsOf(exception);
  final authError = _findAuthGraphQLError(errors);
  final kind = switch (status) {
    401 || 403 => GraphQLFailureKind.unauthorized,
    408 || 504 => GraphQLFailureKind.timeout,
    _ when authError != null => GraphQLFailureKind.unauthorized,
    _ when status != null && status >= 500 => GraphQLFailureKind.server,
    _ => switch (link) {
      LinkException(:final originalException)
          when originalException is TimeoutException =>
        GraphQLFailureKind.timeout,
      LinkException(:final originalException)
          when originalException is GraphQLConnectionFailure =>
        originalException.kind,
      NetworkException() ||
      LinkException(
        originalException: http.ClientException(),
      ) => GraphQLFailureKind.network,
      CacheMissException() ||
      CacheMisconfigurationException() => GraphQLFailureKind.cache,
      ResponseFormatException() ||
      UnexpectedResponseStructureException() ||
      MismatchedDataStructureException() => GraphQLFailureKind.schema,
      ServerException() => GraphQLFailureKind.server,
      _ =>
        errors.isEmpty ? GraphQLFailureKind.unknown : GraphQLFailureKind.server,
    },
  };
  final message =
      authError?.message ??
      (errors.isNotEmpty
          ? errors.map((error) => error.message).join('\n')
          : switch (kind) {
              GraphQLFailureKind.network => 'Unable to connect to the server.',
              GraphQLFailureKind.unauthorized =>
                'The server rejected the current credentials.',
              GraphQLFailureKind.schema => 'The server response did not match the expected GraphQL format.',
              _ =>
                status != null
                    ? 'The server returned HTTP $status.'
                    : (link ?? exception).toString(),
            });
  return AppGraphQLException(
    kind: kind,
    message: message,
    operationException: exception,
    statusCode: status,
    serverDetail: kind == GraphQLFailureKind.server && (status ?? 200) < 500
        ? _displayableServerDetail(errors)
        : null,
  );
}

/// GraphQL errors from the response body, including those Stash sends with a
/// non-2xx status (validation failures arrive as HTTP 400).
List<GraphQLError> _graphqlErrorsOf(OperationException exception) {
  if (exception.graphqlErrors.isNotEmpty) return exception.graphqlErrors;
  final link = exception.linkException;
  return (link is ServerException ? link.parsedResponse?.errors : null) ??
      const <GraphQLError>[];
}

/// Whether the server rejected the request because its schema lacks [field],
/// either as a selected output field or as a field of an input variable.
///
/// Stash before v0.31 and forks such as Vexxx omit fields StashFlow selects;
/// repositories use this to retry with a compatible document.
bool isUnsupportedSchemaField(Object? error, String field) {
  final exception = switch (error) {
    AppGraphQLException(:final operationException) => operationException,
    OperationException() => error,
    _ => null,
  };
  if (exception == null) return false;
  final selection = 'Cannot query field "$field"';
  return _graphqlErrorsOf(exception).any(
    (e) =>
        e.message.startsWith(selection) ||
        (e.message == 'unknown field' &&
            e.path != null &&
            e.path!.isNotEmpty &&
            e.path!.first == 'variable' &&
            e.path!.last == field),
  );
}

final _unsafeServerDetail = RegExp(
  r'[\\/\x00-\x1f\x7f]|\b(cookie|password|token|secret|api[ _-]?key|panic|stack|authorization)\b',
  caseSensitive: false,
);

String? _displayableServerDetail(List<GraphQLError> errors) {
  if (errors.isEmpty) return null;
  final error = errors.first;
  final message = error.message.trim();
  if (message.isEmpty ||
      message.length > 180 ||
      error.extensions?['code'] == 'INTERNAL_SERVER_ERROR' ||
      _unsafeServerDetail.hasMatch(message)) {
    return null;
  }
  return message;
}

GraphQLError? _findAuthGraphQLError(List<GraphQLError> errors) {
  for (final error in errors) {
    final code = error.extensions?['code']?.toString().toUpperCase();
    if (code == 'UNAUTHENTICATED' ||
        code == 'UNAUTHORIZED' ||
        code == 'FORBIDDEN') {
      return error;
    }
    final message = error.message.toLowerCase();
    if (message.contains('unauthorized') ||
        message.contains('unauthenticated') ||
        message.contains('forbidden')) {
      return error;
    }
  }
  return null;
}
