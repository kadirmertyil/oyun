import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/game_state.dart';
import '../models/player_data.dart';

/// Mod-aware skor paneli: hedef, süre, hamle, boss HP gösterir.
class ScorePanel extends StatelessWidget {
  const ScorePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final hi = context.watch<PlayerData>().highScore;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: AppTheme.panelDecoration,
      child: Column(
        children: [
          Row(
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
                          color: AppColors.textHi, fontSize: 26, fontWeight: FontWeight.w800),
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
                      color: AppColors.gold, fontSize: 20, fontWeight: FontWeight.w800)),
                  ],
                ),
            ],
          ),
          // Mod-spesifik info
          if (_extra(game) != null) ...[
            const SizedBox(height: 10),
            _extra(game)!,
          ],
        ],
      ),
    );
  }

  Widget? _extra(GameState g) {
    final widgets = <Widget>[];
    if (g.timeLeftSec > 0) {
      widgets.add(_metric(Icons.timer_rounded,
        '${g.timeLeftSec}s',
        AppColors.warning,
      ));
    }
    if (g.movesLeft > 0) {
      widgets.add(_metric(Icons.touch_app_rounded,
        '${g.movesLeft}',
        AppColors.accent,
      ));
    }
    if (g.goal != LevelGoalLite.endless && g.goalTarget > 0) {
      final progress = _goalProgress(g);
      widgets.add(_metric(Icons.flag_rounded,
        '$progress/${g.goalTarget}',
        AppColors.success,
      ));
    }
    if (g.bossHp != null && g.bossMaxHp != null) {
      final pct = (g.bossHp! / g.bossMaxHp!).clamp(0, 1).toDouble();
      widgets.add(Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('BOSS HP', style: TextStyle(
              color: AppColors.danger, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 2)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 10,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation(AppColors.danger),
              ),
            ),
            const SizedBox(height: 2),
            Text('${g.bossHp} / ${g.bossMaxHp}',
              style: const TextStyle(color: AppColors.textHi, fontSize: 11, fontWeight: FontWeight.w700)),
          ],
        ),
      ));
    }
    if (widgets.isEmpty) return null;
    return Row(children: widgets.map((w) => w is Expanded ? w : Padding(
      padding: const EdgeInsets.only(right: 10),
      child: w,
    )).toList());
  }

  int _goalProgress(GameState g) {
    switch (g.goal) {
      case LevelGoalLite.endless: return 0;
      case LevelGoalLite.scoreTarget:
      case LevelGoalLite.scoreInTime:
      case LevelGoalLite.scoreInMoves:
        return g.score;
      case LevelGoalLite.linesTarget: return g.linesClearedThisGame;
      case LevelGoalLite.placeTarget:
      case LevelGoalLite.surviveTarget: return g.placedThisGame;
      case LevelGoalLite.comboTarget: return g.bestCombo;
      case LevelGoalLite.defeatBoss: return g.bossHp != null ? (g.bossMaxHp! - g.bossHp!) : 0;
    }
  }

  Widget _metric(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
        ],
      ),
    );
  }
}
