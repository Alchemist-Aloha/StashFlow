/// Settings that govern whether local playback may continue unattended.
abstract interface class PlaybackPreferences {
  bool get enableBackgroundPlayback;
  bool get respectAudioFocus;
}

/// The focus opt-out is only available with background playback enabled.
extension PlaybackFocusPolicy on PlaybackPreferences {
  bool get requiresAudioFocus => respectAudioFocus || !enableBackgroundPlayback;
}
