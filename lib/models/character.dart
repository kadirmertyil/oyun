import 'package:flutter/material.dart';

/// Oyuncunun seçebileceği oynanabilir karakterler / avatar setleri.
/// Karakter pasif yetenekleri var: skor / coin / xp / gem buff.
class Character {
  final String id;
  final String name;
  final String desc;
  final IconData icon;
  final Color color;
  final int unlockLevel;
  final int priceCoins;
  final int priceGems;
  final double scoreBuff;   // 1.0 = nötr
  final double coinBuff;
  final double xpBuff;
  final double gemBuff;
  final bool premium;

  const Character({
    required this.id, required this.name, required this.desc,
    required this.icon, required this.color,
    this.unlockLevel = 1,
    this.priceCoins = 0, this.priceGems = 0,
    this.scoreBuff = 1.0, this.coinBuff = 1.0, this.xpBuff = 1.0, this.gemBuff = 1.0,
    this.premium = false,
  });
}

class CharacterCatalog {
  CharacterCatalog._();

  static const List<Character> all = [
    Character(id: 'char_default', name: 'Yolcu',
      desc: 'Macerana başla — temel karakter.',
      icon: Icons.person_rounded, color: Color(0xFF7B5CFF)),

    Character(id: 'char_warrior', name: 'Savaşçı',
      desc: 'Skor +%10, kombo bonusu daha güçlü.',
      icon: Icons.shield_rounded, color: Color(0xFFFF4D9D),
      priceCoins: 2500, scoreBuff: 1.10),

    Character(id: 'char_mage', name: 'Büyücü',
      desc: 'XP kazanımı +%20.',
      icon: Icons.auto_awesome_rounded, color: Color(0xFF49B8FF),
      priceCoins: 3500, xpBuff: 1.20),

    Character(id: 'char_rogue', name: 'Hırsız',
      desc: 'Coin kazanımı +%15.',
      icon: Icons.bolt_rounded, color: Color(0xFFFFD24A),
      priceCoins: 4000, coinBuff: 1.15),

    Character(id: 'char_tank', name: 'Devasa',
      desc: 'Revive +1 ek can.',
      icon: Icons.local_fire_department_rounded, color: Color(0xFFFF8B3D),
      priceCoins: 5000),

    Character(id: 'char_archer', name: 'Okçu',
      desc: 'Sıra temizleme bonusu +%25.',
      icon: Icons.gps_fixed_rounded, color: Color(0xFF35E0A1),
      priceCoins: 6000, scoreBuff: 1.05),

    Character(id: 'char_healer', name: 'Şifacı',
      desc: 'Hayatta kalmayı uzat — boss savaşlarında bonus HP.',
      icon: Icons.healing_rounded, color: Color(0xFFE5A0FF),
      priceCoins: 7000),

    Character(id: 'char_assassin', name: 'Suikastçı',
      desc: 'Kombo katlamaları artar.',
      icon: Icons.shield_moon_rounded, color: Color(0xFF9CFFB1),
      priceGems: 200, scoreBuff: 1.15, premium: true),

    Character(id: 'char_dragon', name: 'Ejder',
      desc: 'Tüm kazanımlar +%10.',
      icon: Icons.flight_takeoff_rounded, color: Color(0xFFFF1B6B),
      priceGems: 350,
      scoreBuff: 1.10, coinBuff: 1.10, xpBuff: 1.10, gemBuff: 1.10, premium: true),

    Character(id: 'char_phoenix', name: 'Anka',
      desc: 'Bir kere ölünce küllerinden doğ (auto-revive).',
      icon: Icons.whatshot_rounded, color: Color(0xFFFF7A00),
      priceGems: 500, premium: true),

    Character(id: 'char_unicorn', name: 'Tek Boynuzlu',
      desc: 'Gem bulma şansı +%50.',
      icon: Icons.diamond_rounded, color: Color(0xFFB400FF),
      priceGems: 600, gemBuff: 1.50, premium: true),

    Character(id: 'char_robot', name: 'Robot',
      desc: 'Otomatik undo bir kez ücretsiz.',
      icon: Icons.smart_toy_rounded, color: Color(0xFF49E0FF),
      priceGems: 250, premium: true),
  ];

  static Character? byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return all.first;
  }
}

/// Avatar (sadece görsel — küçük yuvarlak resim/ikon).
class AvatarItem {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final int priceCoins;
  final int priceGems;
  final bool premium;
  final int unlockLevel;

  const AvatarItem({
    required this.id, required this.name,
    required this.icon, required this.color,
    this.priceCoins = 0, this.priceGems = 0,
    this.premium = false, this.unlockLevel = 1,
  });
}

class AvatarCatalog {
  AvatarCatalog._();

  static const List<AvatarItem> all = [
    AvatarItem(id: 'avatar_default', name: 'Klasik', icon: Icons.face_rounded, color: Color(0xFF7B5CFF)),
    AvatarItem(id: 'avatar_warrior', name: 'Şövalye', icon: Icons.shield_rounded, color: Color(0xFFFF4D9D), priceCoins: 1500),
    AvatarItem(id: 'avatar_mage', name: 'Büyücü', icon: Icons.auto_awesome, color: Color(0xFF49B8FF), priceCoins: 1800),
    AvatarItem(id: 'avatar_dragon', name: 'Ejder', icon: Icons.flight_takeoff, color: Color(0xFFFF1B6B), priceCoins: 2500),
    AvatarItem(id: 'avatar_alien', name: 'Uzaylı', icon: Icons.bug_report_rounded, color: Color(0xFF35E0A1), priceCoins: 1700),
    AvatarItem(id: 'avatar_robot', name: 'Robot', icon: Icons.smart_toy, color: Color(0xFF49E0FF), priceCoins: 2000),
    AvatarItem(id: 'avatar_panda', name: 'Panda', icon: Icons.pets_rounded, color: Color(0xFFE0E0E0), priceCoins: 1200),
    AvatarItem(id: 'avatar_pirate', name: 'Korsan', icon: Icons.sailing_rounded, color: Color(0xFFC9184A), priceCoins: 1700),
    AvatarItem(id: 'avatar_ghost', name: 'Hayalet', icon: Icons.cloud_rounded, color: Color(0xFFCDB4DB), priceGems: 80, premium: true),
    AvatarItem(id: 'avatar_devil', name: 'Şeytan', icon: Icons.local_fire_department, color: Color(0xFFFF4500), priceGems: 100, premium: true),
    AvatarItem(id: 'avatar_angel', name: 'Melek', icon: Icons.water_drop_rounded, color: Color(0xFFFFD24A), priceGems: 100, premium: true),
    AvatarItem(id: 'avatar_king', name: 'Kral', icon: Icons.workspace_premium, color: Color(0xFFFFD700), priceGems: 200, premium: true),
    AvatarItem(id: 'avatar_queen', name: 'Kraliçe', icon: Icons.workspace_premium, color: Color(0xFFFF8FA3), priceGems: 200, premium: true),
    AvatarItem(id: 'avatar_ninja', name: 'Ninja', icon: Icons.shield_moon_rounded, color: Color(0xFF03071E), priceGems: 150, premium: true),
    AvatarItem(id: 'avatar_pet_cat', name: 'Kedi', icon: Icons.pets, color: Color(0xFFFFA500), priceCoins: 1400),
    AvatarItem(id: 'avatar_pet_dog', name: 'Köpek', icon: Icons.pets, color: Color(0xFF8B4513), priceCoins: 1400),
  ];

  static AvatarItem? byId(String id) {
    for (final a in all) {
      if (a.id == id) return a;
    }
    return all.first;
  }
}
