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

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          _PowerButton(
            icon: Icons.shuffle_rounded,
            label: 'Karıştır',
            cost: AppConfig.powerUpShuffleCost,
            inventoryKey: 'shuffle',
            onTap: () async {
              if (await _useOrPay(player, 'shuffle', AppConfig.powerUpShuffleCost)) {
                game.useShuffle();
              }
            },
          ),
          _PowerButton(
            icon: Icons.cleaning_services_rounded,
            label: 'Sıra Sil',
            cost: AppConfig.powerUpLineCost,
            inventoryKey: 'lineClear',
            onTap: () async {
              if (await _useOrPay(player, 'lineClear', AppConfig.powerUpLineCost)) {
                game.useLineClear(4);
              }
            },
          ),
          _PowerButton(
            icon: Icons.bolt_rounded,
            label: 'Bomba',
            cost: AppConfig.powerUpBombCost,
            inventoryKey: 'bomb',
            active: game.bombMode,
            onTap: () async {
              if (game.bombMode) { game.cancelTargeting(); return; }
              if (await _useOrPay(player, 'bomb', AppConfig.powerUpBombCost)) {
                game.enableBombMode();
              }
            },
          ),
          _PowerButton(
            icon: Icons.build_rounded,
            label: 'Çekiç',
            cost: AppConfig.powerUpHammerCost,
            inventoryKey: 'hammer',
            active: game.hammerMode,
            onTap: () async {
              if (game.hammerMode) { game.cancelTargeting(); return; }
              if (await _useOrPay(player, 'hammer', AppConfig.powerUpHammerCost)) {
                game.enableHammerMode();
              }
            },
          ),
          _PowerButton(
            icon: Icons.undo_rounded,
            label: 'Geri',
            cost: AppConfig.powerUpUndoCost,
            inventoryKey: 'undo',
            onTap: () async {
              if (await _useOrPay(player, 'undo', AppConfig.powerUpUndoCost)) {
                game.useUndo();
              }
            },
          ),
          _PowerButton(
            icon: Icons.ac_unit_rounded,
            label: 'Dondur',
            cost: AppConfig.powerUpFreezeCost,
            inventoryKey: 'freeze',
            onTap: () async {
              if (await _useOrPay(player, 'freeze', AppConfig.powerUpFreezeCost)) {
                game.useFreeze();
              }
            },
          ),
          _PowerButton(
            icon: Icons.gradient_rounded,
            label: 'Renk',
            cost: AppConfig.powerUpRainbowCost,
            inventoryKey: 'rainbow',
            onTap: () async {
              if (await _useOrPay(player, 'rainbow', AppConfig.powerUpRainbowCost)) {
                game.useRainbow();
              }
            },
          ),
          _PowerButton(
            icon: Icons.adjust_rounded,
            label: 'Mıknatıs',
            cost: AppConfig.powerUpMagnetCost,
            inventoryKey: 'magnet',
            onTap: () async {
              if (await _useOrPay(player, 'magnet', AppConfig.powerUpMagnetCost)) {
                game.useMagnet();
              }
            },
          ),
          _PowerButton(
            icon: Icons.play_circle_rounded,
            label: 'Reklam',
            cost: 0,
            inventoryKey: '',
            rewarded: true,
            onTap: () async {
              await ads.showRewarded(onRewarded: () {
                player.addCoins(AppConfig.rewardedAdCoins);
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(content: Text('+${AppConfig.rewardedAdCoins} coin kazandın!')),
                );
              });
            },
          ),
        ],
      ),
    );
  }

  /// Önce envanterden, yoksa coin ile öder. true = kullanılabilir oldu.
  static Future<bool> _useOrPay(PlayerData p, String invKey, int coinCost) async {
    if (await p.consumePowerUp(invKey)) return true;
    return p.spendCoins(coinCost);
  }
}

class _PowerButton extends StatelessWidget {
  const _PowerButton({
    required this.icon,
    required this.label,
    required this.cost,
    required this.inventoryKey,
    required this.onTap,
    this.rewarded = false,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final int cost;
  final String inventoryKey;
  final VoidCallback onTap;
  final bool rewarded;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final inv = inventoryKey.isEmpty ? 0 : (player.inventory[inventoryKey] ?? 0);
    final coins = player.coins;
    final disabled = !rewarded && inv == 0 && coins < cost;
    final color = active ? AppColors.gold : (rewarded ? AppColors.accent2 : AppColors.textHi);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Opacity(
        opacity: disabled ? 0.45 : 1.0,
        child: InkWell(
          onTap: disabled ? null : onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 64,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.gold.withOpacity(0.18)
                : (rewarded ? AppColors.accent2.withOpacity(0.20) : AppColors.panelLight),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? AppColors.gold
                  : (rewarded ? AppColors.accent2.withOpacity(0.6) : Colors.white.withOpacity(0.06)),
                width: active ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(icon, color: color, size: 20),
                    if (inv > 0)
                      Positioned(
                        right: -8, top: -6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('$inv', style: const TextStyle(
                            color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textHi, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                if (rewarded)
                  const Text('Reklam', style: TextStyle(fontSize: 9, color: AppColors.accent2, fontWeight: FontWeight.w700))
                else if (inv > 0)
                  const Text('Hazır', style: TextStyle(fontSize: 9, color: AppColors.success, fontWeight: FontWeight.w700))
                else
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.monetization_on, color: AppColors.gold, size: 10),
                    const SizedBox(width: 2),
                    Text('$cost', style: const TextStyle(fontSize: 9, color: AppColors.gold, fontWeight: FontWeight.w700)),
                  ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
