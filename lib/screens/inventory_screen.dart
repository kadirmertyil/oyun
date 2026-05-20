import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/player_data.dart';
import '../widgets/section_header.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerData>();
    return Scaffold(
      appBar: AppBar(title: const Text('ENVANTER')),
      body: Container(
        decoration: AppTheme.backgroundFor(p.selectedTheme),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionHeader(title: 'Güç Eklentileri'),
              ...PowerUpType.values.map((pu) {
                final count = p.powerUpCount(pu.id);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.panelDecoration,
                  child: Row(children: [
                    Icon(pu.icon, color: AppColors.accent, size: 28),
                    const SizedBox(width: 12),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pu.title, style: const TextStyle(
                          color: AppColors.textHi, fontWeight: FontWeight.w700)),
                        Text('Coin: ${pu.coinCost} | Gem: ${pu.gemCost}',
                          style: const TextStyle(color: AppColors.textLow, fontSize: 11)),
                      ],
                    )),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: count > 0 ? AppColors.success.withOpacity(0.2) : AppColors.panel,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('x$count', style: TextStyle(
                        color: count > 0 ? AppColors.success : AppColors.textLow,
                        fontWeight: FontWeight.w900)),
                    ),
                  ]),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
