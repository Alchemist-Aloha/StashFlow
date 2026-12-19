import 'dart:async';

import 'caption_cue.dart';
import '../caption_options.dart';

/// Whether a player can display the current caption or must indicate a delay or failure.
enum CaptionStatus { preparing, ready, failed, translationUnavailable }

/// The current display text and its language, or a status with no text.
class CaptionFrame {
  const CaptionFrame(
    this.status, [
    this.text = '',
    this.language,
    this.outputLanguage,
  ]);
  final CaptionStatus status;
  final String text;
  final String? language, outputLanguage;
}

/// Bounded look-ahead scheduling, owned by one scene/track/model/language session.
class CaptionSession {
  CaptionSession({
    required this.position,
    required this.duration,
    required this.process,
    required this.cancelDecode,
    required this.onFrame,
    this.windowDuration = window,
  });
  final Duration windowDuration;
  final Duration Function() position, duration;
  final Future<List<CaptionCue>> Function(Duration start, Duration end) process;
  final void Function() cancelDecode;
  final void Function(CaptionFrame) onFrame;
  final _cache = <int, List<CaptionCue>>{};
  Timer? _timer;
  Future<void>? _pending;
  bool _disposed = false, _failed = false, _paused = false;
  int _generation = 0;
  Duration? _lastPosition;
  CaptionFrame? _lastFrame;
  static const window = Duration(seconds: 8);

  void start() {
    if (_disposed || _paused) return;
    _timer?.cancel();
    tick();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
  }

  /// Whether scheduling is suspended, for example while no visible surface
  /// shows captions. Pausing stops the clock, abandons in-flight work and
  /// blanks the caption; cached windows survive, and resuming restarts
  /// look-ahead from the current position.
  bool get paused => _paused;
  set paused(bool value) {
    if (_disposed || value == _paused) return;
    _paused = value;
    if (!value) {
      // Time spent paused is not a seek; do not cancel what resume schedules.
      _lastPosition = null;
      start();
      return;
    }
    _timer?.cancel();
    _timer = null;
    if (_pending != null) {
      ++_generation;
      cancelDecode();
    }
    if (!_failed) _emit(const CaptionFrame(CaptionStatus.ready));
  }

  void _emit(CaptionFrame frame) {
    if (_disposed ||
        (_lastFrame?.text == frame.text &&
            _lastFrame?.status == frame.status &&
            _lastFrame?.language == frame.language &&
            _lastFrame?.outputLanguage == frame.outputLanguage)) {
      return;
    }
    _lastFrame = frame;
    onFrame(frame);
  }

  /// Exposed for deterministic tests; production ticks on a timer.
  void tick() {
    if (_disposed || _failed || _paused) return;
    final now = position();
    if (_lastPosition != null &&
        (now - _lastPosition!).abs() > const Duration(seconds: 2)) {
      ++_generation;
      cancelDecode();
    }
    _lastPosition = now;
    final total = duration();
    if (total > Duration.zero && now >= total) {
      _emit(const CaptionFrame(CaptionStatus.ready));
      return;
    }
    final scheduled = now < Duration.zero ? Duration.zero : now;
    final index = scheduled.inMilliseconds ~/ windowDuration.inMilliseconds;
    final current = _cache[index];
    if (now < Duration.zero) {
      _emit(const CaptionFrame(CaptionStatus.ready));
    } else if (current == null) {
      _emit(const CaptionFrame(CaptionStatus.preparing));
    } else {
      _emit(
        CaptionFrame(
          CaptionStatus.ready,
          current
              .where((cue) => cue.contains(now))
              .map((cue) => cue.text)
              .join('\n'),
          current.where((cue) => cue.contains(now)).firstOrNull?.language,
        ),
      );
    }
    if (_pending != null) return;
    for (var next = index; next <= index + 2; next++) {
      if (_cache.containsKey(next)) continue;
      final start = windowDuration * next;
      if (total > Duration.zero && start >= total) return;
      final end = total > Duration.zero && start + windowDuration > total
          ? total
          : start + windowDuration;
      _pending = _process(next, start, end, _generation);
      return;
    }
  }

  Future<void> _process(
    int index,
    Duration start,
    Duration end,
    int generation,
  ) async {
    try {
      final cues = await process(start, end);
      if (_disposed || generation != _generation) return;
      final bucket = _cache.putIfAbsent(index, () => <CaptionCue>[]);
      final windowMs = windowDuration.inMilliseconds;
      for (final cue in cues) {
        if (!bucket.contains(cue)) bucket.add(cue);
        // Continuous VAD phrases can start in the preceding window; distribute
        // them to every already-cached window bucket they overlap.
        if (cue.end > cue.start) {
          final firstBucket = cue.start.inMilliseconds ~/ windowMs;
          final lastBucket = (cue.end.inMilliseconds - 1) ~/ windowMs;
          for (var b = firstBucket; b <= lastBucket; b++) {
            if (b == index) continue;
            final target = _cache[b];
            if (target != null && !target.contains(cue)) {
              target.add(cue);
            }
          }
        }
      }
      // Session-local text only, bounded to 32 processing windows.
      if (_cache.length > 32) _cache.remove(_cache.keys.first);
    } on Object catch (error) {
      if (_disposed || generation != _generation) return;
      _failed = true;
      _emit(
        error is CaptionTranslationUnavailable
            ? CaptionFrame(
                CaptionStatus.translationUnavailable,
                '',
                error.source,
                error.target,
              )
            : const CaptionFrame(CaptionStatus.failed),
      );
    } finally {
      _pending = null;
    }
  }

  Future<void> close() async {
    _disposed = true;
    _timer?.cancel();
    cancelDecode();
    await _pending;
    _cache.clear();
  }
}
