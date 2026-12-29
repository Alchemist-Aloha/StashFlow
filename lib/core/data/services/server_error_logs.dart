import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_log_store.dart';
import '../preferences/secure_storage_provider.dart';

/// Saves the log lines leading up to each server error in secure storage.
///
/// All logs share one storage value that rolls over across sessions: each save
/// appends to it and drops the oldest logs beyond [maxSavedLogs].
class ServerErrorLogs {
  ServerErrorLogs(this._storage);

  /// The instance used by the app; null until startup has opened storage.
  static ServerErrorLogs? instance;

  static const enabledKey = 'auto_save_server_error_logs';
  static const linesKey = 'server_error_log_lines';
  static const storageKey = 'server_error_logs';
  static const lineOptions = [50, 100, 200, 500];
  static const defaultLines = 100;

  /// Oldest logs are dropped beyond this, so an outage cannot fill storage.
  static const maxSavedLogs = 20;

  final AppSecureStorageStore _storage;
  final List<String> _unsaved = [];
  Future<void> _pending = Future.value();
  bool _writeQueued = false;
  int? _lines;

  /// Applies the stored toggle and line count.
  void configure(SharedPreferencesWithCache prefs) {
    _lines = prefs.getBool(enabledKey) ?? false
        ? prefs.getInt(linesKey) ?? defaultLines
        : null;
  }

  /// Saves the newest log entry, which must be the error, and the lines before.
  void save() {
    final lines = _lines;
    final entries = AppLogStore.instance.entries;
    if (lines == null || !AppLogStore.instance.isEnabled || entries.isEmpty) {
      return;
    }
    final before = [
      for (final entry in entries.take(entries.length - 1))
        ...'$entry'.split('\n'),
    ];
    _unsaved.add(
      [
        // Entries only carry the time, and saved logs outlive the day.
        entries.last.timestamp.toIso8601String(),
        ...before.skip(before.length > lines ? before.length - lines : 0),
        '${entries.last}',
      ].join('\n'),
    );
    if (_unsaved.length > maxSavedLogs) _unsaved.removeAt(0);

    // A burst of failures shares one write.
    if (_writeQueued) return;
    _writeQueued = true;
    unawaited(_pending = _pending.then((_) => _flush()));
  }

  /// Returns the saved logs, oldest first.
  Future<List<String>> read() async {
    await _pending;
    return _readStored();
  }

  Future<List<String>> _readStored() async {
    final value = await _storage.read(key: storageKey);
    return value == null
        ? const []
        : (jsonDecode(value) as List<dynamic>).cast<String>();
  }

  /// Deletes every saved log; throws if secure storage rejects the deletion.
  Future<void> clear() {
    final cleared = _pending.then((_) {
      _unsaved.clear();
      return _storage.delete(key: storageKey);
    });
    // The caller reports a failure; later saves must still run.
    _pending = cleared.then((_) {}, onError: (Object _) {});
    return cleared;
  }

  Future<void> _flush() async {
    _writeQueued = false;
    final batch = [..._unsaved];
    _unsaved.clear();
    if (batch.isEmpty) return;
    try {
      final logs = [...await _readStored(), ...batch];
      await _storage.write(
        key: storageKey,
        value: jsonEncode(
          logs.sublist(
            logs.length > maxSavedLogs ? logs.length - maxSavedLogs : 0,
          ),
        ),
      );
    } on Object catch (error, stackTrace) {
      // Diagnostics must not break the request that failed.
      AppLogStore.instance.addError(
        'Save server error log',
        error,
        stackTrace,
        source: 'server_error_logs',
      );
    }
  }
}
