import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../../../core/utils/app_log_store.dart';
import 'stream_relay_stub.dart';

export 'stream_relay_stub.dart' show RelayedStream;

/// Starts fetching [url] and serves it to a player on this device.
///
/// A player opens a file with one request after another, each on a new
/// connection: the start, the index at the end, then the first frame. On a
/// distant server those round trips are nearly the whole start-up time. The
/// relay connects twice at once, reuses connections and answers a return to the
/// start from what it already received.
///
/// It only helps a file start. Requests later than [startup] after the server's
/// first answer, such as seeks, and anything the server answers unexpectedly,
/// are redirected to [url], which then behaves as without it.
///
/// Null when the platform cannot use it. iOS closes listening sockets of
/// suspended apps, which would strand a paused video.
Future<RelayedStream?> relayStream(
  String url,
  Map<String, String> headers, {
  @visibleForTesting Duration startup = const Duration(seconds: 15),
}) async {
  final uri = Uri.tryParse(url);
  if (Platform.isIOS ||
      uri == null ||
      !(uri.isScheme('http') || uri.isScheme('https'))) {
    return null;
  }
  try {
    return await (_relay ??= _Relay()).open(uri, headers, startup);
  } on SocketException catch (error) {
    AppLogStore.instance.add(
      'relay unavailable: ${error.osError}',
      source: 'stream_relay',
    );
    return null;
  }
}

_Relay? _relay;

/// How much of the start stays available for the player to return to.
const _headBytes = 4 * 1024 * 1024;

/// Fetched from the end on the second connection. Holds a Matroska index or a
/// short MP4's; larger ones are requested on that connection when asked for.
const _tailBytes = 128 * 1024;

class _Relay {
  final _sources = <String, _Source>{};
  final _random = Random.secure();
  Future<ServerSocket>? _server;

  /// Shared, so an idle connection also speeds up the next video.
  late final _client = HttpClient()
    ..autoUncompress = false
    ..connectionTimeout = const Duration(seconds: 10)
    ..idleTimeout = const Duration(seconds: 30);

  Future<RelayedStream> open(
    Uri uri,
    Map<String, String> headers,
    Duration startup,
  ) async {
    final ServerSocket server;
    try {
      server = await (_server ??= _listen());
    } on Object {
      _server = null;
      rethrow;
    }
    // Other apps can reach this port, so the path must not be guessable.
    final token = base64Url.encode([
      for (var i = 0; i < 24; i++) _random.nextInt(256),
    ]);
    final source = _sources[token] = _Source(
      _client,
      uri,
      headers,
      startup: startup,
      url: 'http://127.0.0.1:${server.port}/$token',
      onClose: () => _sources.remove(token),
    )..start();
    return source;
  }

  Future<ServerSocket> _listen() async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(
      (socket) => unawaited(_accept(socket)),
      onError: (_) => _server = null,
      onDone: () => _server = null,
    );
    return server;
  }

  Future<void> _accept(Socket socket) async {
    final client = _Client(socket);
    try {
      final request = await client.request.timeout(const Duration(seconds: 10));
      final [method, path, ...] = request.split('\r\n').first.split(' ');
      final source = _sources[path.substring(1)];
      if (method == 'GET' && source != null) {
        await source.serve(client, request);
      }
    } on Object {
      // The player left or the stream broke; it asks again if it needs more.
    } finally {
      await client.finish();
    }
  }
}

/// One connection from the player.
class _Client {
  _Client(this._socket) {
    _socket.done.ignore();
    request.ignore();
    final received = BytesBuilder(copy: false);
    _socket.listen(
      (data) {
        if (_request.isCompleted) return;
        received.add(data);
        final text = latin1.decode(received.toBytes());
        if (text.contains('\r\n\r\n')) {
          _request.complete(text);
        } else if (text.length > 64 * 1024) {
          abort();
        }
      },
      onError: (_) => abort(),
      onDone: abort,
    );
  }

  final Socket _socket;
  final _request = Completer<String>();
  bool gone = false;
  bool _complete = false;

  Future<String> get request => _request.future;

