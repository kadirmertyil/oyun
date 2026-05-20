import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/player_data.dart';
import '../models/quest.dart';
import 'storage_service.dart';

/// Görev sistemi: günlük (3) + haftalık (5) görev üretir, ilerleme tutar.
class QuestService extends ChangeNotifier {
  QuestService({required this.storage, required this.playerData}) {
    _load();
    playerData.addListener(_persist);
  }

  final StorageService storage;
  final PlayerData playerData;

  List<Quest> _daily = [];
  List<Quest> _weekly = [];

  List<Quest> get daily => _daily;
  List<Quest> get weekly => _weekly;

  void _load() {
    _daily = Quest.decodeList(storage.getString(StorageService.kDailyQuestsJson));
    _weekly = Quest.decodeList(storage.getString(StorageService.kWeeklyQuestsJson));
    _maybeRefresh();
  }

  void _maybeRefresh() {
    final now = DateTime.now();
    final today = '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
    final lastDay = storage.getString(StorageService.kQuestsRefreshDay);
    if (today != lastDay || _daily.isEmpty) {
      _daily = _generate(daily: true);
      storage.setString(StorageService.kDailyQuestsJson, Quest.encodeList(_daily));
      storage.setString(StorageService.kQuestsRefreshDay, today);
    }
    // Haftalık her pazartesi
    if (now.weekday == DateTime.monday && _weekly.every((q) => q.claimed) || _weekly.isEmpty) {
      _weekly = _generate(daily: false);
      storage.setString(StorageService.kWeeklyQuestsJson, Quest.encodeList(_weekly));
    }
  }

  List<Quest> _generate({required bool daily}) {
    final r = Random(daily ? DateTime.now().day : DateTime.now().weekOfYear);
    final pool = QuestMetric.values;
    final count = daily ? 3 : 5;
    final list = <Quest>[];
    final used = <QuestMetric>{};
    final uuid = const Uuid();
    while (list.length < count) {
      final m = pool[r.nextInt(pool.length)];
      if (used.contains(m)) continue;
      used.add(m);
      final target = _targetFor(m, daily);
      list.add(Quest(
        id: uuid.v4(),
        metric: m,
        target: target,
        rewardCoins: daily ? 50 + r.nextInt(150) : 250 + r.nextInt(500),
        rewardGems: daily ? r.nextInt(3) : 5 + r.nextInt(10),
        rewardSeasonXp: daily ? 30 + r.nextInt(40) : 100 + r.nextInt(150),
        weekly: !daily,
      ));
    }
    return list;
  }

  int _targetFor(QuestMetric m, bool daily) {
    final mult = daily ? 1 : 5;
    switch (m) {
      case QuestMetric.placeBlocks: return 30 * mult;
      case QuestMetric.clearLines: return 5 * mult;
      case QuestMetric.scorePoints: return 1500 * mult;
      case QuestMetric.comboCount: return 3 * mult;
      case QuestMetric.playGames: return 3 * mult;
      case QuestMetric.watchAds: return 2 * mult;
      case QuestMetric.spendCoins: return 200 * mult;
      case QuestMetric.finishAdventure: return 2 * mult;
      case QuestMetric.defeatBoss: return 1 * mult;
      case QuestMetric.loginDays: return 2 * mult;
      case QuestMetric.spinWheel: return 1 * mult;
      case QuestMetric.buyShopItem: return 1 * mult;
    }
  }

  /// Oyundan gelen olayları görevlere işle.
  void track(String metricId, int amount) {
    bool changed = false;
    for (final q in [..._daily, ..._weekly]) {
      if (q.metric.name == metricId && !q.isComplete) {
        q.progress = (q.progress + amount).clamp(0, q.target);
        changed = true;
      }
    }
    if (changed) {
      _persist();
      notifyListeners();
    }
  }

  Future<void> claim(Quest q) async {
    if (!q.isComplete || q.claimed) return;
    q.claimed = true;
    await playerData.addCoins(q.rewardCoins);
    await playerData.addGems(q.rewardGems);
    await playerData.addSeasonXp(q.rewardSeasonXp);
    await playerData.incrementQuestCompleted();
    _persist();
    notifyListeners();
  }

  void _persist() {
    storage.setString(StorageService.kDailyQuestsJson, Quest.encodeList(_daily));
    storage.setString(StorageService.kWeeklyQuestsJson, Quest.encodeList(_weekly));
  }

  /// Yenilenmeye kalan süre (günlük için).
  Duration timeUntilDailyRefresh() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    return tomorrow.difference(now);
  }
}

extension on DateTime {
  int get weekOfYear {
    final firstJan = DateTime(year, 1, 1);
    final days = difference(firstJan).inDays;
    return ((days + firstJan.weekday) / 7).ceil();
  }
}
