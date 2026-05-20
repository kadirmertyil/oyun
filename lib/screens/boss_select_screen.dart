import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/boss_data.dart';
import '../models/game_state.dart';
import '../models/player_data.dart';
import 'game_screen.dart';

class BossSelectScreen extends StatelessWidget {
  const BossSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final chapter = (player.adventureLevel / 20).ceil().clamp(1, 10);
    final available = BossCatalog.availableForChapter(chapter);
    return Scaffold(
      appBar: AppBar(title: const Text('BOSS SEÇ')),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: BossCatalog.all.length,
            itemBuilder: (ctx, i) {
              final boss = BossCatalog.all[i];
              final unlocked = available.any((b) => b.id == boss.id);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: unlocked ? boss.gradient : [AppColors.panel, AppColors.panelLight],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.10)),
                  boxShadow: unlocked ? [
                    BoxShadow(color: boss.gradient.first.withOpacity(0.4), blurRadius: 18, offset: const Offset(0, 6)),
                  ] : null,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    width: 60, height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(boss.icon, size: 36, color: Colors.white),
                  ),
                  title: Text(boss.name, style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(boss.desc, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 14),
                        const SizedBox(width: 4),
                        Text('${boss.hp} HP', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                        const SizedBox(width: 12),
                        const Icon(Icons.monetization_on, color: AppColors.gold, size: 14),
                        const SizedBox(width: 2),
                        Text('${boss.rewardCoins}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                        const SizedBox(width: 8),
                        const Icon(Icons.diamond_rounded, color: AppColors.gem, size: 14),
                        const SizedBox(width: 2),
                        Text('${boss.rewardGems}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                      ]),
                    ],
                  ),
                  trailing: unlocked
                    ? const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32)
                    : const Icon(Icons.lock_rounded, color: Colors.white60),
                  onTap: !unlocked ? null : () {
                    final game = context.read<GameState>();
                    game.setupBossBattle(bossId: boss.id, hp: boss.hp);
                    Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const GameScreen()));
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
