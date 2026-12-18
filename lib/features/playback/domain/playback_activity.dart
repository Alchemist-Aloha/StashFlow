/// Bridges playback events to the owning library. Positions are transient;
/// saved checkpoints include elapsed play time and survive player disposal.
abstract interface class PlaybackActivity {
  Future<void> incrementPlayCount(String id);
  Future<void> save(String id, double resumeSeconds, double playedSeconds);
  void refresh(String id);
  void updatePosition(String id, Duration position);
  void removeDeleted(Set<String> ids);
}
