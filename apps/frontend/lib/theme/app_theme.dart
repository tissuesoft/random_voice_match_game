import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Deep teal / ink night arcade palette.
class AppColors {
  static const charcoal = Color(0xFF0F1419);
  static const ink = Color(0xFF1A2332);
  static const teal = Color(0xFF0D7377);
  static const tealLight = Color(0xFF14A3A8);
  static const lime = Color(0xFFC5F467);
  static const limeDim = Color(0xFF9BC43A);
  static const textPrimary = Color(0xFFE8EDF2);
  static const textSecondary = Color(0xFF8B9AAB);
  static const surface = Color(0xFF151D28);
  static const surfaceElevated = Color(0xFF1E2A3A);
  static const error = Color(0xFFFF6B6B);
  static const success = Color(0xFF4ADE80);
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.charcoal,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.teal,
        secondary: AppColors.lime,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: AppColors.textPrimary,
        onSecondary: AppColors.charcoal,
        onSurface: AppColors.textPrimary,
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: 0.5,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.ink,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.surfaceElevated),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.tealLight, width: 1.5),
        ),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: AppColors.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.dmSans(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.surfaceElevated,
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.surfaceElevated,
        thickness: 1,
      ),
    );
  }

  static TextStyle brandTitle({double size = 42}) => GoogleFonts.outfit(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        letterSpacing: 1.2,
        height: 1.0,
      );

  static TextStyle brandAccent({double size = 42}) => GoogleFonts.outfit(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: AppColors.lime,
        letterSpacing: 1.2,
        height: 1.0,
      );

  static BoxDecoration heroGradient = const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.charcoal,
        Color(0xFF0A1F24),
        AppColors.teal,
      ],
      stops: [0.0, 0.55, 1.0],
    ),
  );

  static BoxDecoration arcadePattern = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.charcoal,
        AppColors.ink.withOpacity( 0.95),
      ],
    ),
  );
}
