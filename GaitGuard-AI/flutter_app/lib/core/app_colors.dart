import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF1153AB);
  static const Color orange = Color(0xFFFF7A1A);

  static const Color textBlack = Color(0xFF000000);
  static const Color darkText = Color(0xFF1C1C28);
  static const Color textGrey = Color(0xFF858585);
  static const Color bodyGrey = Color(0xFF6A6363);

  static const Color background = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF071323);
  static const Color darkSurface = Color(0xFF10243B);
  static const Color darkSurfaceAlt = Color(0xFF16304C);
  static const Color darkBorder = Color(0xFF29435F);
  static const Color darkTextPrimary = Color(0xFFF4F8FF);
  static const Color darkTextSecondary = Color(0xFFC6D3E3);

  static const Color lightBlue = Color(0xFFD9EEFF);
  static const Color borderGrey = Color(0xFFE0E0E0);
  static const Color inputBorderGrey = Color(0xFFF3F3F3);

  static const Color green = Color(0xFF218C3A);
  static const Color lightGreen = Color(0xFFDDF3E2);
  static const Color lowGreen = Color(0xFFC4F1CD);

  static const Color red = Color(0xFFE02323);
  static const Color lightRed = Color(0xFFFFD7D7);

  static const Color sosRed = Color(0xFFE02323);
  static const Color sosLight1 = Color(0xFFFAE8E9);
  static const Color sosLight2 = Color(0xFFF9D2D2);
  static const Color sosLight3 = Color(0xFFF2A6A6);

  static const Color successGreen = Color(0xFF00D563);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color pageBackground(BuildContext context) =>
      isDark(context) ? darkBackground : background;

  static Color cardBackground(BuildContext context) =>
      isDark(context) ? darkSurface : Colors.white;

  static Color softCardBackground(BuildContext context) =>
      isDark(context) ? darkSurfaceAlt : const Color(0xFFF4F7FA);

  static Color primaryText(BuildContext context) =>
      isDark(context) ? darkTextPrimary : Colors.black;

  static Color secondaryText(BuildContext context) =>
      isDark(context) ? darkTextSecondary : bodyGrey;

  static Color border(BuildContext context) =>
      isDark(context) ? darkBorder : borderGrey;

  static Color icon(BuildContext context) =>
      isDark(context) ? darkTextPrimary : Colors.black;
}
