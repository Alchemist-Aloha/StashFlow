/// Identity and subtitle tracks needed to queue and start a playable item.
/// Implementing this on a library entity avoids copying the queue or its tracks.
abstract interface class PlaybackItem {
  String get id;
  List<PlaybackSubtitle> get captions;
}

/// A selectable external track advertised by a playback item.
abstract interface class PlaybackSubtitle {
  String get languageCode;
  String get captionType;
}

/// Subtitle selection across initial opens, queue changes and forced restarts.
extension PlaybackSubtitleSelection on PlaybackItem {
  /// Preserves a manual selection, including an explicit 'none'. Automatic
  /// selection is only unambiguous when the item has exactly one track.
  (String?, String?) selectPlaybackSubtitle({
    required String preferredLanguage,
    required String? selectedLanguage,
    required String? selectedType,
    required bool force,
  }) {
    if (force || selectedLanguage != null) {
      return (selectedLanguage, selectedType);
    }
    if (preferredLanguage == 'none') return ('none', selectedType);
    final tracks = captions;
    if (preferredLanguage == 'auto') {
      if (tracks.length == 1) {
        final track = tracks.single;
        return (track.languageCode, track.captionType);
      }
    } else {
      final language = preferredLanguage.toLowerCase();
      for (final track in tracks) {
        if (track.languageCode.toLowerCase() == language) {
          return (track.languageCode, track.captionType);
        }
      }
    }
    return (null, selectedType);
  }
}
