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
  /// The track in [language], preferring the given [type]. The type is only a
  /// preference: another item may offer the same language in another format.
  PlaybackSubtitle? findSubtitle(String language, String? type) {
    final matches = captions.where(
      (track) => track.languageCode.toLowerCase() == language.toLowerCase(),
    );
    return matches
            .where((track) => track.captionType == (type ?? ''))
            .firstOrNull ??
        matches.firstOrNull;
  }

  /// Preserves a manual selection, including an explicit 'none' and a language
  /// this item lacks, so that it applies again to later items. Automatic
  /// selection is only unambiguous when the item has exactly one track.
  (String?, String?) selectPlaybackSubtitle({
    required String preferredLanguage,
    required String? selectedLanguage,
    required String? selectedType,
    required bool force,
  }) {
    if (force) return (selectedLanguage, selectedType);
    if (selectedLanguage != null) {
      final track = findSubtitle(selectedLanguage, selectedType);
      return track == null
          ? (selectedLanguage, selectedType)
          : (track.languageCode, track.captionType);
    }
    if (preferredLanguage == 'none') return ('none', selectedType);
    final tracks = captions;
    if (preferredLanguage == 'auto') {
      if (tracks.length == 1) {
        final track = tracks.single;
        return (track.languageCode, track.captionType);
      }
    } else {
      final track = findSubtitle(preferredLanguage, null);
      if (track != null) return (track.languageCode, track.captionType);
    }
    return (null, selectedType);
  }
}
