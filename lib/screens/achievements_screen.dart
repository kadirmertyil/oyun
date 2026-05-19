import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/player_data.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  static final _all = <_Ach>[
    _Ach('first_clear', '🎯 İlk Temizlik', 'İlk satır/sütun temizliğini yap.'),
    _Ach('combo_3',     '🔥 Combo Ustası', '3 zincir combo yap.'),
    _Ach('combo_5',     '⚡ Combo Efsanesi', '5 zincir combo yap.'),
    _Ach('score_1k',    '⭐ 1.000 Puan', 'Tek oyunda 1.000 skora ulaş.'),
    _Ach('score_5k',    '🌟 5.000 Puan', 'Tek oyunda 5.000 skora ulaş.'),
    _Ach('score_10k',   '💎 10.000 Puan', 'Tek oyunda 10.000 skora ulaş.'),
    _Ach('play_10',     '🕹 10 Oyun', '10 oyun oyna.'),
    _Ach('play_50',     '🎮 50 Oyun', '50 oyun oyna.'),
    _Ach('streak_3',    '📅 3 Gün Üst Üste', '3 gün üst üste günlük ödül al.'),
    _Ach('streak_7',    '🏆 1 Haftalık Seri', '7 gün üst üste günlük ödül al.'),
    _Ach('first_purchase','💳 İlk Alışveriş', 'İlk satın almanı tamamla.'),
  ];

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final unlocked = player.achievements;
    return Scaffold(
      appBar: AppBar(title: const Text('ROZETLER')),
      body: Container(
        decoration: AppTheme.backgroundGradient,
        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _all.length,
            itemBuilder: (ctx, i) {
              final a = _all[i];
              final has = unlocked.contains(a.id);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: has
                    ? const LinearGradient(colors: [AppColors.accent, AppColors.accent2])
                    : LinearGradient(colors: [AppColors.panel, AppColors.panelLight]),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Row(
                  children: [
                    Icon(has ? Icons.emoji_events_rounded : Icons.lock_rounded,
                      color: has ? AppColors.gold : AppColors.textLow, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.title, style: TextStyle(
                            color: has ? Colors.white : AppColors.textMed,
                            fontWeight: FontWeight.w800, fontSize: 15)),
                          Text(a.subtitle, style: TextStyle(
                            color: has ? Colors.white70 : AppColors.textLow, fontSize: 12)),
                        ],
                      ),
                    ),
                    if (has) const Icon(Icons.check_circle_rounded, color: Colors.white),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Ach {
  final String id, title, subtitle;
  _Ach(this.id, this.title, this.subtitle);
}
