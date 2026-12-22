/// A stream served from this device; see `stream_relay_io.dart`.
abstract interface class RelayedStream {
  /// The local address to play instead of the original one.
  String get url;

  /// Ends the relay once its player has moved on.
  void close();
}

/// Browsers fetch media themselves.
Future<RelayedStream?> relayStream(
  String url,
  Map<String, String> headers,
) async => null;
