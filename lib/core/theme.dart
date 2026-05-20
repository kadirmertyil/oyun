import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // Ana palet — modern, neon tonlu, gece-modu öncelikli
  static const Color bg            = Color(0xFF0E0B26);
  static const Color bgDeep        = Color(0xFF080517);
  static const Color panel         = Color(0xFF1A1538);
  static const Color panelLight    = Color(0xFF251D52);
  static const Color accent        = Color(0xFF7B5CFF);
  static const Color accent2       = Color(0xFFFF4D9D);
  static const Color gold          = Color(0xFFFFD24A);
  static const Color gem           = Color(0xFF49E0FF);
  static const Color success       = Color(0xFF35E0A1);
  static const Color danger        = Color(0xFFFF5C5C);
  static const Color warning       = Color(0xFFFF8B3D);
  static const Color textHi        = Color(0xFFFFFFFF);
  static const Color textMed       = Color(0xFFB7B0DA);
  static const Color textLow       = Color(0xFF7C76A6);

  static const List<Color> blockPalette = [
    Color(0xFF7B5CFF), Color(0xFFFF4D9D), Color(0xFFFFD24A), Color(0xFF35E0A1),
    Color(0xFF49B8FF), Color(0xFFFF8B3D), Color(0xFFE5A0FF), Color(0xFF9CFFB1),
  ];

  /// Skin/themePalette veri tabanından dinamik renk seti.
  static List<Color> paletteFor(String paletteId) {
    return SkinCatalog.byId(paletteId)?.palette ?? blockPalette;
  }
}

/// Görsel skin paleti — kullanıcı dilerse içeriden seçer.
class SkinPalette {
  final String id;
  final String name;
  final String desc;
  final List<Color> palette;
  final int priceCoins;
  final int priceGems;
  final bool premium;
  final IconData icon;

  const SkinPalette({
    required this.id, required this.name, required this.desc,
    required this.palette,
    this.priceCoins = 0, this.priceGems = 0,
    this.premium = false, this.icon = Icons.palette_rounded,
  });
}

class SkinCatalog {
  SkinCatalog._();

