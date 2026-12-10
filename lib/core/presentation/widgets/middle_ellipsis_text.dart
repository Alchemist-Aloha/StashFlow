import 'package:material_ui/material_ui.dart';

final String _ellipsis = String.fromCharCode(0x2026);

/// Text that, when it overflows [maxLines], keeps its start and end and
/// replaces the middle with an ellipsis, so file-stem suffixes stay visible.
///
/// Lines before the last wrap naturally; the last line continues the text and
/// ends with the text's own ending.
class MiddleEllipsisText extends StatelessWidget {
  const MiddleEllipsisText(
    this.text, {
    this.style,
    this.maxLines = 1,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shown = constraints.hasBoundedWidth
            ? _fit(context, constraints.maxWidth)
            : text;
        return Text(
          shown,
          style: style,
          maxLines: maxLines,
          // Guards against rounding differences from the measured layout.
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }

  String _fit(BuildContext context, double maxWidth) {
    final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);
    TextPainter painterFor(int lines) => TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: lines,
    );

    final full = painterFor(maxLines)
      ..text = TextSpan(text: text, style: effectiveStyle)
      ..layout(maxWidth: maxWidth);
    if (!full.didExceedMaxLines) {
      full.dispose();
      return text;
    }

    // Everything before the last line keeps its natural wrap.
    var headEnd = 0;
    if (maxLines > 1) {
      final lastKept = full.computeLineMetrics()[maxLines - 2];
      final position = full.getPositionForOffset(
        Offset(maxWidth, lastKept.baseline),
      );
      headEnd = full.getLineBoundary(position).end;
    }
    full.dispose();

    final head = text.substring(0, headEnd).trimRight();
    final rest = text.substring(headEnd).trimLeft().characters.toList();
    String lastLine(int keep) {
      final start = (keep + 1) ~/ 2;
      return '${rest.take(start).join()}$_ellipsis'
          '${rest.skip(rest.length - (keep - start)).join()}';
    }

    // A single line only grows with more characters, so binary search works.
    final line = painterFor(1);
    bool fits(String candidate) {
      line
        ..text = TextSpan(text: candidate, style: effectiveStyle)
        ..layout(maxWidth: maxWidth);
      return !line.didExceedMaxLines;
    }

    var low = 0;
    var high = rest.length;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (fits(lastLine(mid))) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    line.dispose();
    return head.isEmpty ? lastLine(low) : '$head\n${lastLine(low)}';
  }
}
