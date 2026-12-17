import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/features/performers/data/career_length.dart';

void main() {
  group('parseCareerLength', () {
    // Cases mirror Stash's models.ParseYearRangeString.
    for (final (input, start, end) in <(String?, String?, String?)>[
      (null, null, null),
      ('', null, null),
      ('   ', null, null),
      ('2005', '2005', null),
      ('2005 - 2010', '2005', '2010'),
      ('2005-2010', '2005', '2010'),
      ('2005 -', '2005', null),
      ('- 2010', null, '2010'),
      ('2005-present', '2005', null),
      ('2005 - Present', '2005', null),
    ]) {
      test('reads "$input"', () {
        final career = parseCareerLength(input);
        expect(career.start, start);
        expect(career.end, end);
      });
    }

    for (final input in ['about ten years', '1850 - 1860', '2005 - soon']) {
      test('keeps unparseable "$input" as the start', () {
        final career = parseCareerLength(input);
        expect(career.start, input);
        expect(career.end, isNull);
      });
    }
  });

  group('formatCareerLength', () {
    for (final (start, end, expected) in <(String?, String?, String)>[
      (null, null, ''),
      ('', '', ''),
      ('2005', null, '2005'),
      ('2005', '2010', '2005 - 2010'),
      (null, '2010', '- 2010'),
      (' 2005 ', ' 2010 ', '2005 - 2010'),
    ]) {
      test('writes ($start, $end)', () {
        expect(formatCareerLength(start, end), expected);
      });
    }

    test('round-trips legacy values', () {
      for (final value in [
        '2005 - 2010',
        '2005',
        '- 2010',
        'about ten years',
      ]) {
        final career = parseCareerLength(value);
        expect(formatCareerLength(career.start, career.end), value);
      }
    });
  });
}
