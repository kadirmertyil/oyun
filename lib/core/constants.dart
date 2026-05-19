/// Oyun sabitleri
class GameConstants {
  GameConstants._();

  static const int boardSize = 8;             // 8x8 tahta
  static const int trayShapeCount = 3;        // Tepside aynı anda 3 parça
  static const int linePoints = 100;          // Bir satır/sütun temizleme puanı
  static const int squarePoints = 150;        // 3x3 kare temizleme puanı
  static const int placePointPerCell = 5;     // Her hücre yerleşimi puanı
  static const double comboMultiplier = 1.5;  // Her zincir +0.5x

  static const int dailyRewardCount = 7;      // 7 günlük ödül zinciri
}

/// Oyuncu durumlarını ve achievement koşullarını anahtarla
class AchievementKeys {
  AchievementKeys._();

  static const String firstClear = 'first_clear';
  static const String combo3 = 'combo_3';
  static const String combo5 = 'combo_5';
  static const String score1k = 'score_1k';
  static const String score5k = 'score_5k';
  static const String score10k = 'score_10k';
  static const String play10games = 'play_10';
  static const String play50games = 'play_50';
  static const String streak3 = 'streak_3';
  static const String streak7 = 'streak_7';
  static const String firstPurchase = 'first_purchase';

  static const List<String> all = [
    firstClear, combo3, combo5,
    score1k, score5k, score10k,
    play10games, play50games,
    streak3, streak7, firstPurchase,
  ];
}
