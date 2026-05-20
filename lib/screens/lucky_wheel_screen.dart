import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/lucky_wheel.dart';
import '../models/player_data.dart';
import '../services/ads_service.dart';
import '../services/battle_pass_service.dart';
import '../widgets/animated_button.dart';
import '../widgets/lucky_wheel_widget.dart';

class LuckyWheelScreen extends StatefulWidget {
  const LuckyWheelScreen({super.key});
  @override
  State<LuckyWheelScreen> createState() => _LuckyWheelScreenState();
}

class _LuckyWheelScreenState extends State<LuckyWheelScreen> {
  bool _spinning = false;
  int _target = 0;
  String? _result;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final bps = context.read<BattlePassService>();
    final ads = context.read<AdsService>();
    final canFree = player.canFreeSpin();
    final adRemain = player.adSpinsRemaining(GameConstants.luckyWheelAdSpinDailyMax);
    return Scaffold(
      appBar: AppBar(title: const Text('ŞANS ÇARKI')),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: Column(children: [
            const Spacer(),
            LuckyWheel(
              size: MediaQuery.of(context).size.width * 0.80,
              targetIndex: _target,
              spinning: _spinning,
              onSpinComplete: () async {
                final slice = WheelCatalog.slices[_target];
                await bps.grantReward(slice.reward);
                setState(() { _spinning = false; _result = slice.label; });
                player.unlockAchievement('wheel_first_win');
              },
            ),
            const SizedBox(height: 20),
            if (_result != null)
              Text('Kazandın: $_result!', style: const TextStyle(
                color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.w900)),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(children: [
                if (canFree)
                  AnimatedButton(
                    height: 52, enabled: !_spinning,
                    onTap: () => _spin(player),
                    child: const Text('BEDAVA ÇEVİR', style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                  ),
                if (!canFree && adRemain > 0) ...[
                  const SizedBox(height: 8),
                  AnimatedButton(
                    height: 50, enabled: !_spinning,
                    gradient: const LinearGradient(colors: [AppColors.accent2, AppColors.gold]),
                    onTap: () async {
                      await ads.showRewarded(onRewarded: () async {
                        await player.addAdSpinUsedToday();
                        _spin(player);
                      });
                    },
                    child: Text('REKLAM İZLE ($adRemain kaldı)', style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800)),
                  ),
                ],
                if (!canFree && adRemain == 0) ...[
                  const SizedBox(height: 8),
                  AnimatedButton(
                    height: 50, enabled: !_spinning,
                    color: AppColors.gem,
                    onTap: () async {
                      if (await player.spendGems(GameConstants.luckyWheelGemSpinCost)) {
                        _spin(player);
                      }
                    },
                    child: Text('${GameConstants.luckyWheelGemSpinCost} 💎 ile Çevir',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  ),
                ],
              ]),
            ),
            const SizedBox(height: 24),
          ]),
        ),
      ),
    );
  }

  void _spin(PlayerData player) {
    final r = Random();
    final idx = WheelCatalog.pick(r);
    setState(() { _spinning = true; _target = idx; _result = null; });
    player.markWheelSpin();
  }
}
