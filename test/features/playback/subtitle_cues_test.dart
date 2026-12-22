import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/features/playback/data/local_captions/subtitle_cues.dart';

void main() {
  test('WebVTT cues keep timing and plain text in start order', () {
    const body = '''WEBVTT

NOTE skipped
00:00:01.000 --> 00:00:02.000

2
00:00:05.500 --> 00:00:07.000 align:start
<i>Second</i> &amp; last
line

1
00:01.000 --> 00:03.250
First
''';
    final cues = parseSubtitleCues(body, language: 'en');
    expect(cues.map((c) => c.text), ['First', 'Second & last line']);
    expect(cues.first.start, const Duration(seconds: 1));
    expect(cues.first.end, const Duration(milliseconds: 3250));
    expect(cues.last.start, const Duration(milliseconds: 5500));
    expect(cues.every((c) => c.language == 'en'), isTrue);
  });

  test('SRT commas parse and malformed cues are skipped', () {
    const body =
        '1\n00:00:02,000 --> 00:00:01,000\nbackwards\n\n'
        '2\n00:00:03,000 --> 00:00:04,500\nok\n';
    final cues = parseSubtitleCues(body);
    expect(cues.single.text, 'ok');
    expect(cues.single.end, const Duration(milliseconds: 4500));
    expect(cues.single.language, isNull);
  });
}
