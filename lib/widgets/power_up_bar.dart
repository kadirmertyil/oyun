import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../models/game_state.dart';
import '../models/player_data.dart';
import '../services/ads_service.dart';

/// Oyun ekranı için güç-eklentileri butonları.
class PowerUpBar extends StatelessWidget {
  const PowerUpBar({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final player = context.watch<PlayerData>();
    final ads = context.read<AdsService>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _PowerButton(
          icon: Icons.shuffle_rounded,
          label: 'Karıştır',
          cost: AppConfig.powerUpShuffleCost,
          coins: player.coins,
          onTap: () async {
            if (await player.spendCoins(AppConfig.powerUpShuffleCost)) {
              game.useShuffle();
            }
          },
        ),
        _PowerButton(
          icon: Icons.cleaning_services_rounded,
          label: 'Sıra Sil',
          cost: AppConfig.powerUpLineCost,
          coins: player.coins,
          onTap: () async {
            // 1.satır default; gerçek seçim için ileride satır seç UI eklenebilir
            final mid = 4;
            if (await player.spendCoins(AppConfig.powerUpLineCost)) {
              game.useLineClear(mid);
            }
          },
        ),
        _PowerButton(
          icon: Icons.bolt_rounded,
          label: 'Bomba',
          cost: AppConfig.powerUpBombCost,
          coins: player.coins,
          onTap: () async {
            if (await player.spendCoins(AppConfig.powerUpBombCost)) {
              game.useBomb(centerX: 4, centerY: 4);
            }
          },
        ),
        _PowerButton(
          icon: Icons.play_circle_rounded,
          label: 'Reklam',
          cost: 0,
          coins: player.coins,
          rewarded: true,
          onTap: () async {
            await ads.showRewarded(onRewarded: () {
              player.addCoins(AppConfig.rewardedAdCoins);
              ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                const SnackBar(content: Text('+30 coin kazandın!')),
              );
            });
          },
        ),
      ],
    );
  }
}

class _PowerButton extends StatelessWidget {
  const _PowerButton({
    required this.icon,
    required this.label,
    required this.cost,
    required this.coins,
    required this.onTap,
    this.rewarded = false,
  });

  final IconData icon;
  final String label;
  final int cost;
  final int coins;
  final VoidCallback onTap;
  final bool rewarded;

  @override
  Widget build(BuildContext context) {
    final disabled = !rewarded && coins < cost;
    return Opacity(
      opacity: disabled ? 0.45 : 1.0,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 70,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: rewarded ? AppColors.accent2.withOpacity(0.20) : AppColors.panelLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: rewarded ? AppColors.accent2.withOpacity(0.6) : Colors.white.withOpacity(0.06),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: rewarded ? AppColors.accent2 : AppColors.textHi, size: 22),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textHi, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              if (rewarded)
                const Text('Reklam İzle', style: TextStyle(fontSize: 9, color: AppColors.accent2, fontWeight: FontWeight.w700))
              else
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.monetization_on, color: AppColors.gold, size: 12),
                  const SizedBox(width: 2),
                  Text('$cost', style: const TextStyle(fontSize: 10, color: AppColors.gold, fontWeight: FontWeight.w700)),
                ]),
            ],
          ),
        ),
      ),
    );
  }
}
