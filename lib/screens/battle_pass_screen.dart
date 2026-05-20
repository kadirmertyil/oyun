import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/battle_pass.dart';
import '../models/player_data.dart';
import '../services/battle_pass_service.dart';
import '../widgets/animated_button.dart';
import '../widgets/section_header.dart';

class BattlePassScreen extends StatelessWidget {
  const BattlePassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final bps = context.watch<BattlePassService>();
    final tier = bps.currentTier;
    return Scaffold(
      appBar: AppBar(title: Text('BATTLE PASS • Sezon ${player.seasonId}')),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: Column(children: [
            // Progress bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Row(children: [
                  Text('Tier $tier / 100',
                    style: const TextStyle(color: AppColors.gold,
                      fontWeight: FontWeight.w900, fontSize: 18)),
                  const Spacer(),
                  Text('${player.seasonXp} XP',
                    style: const TextStyle(color: AppColors.textMed,
                      fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (tier / 100).clamp(0, 1),
                    minHeight: 12,
                    backgroundColor: AppColors.panel,
                    valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                  ),
                ),
                if (!player.battlePassPremium) ...[
                  const SizedBox(height: 12),
                  AnimatedButton(
                    gradient: const LinearGradient(
                      colors: [AppColors.accent, AppColors.accent2]),
                    onTap: () => bps.unlockPremium(fromGems: true),
                    child: const Text('PREMIUM AÇ (800 💎)',
                      style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.w900)),
                  ),
                ],
              ]),
            ),
            // Tier listesi
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: BattlePassCatalog.tiers.length,
                itemBuilder: (ctx, i) {
                  final t = BattlePassCatalog.tiers[i];
                  final reached = i < tier;
                  final freeKey = '${i}_f';
                  final premKey = '${i}_p';
                  final freeClaimed =
                    player.battlePassClaimed.contains(freeKey);
                  final premClaimed =
                    player.battlePassClaimed.contains(premKey);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: reached
                        ? AppColors.panelLight : AppColors.panel,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: reached
                        ? AppColors.gold.withOpacity(0.4)
                        : Colors.white.withOpacity(0.06)),
                    ),
                    child: Row(children: [
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: reached
                            ? AppColors.gold : AppColors.panelLight,
                          borderRadius: BorderRadius.circular(8)),
                        child: Center(child: Text('${i + 1}',
                          style: TextStyle(
                            color: reached
                              ? Colors.black : AppColors.textLow,
                            fontWeight: FontWeight.w900,
                            fontSize: 12))),
                      ),
                      const SizedBox(width: 10),
                      // Free
                      Expanded(child: _RewardChip(
                        reward: t.freeReward,
                        claimed: freeClaimed,
                        canClaim: reached && !freeClaimed,
                        onClaim: () => bps.claim(i, premium: false),
                      )),
                      const SizedBox(width: 6),
                      // Premium
                      Expanded(child: _RewardChip(
                        reward: t.premiumReward,
                        claimed: premClaimed,
                        canClaim: reached && !premClaimed
                          && player.battlePassPremium,
                        isPremium: true,
                        onClaim: () => bps.claim(i, premium: true),
                      )),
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

class _RewardChip extends StatelessWidget {
  const _RewardChip({
    required this.reward,
    required this.claimed,
    required this.canClaim,
    required this.onClaim,
    this.isPremium = false,
  });
  final TierReward reward;
  final bool claimed, canClaim, isPremium;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final color = isPremium ? AppColors.accent2 : AppColors.accent;
    return InkWell(
      onTap: canClaim ? onClaim : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: claimed
            ? AppColors.success.withOpacity(0.2)
            : color.withOpacity(canClaim ? 0.25 : 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: canClaim
            ? AppColors.gold : color.withOpacity(0.3)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(reward.icon, size: 16,
            color: claimed ? AppColors.success : color),
          const SizedBox(width: 4),
          Flexible(child: Text(
            '${reward.amount}',
            style: TextStyle(color: claimed
              ? AppColors.success : AppColors.textHi,
              fontWeight: FontWeight.w800, fontSize: 11),
            overflow: TextOverflow.ellipsis,
          )),
          if (claimed)
            const Icon(Icons.check, size: 14,
              color: AppColors.success),
        ]),
      ),
    );
  }
}
