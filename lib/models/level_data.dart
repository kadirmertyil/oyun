import 'package:flutter/foundation.dart';

/// Macera bölümü için hedef türü.
enum LevelGoal {
  reachScore,        // X puana ulaş
  clearLines,        // X sıra temizle
  placeBlocks,       // X taş yerleştir
  comboTarget,       // X kombo yap
  surviveBlocks,     // X taş yerleştir, oyun bitmeden tut
}

@immutable
class LevelData {
  final int id;          // 1..200
  final int chapter;     // 1..10
  final int chapterIndex; // 1..20
  final LevelGoal goal;
  final int target;
  final int? movesLimit; // null = sınırsız
  final int? timeLimitSec; // null = sınırsız
  final int rewardCoins;
  final int rewardGems;
  final String hint;

  const LevelData({
    required this.id,
    required this.chapter,
    required this.chapterIndex,
    required this.goal,
    required this.target,
    this.movesLimit,
    this.timeLimitSec,
    required this.rewardCoins,
    required this.rewardGems,
    this.hint = '',
  });

  String get title => 'Bölüm $chapter • Seviye $chapterIndex';
  String get goalDescription {
    switch (goal) {
      case LevelGoal.reachScore: return '$target puana ulaş';
      case LevelGoal.clearLines: return '$target sıra temizle';
      case LevelGoal.placeBlocks: return '$target taş yerleştir';
      case LevelGoal.comboTarget: return '$target kombo yap';
      case LevelGoal.surviveBlocks: return '$target taş hayatta kal';
    }
  }
}

class LevelCatalog {
  LevelCatalog._();

  /// 200 seviye prosedürel olarak üretilir — gittikçe zorlaşır.
  static final List<LevelData> all = _generate();

  static List<LevelData> _generate() {
    final list = <LevelData>[];
    int id = 1;
    for (int ch = 1; ch <= 10; ch++) {
      for (int ix = 1; ix <= 20; ix++) {
        final difficulty = (ch - 1) * 20 + ix; // 1..200
        final goal = _goalFor(id, ch, ix);
        final target = _targetFor(goal, difficulty);
        final movesLimit = ix % 5 == 0 ? null : (15 + ch * 4 + ix);
        final timeLimit = ix % 7 == 0 ? (60 + ch * 10) : null;
        final coins = 50 + difficulty * 5;
        final gems = ix % 5 == 0 ? 5 + ch : 1;
        list.add(LevelData(
          id: id, chapter: ch, chapterIndex: ix,
          goal: goal, target: target,
          movesLimit: movesLimit, timeLimitSec: timeLimit,
          rewardCoins: coins, rewardGems: gems,
          hint: _hintFor(goal),
        ));
        id += 1;
      }
    }
    return list;
  }

  static LevelGoal _goalFor(int id, int ch, int ix) {
    final pattern = id % 5;
    switch (pattern) {
      case 0: return LevelGoal.comboTarget;
      case 1: return LevelGoal.reachScore;
      case 2: return LevelGoal.clearLines;
      case 3: return LevelGoal.placeBlocks;
      case 4: return LevelGoal.surviveBlocks;
      default: return LevelGoal.reachScore;
    }
  }

  static int _targetFor(LevelGoal g, int d) {
    switch (g) {
      case LevelGoal.reachScore:
        return 500 + d * 80;
      case LevelGoal.clearLines:
        return 3 + (d ~/ 20);
      case LevelGoal.placeBlocks:
        return 8 + (d ~/ 10);
      case LevelGoal.comboTarget:
        return 2 + (d ~/ 40);
      case LevelGoal.surviveBlocks:
        return 12 + (d ~/ 12);
    }
  }

  static String _hintFor(LevelGoal g) {
    switch (g) {
      case LevelGoal.reachScore: return 'Komboları zincirleyerek skor topla.';
      case LevelGoal.clearLines: return 'Sıra ve sütunları doldurmaya odaklan.';
      case LevelGoal.placeBlocks: return 'Hızlı yerleştir, alanı boşaltma.';
      case LevelGoal.comboTarget: return 'Üst üste temizlikle kombo zinciri kur.';
      case LevelGoal.surviveBlocks: return 'Tahtayı doldurmadan ilerle.';
    }
  }

  static LevelData? byId(int id) {
    if (id < 1 || id > all.length) return null;
    return all[id - 1];
  }

  static int totalLevels() => all.length;

  /// Bölüm başlıkları
  static const List<String> chapterTitles = [
    'Mor Vadi', 'Aurora Tepeleri', 'Neon Şehir', 'Galaksi Kıyısı',
    'Kristal Mağara', 'Ateş Çölü', 'Buz Ovası', 'Sakura Bahçesi',
    'Kraliyet Kulesi', 'Sonsuz Boşluk',
  ];
  static const List<String> chapterDescriptions = [
    'Yolculuk başlıyor — basit görevlerle ısın.',
    'Yumuşak rüzgârlar, beyaz tepeler.',
    'Lazer ışıkları arasında ritim tut.',
    'Yıldızların ışığında yolunu bul.',
    'Kristaller patlat, yansımalarla oyna.',
    'Sıcak rüzgârlar, yanan komboların.',
    'Buzları kır, hızla ilerle.',
    'Çiçekler açar, kombolar dansta.',
    'Kraliyet için zafer kazan.',
    'En zorlu yolculuk seni bekliyor.',
  ];
}
