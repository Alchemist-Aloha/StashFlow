import 'package:test/test.dart';
import 'package:webvtt_sprites/webvtt_sprites.dart';

void main() {
  final base = Uri.parse('https://media.test/video/tracks/thumbs.vtt?v=1');

  test(
    'resolves multiple sheets, cue identifiers, settings and pixel offsets',
    () {
      final cues = parseSprites(
        '''
WEBVTT previews
Kind: metadata
Language: en

preview 1
00:00.250 --> 01:02.750 align:start position:25%
../images/a.jpg?v=2#xywh=0,90,160,90

00:01:02.750 --> 01:00:00.000
https://cdn.test/b.png#XYWH=160,0,80,45
''',
        baseUri: base,
        strict: true,
      );
      expect(cues, [
        (
          uri: Uri.parse('https://media.test/video/images/a.jpg?v=2'),
          start: 0.25,
          end: 62.75,
          x: 0.0,
          y: 90.0,
          w: 160.0,
          h: 90.0,
        ),
        (
          uri: Uri.parse('https://cdn.test/b.png'),
          start: 62.75,
          end: 3600.0,
          x: 160.0,
          y: 0.0,
          w: 80.0,
          h: 45.0,
        ),
      ]);
    },
  );

  for (final newline in ['\r\n', '\r', '\n']) {
    test(
      'skips whole non-cue blocks with line ending ${newline.codeUnits}',
      () {
        const decoy = '00:00 --> 00:01\nignored.jpg#xywh=0,0,1,1';
        final body =
            '''
\uFEFFWEBVTT title
X-TIMESTAMP-MAP=LOCAL:00:00:00.000,MPEGTS:0
$decoy

NOTE\tcomment
$decoy

STYLE
$decoy

REGION
$decoy

NOTE
$decoy

NOTEworthy
00:01 --> 00:02
/sheet.jpg#xywh=0,0,1,1'''
                .replaceAll('\n', newline);
        final cue = parseSprites(body, baseUri: base, strict: true).single;
        expect(cue.uri, Uri.parse('https://media.test/sheet.jpg'));
        expect(cue.start, 1);
      },
    );
  }

  test(
    'lookup respects gaps, shared boundaries and first match in file order',
    () {
      final cues = parseSprites('''
00:01 --> 00:02
a.jpg#xywh=0,0,1,1

00:02 --> 00:04
a.jpg#xywh=1,0,1,1

00:03 --> 00:05
b.jpg#xywh=2,0,1,1

00:06 --> 00:07
b.jpg#xywh=3,0,1,1
''', baseUri: base).toList();
      expect(spriteAt(cues, 0), isNull);
      expect(spriteAt(cues, 1), cues[0]);
      expect(spriteAt(cues, 2), cues[1]);
      expect(spriteAt(cues, 3.5), cues[1]);
      expect(spriteAt(cues, 4), cues[2]);
      expect(spriteAt(cues, 5), isNull);
      expect(spriteAt(cues, 7), isNull);
    },
  );
}
