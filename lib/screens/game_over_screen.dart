import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../models/game_state.dart';
import '../models/player_data.dart';
import '../services/ads_service.dart';
import '../widgets/animated_button.dart';
import '../widgets/banner_ad_widget.dart';
import 'game_screen.dart';
import 'home_screen.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({super.key});

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  late ConfettiController _confetti;
  bool _newRecord = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    final game = context.read<GameState>();
    final player = context.read<PlayerData>();
    if (game.score >= player.highScore && game.score > 0) {
      _newRecord = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _confetti.play());
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final player = context.watch<PlayerData>();
    final ads = context.read<AdsService>();
    final canRevive = !game.revivedThisGame; // her oyunda 1 kez revive

    return Scaffold(
      body: Container(
        decoration: AppTheme.backgroundGradient,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: _confetti,
                    blastDirectionality: BlastDirectionality.explosive,
                    numberOfParticles: 28,
                    maxBlastForce: 28,
                    minBlastForce: 8,
                    emissionFrequency: 0.05,
                    gravity: 0.18,
                    colors: const [
                      AppColors.accent, AppColors.accent2, AppColors.gold, AppColors.success,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 24),
                    Center(
                      child: Text(
                        _newRecord ? 'YENİ REKOR!' : 'OYUN BİTTİ',
                        style: TextStyle(
                          fontSize: 32, fontWeight: FontWeight.w900,
                          color: _newRecord ? AppColors.gold : AppColors.textHi,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      decoration: AppTheme.panelDecoration,
                      child: Column(
                        children: [
                          const Text('Skorun', style: TextStyle(color: AppColors.textMed, fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text('${game.score}', style: const TextStyle(
                            color: AppColors.textHi, fontSize: 56, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _stat('Rekor', '${player.highScore}'),
                              _stat('En İyi Combo', 'x${game.bestCombo}'),
                              _stat('Coin', '${player.coins}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (canRevive)
                      AnimatedButton(
                        gradient: const LinearGradient(colors: [AppColors.accent2, AppColors.gold]),
                        height: 56,
                        onTap: () async {
                          final ok = await ads.showRewarded(onRewarded: () {
                            game.revive();
                          });
                          if (!ok && context.mounted) {
                            // Reklam yüklü değilse, coin ile revive teklif et
                            final spent = await player.spendCoins(AppConfig.reviveCost);
                            if (spent) game.revive();
                          }
                          if (game.isGameOver == false && context.mounted) {
                            Navigator.pushReplacement(context,
                              MaterialPageRoute(builder: (_) => const GameScreen()));
                          }
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.play_circle_filled_rounded, color: Colors.white, size: 24),
                            SizedBox(width: 8),
                            Text('REKLAM İZLE & DEVAM ET', style: TextStyle(
                              fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    AnimatedButton(
                      onTap: () {
                        game.newGame();
                        Navigator.pushReplacement(context,
                          MaterialPageRoute(builder: (_) => const GameScreen()));
                      },
                      height: 56,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.refresh_rounded, color: Colors.white),
                          SizedBox(width: 8),
                          Text('TEKRAR OYNA', style: TextStyle(
                            fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    AnimatedButton(
                      color: AppColors.panel,
                      height: 56,
                      onTap: () => Navigator.pushAndRemoveUntil(context,
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (_) => false),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.home_rounded, color: Colors.white),
                          SizedBox(width: 8),
                          Text('ANA MENÜ', style: TextStyle(
                            fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const BannerAdWidget(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.textLow, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: AppColors.textHi, fontWeight: FontWeight.w800, fontSize: 18)),
      ],
    );
  }
}
