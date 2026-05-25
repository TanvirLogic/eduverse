import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central theme — pages should NOT override scaffoldBackgroundColor or
/// InputDecorationTheme. Use cs (colorScheme) shorthand for on-surface colors.
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: const Color(0xFF134BBF),
      scaffoldBackgroundColor: const Color(0xFFFCFCFD),
      textTheme: GoogleFonts.urbanistTextTheme().apply(
        bodyColor: const Color(0xFF1F2937),
        displayColor: const Color(0xFF1F2937),
      ).copyWith(
        bodyLarge: GoogleFonts.urbanist(fontWeight: FontWeight.w500),
        bodyMedium: GoogleFonts.urbanist(fontWeight: FontWeight.w500),
        titleLarge: GoogleFonts.urbanist(fontWeight: FontWeight.w700),
      ),
      // All CustomTextField and TextFormField inherit this theme.
      // Override enabledBorder per-field only if custom borderRadius needed.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: GoogleFonts.urbanist(
          color: const Color(0xFF9CA3AF),
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF134BBF),
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: GoogleFonts.urbanist(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          minimumSize: const Size(double.infinity, 56),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF134BBF),
      scaffoldBackgroundColor: const Color(0xFF111827), // Dark navy/black
      textTheme: GoogleFonts.urbanistTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ).copyWith(
        bodyLarge: GoogleFonts.urbanist(fontWeight: FontWeight.w500, color: Colors.white),
        bodyMedium: GoogleFonts.urbanist(fontWeight: FontWeight.w500, color: Colors.white),
        titleLarge: GoogleFonts.urbanist(fontWeight: FontWeight.w700, color: Colors.white),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1F2937), // Darker grey for inputs
        hintStyle: GoogleFonts.urbanist(
          color: const Color(0xFF6B7280),
          fontWeight: FontWeight.w500,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF134BBF),
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: GoogleFonts.urbanist(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}
