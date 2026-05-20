import 'package:flutter/foundation.dart';

import '../models/leaderboard.dart';
import '../models/player_data.dart';
import 'storage_service.dart';

/// Lokal leaderboard yönetimi (Top 10 yüksek skorlar) +
/// "global leaderboard" simulasyonu (bot oyuncular).
class LeaderboardService extends ChangeNotifier {
  LeaderboardService({required this.storage, required this.playerData}) {
    _load();
  }

  final StorageService storage;
  final PlayerData playerData;

  List<LeaderboardEntry> _local = [];
  List<LeaderboardEntry> _global = [];

  List<LeaderboardEntry> get local => _local;
  List<LeaderboardEntry> get global => _global;

  void _load() {
    _local = LeaderboardEntry.decodeList(storage.getString(StorageService.kLeaderboardLocal));
    refreshGlobal();
  }

  Future<void> submitScore(int score) async {
    final entry = LeaderboardEntry(
      name: playerData.playerName,
      score: score,
      level: playerData.level,
      avatarId: playerData.selectedAvatar,
      millisecondsSinceEpoch: DateTime.now().millisecondsSinceEpoch,
    );
    _local.add(entry);
    _local.sort((a, b) => b.score.compareTo(a.score));
    if (_local.length > 30) _local = _local.sublist(0, 30);
    await storage.setString(StorageService.kLeaderboardLocal, LeaderboardEntry.encodeList(_local));
    refreshGlobal();
    notifyListeners();
  }

  /// Sahte global leaderboard — günlük seed ile deterministic.
  void refreshGlobal() {
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;
    _global = BotLeaderboard.generate(seed: seed, yourScore: playerData.highScore);
    // Oyuncuyu listeye ekle
    if (playerData.highScore > 0) {
      _global.add(LeaderboardEntry(
        name: playerData.playerName,
        score: playerData.highScore,
        level: playerData.level,
        avatarId: playerData.selectedAvatar,
        millisecondsSinceEpoch: DateTime.now().millisecondsSinceEpoch,
      ));
      _global.sort((a, b) => b.score.compareTo(a.score));
    }
  }

  int rankOfPlayer() {
    for (int i = 0; i < _global.length; i++) {
      if (_global[i].name == playerData.playerName) return i + 1;
    }
    return _global.length + 1;
  }
}
