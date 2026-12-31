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
      expect(lines[50], contains('GraphQL request (server, boom) failed'));
    },
  );

  test(
    'saves unreachable servers and timeouts, but not cache misses',
    () async {
      await configure();
      fail(
        OperationException(
          linkException: CacheMissException(
            'miss',
            Request(operation: Operation(document: gql('{ version }'))),
          ),
        ),
      );
      expect(await logs.read(), ['past session']);

      fail(
        OperationException(
          linkException: NetworkException(
            originalException: Exception('offline'),
            uri: Uri.parse('http://server.lan/graphql'),
          ),
        ),
      );
      expect((await logs.read()).last, contains('(network)'));

      fail(
        OperationException(
          linkException: const ServerException(
            parsedResponse: null,
            statusCode: 504,
          ),
        ),
      );
      expect((await logs.read()).last, contains('(timeout, HTTP 504)'));
    },
  );

  test('records the server message unless it may hold a secret', () async {
    await configure();
    fail(serverError);
    fail(
      OperationException(
        graphqlErrors: const [GraphQLError(message: 'bad api_key abc123')],
      ),
    );

    final saved = await logs.read();
    expect(saved[1], contains('GraphQL request (server, boom) failed'));
    expect(saved.last, isNot(contains('abc123')));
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
    expect(saved.last, contains('GraphQL request (server, boom) failed'));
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

  test('bounds long lines and the total size, keeping the newest', () async {
    await configure(lines: 500);
    for (var i = 0; i < 5; i++) {
      for (var line = 0; line < 500; line++) {
        // An emoji straddles the cut, which must not leave half a character.
        log.add('${'x' * 477}😀' * 40, source: 'big');
      }
      fail(serverError);
    }

    final saved = await logs.read();
    expect(
      saved.fold(0, (sum, log) => sum + log.length),
      lessThanOrEqualTo(ServerErrorLogs.maxChars + 60000),
    );
    expect(saved.last, contains('GraphQL request (server, boom) failed'));
    for (final line in saved.last.split('\n')) {
      expect(line.length, lessThanOrEqualTo(ServerErrorLogs.maxLineChars + 1));
      expect(utf8.decode(utf8.encode(line)), line);
    }
  });

  test('never reads the unbounded legacy value, but clears it', () async {
    storage.values[ServerErrorLogs.legacyStorageKey] = 'oversized';
    await configure();
    fail(serverError);
    await logs.read();
    expect(storage.reads, isNot(contains(ServerErrorLogs.legacyStorageKey)));

    await logs.clear();
    expect(storage.values, isEmpty);
  });

  test('recovers from a damaged value and a failed write', () async {
    storage.values[ServerErrorLogs.storageKey] = '{"not a list';
    await configure();
    expect(await logs.read(), isEmpty);

    storage.failWrites = true;
    fail(serverError);
    await logs.read();
    storage.failWrites = false;
    fail(serverError);
    expect(await logs.read(), hasLength(2));
  });
}

class _MemoryStorage implements AppSecureStorageStore {
  final values = <String, String>{};
  final reads = <String>[];
  int writes = 0;
  bool failWrites = false;

  @override
  Future<String?> read({required String key}) async {
    reads.add(key);
    return values[key];
  }

  @override
  Future<void> write({required String key, required String? value}) async {
    if (failWrites) throw StateError('storage unavailable');
    writes++;
    values[key] = value!;
  }

  @override
  Future<void> delete({required String key}) async => values.remove(key);
}