  /// Returns once the data is on its way, so a full player slows the server.
  Future<bool> write(List<int> data) async {
    if (gone) return false;
    _socket.add(data);
    await _socket.flush();
    return !gone;
  }

  Future<bool> writeHead(String status, Map<String, Object> headers) => write(
    latin1.encode(
      [
        'HTTP/1.1 $status',
        for (final MapEntry(:key, :value) in headers.entries) '$key: $value',
        'Connection: close',
        '\r\n',
      ].join('\r\n'),
    ),
  );

  void markComplete() => _complete = true;

  /// Closes normally only after a whole answer; otherwise the player must
  /// notice that some is missing.
  Future<void> finish() async {
    if (_complete && !gone) {
      try {
        await _socket.close();
        return;
      } on SocketException {
        // The player closed first.
      }
    }
    abort();
  }

  void abort() {
    gone = true;
    if (!_request.isCompleted) {
      _request.completeError(const SocketException.closed());
    }
    _socket.destroy();
  }
}

class _Source implements RelayedStream {
  _Source(
    this._client,
    this._uri,
    this._headers, {
    required this._startup,
    required this.url,
    required this._onClose,
  });

  final HttpClient _client;
  final Uri _uri;
  final Map<String, String> _headers;
  final Duration _startup;
  final void Function() _onClose;
  @override
  final String url;

  late final Future<_Body?> _head = _fetch('bytes=0-');
  late final Future<({int start, Uint8List bytes})?> _tail = _fetchTail();
  Timer? _release;
  final _clients = <_Client>{};
  bool _starting = true;

  /// Briefly two when the player comes back before its old request ends.
  int _headReaders = 0;
  bool _closed = false;

  /// Begins both requests before the player asks.
  void start() {
    // Counts from the answer, which a slow server may take long to give.
    unawaited(
      _head.then((head) {
        if (_closed) return;
        _release = Timer(_startup, () {
          _starting = false;
          if (_headReaders == 0) head?.cancel();
        });
      }),
    );
    _tail.ignore();
  }

  /// The body of a partial response, or null for any other answer.
  Future<_Body?> _fetch(String range) async {
    try {
      final request = await _client.getUrl(_uri);
      request.followRedirects = false;
      _headers.forEach(request.headers.set);
      request.headers
        ..set(HttpHeaders.rangeHeader, range)
        ..set(HttpHeaders.acceptEncodingHeader, 'identity');
      final response = await request.close();
      final body = _Body.of(response);
      if (body == null || _closed) {
        await response.listen(null).cancel();
        return null;
      }
      return body;
    } on Object catch (error) {
      // The player meets the same problem at the original address.
      AppLogStore.instance.add(
        'relay request failed: ${error.runtimeType}',
        source: 'stream_relay',
      );
      return null;
    }
  }

  Future<({int start, Uint8List bytes})?> _fetchTail() async {
    final body = await _fetch('bytes=-$_tailBytes');
    if (body == null) return null;
    // A server that ignores suffix ranges would send the whole file.
    if (body.start < body.total - _tailBytes) {
      body.cancel();
      return null;
    }
    final bytes = BytesBuilder(copy: false);
    await body.pipe(body.start, (data) async {
      bytes.add(data);
      return !_closed;
    }, keep: 0);
    return body.start + bytes.length == body.total
        ? (start: body.start, bytes: bytes.takeBytes())
        : null;
  }

  Future<void> serve(_Client client, String request) async {
    _clients.add(client);
    try {
      final range = RegExp(
        r'^range: *bytes=(\d+)-[ \t]*\r$',
        caseSensitive: false,
        multiLine: true,
      ).firstMatch(request);
      final from = int.tryParse(range?[1] ?? '');
      if (from == null || !_starting || !await _serveFrom(client, from)) {
        await client.writeHead('302 Found', {
          'Location': _uri,
          'Content-Length': 0,
        });
        client.markComplete();
      }
    } finally {
      _clients.remove(client);
    }
  }

