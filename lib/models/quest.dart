import 'dart:convert';

/// Görev metrikleri (oyun içinde tetiklenir).
enum QuestMetric {
  placeBlocks,    // X taş yerleştir
  clearLines,     // X sıra/sütun temizle
  scorePoints,    // X puana ulaş (tek oyunda)
  comboCount,     // X kombo yap
  playGames,      // X oyun oyna
  watchAds,       // X ödüllü reklam izle
  spendCoins,     // X coin harca
  finishAdventure, // X macera level'i bitir
  defeatBoss,     // X boss yen
  loginDays,      // X gün giriş yap
  spinWheel,      // X kez şans çarkı çevir
  buyShopItem,    // X kez mağaza alımı
}

extension QuestMetricX on QuestMetric {
  String get id => name;
  String get title {
    switch (this) {
      case QuestMetric.placeBlocks: return 'Blok yerleştir';
      case QuestMetric.clearLines: return 'Sıra/sütun temizle';
      case QuestMetric.scorePoints: return 'Skor yap';
      case QuestMetric.comboCount: return 'Kombo zinciri yap';
      case QuestMetric.playGames: return 'Oyun oyna';
      case QuestMetric.watchAds: return 'Reklam izle';
      case QuestMetric.spendCoins: return 'Coin harca';
      case QuestMetric.finishAdventure: return 'Macera bölümü bitir';
      case QuestMetric.defeatBoss: return 'Boss yen';
      case QuestMetric.loginDays: return 'Üst üste gir';
      case QuestMetric.spinWheel: return 'Şans çarkı çevir';
      case QuestMetric.buyShopItem: return 'Mağazadan alışveriş yap';
    }
  }
}

/// Tek bir görev.
class Quest {
  final String id;
  final QuestMetric metric;
  final int target;
  final int rewardCoins;
  final int rewardGems;
  final int rewardSeasonXp;
  final bool weekly;
  int progress;
  bool claimed;

  Quest({
    required this.id,
    required this.metric,
    required this.target,
    required this.rewardCoins,
    required this.rewardGems,
    required this.rewardSeasonXp,
    this.weekly = false,
    this.progress = 0,
    this.claimed = false,
  });

  bool get isComplete => progress >= target;
  double get progressPercent => (progress / target).clamp(0, 1);

  String get title => '${metric.title}: $target';
  String get description {
    switch (metric) {
      case QuestMetric.placeBlocks: return '$target taş yerleştir';
      case QuestMetric.clearLines: return '$target sıra/sütun temizle';
      case QuestMetric.scorePoints: return 'Tek oyunda $target puan yap';
      case QuestMetric.comboCount: return '$target kombo zinciri yap';
      case QuestMetric.playGames: return '$target oyun oyna';
      case QuestMetric.watchAds: return '$target ödüllü reklam izle';
      case QuestMetric.spendCoins: return '$target coin harca';
      case QuestMetric.finishAdventure: return 'Macerada $target bölüm bitir';
      case QuestMetric.defeatBoss: return '$target boss yen';
      case QuestMetric.loginDays: return '$target gün üst üste oyuna gir';
      case QuestMetric.spinWheel: return 'Şans çarkını $target kez çevir';
      case QuestMetric.buyShopItem: return 'Mağazadan $target ürün al';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'metric': metric.name, 'target': target,
    'rewardCoins': rewardCoins, 'rewardGems': rewardGems, 'rewardSeasonXp': rewardSeasonXp,
    'weekly': weekly, 'progress': progress, 'claimed': claimed,
  };

  static Quest fromJson(Map<String, dynamic> j) => Quest(
    id: j['id'] as String,
    metric: QuestMetric.values.firstWhere((m) => m.name == j['metric']),
    target: j['target'] as int,
    rewardCoins: j['rewardCoins'] as int,
    rewardGems: j['rewardGems'] as int,
    rewardSeasonXp: j['rewardSeasonXp'] as int,
    weekly: j['weekly'] as bool? ?? false,
    progress: j['progress'] as int? ?? 0,
    claimed: j['claimed'] as bool? ?? false,
  );

  static String encodeList(List<Quest> list) =>
      jsonEncode(list.map((q) => q.toJson()).toList());

  static List<Quest> decodeList(String s) {
    if (s.isEmpty) return [];
    try {
      final raw = jsonDecode(s) as List;
      return raw.map((e) => Quest.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }
}
