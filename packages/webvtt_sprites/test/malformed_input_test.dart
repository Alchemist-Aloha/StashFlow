import 'package:test/test.dart';
import 'package:webvtt_sprites/webvtt_sprites.dart';

void main() {
  final base = Uri.parse('https://media.test/sub/thumbs.vtt');
  const timing = '00:00 --> 00:01';
  const image = 'sheet.jpg#xywh=0,0,160,90';
  const valid = '00:10 --> 00:11\n$image';

  void checkInvalid(String block) {
    final track = '$block\n\n$valid';
    expect(parseSprites(track, baseUri: base).single.start, 10, reason: block);
    final strict = parseSprites(track, baseUri: base, strict: true);
    expect(() => strict.toList(), throwsFormatException, reason: block);
  }

  test('incomplete cues cannot borrow a payload from a later block', () {
    checkInvalid('$timing\n\n$image');
    checkInvalid('$timing\n \t \n$image');
    checkInvalid('identifier\n$timing');
    checkInvalid('identifier');
    expect(parseSprites(timing, baseUri: base), isEmpty);
  });

  test(
    'rejects nonpositive dimensions, negative offsets and malformed regions',
    () {
      for (final xywh in [
        '0,0,0,1',
        '0,0,1,0',
        '0,0,-1,1',
        '-1,0,1,1',
        '0,-1,1,1',
        '0,0,NaN,1',
        '0,0,1,Infinity',
        '0,0,1.5,1',
        '0,1,2',
        '0,0,1,1,1',
      ]) {
        checkInvalid('$timing\nsheet.jpg#xywh=$xywh');
      }
      checkInvalid('$timing\n#xywh=0,0,1,1');
      checkInvalid('$timing\nhttp://[broken#xywh=0,0,1,1');
      checkInvalid('$timing\n$image#xywh=1,1,1,1');
    },
  );

  test('skips overflowed times, coordinates, dimensions and far edges', () {
    final huge = '9' * 400;
    final finite = '1${'0' * 308}';
    for (final xywh in [
      '$huge,0,1,1',
      '0,$huge,1,1',
      '0,0,$huge,1',
      '0,0,1,$huge',
      '$finite,0,$finite,1',
      '0,$finite,1,$finite',
    ]) {
      checkInvalid('$timing\nsheet.jpg#xywh=$xywh');
    }
    checkInvalid('00:00 --> $huge:00:00\n$image');
    checkInvalid('00:00 --> $finite:00:00\n$image');
  });

  test('rejects invalid, empty or reversed time intervals', () {
    for (final times in [
      '00:00 --> 00:00',
      '00:02 --> 00:01',
      '00:60 --> 02:00',
      '00:00 --> 01:60:00',
      '00:00 --> 00:01 --> 00:02',
      '00:00 --> 00:01junk',
      '00:00 -->',
      'not a timestamp',
    ]) {
      checkInvalid('$times\n$image');
    }
  });
}
