import 'dart:convert';
import 'dart:math';

/// Lokal leaderboard girdisi.
class LeaderboardEntry {
  final String name;
  final int score;
  final int level;
  final String avatarId;
  final int millisecondsSinceEpoch;

  const LeaderboardEntry({
    required this.name,
    required this.score,
    required this.level,
    required this.avatarId,
    required this.millisecondsSinceEpoch,
  });

  Map<String, dynamic> toJson() => {
    'name': name, 'score': score, 'level': level,
    'avatarId': avatarId, 'ts': millisecondsSinceEpoch,
  };

  static LeaderboardEntry fromJson(Map<String, dynamic> j) => LeaderboardEntry(
    name: j['name'] as String,
    score: j['score'] as int,
    level: j['level'] as int? ?? 1,
    avatarId: j['avatarId'] as String? ?? 'avatar_default',
    millisecondsSinceEpoch: j['ts'] as int? ?? 0,
  );

  static String encodeList(List<LeaderboardEntry> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<LeaderboardEntry> decodeList(String s) {
    if (s.isEmpty) return [];
    try {
      final raw = jsonDecode(s) as List;
      return raw.map((e) => LeaderboardEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }
}

/// Sahte global leaderboard üretir (bot oyuncular).
class BotLeaderboard {
  BotLeaderboard._();

  static const _names = [
    'Aslan', 'Yıldız', 'Elif', 'Mert', 'Beren', 'Cem', 'Defne', 'Ekin',
    'Ferda', 'Gökhan', 'Hira', 'Irmak', 'Jasmin', 'Kaan', 'Leyla', 'Murat',
    'Naz', 'Ozan', 'Pelin', 'Ruzgar', 'Selim', 'Tuğçe', 'Umut', 'Veli',
    'Yağmur', 'Zeynep', 'Atlas', 'Buse', 'Ceren', 'Doruk', 'Emre', 'Fulya',
    'PixelMaster', 'BlockKing', 'NeonRider', 'GalaxyQueen', 'Phoenix99',
    'DragonHeart', 'IceWizard', 'StormCaller', 'ShadowBlade', 'CrystalGuard',
  ];
  static const _avatars = [
    'avatar_default', 'avatar_warrior', 'avatar_mage', 'avatar_dragon',
    'avatar_alien', 'avatar_robot', 'avatar_panda', 'avatar_pirate',
    'avatar_ghost', 'avatar_king', 'avatar_queen', 'avatar_ninja',
  ];

  /// Verilen seed'e göre deterministic 50 oyuncu üret.
  static List<LeaderboardEntry> generate({required int seed, required int yourScore}) {
    final r = Random(seed);
    final list = <LeaderboardEntry>[];
    for (int i = 0; i < 50; i++) {
      // Skor dağılımı: top oyuncular yüksek, tail düşük
      final base = max(yourScore, 1000);
      final spread = (base * (1.5 + r.nextDouble() * 1.5)).toInt();
      final score = (base + r.nextInt(spread) - r.nextInt(spread ~/ 3)).clamp(100, 1000000);
      list.add(LeaderboardEntry(
        name: _names[r.nextInt(_names.length)],
        score: score,
        level: 1 + r.nextInt(80),
        avatarId: _avatars[r.nextInt(_avatars.length)],
        millisecondsSinceEpoch: DateTime.now().millisecondsSinceEpoch - r.nextInt(7 * 24 * 3600 * 1000),
      ));
    }
    list.sort((a, b) => b.score.compareTo(a.score));
    return list;
  }
}
