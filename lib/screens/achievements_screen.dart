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
    _Ach('combo_7',     '💥 Combo Tanrısı', '7 zincir combo yap.'),
    _Ach('combo_10',    '🌟 Efsanevi Combo', '10 zincir combo yap.'),
    _Ach('score_1k',    '⭐ 1.000 Puan', 'Tek oyunda 1.000 skora ulaş.'),
    _Ach('score_5k',    '🌟 5.000 Puan', 'Tek oyunda 5.000 skora ulaş.'),
    _Ach('score_10k',   '💎 10.000 Puan', 'Tek oyunda 10.000 skora ulaş.'),
    _Ach('score_25k',   '👑 25.000 Puan', 'Tek oyunda 25.000 skora ulaş.'),
    _Ach('score_50k',   '🏆 50.000 Puan', 'Tek oyunda 50.000 skora ulaş.'),
    _Ach('score_100k',  '🚀 100.000 Puan', 'Tek oyunda 100.000 skora ulaş.'),
    _Ach('play_10',     '🕹 10 Oyun', '10 oyun oyna.'),
    _Ach('play_50',     '🎮 50 Oyun', '50 oyun oyna.'),
    _Ach('play_100',    '🕹️ 100 Oyun', '100 oyun oyna.'),
    _Ach('play_500',    '🎯 500 Oyun', '500 oyun oyna.'),
    _Ach('streak_3',    '📅 3 Gün Üst Üste', '3 gün üst üste günlük ödül al.'),
    _Ach('streak_7',    '📆 1 Hafta Seri', '7 gün üst üste günlük ödül al.'),
    _Ach('streak_14',   '🗓️ 2 Hafta Seri', '14 gün üst üste oyna.'),
    _Ach('streak_30',   '🏅 1 Ay Seri', '30 gün üst üste oyna.'),
    _Ach('first_purchase','💳 İlk Alışveriş', 'İlk satın almanı tamamla.'),
    _Ach('adventure_first_clear','🏞️ İlk Macera', 'İlk macera bölümünü tamamla.'),
    _Ach('adventure_50','🗺️ Yarı Yolda', '50 macera bölümünü bitir.'),
    _Ach('adventure_100','🌄 Maceracı', '100 macera bölümünü bitir.'),
    _Ach('adventure_all','👑 Tüm Macera', '200 macera bölümünü bitir.'),
    _Ach('boss_first', '⚔️ İlk Boss', 'İlk boss\'u yen.'),
    _Ach('boss_10', '🛡️ Boss Avcısı', '10 boss yen.'),
    _Ach('wheel_first_win', '🎡 İlk Çarkı Kazandın', 'Şans çarkından ödül al.'),
    _Ach('battle_pass_max', '🎖️ Battle Pass Maks', 'Battle Pass\'ı 100. seviyeye getir.'),
    _Ach('all_skins', '🎨 Tüm Skinler', 'Tüm skinleri topla.'),
    _Ach('all_chars', '👥 Tüm Karakterler', 'Tüm karakterleri topla.'),
    _Ach('profile_lvl_10', '🎓 Seviye 10', 'Profil seviyeni 10\'a ulaştır.'),
    _Ach('profile_lvl_25', '🎓 Seviye 25', 'Profil seviyeni 25\'e ulaştır.'),
    _Ach('profile_lvl_50', '🎓 Seviye 50', 'Profil seviyeni 50\'ye ulaştır.'),
    _Ach('profile_lvl_100','🎓 Seviye 100', 'Profil seviyeni 100\'e ulaştır.'),
    _Ach('quest_100', '✅ 100 Görev', 'Toplam 100 görev tamamla.'),
    _Ach('share_game', '📣 Paylaş', 'Oyunu arkadaşınla paylaş.'),
  ];

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final unlocked = player.achievements;
    final percent = (unlocked.length / _all.length).clamp(0, 1).toDouble();
    return Scaffold(
      appBar: AppBar(title: Text('ROZETLER (${unlocked.length}/${_all.length})')),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: percent, minHeight: 10,
                  backgroundColor: AppColors.panel,
                  valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                        : const LinearGradient(colors: [AppColors.panel, AppColors.panelLight]),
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
          ]),
        ),
      ),
    );
  }
}

class _Ach {
  final String id, title, subtitle;
  _Ach(this.id, this.title, this.subtitle);
}
