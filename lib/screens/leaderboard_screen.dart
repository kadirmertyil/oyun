import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/player_data.dart';
import '../services/leaderboard_service.dart';
import '../widgets/avatar_widget.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lb = context.watch<LeaderboardService>();
    final player = context.watch<PlayerData>();
    final rank = lb.rankOfPlayer();
    return Scaffold(
      appBar: AppBar(title: const Text('LİDER TABLOSU')),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: Column(children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.panelDecoration,
              child: Row(children: [
                AvatarWidget(avatarId: player.selectedAvatar, size: 44),
                const SizedBox(width: 10),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(player.playerName, style: const TextStyle(
                      color: AppColors.textHi, fontWeight: FontWeight.w800)),
                    Text('Sıralama: #$rank', style: const TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.w700)),
                  ],
                )),
                Text('${player.highScore}', style: const TextStyle(
                  color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 20)),
              ]),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: lb.global.length,
                itemBuilder: (ctx, i) {
                  final e = lb.global[i];
                  final isMe = e.name == player.playerName;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.gold.withOpacity(0.15) : AppColors.panel,
                      borderRadius: BorderRadius.circular(12),
                      border: isMe ? Border.all(color: AppColors.gold, width: 2) : null,
                    ),
                    child: Row(children: [
                      SizedBox(width: 28, child: Text('#${i + 1}',
                        style: TextStyle(
                          color: i < 3 ? AppColors.gold : AppColors.textMed,
                          fontWeight: FontWeight.w900, fontSize: 13))),
                      AvatarWidget(avatarId: e.avatarId, size: 32, border: false),
                      const SizedBox(width: 10),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.name, style: TextStyle(
                            color: isMe ? AppColors.gold : AppColors.textHi,
                            fontWeight: FontWeight.w700, fontSize: 13)),
                          Text('Lv ${e.level}', style: const TextStyle(
                            color: AppColors.textLow, fontSize: 10)),
                        ],
                      )),
                      Text('${e.score}', style: TextStyle(
                        color: isMe ? AppColors.gold : AppColors.textHi,
                        fontWeight: FontWeight.w800, fontSize: 14)),
                    ]),
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