  static const List<SkinPalette> all = [
    SkinPalette(id: 'default', name: 'Klasik', desc: 'Renkli ve canlı', palette: AppColors.blockPalette),
    SkinPalette(id: 'neon', name: 'Neon Şehir', desc: 'Cyberpunk neon ışıklar',
        palette: [Color(0xFFFF1B6B), Color(0xFF45CAFF), Color(0xFFFFEE00), Color(0xFF00FFA8), Color(0xFFFF7A00), Color(0xFFB400FF), Color(0xFF00B8FF), Color(0xFFFF36A0)],
        priceCoins: 1500),
    SkinPalette(id: 'pastel', name: 'Pastel Rüya', desc: 'Yumuşak pastel tonlar',
        palette: [Color(0xFFFFB5A7), Color(0xFFFCD5CE), Color(0xFFF8EDEB), Color(0xFFD8E2DC), Color(0xFFFFD7BA), Color(0xFFB7E4C7), Color(0xFFCDB4DB), Color(0xFFFFC8DD)],
        priceCoins: 1500),
    SkinPalette(id: 'galaxy', name: 'Galaksi', desc: 'Yıldızlar arası palet',
        palette: [Color(0xFF240046), Color(0xFF3C096C), Color(0xFF5A189A), Color(0xFF7B2CBF), Color(0xFF9D4EDD), Color(0xFFC77DFF), Color(0xFFE0AAFF), Color(0xFFFFD60A)],
        priceCoins: 2500, premium: true),
    SkinPalette(id: 'ocean', name: 'Okyanus', desc: 'Derin denizin tonları',
        palette: [Color(0xFF03045E), Color(0xFF023E8A), Color(0xFF0077B6), Color(0xFF0096C7), Color(0xFF00B4D8), Color(0xFF48CAE4), Color(0xFF90E0EF), Color(0xFFADE8F4)],
        priceCoins: 2000),
    SkinPalette(id: 'sunset', name: 'Gün Batımı', desc: 'Sıcak gradyanlar',
        palette: [Color(0xFF590D22), Color(0xFF800F2F), Color(0xFFA4133C), Color(0xFFC9184A), Color(0xFFFF4D6D), Color(0xFFFF758F), Color(0xFFFF8FA3), Color(0xFFFFB3C1)],
        priceCoins: 2000),
    SkinPalette(id: 'aurora', name: 'Aurora', desc: 'Kuzey ışıkları',
        palette: [Color(0xFF7400B8), Color(0xFF6930C3), Color(0xFF5E60CE), Color(0xFF5390D9), Color(0xFF4EA8DE), Color(0xFF48BFE3), Color(0xFF56CFE1), Color(0xFF80FFDB)],
        priceCoins: 3000, premium: true),
    SkinPalette(id: 'gold', name: 'Altın Çağ', desc: 'VIP altın seti',
        palette: [Color(0xFFFFD700), Color(0xFFFFC300), Color(0xFFFFB000), Color(0xFFFF9E00), Color(0xFFFF8500), Color(0xFFFFB627), Color(0xFFFCBF49), Color(0xFFEAE2B7)],
        priceGems: 250, premium: true),
    SkinPalette(id: 'jade', name: 'Yeşim', desc: 'Antik yeşim taşı',
        palette: [Color(0xFF1B4332), Color(0xFF2D6A4F), Color(0xFF40916C), Color(0xFF52B788), Color(0xFF74C69D), Color(0xFF95D5B2), Color(0xFFB7E4C7), Color(0xFFD8F3DC)],
        priceCoins: 1800),
    SkinPalette(id: 'fire', name: 'Ejderha Ateşi', desc: 'Ateş ve duman',
        palette: [Color(0xFFFF0000), Color(0xFFFF4500), Color(0xFFFF6347), Color(0xFFFF7F50), Color(0xFFFFA500), Color(0xFFFFD700), Color(0xFFFFE4B5), Color(0xFFFFEFD5)],
        priceCoins: 2200),
    SkinPalette(id: 'ice', name: 'Buz Diyarı', desc: 'Kristal buzul',
        palette: [Color(0xFF03045E), Color(0xFF0096C7), Color(0xFF48CAE4), Color(0xFF90E0EF), Color(0xFFCAF0F8), Color(0xFFE0F7FA), Color(0xFFB2EBF2), Color(0xFF80DEEA)],
        priceCoins: 1800),
    SkinPalette(id: 'cherry', name: 'Sakura', desc: 'Japon kiraz çiçeği',
        palette: [Color(0xFFFFC2D1), Color(0xFFFFB3C6), Color(0xFFFF8FA3), Color(0xFFFF758F), Color(0xFFFF4D6D), Color(0xFFC9184A), Color(0xFFA4133C), Color(0xFF800F2F)],
        priceCoins: 2000),
    SkinPalette(id: 'forest', name: 'Mistik Orman', desc: 'Ormanın yeşilleri',
        palette: [Color(0xFF081C15), Color(0xFF1B4332), Color(0xFF2D6A4F), Color(0xFF40916C), Color(0xFF52B788), Color(0xFF74C69D), Color(0xFF95D5B2), Color(0xFFB7E4C7)],
        priceCoins: 1500),
    SkinPalette(id: 'rainbow', name: 'Gökkuşağı', desc: 'Tüm renkler',
        palette: [Color(0xFFE63946), Color(0xFFF77F00), Color(0xFFFCBF49), Color(0xFF06D6A0), Color(0xFF00B4D8), Color(0xFF7209B7), Color(0xFFB5179E), Color(0xFFF15BB5)],
        priceGems: 400, premium: true),
    SkinPalette(id: 'matrix', name: 'Matrix', desc: 'Yeşil dijital yağmur',
        palette: [Color(0xFF003B00), Color(0xFF005500), Color(0xFF008F11), Color(0xFF00BB00), Color(0xFF00FF41), Color(0xFF39FF14), Color(0xFF7FFF00), Color(0xFFCCFF00)],
        priceGems: 300, premium: true),
    SkinPalette(id: 'royal', name: 'Kraliyet', desc: 'Lüks mor & altın',
        palette: [Color(0xFF240046), Color(0xFF3C096C), Color(0xFF5A189A), Color(0xFFFFD700), Color(0xFFFFC300), Color(0xFF7B2CBF), Color(0xFF9D4EDD), Color(0xFFFFB000)],
        priceGems: 350, premium: true),
    SkinPalette(id: 'desert', name: 'Çöl', desc: 'Sahara tonları',
        palette: [Color(0xFF6F1D1B), Color(0xFFBB9457), Color(0xFFC68B59), Color(0xFFE3B23C), Color(0xFFEDC9AF), Color(0xFFD4A276), Color(0xFFB08968), Color(0xFF9C6644)],
        priceCoins: 1700),
    SkinPalette(id: 'candy', name: 'Şeker', desc: 'Tatlı renkler',
        palette: [Color(0xFFFFB6C1), Color(0xFFFFC0CB), Color(0xFFFFD1DC), Color(0xFFFFE4E1), Color(0xFFFADADD), Color(0xFFF8C8DC), Color(0xFFE0BBE4), Color(0xFFFFC8DD)],
        priceCoins: 1600),
    SkinPalette(id: 'midnight', name: 'Gece Yarısı', desc: 'Karanlık ve sis',
        palette: [Color(0xFF03071E), Color(0xFF0F1A33), Color(0xFF1B263B), Color(0xFF2A2D34), Color(0xFF3A506B), Color(0xFF5BC0BE), Color(0xFF6FFFE9), Color(0xFFC8C8C8)],
        priceCoins: 2200),
    SkinPalette(id: 'mono', name: 'Monokrom', desc: 'Yalın gri tonlar',
        palette: [Color(0xFFE0E0E0), Color(0xFFC2C2C2), Color(0xFFA1A1A1), Color(0xFF7C7C7C), Color(0xFF5C5C5C), Color(0xFF454545), Color(0xFF2C2C2C), Color(0xFF1A1A1A)],
        priceCoins: 1200),
  ];

