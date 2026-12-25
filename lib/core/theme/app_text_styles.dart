import 'package:flutter/material.dart';
import '../l10n/s.dart';
import 'app_palette.dart';
import 'app_typography.dart';

/// Ready-coloured text styles for the current theme and language:
/// `Text('Hi', style: context.text.secondary)`.
class AppTextStyles {
  const AppTextStyles(this._p, {this.nepali = false});
  final AppPalette _p;
  final bool nepali;

  TextStyle _style(TextStyle style, Color color) =>
      AppTypography.forLanguage(style, nepali: nepali).copyWith(color: color);

  /// The one big number of a page.
  TextStyle get display => _style(AppTypography.display, _p.textPrimary);

  /// Page title.
  TextStyle get h1 => _style(AppTypography.headingLarge, _p.textPrimary);

  /// Section title.
  TextStyle get h2 => _style(AppTypography.headingMedium, _p.textPrimary);

  /// Names of dishes, restaurants and rows.
  TextStyle get h3 => _style(AppTypography.headingSmall, _p.textPrimary);
  TextStyle get bodyLarge => _style(AppTypography.bodyLarge, _p.textPrimary);
  TextStyle get body => _style(AppTypography.bodyMedium, _p.textPrimary);

  /// Descriptions and details.
  TextStyle get secondary => _style(AppTypography.bodyMedium, _p.textSecondary);
  TextStyle get caption => _style(AppTypography.bodySmall, _p.textSecondary);
  TextStyle get hint => _style(AppTypography.bodySmall, _p.textHint);
  TextStyle get labelLarge => _style(AppTypography.labelLarge, _p.textPrimary);
  TextStyle get label => _style(AppTypography.labelMedium, _p.textPrimary);
  TextStyle get labelSecondary =>
      _style(AppTypography.labelMedium, _p.textSecondary);
  TextStyle get overline => _style(AppTypography.labelSmall, _p.textSecondary);
  TextStyle get price => _style(AppTypography.priceMedium, _p.textPrimary);
  TextStyle get priceLarge => _style(AppTypography.priceLarge, _p.textPrimary);
  TextStyle get link => _style(AppTypography.labelMedium, _p.brand);

  /// Offers: "20% off".
  TextStyle get offer => _style(AppTypography.labelMedium, _p.accentText);
}

extension AppTextStylesX on BuildContext {
  AppTextStyles get text => AppTextStyles(palette, nepali: s.isNe);
}
