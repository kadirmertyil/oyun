import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/character.dart';
import '../models/player_data.dart';
import '../widgets/coin_chip.dart';
import '../widgets/section_header.dart';

class CharacterSelectScreen extends StatelessWidget {
  const CharacterSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerData>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('KARAKTERLER'),
        actions: const [Padding(padding: EdgeInsets.only(right: 12),
          child: Center(child: CurrencyBar(showEnergy: false)))],
      ),
      body: Container(
        decoration: AppTheme.backgroundFor(p.selectedTheme),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionHeader(
                title: 'Karakterini Seç',
                subtitle: 'Her karakterin özel bir buff\'ı var',
              ),
              ...CharacterCatalog.all.map((c) {
                final owned = p.ownedCharacters.contains(c.id);
                final selected = p.selectedCharacter == c.id;
                final canAffordCoin = c.priceCoins > 0 && p.coins >= c.priceCoins;
                final canAffordGem = c.priceGems > 0 && p.gems >= c.priceGems;
                final canBuy = (c.priceCoins > 0 && canAffordCoin) ||
                              (c.priceGems > 0 && canAffordGem);
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [c.color, c.color.withOpacity(0.5)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: selected
                      ? Border.all(color: AppColors.gold, width: 3) : null,
                    boxShadow: selected ? [BoxShadow(
                      color: c.color.withOpacity(0.5),
                      blurRadius: 18, offset: const Offset(0, 6))] : null,
                  ),
                  child: Row(children: [
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(c.icon, size: 36, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text(c.name, style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 17)),
                          if (c.premium) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.workspace_premium,
                              color: AppColors.gold, size: 16),
                          ],
                        ]),
                        const SizedBox(height: 2),
                        Text(c.desc, style: const TextStyle(
                          color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 6),
                        Wrap(spacing: 6, children: [
                          if (c.scoreBuff > 1.0)
                            _Buff(label: 'Skor +%${((c.scoreBuff - 1) * 100).round()}'),
                          if (c.coinBuff > 1.0)
                            _Buff(label: 'Coin +%${((c.coinBuff - 1) * 100).round()}'),
                          if (c.xpBuff > 1.0)
                            _Buff(label: 'XP +%${((c.xpBuff - 1) * 100).round()}'),
                          if (c.gemBuff > 1.0)
                            _Buff(label: 'Gem +%${((c.gemBuff - 1) * 100).round()}'),
                        ]),
                      ],
                    )),
                    const SizedBox(width: 8),
                    if (selected)
                      const Icon(Icons.check_circle,
                        color: AppColors.gold, size: 32)
                    else if (owned)
                      ElevatedButton(
                        onPressed: () => p.setSelectedCharacter(c.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: c.color,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('SEÇ',
                          style: TextStyle(fontWeight: FontWeight.w900)),
                      )
                    else
                      ElevatedButton(
                        onPressed: !canBuy ? null : () async {
                          if (c.priceGems > 0) {
                            if (await p.spendGems(c.priceGems)) {
                              await p.ownCharacter(c.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${c.name} alındı!')));
                              }
                            }
                          } else if (c.priceCoins > 0) {
                            if (await p.spendCoins(c.priceCoins)) {
                              await p.ownCharacter(c.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${c.name} alındı!')));
                              }
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.priceGems > 0
                            ? AppColors.gem : AppColors.gold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(c.priceGems > 0
                            ? Icons.diamond_rounded
                            : Icons.monetization_on_rounded,
                            size: 14, color: Colors.white),
                          const SizedBox(width: 3),
                          Text('${c.priceGems > 0 ? c.priceGems : c.priceCoins}',
                            style: const TextStyle(fontWeight: FontWeight.w900,
                              fontSize: 13)),
                        ]),
                      ),
                  ]),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _Buff extends StatelessWidget {
  const _Buff({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.gold,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(label, style: const TextStyle(
      color: Colors.black87, fontSize: 10, fontWeight: FontWeight.w900)),
  );
}