  static SkinPalette? byId(String id) {
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }
}

/// Arka plan teması (tahta arkası, ekranın gradient'i).
class BoardTheme {
  final String id;
  final String name;
  final List<Color> bgGradient;
  final Color boardBg;
  final int priceCoins;
  final int priceGems;
  final bool premium;

  const BoardTheme({
    required this.id, required this.name,
    required this.bgGradient, required this.boardBg,
    this.priceCoins = 0, this.priceGems = 0, this.premium = false,
  });
}

class BoardThemeCatalog {
  BoardThemeCatalog._();

  static const List<BoardTheme> all = [
    BoardTheme(id: 'default', name: 'Mor Sis',
      bgGradient: [Color(0xFF1B1338), Color(0xFF0E0B26), Color(0xFF080517)],
      boardBg: Color(0xFF080517)),
    BoardTheme(id: 'aurora', name: 'Aurora', priceCoins: 1500,
      bgGradient: [Color(0xFF24243E), Color(0xFF302B63), Color(0xFF0F0C29)],
      boardBg: Color(0xFF0F0C29)),
    BoardTheme(id: 'sunset', name: 'Gün Batımı', priceCoins: 1500,
      bgGradient: [Color(0xFF2C1B47), Color(0xFF8B1E3F), Color(0xFFFF6B35)],
      boardBg: Color(0xFF1A0A1F)),
    BoardTheme(id: 'ocean', name: 'Derin Okyanus', priceCoins: 1800,
      bgGradient: [Color(0xFF000428), Color(0xFF004E92), Color(0xFF003B6F)],
      boardBg: Color(0xFF000814)),
    BoardTheme(id: 'forest', name: 'Sihirli Orman', priceCoins: 1800,
      bgGradient: [Color(0xFF134E5E), Color(0xFF71B280), Color(0xFF0B2027)],
      boardBg: Color(0xFF071A1F)),
    BoardTheme(id: 'space', name: 'Uzay', priceGems: 200, premium: true,
      bgGradient: [Color(0xFF000000), Color(0xFF1A1A2E), Color(0xFF16213E)],
      boardBg: Color(0xFF000000)),
    BoardTheme(id: 'cherry', name: 'Sakura', priceCoins: 2200,
      bgGradient: [Color(0xFF512B58), Color(0xFFE94560), Color(0xFFFFC2D1)],
      boardBg: Color(0xFF2A0A2A)),
    BoardTheme(id: 'royal', name: 'Kraliyet', priceGems: 250, premium: true,
      bgGradient: [Color(0xFF000000), Color(0xFF240046), Color(0xFF7B2CBF)],
      boardBg: Color(0xFF0A0014)),
  ];

  static BoardTheme? byId(String id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return all.first;
  }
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
        displayLarge: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: AppColors.textHi, letterSpacing: -0.5),
        headlineSmall: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: AppColors.textHi),
        bodyMedium: GoogleFonts.poppins(color: AppColors.textMed),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.textHi),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.textHi),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: AppColors.panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 18, offset: const Offset(0, 6))],
  );

  static BoxDecoration get backgroundGradient => const BoxDecoration(
    gradient: RadialGradient(
      center: Alignment.topCenter, radius: 1.2,
      colors: [Color(0xFF1B1338), AppColors.bg, AppColors.bgDeep],
      stops: [0.0, 0.6, 1.0],
    ),
  );

  /// Seçili BoardTheme'a göre dinamik arka plan dekorasyonu üretir.
  static BoxDecoration backgroundFor(String themeId) {
    final theme = BoardThemeCatalog.byId(themeId)!;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: theme.bgGradient,
      ),
    );
  }
}
