import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../core/theme.dart';
import '../models/quest.dart';

/// Görev kartı.
class QuestCard extends StatelessWidget {
  const QuestCard({
    super.key,
    required this.quest,
    required this.onClaim,
  });

  final Quest quest;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final canClaim = quest.isComplete && !quest.claimed;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: quest.claimed ? 0.5 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: AppTheme.panelDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: (canClaim ? AppColors.success : AppColors.accent).withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  quest.weekly ? Icons.calendar_view_week_rounded : Icons.today_rounded,
                  color: canClaim ? AppColors.success : AppColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(quest.description, style: const TextStyle(
                      color: AppColors.textHi, fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 6),
                    LinearPercentIndicator(
                      lineHeight: 8,
                      percent: quest.progressPercent,
                      progressColor: canClaim ? AppColors.success : AppColors.accent,
                      backgroundColor: AppColors.panelLight,
                      barRadius: const Radius.circular(6),
                      padding: EdgeInsets.zero,
                      animation: true,
                      animationDuration: 600,
                      trailing: Text('${quest.progress}/${quest.target}', style: const TextStyle(
                        color: AppColors.textMed, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              _RewardChip(icon: Icons.monetization_on_rounded, color: AppColors.gold, value: quest.rewardCoins),
              const SizedBox(width: 8),
              _RewardChip(icon: Icons.diamond_rounded, color: AppColors.gem, value: quest.rewardGems),
              const SizedBox(width: 8),
              _RewardChip(icon: Icons.bolt_rounded, color: AppColors.accent2, value: quest.rewardSeasonXp, suffix: ' BP'),
              const Spacer(),
              if (canClaim)
                ElevatedButton(
                  onPressed: onClaim,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('AL', style: TextStyle(fontWeight: FontWeight.w900)),
                )
              else if (quest.claimed)
                const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 22),
            ]),
          ],
        ),
      ),
    );
  }
}

class _RewardChip extends StatelessWidget {
  const _RewardChip({required this.icon, required this.color, required this.value, this.suffix = ''});
  final IconData icon;
  final Color color;
  final int value;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    if (value <= 0) return const SizedBox();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 3),
        Text('$value$suffix', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11)),
      ]),
    );
  }
}
