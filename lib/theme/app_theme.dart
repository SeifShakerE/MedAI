import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryBlue = Color(0xFF18A8E8);
  static const Color accentCyan = Color(0xFF1FD1F9);
  static const Color bg = Color(0xFFF4FAFD);
  static const Color card = Colors.white;
  static const Color textDark = Color(0xFF0B1320);
  static const Color textMuted = Color(0xFF5F7187);
  static const Color border = Color(0xFFD7E6F2);
  static const Color success = Color(0xFF2BB673);
  static const Color danger = Color(0xFFFF5B5B);

  static ThemeData get lightTheme {
    final base = ThemeData.light();

    return base.copyWith(
      scaffoldBackgroundColor: bg,
      primaryColor: primaryBlue,
      textTheme: GoogleFonts.outfitTextTheme(
        base.textTheme.copyWith(
          headlineLarge: const TextStyle(
            color: textDark,
            fontWeight: FontWeight.w800,
          ),
          headlineMedium: const TextStyle(
            color: textDark,
            fontWeight: FontWeight.w700,
          ),
          bodyLarge: const TextStyle(
            color: textDark,
          ),
          bodyMedium: const TextStyle(
            color: textMuted,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        foregroundColor: textDark,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        color: card,
        elevation: 6,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        hintStyle: const TextStyle(color: textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryBlue, width: 1.5),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textDark,
          minimumSize: const Size.fromHeight(54),
          side: const BorderSide(color: primaryBlue),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primaryBlue,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        secondary: accentCyan,
        surface: card,
      ),
    );
  }

  static ThemeData get darkTheme => lightTheme;
}