  /// Answers from [from] on, or returns false without having sent anything.
  Future<bool> _serveFrom(_Client client, int from) async {
    final head = await _head;
    if (head == null || from >= head.total) return false;
    Future<void> writeHead() => client.writeHead('206 Partial Content', {
      'Content-Type': head.contentType,
      'Accept-Ranges': 'bytes',
      'Content-Range': 'bytes $from-${head.total - 1}/${head.total}',
      'Content-Length': head.total - from,
    });

    if (head.covers(from)) {
      _headReaders++;
      try {
        await writeHead();
        if (await head.pipe(
          from,
          client.write,
          keep: _headBytes,
          keepWhile: () => _starting,
        )) {
          client.markComplete();
        }
      } finally {
        _headReaders--;
        if (!_starting && _headReaders == 0) head.cancel();
      }
      return true;
    }
    if (from >= head.total - _tailBytes) {
      final tail = await _tail;
      if (tail != null && from >= tail.start) {
        await writeHead();
        await client.write(
          Uint8List.sublistView(tail.bytes, from - tail.start),
        );
        client.markComplete();
        return true;
      }
    }
    final body = await _fetch('bytes=$from-');
    if (body == null) return false;
    if (body.start != from || body.total != head.total) {
      body.cancel();
      return false;
    }
    try {
      await writeHead();
      if (await body.pipe(from, client.write, keep: 0)) client.markComplete();
    } finally {
      body.cancel();
    }
    return true;
  }

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _release?.cancel();
    _onClose();
    for (final client in [..._clients]) {
      client.abort();
    }
    unawaited(_head.then((head) => head?.cancel()));
  }
}

/// A partial response that remembers what it sent last, so a player that leaves
/// can come back for it.
class _Body {
  _Body._(this._chunksIn, this.start, this.total, this.contentType)
    : _base = start,
      _end = start;

  static _Body? of(HttpClientResponse response) {
    if (response.statusCode != HttpStatus.partialContent) return null;
    final range = RegExp(
      r'^bytes (\d+)-(\d+)/(\d+)$',
    ).firstMatch(response.headers.value(HttpHeaders.contentRangeHeader) ?? '');
    if (range == null) return null;
    final total = int.parse(range[3]!);
    if (int.parse(range[2]!) != total - 1) return null;
    return _Body._(
      StreamIterator(response),
      int.parse(range[1]!),
      total,
      response.headers.value(HttpHeaders.contentTypeHeader) ??
          'application/octet-stream',
    );
  }

  final StreamIterator<List<int>> _chunksIn;
  final int start;
  final int total;
  final String contentType;

  final _chunks = <List<int>>[];
  int _base;
  int _end;
  Future<bool>? _pending;
  Object? _reader;
  bool _cancelled = false;

  bool covers(int offset) => !_cancelled && offset >= _base && offset <= _end;

  /// Sends everything from [from] to [write] until it returns false, another
  /// pipe takes over or the body ends. Returns whether it was all sent.
  ///
  /// The last [keep] bytes stay available while [keepWhile] holds.
  Future<bool> pipe(
    int from,
    Future<bool> Function(List<int> data) write, {
    required int keep,
    bool Function()? keepWhile,
  }) async {
    final reader = _reader = Object();
    var at = from;
    while (at < total && identical(_reader, reader)) {
      if (at == _end) {
        if (!await _more()) return false;
        continue;
      }
      var offset = _base;
      var index = 0;
      while (at >= offset + _chunks[index].length) {
        offset += _chunks[index++].length;
      }
      final chunk = _chunks[index];
      final data = at == offset ? chunk : chunk.sublist(at - offset);
      if (!await write(data)) return false;
      if (!identical(_reader, reader)) return false;
      at += data.length;
      final kept = keepWhile?.call() ?? true ? keep : 0;
      while (_chunks.isNotEmpty && at - _base - _chunks.first.length >= kept) {
        _base += _chunks.removeAt(0).length;
      }
    }
    return at == total;
  }

  /// Both a pipe that is being replaced and its successor may wait here.
  Future<bool> _more() => _pending ??= _read().whenComplete(() {
    _pending = null;
  });

  Future<bool> _read() async {
    if (_cancelled || !await _chunksIn.moveNext()) return false;
    _chunks.add(_chunksIn.current);
    _end += _chunksIn.current.length;
    return true;
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _reader = null;
    _chunks.clear();
    unawaited(_chunksIn.cancel());
  }
}
