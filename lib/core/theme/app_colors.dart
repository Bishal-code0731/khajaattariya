import 'package:flutter/material.dart';

/// Raw brand colours.
class AppColors {
  AppColors._();

  // Brand
  static const Color pine = Color(0xFF0B6E4F);
  static const Color pineDeep = Color(0xFF07513A);
  static const Color pineBright =
      Color(0xFF3ED69B); // brand on dark backgrounds
  static const Color marigold = Color(0xFFF5A524);
  static const Color marigoldBright = Color(0xFFF5B94E); // on dark backgrounds
  static const Color marigoldDeep = Color(0xFFB86E00);
  static const Color vegMark = Color(0xFF1B8A4B);
  static const Color nonVegMark = Color(0xFFC0563B);
  static const Color marigoldText = Color(0xFF8A5200);

  // Light neutrals
  static const Color lightBackground = Color(0xFFFAF9F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF3EEE3);
  static const Color lightBorder = Color(0xFFEBE7DE);
  static const Color lightTextPrimary = Color(0xFF14171A);
  static const Color lightTextSecondary = Color(0xFF555C66);
  static const Color lightTextHint = Color(0xFF6B717A);

  // Dark neutrals
  static const Color darkBackground = Color(0xFF0C110F);
  static const Color darkSurface = Color(0xFF151C19);
  static const Color darkSurfaceAlt = Color(0xFF1D2723);
  static const Color darkBorder = Color(0xFF26302B);
  static const Color darkTextPrimary = Color(0xFFF1F4F2);
  static const Color darkTextSecondary = Color(0xFFAAB4AF);
  static const Color darkTextHint = Color(0xFF7D8884);

  // Meaning: green is good, marigold needs a look, red is a problem.
  static const Color error = Color(0xFFC62828);
  static const Color errorOnDark = Color(0xFFFF8A80);

  // Order steps in charts: marigold while waiting, then ever deeper green.
  static const Color statusPending = marigold;
  static const Color statusConfirmed = Color(0xFFA9D5C3);
  static const Color statusPreparing = Color(0xFF6FB89B);
  static const Color statusReady = Color(0xFF3A9C79);
  static const Color statusDelivering = Color(0xFF1B7F5E);
  static const Color statusDelivered = pine;
  static const Color statusCancelled = Color(0xFF7A807C);

  // Payment brands
  static const Color khaltiPurple = Color(0xFF5C2D91);
  static const Color esewaGreen = Color(0xFF60BB46);

  // Roles
  static const Color customerColor = pine;
  static const Color restaurantColor = marigoldText;
  static const Color riderColor = pineDeep;
  static const Color adminColor = lightTextSecondary;

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);
  static const Color scrim = Color(0x99000000);
}
