import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/player_data.dart';
import '../services/ads_service.dart';
import '../widgets/animated_button.dart';

class DailyRewardScreen extends StatefulWidget {
  const DailyRewardScreen({super.key});
  @override
  State<DailyRewardScreen> createState() => _DailyRewardScreenState();
}

class _DailyRewardScreenState extends State<DailyRewardScreen> {
  late ConfettiController _confetti;
  int? _claimedCoins;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 1));
  }

  @override
  void dispose() { _confetti.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final canClaim = player.canClaimDailyReward();
    final ads = context.read<AdsService>();
    return Scaffold(
      appBar: AppBar(title: const Text('GÜNLÜK ÖDÜL')),
      body: Container(
        decoration: AppTheme.backgroundGradient,
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: AppTheme.panelDecoration,
                      child: Column(
                        children: [
                          const Text('🔥 Günlük Seri', style: TextStyle(
                            color: AppColors.textMed, fontWeight: FontWeight.w700, letterSpacing: 2)),
                          const SizedBox(height: 4),
                          Text('${player.dailyStreak} / ${GameConstants.dailyRewardCount}',
                            style: const TextStyle(
                              color: AppColors.gold, fontSize: 28, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 12),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7, mainAxisSpacing: 6, crossAxisSpacing: 6),
                            itemCount: 7,
                            itemBuilder: (ctx, i) {
                              final day = i + 1;
                              final claimed = day <= player.dailyStreak;
                              final today = day == (player.dailyStreak + 1) || (claimed && canClaim && day == player.dailyStreak);
                              final reward = player.dailyRewardForDay(day);
                              return Container(
                                decoration: BoxDecoration(
                                  gradient: claimed
                                    ? const LinearGradient(colors: [AppColors.success, AppColors.accent])
                                    : LinearGradient(colors: [AppColors.panel, AppColors.panelLight]),
                                  borderRadius: BorderRadius.circular(10),
                                  border: today
                                    ? Border.all(color: AppColors.gold, width: 2)
                                    : Border.all(color: Colors.white.withOpacity(0.06)),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Gün $day', style: const TextStyle(
                                      color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                                    const Icon(Icons.monetization_on, color: AppColors.gold, size: 18),
                                    Text('$reward', style: const TextStyle(
                                      color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (canClaim)
                      AnimatedButton(
                        height: 56,
                        onTap: () async {
                          final reward = await player.claimDailyReward();
                          if (reward > 0) {
                            setState(() => _claimedCoins = reward);
                            _confetti.play();
                          }
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.card_giftcard_rounded, color: Colors.white),
                            SizedBox(width: 8),
                            Text('ÖDÜLÜ AL', style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1, fontSize: 16)),
                          ],
                        ),
                      )
                    else if (_claimedCoins != null)
                      Column(children: [
                        Text('+$_claimedCoins coin kazandın!',
                          style: const TextStyle(color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        AnimatedButton(
                          gradient: const LinearGradient(colors: [AppColors.accent2, AppColors.gold]),
                          height: 50,
                          onTap: () async {
                            await ads.showRewarded(onRewarded: () async {
                              await player.addCoins(_claimedCoins ?? 0);
                              setState(() => _claimedCoins = (_claimedCoins ?? 0) * 2);
                            });
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.play_circle_rounded, color: Colors.white),
                              SizedBox(width: 8),
                              Text('REKLAM İZLE & ÇİFTE KAT', style: TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ])
                    else
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: AppTheme.panelDecoration,
                        child: const Text(
                          'Bugünkü ödülünü aldın! Yarın gelmeyi unutma — seri bozulursa tekrar başa dönersin!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textMed),
                        ),
                      ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confetti,
                  blastDirectionality: BlastDirectionality.explosive,
                  numberOfParticles: 25,
                  emissionFrequency: 0.05,
                  gravity: 0.18,
                  colors: const [AppColors.gold, AppColors.accent, AppColors.accent2, AppColors.success],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
