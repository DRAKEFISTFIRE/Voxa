import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Backgrounds
  static const bgPrimary   = Color(0xFF09090F);
  static const bgCard      = Color(0xFF111118);
  static const bgElevated  = Color(0xFF1A1A26);

  // Accent — amber/gold
  static const amber       = Color(0xFFF5A623);
  static const amberDim    = Color(0xFF7A5312);
  static const amberGlow   = Color(0x33F5A623);

  // Text
  static const textPrimary   = Color(0xFFEEEEFF);
  static const textSecondary = Color(0xFF8888AA);
  static const textMuted     = Color(0xFF444460);

  // Semantic
  static const error   = Color(0xFFFF5C5C);
  static const success = Color(0xFF4DFF91);

  // Borders
  static const border      = Color(0xFF222233);
  static const borderFocus = Color(0xFFF5A623);
}

class AppTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bgPrimary,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.amber,
      surface: AppColors.bgCard,
      error: AppColors.error,
    ),
    textTheme: GoogleFonts.spaceGroteskTextTheme().copyWith(
      displayLarge: GoogleFonts.spaceGrotesk(
        fontSize: 42,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        letterSpacing: -1.5,
      ),
      displayMedium: GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -1.0,
      ),
      headlineMedium: GoogleFonts.spaceGrotesk(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      bodyLarge: GoogleFonts.spaceGrotesk(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
      bodyMedium: GoogleFonts.spaceGrotesk(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
      labelLarge: GoogleFonts.spaceGrotesk(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.bgPrimary,
        letterSpacing: 0.5,
      ),
    ),
  );
}
