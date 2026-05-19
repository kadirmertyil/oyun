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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.panel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withOpacity(0.18),
                blurRadius: 18,
                spreadRadius: -4,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.monetization_on_rounded, color: AppColors.gold, size: 20),
              const SizedBox(width: 6),
              Text(
                '$coins',
                style: const TextStyle(
                  color: AppColors.textHi,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 6),
                const Icon(Icons.add_circle, color: AppColors.gold, size: 18),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
