import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/game_state.dart';
import '../models/player_data.dart';
import '../widgets/animated_button.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/coin_chip.dart';
import 'achievements_screen.dart';
import 'daily_reward_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    return Scaffold(
      body: Container(
        decoration: AppTheme.backgroundGradient,
        child: SafeArea(
          child: Column(
            children: [
              // Üst bar: ayarlar, coin
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    _CircleIcon(
                      icon: Icons.settings_rounded,
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen())),
                    ),
                    const SizedBox(width: 10),
                    _CircleIcon(
                      icon: Icons.emoji_events_rounded,
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const AchievementsScreen())),
                    ),
                    const Spacer(),
                    CoinChip(onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ShopScreen()))),
                  ],
                ),
              ),
              const Spacer(flex: 2),
              // Logo
              const Text(
                'BlockBlast',
                style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900,
                  color: AppColors.textHi, letterSpacing: -1),
              ),
              const Text(
                'MANIA',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800,
                  color: AppColors.gold, letterSpacing: 10),
              ),
              const SizedBox(height: 12),
              Text('REKOR: ${player.highScore}',
                style: const TextStyle(color: AppColors.textMed, fontWeight: FontWeight.w600, letterSpacing: 2)),
              const Spacer(flex: 2),
              // PLAY
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: AnimatedButton(
                  height: 64,
                  onTap: () {
                    context.read<GameState>().newGame();
                    Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const GameScreen()));
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32),
                      SizedBox(width: 6),
                      Text('OYNA', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Daily reward
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: AnimatedButton(
                  gradient: LinearGradient(colors: [AppColors.gold.withOpacity(0.9), AppColors.accent2]),
                  onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const DailyRewardScreen())),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.card_giftcard_rounded, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        player.canClaimDailyReward()
                          ? 'GÜNLÜK ÖDÜL HAZIR!'
                          : 'GÜNLÜK ÖDÜL (${_remaining(player)})',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Shop
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: AnimatedButton(
                  gradient: const LinearGradient(colors: [AppColors.success, AppColors.accent]),
                  onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ShopScreen())),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_bag_rounded, color: Colors.white),
                      SizedBox(width: 8),
                      Text('MAĞAZA', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
                    ],
                  ),
                ),
              ),
              const Spacer(flex: 2),
              const BannerAdWidget(),
            ],
          ),
        ),
      ),
    );
  }

  String _remaining(PlayerData p) {
    if (p.lastDailyRewardMs == 0) return 'şimdi';
    final next = DateTime.fromMillisecondsSinceEpoch(p.lastDailyRewardMs).add(const Duration(days: 1));
    final dur = next.difference(DateTime.now());
    if (dur.isNegative) return 'şimdi';
    final h = dur.inHours;
    final m = dur.inMinutes % 60;
    return '$h sa $m dk';
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.panel,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: AppColors.textHi, size: 24),
        ),
      ),
    );
  }
}
