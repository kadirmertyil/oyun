import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/event_data.dart';
import '../models/player_data.dart';
import '../widgets/animated_button.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/coin_chip.dart';
import '../widgets/level_progress.dart';
import 'achievements_screen.dart';
import 'adventure_map_screen.dart';
import 'battle_pass_screen.dart';
import 'daily_reward_screen.dart';
import 'events_screen.dart';
import 'inventory_screen.dart';
import 'leaderboard_screen.dart';
import 'lucky_wheel_screen.dart';
import 'mode_select_screen.dart';
import 'profile_screen.dart';
import 'quest_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    return Scaffold(
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: Stack(children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
              children: [
                // Üst bar
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ProfileScreen())),
                      borderRadius: BorderRadius.circular(40),
                      child: Row(
                        children: [
                          AvatarWidget(avatarId: player.selectedAvatar, size: 44),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(player.playerName, style: const TextStyle(
                                color: AppColors.textHi, fontWeight: FontWeight.w800, fontSize: 13)),
                              SizedBox(width: 100, child: LevelProgressBar(player: player, compact: true)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    CurrencyBar(
                      onCoinTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ShopScreen())),
                      onGemTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ShopScreen(initialTab: 1))),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(children: [
                  _CircleIcon(icon: Icons.settings_rounded,
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()))),
                  const SizedBox(width: 8),
                  _CircleIcon(icon: Icons.emoji_events_rounded,
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AchievementsScreen()))),
                  const SizedBox(width: 8),
                  _CircleIcon(icon: Icons.leaderboard_rounded,
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LeaderboardScreen()))),
                  const SizedBox(width: 8),
                  _CircleIcon(icon: Icons.inventory_2_rounded,
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const InventoryScreen()))),
                  const Spacer(),
                  _CircleIcon(icon: Icons.event_rounded,
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const EventsScreen())),
                    badge: EventCatalog.currentEvents().any((e) => e.isActive(DateTime.now())) ? '!' : null),
                ]),
                const SizedBox(height: 18),
                // Logo
                Center(
                  child: Column(
                    children: [
                      const Text('BlockBlast',
                        style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900,
                          color: AppColors.textHi, letterSpacing: -1))
                          .animate().fadeIn(duration: 600.ms).slideY(begin: -0.3),
                      const Text('MANIA',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800,
                          color: AppColors.gold, letterSpacing: 10))
                          .animate().fadeIn(duration: 700.ms).slideY(begin: -0.5),
                      const SizedBox(height: 8),
                      Text('REKOR: ${player.highScore}',
                        style: const TextStyle(color: AppColors.textMed, fontWeight: FontWeight.w600, letterSpacing: 2)),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                // PLAY (mod seç)
                AnimatedButton(
                  height: 64,
                  onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ModeSelectScreen())),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32),
                      SizedBox(width: 6),
                      Text('OYNA', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2)),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.9, 0.9)),
                const SizedBox(height: 12),

                // Adventure
                Row(children: [
                  Expanded(
                    child: AnimatedButton(
                      gradient: const LinearGradient(colors: [Color(0xFF134E5E), Color(0xFF71B280)]),
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const AdventureMapScreen())),
                      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.terrain_rounded, color: Colors.white),
                        SizedBox(width: 8),
                        Text('MACERA', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1)),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AnimatedButton(
                      gradient: const LinearGradient(colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)]),
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const BattlePassScreen())),
                      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.military_tech_rounded, color: Colors.white),
                        SizedBox(width: 6),
                        Text('BATTLE PASS', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 12)),
                      ]),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: AnimatedButton(
                      gradient: const LinearGradient(colors: [Color(0xFFFF512F), Color(0xFFDD2476)]),
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const QuestScreen())),
                      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.task_alt_rounded, color: Colors.white),
                        SizedBox(width: 8),
                        Text('GÖREVLER', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1)),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AnimatedButton(
                      gradient: const LinearGradient(colors: [Color(0xFFFF8008), Color(0xFFFFC837)]),
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const LuckyWheelScreen())),
                      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.casino_rounded, color: Colors.white),
                        SizedBox(width: 6),
                        Text('ŞANS ÇARKI', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 12)),
                      ]),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                // Daily reward + Shop
                AnimatedButton(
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
                          ? 'GÜNLÜK ÖDÜL HAZIR! 🎁'
                          : 'GÜNLÜK ÖDÜL (${_remaining(player)})',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedButton(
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
              ],
            ),
            // Banner ad altta
            const Align(alignment: Alignment.bottomCenter, child: BannerAdWidget()),
          ]),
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
  const _CircleIcon({required this.icon, required this.onTap, this.badge});
  final IconData icon;
  final VoidCallback onTap;
  final String? badge;
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: AppColors.panel,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(icon, color: AppColors.textHi, size: 22),
            ),
          ),
        ),
        if (badge != null)
          Positioned(
            right: -2, top: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.bg, width: 1.5),
              ),
              child: Text(badge!, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
            ),
          ),
      ],
    );
  }
}
