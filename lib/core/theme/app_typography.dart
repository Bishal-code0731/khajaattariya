import 'package:flutter/material.dart';

/// Type scale (Mukta — Latin + Devanagari): 34 the one big number, 26 page title,
/// 20 section, 16 names, prices and text, 14 details, 13 small labels.
class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Mukta';

  /// The one big number of a page, such as today's sales.
  static const TextStyle display = TextStyle(
      fontFamily: fontFamily,
      fontSize: 34,
      fontWeight: FontWeight.w700,
      height: 1.2);

  // Headings
  static const TextStyle headingLarge = TextStyle(
      fontFamily: fontFamily,
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.25);
  static const TextStyle headingMedium = TextStyle(
      fontFamily: fontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.35);
  static const TextStyle headingSmall = TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.5);

  // Body
  static const TextStyle bodyLarge = TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5);
  static const TextStyle bodyMedium = TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.5);
  static const TextStyle bodySmall = TextStyle(
      fontFamily: fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.45);

  // Labels (buttons, tabs, chips, form labels)
  static const TextStyle labelLarge = TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.3);
  static const TextStyle labelMedium = TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.35);
  static const TextStyle labelSmall = TextStyle(
      fontFamily: fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      height: 1.35);

  // Money
  static const TextStyle priceLarge = TextStyle(
      fontFamily: fontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.35,
      fontFeatures: [FontFeature.tabularFigures()]);
  static const TextStyle priceMedium = TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.5,
      fontFeatures: [FontFeature.tabularFigures()]);

  /// Devanagari has marks above and below the line, so it needs more room.
  static TextStyle forLanguage(TextStyle style, {required bool nepali}) =>
      nepali
          ? style.copyWith(height: (style.fontSize ?? 16) > 16 ? 1.4 : 1.6)
          : style;

  /// Material TextTheme built from this scale (used by AppTheme).
  static TextTheme textTheme(Color primary, Color secondary,
      {bool nepali = false}) {
    TextStyle style(TextStyle s, Color color) =>
        forLanguage(s, nepali: nepali).copyWith(color: color);
    final title = style(headingLarge, primary);
    final section = style(headingMedium, primary);
    return TextTheme(
      displayLarge: title,
      displayMedium: title,
      displaySmall: title,
      headlineLarge: title,
      headlineMedium: title,
      headlineSmall: section,
      titleLarge: section,
      titleMedium: style(headingSmall, primary),
      titleSmall: style(labelMedium, primary),
      bodyLarge: style(bodyLarge, primary),
      bodyMedium: style(bodyMedium, primary),
      bodySmall: style(bodySmall, secondary),
      labelLarge: style(labelLarge, primary),
      labelMedium: style(labelMedium, primary),
      labelSmall: style(labelSmall, secondary),
    );
  }
}
