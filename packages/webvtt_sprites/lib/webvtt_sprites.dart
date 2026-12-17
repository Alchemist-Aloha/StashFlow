/// A time interval in seconds and its pixel rectangle on a sprite sheet.
typedef SpriteCue = ({
  Uri uri,
  double start,
  double end,
  double x,
  double y,
  double w,
  double h,
});

final _region = RegExp(
  r'^(.+)#xywh=(\d+),(\d+),(\d+),(\d+)$',
  caseSensitive: false,
);
final _time = RegExp(r'^(?:(\d+):)?([0-5]?\d):([0-5]?\d(?:\.\d+)?)$');

double? _seconds(String value) {
  final match = _time.firstMatch(value);
  if (match == null) return null;
  return double.parse(match[1] ?? '0') * 3600 +
      double.parse(match[2]!) * 60 +
      double.parse(match[3]!);
}

/// Resolves thumbnail references against [baseUri], skipping invalid cues.
Iterable<SpriteCue> parseSprites(String body, {required Uri baseUri}) sync* {
  double? start, end;
  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (line.contains('-->')) {
      final parts = line.split('-->');
      start = _seconds(parts.first.trim());
      end = _seconds(parts.last.trim().split(RegExp(r'\s+')).first);
      continue;
    }
    if (start == null || end == null || line.isEmpty) continue;
    final from = start;
    start = null;
    final m = _region.firstMatch(line);
    if (m == null || end <= from) continue;
    final ref = Uri.tryParse(m[1]!);
    if (ref == null) continue;
    yield (
      uri: baseUri.resolveUri(ref),
      start: from,
      end: end,
      x: double.parse(m[2]!),
      y: double.parse(m[3]!),
      w: double.parse(m[4]!),
      h: double.parse(m[5]!),
    );
  }
}
