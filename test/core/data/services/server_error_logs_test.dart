import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/core/data/preferences/secure_storage_provider.dart';
import 'package:stash_app_flutter/core/data/services/server_error_logs.dart';
import 'package:stash_app_flutter/core/utils/app_log_store.dart';

import '../../../support/preferences_fixture.dart';

void main() {
  final log = AppLogStore.instance;
  late _MemoryStorage storage;
  late ServerErrorLogs logs;

  Future<void> configure({bool enabled = true, int lines = 50}) async {
    seedPreferences({
      ServerErrorLogs.enabledKey: enabled,
      ServerErrorLogs.linesKey: lines,
    });
    logs.configure(await openPreferences());
  }

  void fail(OperationException exception) => expect(
    () => validateGraphQLResult(
      QueryResult.unexecuted.copyWith(exception: exception),
    ),
    throwsA(isA<AppGraphQLException>()),
  );

  final serverError = OperationException(
    graphqlErrors: const [GraphQLError(message: 'boom')],
  );

  setUp(() {
    log
      ..clear()
      ..isEnabled = true;
    storage = _MemoryStorage()
      ..values[ServerErrorLogs.storageKey] = jsonEncode(['past session']);
    ServerErrorLogs.instance = logs = ServerErrorLogs(storage);
  });
  tearDown(() {
    ServerErrorLogs.instance = null;
    log
      ..isEnabled = false
      ..clear();
  });

  test(
    'saves the error and the configured number of lines before it',
    () async {
      await configure();
      for (var i = 0; i < 40; i++) {
        log.add('first $i\nsecond $i');
      }
      fail(serverError);

      final saved = (await logs.read()).last;
      final lines = saved.split('\n').skip(1).toList();
      expect(lines.first, contains('first 15'));
      expect(lines[49], 'second 39');
      expect(lines[50], contains('GraphQL request (server) failed'));
    },
  );

  test('saves a timeout only when the server sent it', () async {
    await configure();
    fail(
      OperationException(
        linkException: NetworkException(
          originalException: Exception('offline'),
          uri: Uri.parse('http://server.lan/graphql'),
        ),
      ),
    );
    expect(await logs.read(), ['past session']);

    fail(
      OperationException(
        linkException: const ServerException(
          parsedResponse: null,
          statusCode: 504,
        ),
      ),
    );
    expect((await logs.read()).last, contains('(timeout)'));
  });

  test('saves nothing when the toggle or debug logging is off', () async {
    await configure(enabled: false);
    fail(serverError);
    await configure();
    log.isEnabled = false;
    fail(serverError);

    expect(await logs.read(), ['past session']);
  });

  test('clear deletes saved and queued logs, then saving resumes', () async {
    await configure();
    fail(serverError);
    await logs.clear();
    expect(storage.values, isEmpty);

    fail(serverError);
    expect(await logs.read(), hasLength(1));
  });

  test('rolls over logs of past sessions, dropping the oldest', () async {
    storage.values[ServerErrorLogs.storageKey] = jsonEncode([
      for (var i = 0; i < ServerErrorLogs.maxSavedLogs; i++) 'past $i',
    ]);
    await configure();
    fail(serverError);

    final saved = await logs.read();
    expect(saved, hasLength(ServerErrorLogs.maxSavedLogs));
    expect(saved.first, 'past 1');
    expect(saved.last, contains('GraphQL request (server) failed'));
  });

  test('shares one write per burst and keeps the newest logs', () async {
    await configure();
    for (var i = 0; i < ServerErrorLogs.maxSavedLogs + 5; i++) {
      log.add('request $i');
      fail(serverError);
    }

    final saved = await logs.read();
    expect(saved, hasLength(ServerErrorLogs.maxSavedLogs));
    expect(saved.last, contains('request 24'));
    expect(storage.writes, 1);
  });
}

class _MemoryStorage implements AppSecureStorageStore {
  final values = <String, String>{};
  int writes = 0;

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String? value}) async {
    writes++;
    values[key] = value!;
  }

  @override
  Future<void> delete({required String key}) async => values.remove(key);
}
