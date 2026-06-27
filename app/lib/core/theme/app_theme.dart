import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tokens.dart';

/// Material 3 theme assembled from the SpendFlow tokens. Poppins for display +
/// amounts, Inter for body/UI. Light slate canvas, rounded everything.
class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bgApp,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brandViolet,
        primary: AppColors.brand500,
        secondary: AppColors.brandBlue,
        surface: AppColors.surfaceCard,
        error: AppColors.danger,
        brightness: Brightness.light,
      ).copyWith(
        surfaceContainerHighest: AppColors.surfaceSunken,
        outline: AppColors.borderSubtle,
      ),
    );

    final inter = GoogleFonts.interTextTheme(base.textTheme);

    return base.copyWith(
      textTheme: inter.copyWith(
        // Display + headings use Poppins.
        displayLarge: GoogleFonts.poppins(
            fontSize: 34, fontWeight: FontWeight.w700, color: AppColors.textStrong, letterSpacing: -0.6),
        headlineMedium: GoogleFonts.poppins(
            fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textStrong, letterSpacing: -0.5),
        headlineSmall: GoogleFonts.poppins(
            fontSize: 21, fontWeight: FontWeight.w700, color: AppColors.textStrong, letterSpacing: -0.3),
        titleLarge: GoogleFonts.poppins(
            fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textStrong),
        bodyLarge: GoogleFonts.inter(fontSize: 15, color: AppColors.textBody),
        bodyMedium: GoogleFonts.inter(fontSize: 14, color: AppColors.textBody),
        labelLarge: GoogleFonts.inter(
            fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textStrong),
        bodySmall: GoogleFonts.inter(fontSize: 13, color: AppColors.textMuted),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgApp,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.poppins(
            fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textStrong),
        iconTheme: const IconThemeData(color: AppColors.textStrong),
      ),
      splashFactory: InkRipple.splashFactory,
      dividerTheme: const DividerThemeData(
          color: AppColors.slate100, thickness: 1, space: 1),
    );
  }

  /// Poppins, tabular figures, tight tracking — for money amounts.
  static TextStyle amount({
    double size = 20,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.textStrong,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: -0.02 * size,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
