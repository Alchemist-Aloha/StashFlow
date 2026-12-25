import 'dart:convert';

import 'package:offline_video_captions/offline_video_captions.dart';

final _timing = RegExp(
  r'^((?:\d+:)?\d{1,2}:\d{1,2}[.,]\d{1,3})\s*-->\s*((?:\d+:)?\d{1,2}:\d{1,2}[.,]\d{1,3})',
);
final _tag = RegExp(r'<[^>]*>');

Duration? _time(String value) {
  final parts = value.replaceAll(',', '.').split(':');
  final seconds = double.tryParse(parts.last);
  if (seconds == null) return null;
  var total = seconds;
  for (var i = parts.length - 2, scale = 60; i >= 0; i--, scale *= 60) {
    final unit = int.tryParse(parts[i]);
    if (unit == null) return null;
    total += unit * scale;
  }
  return Duration(microseconds: (total * 1e6).round());
}

/// Text cues of a WebVTT (or SRT) subtitle sorted by start, with markup
/// removed and lines joined. Stash serves every caption as WebVTT. Cues get
/// [language] so translation can route them.
List<CaptionCue> parseSubtitleCues(String body, {String? language}) {
  final cues = <CaptionCue>[];
  final lines = LineSplitter.split(body).toList();
  for (var i = 0; i < lines.length; i++) {
    final timing = _timing.firstMatch(lines[i].trim());
    if (timing == null) continue;
    final start = _time(timing[1]!), end = _time(timing[2]!);
    final text = <String>[];
    while (i + 1 < lines.length && lines[i + 1].trim().isNotEmpty) {
      text.add(lines[++i].replaceAll(_tag, '').trim());
    }
    final joined = text.where((t) => t.isNotEmpty).join(' ');
    if (start == null || end == null || end <= start || joined.isEmpty) {
      continue;
    }
    cues.add(
      CaptionCue(
        start,
        end,
        joined
            .replaceAll('&amp;', '&')
            .replaceAll('&lt;', '<')
            .replaceAll('&gt;', '>')
            .replaceAll('&nbsp;', ' '),
        language: language,
      ),
    );
  }
  return cues..sort((a, b) => a.start.compareTo(b.start));
}
