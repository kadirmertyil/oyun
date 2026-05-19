import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // Ana palet — modern, neon tonlu, gece-modu öncelikli
  static const Color bg            = Color(0xFF0E0B26);
  static const Color bgDeep        = Color(0xFF080517);
  static const Color panel         = Color(0xFF1A1538);
  static const Color panelLight    = Color(0xFF251D52);
  static const Color accent        = Color(0xFF7B5CFF);   // mor
  static const Color accent2       = Color(0xFFFF4D9D);   // pembe-magenta
  static const Color gold          = Color(0xFFFFD24A);   // coin
  static const Color success       = Color(0xFF35E0A1);
  static const Color danger        = Color(0xFFFF5C5C);
  static const Color textHi        = Color(0xFFFFFFFF);
  static const Color textMed       = Color(0xFFB7B0DA);
  static const Color textLow       = Color(0xFF7C76A6);

  static const List<Color> blockPalette = [
    Color(0xFF7B5CFF),
    Color(0xFFFF4D9D),
    Color(0xFFFFD24A),
    Color(0xFF35E0A1),
    Color(0xFF49B8FF),
    Color(0xFFFF8B3D),
    Color(0xFFE5A0FF),
    Color(0xFF9CFFB1),
  ];
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.accent2,
        surface: AppColors.panel,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).copyWith(
        displayLarge: GoogleFonts.poppins(
          fontWeight: FontWeight.w800, color: AppColors.textHi, letterSpacing: -0.5,
        ),
        headlineSmall: GoogleFonts.poppins(
          fontWeight: FontWeight.w700, color: AppColors.textHi,
        ),
        bodyMedium: GoogleFonts.poppins(color: AppColors.textMed),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.textHi),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.textHi,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }

  static BoxDecoration get panelDecoration => BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [AppColors.panel, AppColors.panelLight],
    ),
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: Colors.white.withOpacity(0.06)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.35),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ],
  );

  static BoxDecoration get backgroundGradient => const BoxDecoration(
    gradient: RadialGradient(
      center: Alignment.topCenter,
      radius: 1.2,
      colors: [Color(0xFF1B1338), AppColors.bg, AppColors.bgDeep],
      stops: [0.0, 0.6, 1.0],
    ),
  );
}
