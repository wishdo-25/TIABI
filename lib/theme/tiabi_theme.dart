import 'package:flutter/material.dart';

class TiabiColors {
  static const forestGreen = Color(0xFF1B5E20);
  static const emeraldGreen = Color(0xFF1EA653);
  static const offWhiteBg = Color(0xFFF6F8F6);
  static const darkSlate = Color(0xFF1C2632);
  static const borderGrey = Color(0xFFD1D5DB);
  static const mutedText = Color(0xFF6B7280);
  static const inkText = Color(0xFF111827);
  static const softMint = Color(0xFFE9F5EC);
}

ThemeData buildTiabiTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: Colors.white,
    colorScheme: const ColorScheme.light(
      primary: TiabiColors.forestGreen,
      secondary: TiabiColors.emeraldGreen,
      surface: Colors.white,
      onSurface: TiabiColors.inkText,
    ),
  );
}
