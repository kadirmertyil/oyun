import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../core/theme.dart';
import '../models/player_data.dart';

/// Profil seviyesi ilerleme çubuğu.
class LevelProgressBar extends StatelessWidget {
  const LevelProgressBar({super.key, required this.player, this.compact = false});
  final PlayerData player;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final span = player.xpSpanForLevel == 0 ? 1 : player.xpSpanForLevel;
    final pct = (player.xpProgressInLevel / span).clamp(0, 1).toDouble();
    return LinearPercentIndicator(
      lineHeight: compact ? 6 : 10,
      percent: pct,
      progressColor: AppColors.accent,
      backgroundColor: AppColors.panelLight,
      barRadius: const Radius.circular(6),
      padding: EdgeInsets.zero,
      animation: true,
      animationDuration: 600,
      leading: compact ? null : Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text('Sv ${player.level}',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
      ),
      trailing: compact ? null : Text('${player.xpProgressInLevel}/$span XP',
        style: const TextStyle(color: AppColors.textMed, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}
