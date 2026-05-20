// ============================================================================
// NEXORA - Cosmic Neon Theme
// ============================================================================
import 'package:flutter/material.dart';

class NexoraColors {
  NexoraColors._();

  // Background gradient stops (deep cosmic) ----------------------------------
  static const Color bgTop = Color(0xFF0A0420);
  static const Color bgMid = Color(0xFF1A0B3D);
  static const Color bgBot = Color(0xFF2D0F4A);

  // UI panels / surfaces ------------------------------------------------------
  static const Color surface = Color(0xFF180A35);
  static const Color surfaceLight = Color(0xFF26134F);
  static const Color border = Color(0xFF3D1F70);

  // Accents -------------------------------------------------------------------
  static const Color accent = Color(0xFF00E5FF); // cyan glow
  static const Color accentAlt = Color(0xFFFF2DAA); // magenta glow
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB8A8E0);

  // Gem colors (5 distinct, vibrant, accessible) -----------------------------
  static const List<Color> gemColors = <Color>[
    Color(0xFF00E5FF), // 0 - cyan
    Color(0xFFFF2DAA), // 1 - magenta
    Color(0xFFFFD600), // 2 - amber
    Color(0xFF1AFF8C), // 3 - mint
    Color(0xFFFF6B3D), // 4 - coral
  ];

  // NOVA gem color (special)
  static const Color novaCore = Color(0xFFFFFFFF);
  static const Color novaGlow = Color(0xFFFFEB3B);

  // Gradient helpers ---------------------------------------------------------
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[bgTop, bgMid, bgBot],
    stops: <double>[0.0, 0.5, 1.0],
  );

  static LinearGradient gemGradient(int colorIndex) {
    final Color base = gemColors[colorIndex % gemColors.length];
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color.lerp(base, Colors.white, 0.45)!,
        base,
        Color.lerp(base, Colors.black, 0.35)!,
      ],
      stops: const <double>[0.0, 0.55, 1.0],
    );
  }
}

class NexoraTheme {
  NexoraTheme._();

  static ThemeData build() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: NexoraColors.bgTop,
      colorScheme: const ColorScheme.dark(
        primary: NexoraColors.accent,
        secondary: NexoraColors.accentAlt,
        surface: NexoraColors.surface,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        onSurface: NexoraColors.textPrimary,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'monospace',
          fontWeight: FontWeight.w900,
          letterSpacing: 6,
          color: NexoraColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          color: NexoraColors.textPrimary,
        ),
        bodyMedium: TextStyle(color: NexoraColors.textSecondary),
        labelLarge: TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          color: NexoraColors.textPrimary,
        ),
      ),
    );
  }
}
