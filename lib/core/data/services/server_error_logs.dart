import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_log_store.dart';
import '../preferences/secure_storage_provider.dart';

/// Saves the log lines leading up to each server error in secure storage.
///
/// All logs share one storage value that rolls over across sessions: each save
/// appends to it and drops the oldest logs beyond [maxSavedLogs] or [maxChars].
class ServerErrorLogs {
  ServerErrorLogs(this._storage);

  /// The instance used by the app; null until startup has opened storage.
  static ServerErrorLogs? instance;

  static const enabledKey = 'auto_save_server_error_logs';
  static const linesKey = 'server_error_log_lines';
  static const storageKey = 'server_error_logs_v2';

  /// Build 156 saved here without a size limit. Only ever delete it: reading an
  /// oversized value exhausts the Android heap, which kills the app.
  static const legacyStorageKey = 'server_error_logs';
  static const lineOptions = [50, 100, 200, 500];
  static const defaultLines = 100;

  /// Oldest logs are dropped beyond this, so an outage cannot fill storage.
  static const maxSavedLogs = 20;

  /// Keeps the value well inside the Android heap and 1 MB clipboard limit.
  static const maxChars = 256 * 1024;
  static const maxLineChars = 500;
  static const _maxErrorLines = 100;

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
    final newestFirst = <String>[];
    for (
      var i = entries.length - 2;
      i >= 0 && newestFirst.length < lines;
      i--
    ) {
      newestFirst.addAll('${entries[i]}'.split('\n').reversed);
    }
    _unsaved.add(
      [
        // Entries only carry the time, and saved logs outlive the day.
        entries.last.timestamp.toIso8601String(),
        ...newestFirst.take(lines).toList().reversed.map(_clip),
        ...'${entries.last}'.split('\n').take(_maxErrorLines).map(_clip),
      ].join('\n'),
    );
    if (_unsaved.length > maxSavedLogs) _unsaved.removeAt(0);

    // A burst of failures shares one write.
    if (_writeQueued) return;
    _writeQueued = true;
    unawaited(_pending = _pending.then((_) => _flush()));
  }

  /// Shortens [line] and replaces broken surrogates, which cannot be rendered.
  static String _clip(String line) => utf8.decode(
    utf8.encode(
      line.length > maxLineChars ? '${line.substring(0, maxLineChars)}…' : line,
    ),
  );

  /// Returns the saved logs, oldest first.
  Future<List<String>> read() async {
    await _pending;
    return _readStored();
  }

  Future<List<String>> _readStored() async {
    final value = await _storage.read(key: storageKey);
    if (value == null) return const [];
    try {
      return List<String>.from(jsonDecode(value) as List<dynamic>);
    } on Object catch (error, stackTrace) {
      // A damaged value must not block new logs; the next save replaces it.
      AppLogStore.instance.addError(
        'Decode server error logs',
        error,
        stackTrace,
        source: 'server_error_logs',
      );
      return const [];
    }
  }

  /// Deletes every saved log; throws if secure storage rejects the deletion.
  Future<void> clear() {
    final cleared = _pending.then((_) async {
      _unsaved.clear();
      await _storage.delete(key: legacyStorageKey);
      await _storage.delete(key: storageKey);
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
      var chars = logs.fold(0, (sum, log) => sum + log.length);
      while (logs.length > maxSavedLogs ||
          (logs.length > 1 && chars > maxChars)) {
        chars -= logs.removeAt(0).length;
      }
      await _storage.write(key: storageKey, value: jsonEncode(logs));
    } on Object catch (error, stackTrace) {
      // Diagnostics must not break the request that failed. The next save
      // retries this batch.
      _unsaved.insertAll(0, batch);
      if (_unsaved.length > maxSavedLogs) {
        _unsaved.removeRange(0, _unsaved.length - maxSavedLogs);
      }
      AppLogStore.instance.addError(
        'Save server error log',
        error,
        stackTrace,
        source: 'server_error_logs',
      );
    }
  }
}
