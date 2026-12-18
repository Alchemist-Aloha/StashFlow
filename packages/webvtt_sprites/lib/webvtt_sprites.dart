/// Parses thumbnail tracks without fetching tracks or sprite sheets.
library;

import 'dart:convert';

/// A sprite sheet [Uri], half-open time interval in seconds and pixel rectangle.
///
/// `x` and `y` locate the top-left corner. `w` and `h` are positive dimensions.
typedef SpriteCue = ({
  Uri uri,
  double start,
  double end,
  double x,
  double y,
  double w,
  double h,
});

/// Returns the first cue covering [seconds], or null outside all intervals.
///
/// Cues need not be sorted. The start is inclusive and the end is exclusive.
SpriteCue? spriteAt(Iterable<SpriteCue> cues, double seconds) {
  for (final cue in cues) {
    if (cue.start <= seconds && seconds < cue.end) return cue;
  }
  return null;
}

final _metadata = RegExp(r'^(?:WEBVTT|NOTE|STYLE|REGION)(?:[ \t]|$)');
final _timing = RegExp(r'^([\d:.]+)[ \t]*-->[ \t]*([\d:.]+)(?:[ \t]+.*)?$');
final _region = RegExp(
  r'^([^#]+)#xywh=(\d+),(\d+),(\d+),(\d+)$',
  caseSensitive: false,
);
final _time = RegExp(r'^(?:(\d+):)?([0-5]?\d):([0-5]?\d(?:\.\d+)?)$');

double? _seconds(String value) {
  final match = _time.firstMatch(value);
  if (match == null) return null;
  final seconds =
      double.parse(match[1] ?? '0') * 3600 +
      double.parse(match[2]!) * 60 +
      double.parse(match[3]!);
  return seconds.isFinite ? seconds : null;
}

SpriteCue? _cue(String timing, String payload, Uri baseUri) {
  final times = _timing.firstMatch(timing);
  if (times == null || timing.indexOf('-->') != timing.lastIndexOf('-->')) {
    return null;
  }
  final start = _seconds(times[1]!);
  final end = _seconds(times[2]!);
  if (start == null || end == null || end <= start) return null;

  final region = _region.firstMatch(payload);
  if (region == null) return null;
  final x = double.parse(region[2]!);
  final y = double.parse(region[3]!);
  final w = double.parse(region[4]!);
  final h = double.parse(region[5]!);
  // The grammar permits only unsigned numbers. Check the far edges too:
  // adding two finite coordinates can overflow.
  if (w <= 0 || h <= 0 || !(x + w).isFinite || !(y + h).isFinite) {
    return null;
  }
  final ref = Uri.tryParse(region[1]!);
  if (ref == null) return null;
  return (
    uri: baseUri.resolveUri(ref),
    start: start,
    end: end,
    x: x,
    y: y,
    w: w,
    h: h,
  );
}

/// Reads WebVTT thumbnail cues in file order, resolving images against [baseUri].
///
/// Each cue has an optional identifier, timing line and `URI#xywh=x,y,w,h`
/// payload. Header, NOTE, STYLE and REGION blocks are ignored. No network
/// requests or origin checks are performed.
///
/// Malformed cues are skipped by default. With [strict], iteration throws a
/// [FormatException] at the first malformed cue. This checks sprite cues, not
/// general WebVTT conformance.
Iterable<SpriteCue> parseSprites(
  String body, {
  required Uri baseUri,
  bool strict = false,
}) sync* {
  final lines = LineSplitter.split(body).iterator;
  while (lines.moveNext()) {
    var timing = lines.current.trim();
    if (timing.isEmpty) continue;
    if (_metadata.hasMatch(timing)) {
      while (lines.moveNext() && lines.current.trim().isNotEmpty) {}
      continue;
    }

    if (!timing.contains('-->')) {
      // A cue identifier must be followed by timing in the same block.
      if (!lines.moveNext() || lines.current.trim().isEmpty) {
        if (strict) throw FormatException('Missing timing after "$timing"');
        continue;
      }
      timing = lines.current.trim();
    }
    final payload = lines.moveNext() ? lines.current.trim() : '';
    final cue = _cue(timing, payload, baseUri);
    if (cue != null) {
      yield cue;
    } else if (strict) {
      throw FormatException('Invalid sprite cue at "$timing"');
    }
  }
}
