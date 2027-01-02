import 'package:shared_preferences/shared_preferences.dart';

/// A persisted network timeout in whole seconds.
class TimeoutSetting {
  const TimeoutSetting(this.key, this.defaultSeconds);

  static const minSeconds = 5;
  static const maxSeconds = 120;

  final String key;
  final int defaultSeconds;

  /// The saved value, or the default when it is missing or out of range.
  int read(SharedPreferencesWithCache prefs) {
    final value = prefs.get(key);
    return value is int && value >= minSeconds && value <= maxSeconds
        ? value
        : defaultSeconds;
  }
}

/// How long to wait for a silent media server. Long enough for one that must
/// first wake a disk or find the file.
const mediaTimeoutSetting = TimeoutSetting('video_network_timeout_seconds', 30);
