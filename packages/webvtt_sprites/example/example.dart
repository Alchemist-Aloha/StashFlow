import 'dart:io';

import 'package:webvtt_sprites/webvtt_sprites.dart';

void main() {
  const track = '''
WEBVTT

00:00.000 --> 00:05.000
sheet.jpg#xywh=0,0,160,90

00:05.000 --> 00:10.000
sheet.jpg#xywh=160,0,160,90
''';
  final cues = parseSprites(
    track,
    baseUri: Uri.parse('https://example.org/video/previews.vtt'),
  ).toList();
  final cue = spriteAt(cues, 5);
  if (cue != null) {
    stdout.writeln(
      'Crop ${cue.uri} at (${cue.x}, ${cue.y}) to ${cue.w} × ${cue.h} px.',
    );
  }
}
