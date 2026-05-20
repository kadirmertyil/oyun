import 'package:flutter/material.dart';

/// Battle Pass tier ödülü.
enum RewardKind { coins, gems, powerUp, skin, theme, avatar, character, energy, mystery }

class TierReward {
  final RewardKind kind;
  final String? itemId;   // skin/theme/character/avatar/powerUp id'si
  final int amount;       // coin/gem/energy adedi
  final IconData icon;

  const TierReward({
    required this.kind,
    required this.amount,
    this.itemId,
    this.icon = Icons.star_rounded,
  });
}

class BattlePassTier {
  final int index;        // 0..99
  final int xpRequired;
  final TierReward freeReward;
  final TierReward premiumReward;

  const BattlePassTier({
    required this.index,
    required this.xpRequired,
    required this.freeReward,
    required this.premiumReward,
  });
}

class BattlePassCatalog {
  BattlePassCatalog._();

  /// 100 tier üretir. Free track düşük, premium yüksek ödüller.
  static final List<BattlePassTier> tiers = _generate();

  static List<BattlePassTier> _generate() {
    final list = <BattlePassTier>[];
    for (int i = 0; i < 100; i++) {
      final tierIndex = i + 1;
      final xpRequired = i * 100 + 100; // her tier 100 XP
      list.add(BattlePassTier(
        index: i,
        xpRequired: xpRequired,
        freeReward: _freeFor(tierIndex),
        premiumReward: _premiumFor(tierIndex),
      ));
    }
    return list;
  }

  static TierReward _freeFor(int t) {
    if (t % 25 == 0) {
      return TierReward(kind: RewardKind.gems, amount: 30, icon: Icons.diamond_rounded);
    }
    if (t % 10 == 0) {
      return TierReward(kind: RewardKind.coins, amount: 300, icon: Icons.monetization_on);
    }
    if (t % 5 == 0) {
      return TierReward(kind: RewardKind.powerUp, itemId: 'shuffle', amount: 1, icon: Icons.shuffle);
    }
    return TierReward(kind: RewardKind.coins, amount: 50, icon: Icons.monetization_on);
  }

  static TierReward _premiumFor(int t) {
    if (t == 100) {
      return const TierReward(kind: RewardKind.character, itemId: 'char_phoenix', amount: 1, icon: Icons.whatshot_rounded);
    }
    if (t == 75) {
      return const TierReward(kind: RewardKind.character, itemId: 'char_dragon', amount: 1, icon: Icons.flight_takeoff_rounded);
    }
    if (t == 50) {
      return const TierReward(kind: RewardKind.skin, itemId: 'galaxy', amount: 1, icon: Icons.palette_rounded);
    }
    if (t == 25) {
      return const TierReward(kind: RewardKind.skin, itemId: 'aurora', amount: 1, icon: Icons.palette_rounded);
    }
    if (t % 20 == 0) {
      return const TierReward(kind: RewardKind.theme, itemId: 'space', amount: 1, icon: Icons.brush_rounded);
    }
    if (t % 10 == 0) {
      return const TierReward(kind: RewardKind.gems, amount: 50, icon: Icons.diamond_rounded);
    }
    if (t % 5 == 0) {
      return const TierReward(kind: RewardKind.coins, amount: 500, icon: Icons.monetization_on);
    }
    return const TierReward(kind: RewardKind.gems, amount: 5, icon: Icons.diamond_rounded);
  }

  /// Mevcut sezon XP'sine göre hangi tierde olduğumuzu hesapla (0-100).
  static int currentTier(int seasonXp) {
    int tier = 0;
    for (var t in tiers) {
      if (seasonXp >= t.xpRequired) {
        tier = t.index + 1;
      }
    }
    return tier.clamp(0, 100);
  }

  static int xpForNext(int tierCompleted) {
    if (tierCompleted >= tiers.length) return 0;
    return tiers[tierCompleted].xpRequired;
  }
}
