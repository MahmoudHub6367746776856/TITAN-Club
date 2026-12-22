import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TitanClubTheme {
  static const Color canvas = Color(0xFF0A0B0E);
  static const Color card = Color(0xFF14171D);
  static const Color cardStroke = Color(0xFF232730);
  static const Color gold = Color(0xFFE5C170);
  static const Color goldDeep = Color(0xFFC5A059);
  static const Color textPrimary = Color(0xFFE9EBEF);
  static const Color textSecondary = Color(0xFFA6ADB9);
  static const Color textFaint = Color(0xFF707784);
  static const Color frameBorder = Color(0xFF2A2F38);

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final soraText = GoogleFonts.soraTextTheme(base.textTheme);

    TextStyle labelCaps(Color color) => TextStyle(
          color: color,
          fontSize: 12,
          height: 1.2,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
        );

    return base.copyWith(
      scaffoldBackgroundColor: canvas,
      canvasColor: canvas,
      primaryColor: gold,
      colorScheme: base.colorScheme.copyWith(
        brightness: Brightness.dark,
        primary: gold,
        secondary: goldDeep,
        surface: card,
        onPrimary: const Color(0xFF141005),
        onSecondary: canvas,
        onSurface: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
      ),
      cardColor: card,
      dividerColor: cardStroke,
      textTheme: soraText.copyWith(
        displayLarge: const TextStyle(
          color: textPrimary,
          fontSize: 48,
          height: 1.1,
          letterSpacing: -0.96,
          fontWeight: FontWeight.w600,
        ),
        displayMedium: const TextStyle(
          color: textPrimary,
          fontSize: 32,
          height: 1.2,
          letterSpacing: -0.64,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: const TextStyle(
          color: textPrimary,
          fontSize: 24,
          height: 1.3,
          letterSpacing: -0.24,
          fontWeight: FontWeight.w500,
        ),
        titleMedium: const TextStyle(
          color: textPrimary,
          fontSize: 20,
          height: 1.0,
          letterSpacing: -0.4,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: const TextStyle(
          color: textPrimary,
          fontSize: 16,
          height: 1.5,
          fontWeight: FontWeight.w400,
        ),
        bodyMedium: const TextStyle(
          color: textSecondary,
          fontSize: 14,
          height: 1.5,
          fontWeight: FontWeight.w400,
        ),
        bodySmall: const TextStyle(
          color: textFaint,
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
        labelLarge: labelCaps(textSecondary),
        labelMedium: labelCaps(goldDeep),
        labelSmall: const TextStyle(
          color: textFaint,
          fontSize: 10,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: const TextStyle(color: textFaint),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: cardStroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: gold, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: const Color(0xFF141005),
          textStyle: const TextStyle(
            fontSize: 12,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: goldDeep,
          side: const BorderSide(color: goldDeep),
          textStyle: const TextStyle(
            fontSize: 12,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      iconTheme: const IconThemeData(color: textPrimary),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1D2129),
        contentTextStyle: soraText.bodyMedium?.copyWith(color: textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: cardStroke),
        ),
      ),
    );
  }
}
