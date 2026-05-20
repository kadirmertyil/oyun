import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../models/game_state.dart';
import '../models/player_data.dart';
import '../services/ads_service.dart';
import '../services/leaderboard_service.dart';
import '../widgets/animated_button.dart';
import 'home_screen.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({super.key});
  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  late ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    final game = context.read<GameState>();
    if (game.goalReached || game.score > context.read<PlayerData>().highScore) {
      _confetti.play();
    }
    // Leaderboard submit
    context.read<LeaderboardService>().submitScore(game.score);
  }

  @override
  void dispose() { _confetti.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameState>();
    final player = context.watch<PlayerData>();
    final ads = context.read<AdsService>();
    final isNewRecord = game.score >= player.highScore && game.score > 0;
    final won = game.goalReached;

    return Scaffold(
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: Stack(children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(won ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded,
                      color: won ? AppColors.gold : AppColors.accent2, size: 72),
                    const SizedBox(height: 12),
                    Text(
                      won ? 'ZAFER!' : (isNewRecord ? 'YENİ REKOR!' : 'OYUN BİTTİ'),
                      style: TextStyle(
                        color: won || isNewRecord ? AppColors.gold : AppColors.textHi,
                        fontSize: 32, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: AppTheme.panelDecoration,
                      child: Column(children: [
                        _StatRow('Skor', '${game.score}'),
                        _StatRow('En İyi Combo', 'x${game.bestCombo}'),
                        _StatRow('Yerleştirilen', '${game.placedThisGame}'),
                        _StatRow('Temizlenen Sıra', '${game.linesClearedThisGame}'),
                        if (game.bossId != null)
                          _StatRow('Boss Hasar', '${game.bossMaxHp! - (game.bossHp ?? 0)}'),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    // Revive
                    if (game.isGameOver && !game.revivedThisGame && !won) ...[
                      AnimatedButton(
                        gradient: const LinearGradient(colors: [AppColors.accent2, AppColors.gold]),
                        height: 52,
                        onTap: () async {
                          await ads.showRewarded(onRewarded: () {
                            game.revive();
                            Navigator.pop(context);
                          });
                        },
                        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.play_circle_rounded, color: Colors.white),
                          SizedBox(width: 8),
                          Text('REKLAM İZLE & DEVAM ET', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                        ]),
                      ),
                      const SizedBox(height: 8),
                      AnimatedButton(
                        color: AppColors.panel,
                        shadow: false,
                        height: 48,
                        onTap: () async {
                          if (await player.spendCoins(AppConfig.reviveCost)) {
                            game.revive();
                            if (mounted) Navigator.pop(context);
                          }
                        },
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(Icons.monetization_on, color: AppColors.gold, size: 18),
                          const SizedBox(width: 6),
                          Text('${AppConfig.reviveCost} coin ile devam et',
                            style: const TextStyle(color: AppColors.textHi, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                      const SizedBox(height: 14),
                    ],
                    // Yeniden oyna
                    AnimatedButton(
                      height: 56,
                      onTap: () {
                        game.newGame(mode: game.mode);
                        Navigator.pushReplacement(context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()));
                      },
                      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.replay_rounded, color: Colors.white, size: 28),
                        SizedBox(width: 8),
                        Text('TEKRAR OYNA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => Navigator.pushAndRemoveUntil(context,
                        MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false),
                      child: const Text('ANA MENÜ', style: TextStyle(color: AppColors.textMed, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 30,
                emissionFrequency: 0.04,
                gravity: 0.15,
                colors: const [AppColors.gold, AppColors.accent, AppColors.accent2, AppColors.success],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(label, style: const TextStyle(color: AppColors.textMed, fontWeight: FontWeight.w600))),
        Text(value, style: const TextStyle(color: AppColors.textHi, fontWeight: FontWeight.w800, fontSize: 16)),
      ]),
    );
  }
}
