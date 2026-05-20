import 'package:flutter/material.dart';

/// Genel oyun sabitleri.
class GameConstants {
  GameConstants._();

  static const int boardSize = 8;
  static const int trayShapeCount = 3;
  static const int linePoints = 100;
  static const int squarePoints = 150;
  static const int placePointPerCell = 5;
  static const double comboMultiplier = 1.5;

  static const int dailyRewardCount = 7;
  static const int weeklyChallengeReward = 1000;
  static const int adventureChapterCount = 10;
  static const int adventureLevelsPerChapter = 20; // 200 toplam level
  static const int battlePassTierCount = 100;
  static const Duration seasonDuration = Duration(days: 30);
  static const int luckyWheelDailyFreeSpins = 1;
  static const int luckyWheelGemSpinCost = 20;
  static const int luckyWheelAdSpinDailyMax = 3;

  // Time attack
  static const Duration timeAttackDuration = Duration(seconds: 90);

  // Boss
  static const int bossBaseHp = 5000;

  // Tutorial
  static const String tutorialKey = 'tutorial_completed_v2';
}

/// Achievement anahtarları (storage'da Set<String>).
class AchievementKeys {
  AchievementKeys._();

  static const String firstClear = 'first_clear';
  static const String combo3 = 'combo_3';
  static const String combo5 = 'combo_5';
  static const String combo7 = 'combo_7';
  static const String combo10 = 'combo_10';
  static const String score1k = 'score_1k';
  static const String score5k = 'score_5k';
  static const String score10k = 'score_10k';
  static const String score25k = 'score_25k';
  static const String score50k = 'score_50k';
  static const String score100k = 'score_100k';
  static const String play10games = 'play_10';
  static const String play50games = 'play_50';
  static const String play100games = 'play_100';
  static const String play500games = 'play_500';
  static const String streak3 = 'streak_3';
  static const String streak7 = 'streak_7';
  static const String streak14 = 'streak_14';
  static const String streak30 = 'streak_30';
  static const String firstPurchase = 'first_purchase';
  static const String firstAdventure = 'adventure_first_clear';
  static const String adventure50 = 'adventure_50';
  static const String adventure100 = 'adventure_100';
  static const String adventureAll = 'adventure_all';
  static const String firstBossKill = 'boss_first';
  static const String boss10Kill = 'boss_10';
  static const String firstSpinWin = 'wheel_first_win';
  static const String battlePassMax = 'battle_pass_max';
  static const String allSkins = 'all_skins';
  static const String allCharacters = 'all_chars';
  static const String level10 = 'profile_lvl_10';
  static const String level25 = 'profile_lvl_25';
  static const String level50 = 'profile_lvl_50';
  static const String level100 = 'profile_lvl_100';
  static const String quest100 = 'quest_100';
  static const String shareGame = 'share_game';

  static const List<String> all = [
    firstClear, combo3, combo5, combo7, combo10,
    score1k, score5k, score10k, score25k, score50k, score100k,
    play10games, play50games, play100games, play500games,
    streak3, streak7, streak14, streak30,
    firstPurchase, firstAdventure, adventure50, adventure100, adventureAll,
    firstBossKill, boss10Kill, firstSpinWin, battlePassMax,
    allSkins, allCharacters,
    level10, level25, level50, level100,
    quest100, shareGame,
  ];
}

/// Oyun modu enum.
enum GameMode {
  classic,
  adventure,
  timeAttack,
  zen,
  daily,
  bossBattle,
}

extension GameModeX on GameMode {
  String get id => name;
  String get title {
    switch (this) {
      case GameMode.classic: return 'Klasik';
      case GameMode.adventure: return 'Macera';
      case GameMode.timeAttack: return 'Zamana Karşı';
      case GameMode.zen: return 'Zen Modu';
      case GameMode.daily: return 'Günlük Meydan Okuma';
      case GameMode.bossBattle: return 'Boss Savaşı';
    }
  }
  String get subtitle {
    switch (this) {
      case GameMode.classic: return 'Sonsuz, klasik oyun deneyimi';
      case GameMode.adventure: return '200 seviyede destansı yolculuk';
      case GameMode.timeAttack: return '90 saniye, en yüksek skor';
      case GameMode.zen: return 'Süresiz ve baskısız';
      case GameMode.daily: return 'Tüm dünya aynı tahta';
      case GameMode.bossBattle: return 'Devleri devirip ödül kap';
    }
  }
  IconData get icon {
    switch (this) {
      case GameMode.classic: return Icons.grid_view_rounded;
      case GameMode.adventure: return Icons.terrain_rounded;
      case GameMode.timeAttack: return Icons.timer_rounded;
      case GameMode.zen: return Icons.spa_rounded;
      case GameMode.daily: return Icons.event_rounded;
      case GameMode.bossBattle: return Icons.shield_rounded;
    }
  }
}

/// Power-up türleri (envanter ve UI için).
enum PowerUpType { bomb, lineClear, shuffle, undo, hammer, swap, freeze, rainbow, magnet }

extension PowerUpTypeX on PowerUpType {
  String get id => name;
  String get title {
    switch (this) {
      case PowerUpType.bomb: return 'Bomba';
      case PowerUpType.lineClear: return 'Sıra Sil';
      case PowerUpType.shuffle: return 'Karıştır';
      case PowerUpType.undo: return 'Geri Al';
      case PowerUpType.hammer: return 'Çekiç';
      case PowerUpType.swap: return 'Takas';
      case PowerUpType.freeze: return 'Dondur';
      case PowerUpType.rainbow: return 'Gökkuşağı';
      case PowerUpType.magnet: return 'Mıknatıs';
    }
  }
  IconData get icon {
    switch (this) {
      case PowerUpType.bomb: return Icons.bolt_rounded;
      case PowerUpType.lineClear: return Icons.cleaning_services_rounded;
      case PowerUpType.shuffle: return Icons.shuffle_rounded;
      case PowerUpType.undo: return Icons.undo_rounded;
      case PowerUpType.hammer: return Icons.build_rounded;
      case PowerUpType.swap: return Icons.swap_horiz_rounded;
      case PowerUpType.freeze: return Icons.ac_unit_rounded;
      case PowerUpType.rainbow: return Icons.gradient_rounded;
      case PowerUpType.magnet: return Icons.adjust_rounded;
    }
  }
  int get coinCost {
    switch (this) {
      case PowerUpType.bomb: return 80;
      case PowerUpType.lineClear: return 60;
      case PowerUpType.shuffle: return 40;
      case PowerUpType.undo: return 50;
      case PowerUpType.hammer: return 70;
      case PowerUpType.swap: return 90;
      case PowerUpType.freeze: return 100;
      case PowerUpType.rainbow: return 120;
      case PowerUpType.magnet: return 110;
    }
  }
  int get gemCost => (coinCost / 10).ceil();
}
