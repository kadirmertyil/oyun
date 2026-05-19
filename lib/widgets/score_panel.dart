import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/game_state.dart';
import '../models/player_data.dart';

class ScorePanel extends StatelessWidget {
  const ScorePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final hi = context.watch<PlayerData>().highScore;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: AppTheme.panelDecoration,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('SKOR', style: TextStyle(
                  color: AppColors.textLow, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 2)),
                const SizedBox(height: 2),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    '${game.score}',
                    key: ValueKey(game.score),
                    style: const TextStyle(
                      color: AppColors.textHi, fontSize: 28, fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (game.combo >= 2)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.accent2, AppColors.gold]),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(children: [
                const Icon(Icons.bolt_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 4),
                Text('x${game.combo} COMBO',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
              ]),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('REKOR', style: TextStyle(
                  color: AppColors.textLow, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 2)),
                const SizedBox(height: 2),
                Text('$hi', style: const TextStyle(
                  color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.w800)),
              ],
            )
        ],
      ),
    );
  }
}
