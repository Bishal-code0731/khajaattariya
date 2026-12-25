import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Text for places that can't grow, such as a page bar. It gets smaller, then
/// uses more lines, and always shows every word.
class FittedText extends StatelessWidget {
  const FittedText(this.text,
      {super.key, required this.style, this.maxLines = 1, this.textAlign});

  final String text;
  final TextStyle style;

  /// Lines there is room for. Null: as many as the text needs, and only
  /// smaller when one word is wider than the space.
  final int? maxLines;
  final TextAlign? textAlign;

  /// Smallest size before a second line is used, and smallest size of all.
  static const _oneLine = .75, _smallest = .5;

  /// [style], smaller only if one word of [text] is wider than [width]. For
  /// places that need the size of the text before it is laid out.
  static TextStyle forWords(
      BuildContext context, String text, TextStyle style, double width) {
    final full = DefaultTextStyle.of(context).style.merge(style);
    final painter = TextPainter(
        text: TextSpan(text: text, style: full),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context))
      ..layout();
    final fit = (width / (painter.minIntrinsicWidth + 1)).clamp(_smallest, 1.0);
    painter.dispose();
    return full.copyWith(
        fontSize: full.fontSize! * fit,
        letterSpacing: (full.letterSpacing ?? 0) * fit);
  }

  @override
  Widget build(BuildContext context) {
    final full = DefaultTextStyle.of(context).style.merge(style);
    TextStyle sized(double size) =>
        full.copyWith(fontSize: full.fontSize! * size);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);

    return LayoutBuilder(builder: (context, box) {
      final painter = TextPainter(
          textDirection: direction, textScaler: scaler, locale: locale);
      void measure(double size, double width) => painter
        ..text = TextSpan(text: text, style: sized(size))
        ..layout(maxWidth: width);

      measure(1, double.infinity);
      final longest =
          maxLines == null ? painter.minIntrinsicWidth : painter.width;
      final fit = math.min(1.0, box.maxWidth / (longest + 1));
      var size = math.max(fit, _smallest);
      if (maxLines != null && maxLines! > 1 && fit < _oneLine) {
        size = _oneLine;
        while (size > _smallest) {
          measure(size, box.maxWidth);
          if (painter.computeLineMetrics().length <= maxLines!) break;
          size = math.max(size - .05, _smallest);
        }
      }
      painter.dispose();
      return Text(text,
          softWrap: true,
          overflow: TextOverflow.visible,
          textAlign: textAlign,
          style: sized(size));
    });
  }
}
