/// Conversion between Stash's legacy `career_length` text and the
/// `career_start`/`career_end` dates that replaced it in Stash v0.31.
///
/// Stash before v0.31 and forks such as Vexxx only expose `career_length`.
/// Parsing mirrors Stash's own migration (`models.ParseYearRangeString`), so
/// a value reads the same in StashFlow as it would after a server upgrade.
library;

final _year = RegExp(r'^(\d{4})(?:-\d{2}(?:-\d{2})?)?$');

/// Splits a legacy career range such as `2005 - 2010`, `2005-present`,
/// `2005 -`, `- 2010` or `2005` into start and end years.
///
/// Text Stash itself could not migrate is kept whole as the start, so it is
/// still shown, and [formatCareerLength] writes it back unchanged.
({String? start, String? end}) parseCareerLength(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return (start: null, end: null);

  final normalized = text.toLowerCase().replaceAll('present', '');
  final separator = normalized.indexOf('-');
  if (separator < 0) {
    final year = _parseYear(normalized);
    return year == null ? (start: text, end: null) : (start: year, end: null);
  }

  final startText = normalized.substring(0, separator).trim();
  final endText = normalized.substring(separator + 1).trim();
  final start = startText.isEmpty ? null : _parseYear(startText);
  final end = endText.isEmpty ? null : _parseYear(endText);
  final invalid =
      (startText.isNotEmpty && start == null) ||
      (endText.isNotEmpty && end == null) ||
      (start == null && end == null);
  return invalid ? (start: text, end: null) : (start: start, end: end);
}

/// Formats start and end values as a legacy `career_length` range.
///
/// A start without an end is written alone, which Stash reads as an open
/// range and which round-trips unparseable legacy text unchanged.
String formatCareerLength(String? start, String? end) {
  final from = start?.trim() ?? '';
  final to = end?.trim() ?? '';
  if (to.isEmpty) return from;
  return from.isEmpty ? '- $to' : '$from - $to';
}

String? _parseYear(String text) {
  final match = _year.firstMatch(text);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  return year < 1900 || year > 2200 ? null : match.group(1);
}
