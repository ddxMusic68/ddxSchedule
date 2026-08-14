import 'package:flutter/material.dart';

class AppColors {
  static const mint = Color(0xFF98FF98);
  static const mintDark = Color(0xFF00CC66);
  static const mintLight = Color(0xFF016305);
  static const coral = Color(0xFFFF6B6B);
  static const coralDark = Color(0xFFCC3333);
  static const coralLight = Color(0xFFF2D5D5);
  static const background = Color(0xFFF5FFF5);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF666666);
  static const emptySquare = Color(0xFFE0E0E0);

  static const darkGreenBg = Color(0xFF0D1F0D);
  static const darkGreenSurface = Color(0xFF1A2E1A);
  static const darkGreenPrimary = Color(0xFF4CAF50);
  static const darkGreenAccent = Color(0xFF81C784);

  static const List<Color> palette = [
    Color(0xFF00CC66),
    Color(0xFFFF6B6B),
    Color(0xFF4C6FFF),
    Color(0xFF9C6BFF),
    Color(0xFFFF9800),
    Color(0xFF26A69A),
    Color(0xFFEC407A),
    Color(0xFF8D6E63),
    Color(0xFF42A5F5),
    Color(0xFF66BB6A),
  ];
}

Color onColor(Color background) {
  return background.computeLuminance() > 0.5
      ? const Color(0xFF1A1A1A)
      : Colors.white;
}
