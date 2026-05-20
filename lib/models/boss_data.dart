import 'package:flutter/material.dart';

/// Boss savaşı tanımı — boss'un HP'si var, tahta üzerindeki temizleme ve combolar
/// hasar verir, oyuncu süre/limit içinde HP'yi 0'a indirmelidir.
class BossDef {
  final String id;
  final String name;
  final String desc;
  final int hp;
  final IconData icon;
  final List<Color> gradient;
  final int rewardCoins;
  final int rewardGems;
  final int unlockChapter;

  const BossDef({
    required this.id,
    required this.name,
    required this.desc,
    required this.hp,
    required this.icon,
    required this.gradient,
    required this.rewardCoins,
    required this.rewardGems,
    this.unlockChapter = 1,
  });
}

class BossCatalog {
  BossCatalog._();

  static const List<BossDef> all = [
    BossDef(
      id: 'boss_slime', name: 'Mor Slime',
      desc: 'Yapışkan jöleli devasa slime. Üzerinden geç!',
      hp: 5000,
      icon: Icons.bubble_chart_rounded,
      gradient: [Color(0xFF7B5CFF), Color(0xFFE5A0FF)],
      rewardCoins: 500, rewardGems: 10,
    ),
    BossDef(
      id: 'boss_golem', name: 'Taş Golem',
      desc: 'Kayalardan örülmüş savaşçı.',
      hp: 8000,
      icon: Icons.terrain_rounded,
      gradient: [Color(0xFF6F1D1B), Color(0xFFBB9457)],
      rewardCoins: 800, rewardGems: 15, unlockChapter: 2,
    ),
    BossDef(
      id: 'boss_phoenix', name: 'Anka Kuşu',
      desc: 'Küllerinden doğan kanatlı kuş.',
      hp: 12000,
      icon: Icons.whatshot_rounded,
      gradient: [Color(0xFFFF4500), Color(0xFFFFD700)],
      rewardCoins: 1200, rewardGems: 25, unlockChapter: 3,
    ),
    BossDef(
      id: 'boss_kraken', name: 'Kraken',
      desc: 'Derin denizin sekiz kollu canavarı.',
      hp: 18000,
      icon: Icons.water_rounded,
      gradient: [Color(0xFF023E8A), Color(0xFF48CAE4)],
      rewardCoins: 1800, rewardGems: 40, unlockChapter: 4,
    ),
    BossDef(
      id: 'boss_dragon', name: 'Buz Ejderhası',
      desc: 'Donuk gözleri ve mavi alevleri.',
      hp: 25000,
      icon: Icons.ac_unit_rounded,
      gradient: [Color(0xFF03045E), Color(0xFF90E0EF)],
      rewardCoins: 2500, rewardGems: 60, unlockChapter: 5,
    ),
    BossDef(
      id: 'boss_lich', name: 'Lich Kralı',
      desc: 'Ölü ordularını yöneten karanlık büyücü.',
      hp: 35000,
      icon: Icons.shield_moon_rounded,
      gradient: [Color(0xFF240046), Color(0xFF7B2CBF)],
      rewardCoins: 3500, rewardGems: 80, unlockChapter: 6,
    ),
    BossDef(
      id: 'boss_titan', name: 'Titan',
      desc: 'Eski tanrıların devasa savaşçısı.',
      hp: 50000,
      icon: Icons.fitness_center_rounded,
      gradient: [Color(0xFF134E5E), Color(0xFF71B280)],
      rewardCoins: 5000, rewardGems: 120, unlockChapter: 7,
    ),
    BossDef(
      id: 'boss_void', name: 'Boşluk Lordu',
      desc: 'Sonsuzluk ve kaosun hakimi.',
      hp: 80000,
      icon: Icons.dark_mode_rounded,
      gradient: [Color(0xFF000000), Color(0xFF240046)],
      rewardCoins: 8000, rewardGems: 200, unlockChapter: 9,
    ),
  ];

  static BossDef? byId(String id) {
    for (final b in all) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// Oyuncunun macera bölüm'üne göre erişebileceği boss'lar.
  static List<BossDef> availableForChapter(int chapter) =>
      all.where((b) => b.unlockChapter <= chapter).toList();
}
