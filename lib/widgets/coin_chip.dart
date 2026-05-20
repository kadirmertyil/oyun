import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/player_data.dart';

class CoinChip extends StatelessWidget {
  const CoinChip({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final coins = context.watch<PlayerData>().coins;
    return _Chip(
      onTap: onTap,
      icon: Icons.monetization_on_rounded,
      iconColor: AppColors.gold,
      label: '$coins',
      borderColor: AppColors.gold.withOpacity(0.5),
      glow: AppColors.gold.withOpacity(0.18),
      showAdd: onTap != null,
    );
  }
}

class GemChip extends StatelessWidget {
  const GemChip({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final gems = context.watch<PlayerData>().gems;
    return _Chip(
      onTap: onTap,
      icon: Icons.diamond_rounded,
      iconColor: AppColors.gem,
      label: '$gems',
      borderColor: AppColors.gem.withOpacity(0.5),
      glow: AppColors.gem.withOpacity(0.18),
      showAdd: onTap != null,
    );
  }
}

class EnergyChip extends StatelessWidget {
  const EnergyChip({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerData>();
    p.tickEnergy();
    return _Chip(
      onTap: onTap,
      icon: Icons.bolt_rounded,
      iconColor: AppColors.success,
      label: '${p.energy}/${p.maxEnergy}',
      borderColor: AppColors.success.withOpacity(0.5),
      glow: AppColors.success.withOpacity(0.18),
      showAdd: false,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.onTap,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.borderColor,
    required this.glow,
    required this.showAdd,
  });
  final VoidCallback? onTap;
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color borderColor;
  final Color glow;
  final bool showAdd;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.panel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
            boxShadow: [BoxShadow(color: glow, blurRadius: 18, spreadRadius: -4)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 5),
              Text(label, style: const TextStyle(color: AppColors.textHi, fontWeight: FontWeight.w800, fontSize: 14)),
              if (showAdd) ...[
                const SizedBox(width: 4),
                Icon(Icons.add_circle, color: iconColor, size: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Tüm sayaçlar yan yana — top bar için tek bileşen.
class CurrencyBar extends StatelessWidget {
  const CurrencyBar({super.key, this.onCoinTap, this.onGemTap, this.onEnergyTap, this.showEnergy = true});
  final VoidCallback? onCoinTap;
  final VoidCallback? onGemTap;
  final VoidCallback? onEnergyTap;
  final bool showEnergy;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CoinChip(onTap: onCoinTap),
        const SizedBox(width: 6),
        GemChip(onTap: onGemTap),
        if (showEnergy) ...[
          const SizedBox(width: 6),
          EnergyChip(onTap: onEnergyTap),
        ],
      ],
    );
  }
}
