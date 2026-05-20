import 'dart:math';
import 'package:flutter/material.dart';

import 'battle_pass.dart' show RewardKind, TierReward;

/// Tek bir çark dilimi.
class WheelSlice {
  final TierReward reward;
  final Color color;
  final String label;
  final double weight; // büyük = daha sık

  const WheelSlice({
    required this.reward,
    required this.color,
    required this.label,
    this.weight = 1.0,
  });
}

class WheelCatalog {
  WheelCatalog._();

  static const List<WheelSlice> slices = [
    WheelSlice(
      reward: TierReward(kind: RewardKind.coins, amount: 100, icon: Icons.monetization_on),
      color: Color(0xFFFFD24A), label: '100', weight: 4.0,
    ),
    WheelSlice(
      reward: TierReward(kind: RewardKind.coins, amount: 500, icon: Icons.monetization_on),
      color: Color(0xFFFF8B3D), label: '500', weight: 2.0,
    ),
    WheelSlice(
      reward: TierReward(kind: RewardKind.gems, amount: 5, icon: Icons.diamond_rounded),
      color: Color(0xFF49E0FF), label: '5💎', weight: 3.0,
    ),
    WheelSlice(
      reward: TierReward(kind: RewardKind.gems, amount: 25, icon: Icons.diamond_rounded),
      color: Color(0xFF49B8FF), label: '25💎', weight: 1.0,
    ),
    WheelSlice(
      reward: TierReward(kind: RewardKind.coins, amount: 50, icon: Icons.monetization_on),
      color: Color(0xFFFFEE00), label: '50', weight: 5.0,
    ),
    WheelSlice(
      reward: TierReward(kind: RewardKind.powerUp, itemId: 'bomb', amount: 1, icon: Icons.bolt_rounded),
      color: Color(0xFFFF4D9D), label: 'BOMBA', weight: 2.0,
    ),
    WheelSlice(
      reward: TierReward(kind: RewardKind.powerUp, itemId: 'rainbow', amount: 1, icon: Icons.gradient_rounded),
      color: Color(0xFF7B5CFF), label: 'GÖKKUŞAĞI', weight: 0.5,
    ),
    WheelSlice(
      reward: TierReward(kind: RewardKind.coins, amount: 1000, icon: Icons.monetization_on),
      color: Color(0xFF35E0A1), label: '1000', weight: 0.5,
    ),
    WheelSlice(
      reward: TierReward(kind: RewardKind.energy, amount: 5, icon: Icons.bolt_rounded),
      color: Color(0xFF80FFDB), label: 'ENERJİ', weight: 1.0,
    ),
    WheelSlice(
      reward: TierReward(kind: RewardKind.mystery, amount: 1, icon: Icons.help_rounded),
      color: Color(0xFFE0AAFF), label: 'GİZEM', weight: 1.0,
    ),
  ];

  /// Ağırlıklı rastgele indeks döner.
  static int pick(Random r) {
    final total = slices.fold<double>(0, (a, s) => a + s.weight);
    var pick = r.nextDouble() * total;
    for (int i = 0; i < slices.length; i++) {
      pick -= slices[i].weight;
      if (pick <= 0) return i;
    }
    return slices.length - 1;
  }
}
