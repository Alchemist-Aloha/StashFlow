import 'playback_item.dart';

/// A playable stream candidate, independent of the library's query model.
abstract interface class PlaybackSource {
  String get url;
  String get mimeType;
  String? get label;
}

/// Library-specific source resolution and playback metadata.
abstract interface class PlaybackSources<T extends PlaybackItem> {
  Future<PlaybackSource?> resolve(T item);
  String? subtitleUrl(T item, String languageCode, String? captionType);
  String displayTitle(T item);

  /// Where [item] was last left, or null when it should start over.
  Duration? resumePosition(T item);

  /// Original file length when the selected stream cannot report its duration.
  Duration? duration(T item);
}

/// Classifies stream URLs by the final path segment, ignoring query parameters.
String streamSourceKind(String url) {
  final segment = Uri.tryParse(url)?.pathSegments.lastOrNull ?? '';
  final dot = segment.lastIndexOf('.');
  if (dot < 0) return 'direct';
  return switch (segment.substring(dot + 1).toLowerCase()) {
    'm3u8' => 'hls',
    'mpd' => 'dash',
    final ext => ext,
  };
}
