import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/player_data.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/level_progress.dart';
import '../widgets/section_header.dart';
import 'character_select_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerData>();
    return Scaffold(
      appBar: AppBar(title: const Text('PROFİL')),
      body: Container(
        decoration: AppTheme.backgroundFor(p.selectedTheme),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(child: AvatarWidget(avatarId: p.selectedAvatar, size: 80)),
              const SizedBox(height: 12),
              Center(child: Text(p.playerName, style: const TextStyle(
                color: AppColors.textHi, fontSize: 22, fontWeight: FontWeight.w900))),
              const SizedBox(height: 8),
              LevelProgressBar(player: p),
              const SizedBox(height: 16),
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                decoration: AppTheme.panelDecoration,
                child: ListTile(
                  onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CharacterSelectScreen())),
                  leading: const Icon(Icons.person_rounded, color: AppColors.accent),
                  title: const Text('Karakter Seç',
                    style: TextStyle(color: AppColors.textHi, fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMed),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'İstatistikler'),
              _StatTile('Oynanan Oyun', '${p.gamesPlayed}'),
              _StatTile('En Yüksek Skor', '${p.highScore}'),
              _StatTile('Toplam Skor', '${p.totalScoreEver}'),
              _StatTile('Temizlenen Sıra', '${p.totalLinesCleared}'),
              _StatTile('Yerleştirilen Hücre', '${p.totalCellsPlaced}'),
              _StatTile('Macera İlerlemesi', '${p.adventureLevel}/200'),
              _StatTile('Macera Yıldızları', '${p.adventureTotalStars}'),
              _StatTile('Boss Yenilen', '${p.bossDefeated}'),
              _StatTile('Günlük Seri', '${p.dailyStreak} gün'),
              _StatTile('Oynama Serisi', '${p.playStreakDays} gün'),
              _StatTile('Tamamlanan Görev', '${p.questsCompletedTotal}'),
              _StatTile('Başarım', '${p.achievements.length}'),
              const SizedBox(height: 16),
              const SectionHeader(title: 'Koleksiyon'),
              _StatTile('Skinler', '${p.ownedSkins.length}/${SkinCatalog.all.length}'),
              _StatTile('Temalar', '${p.ownedThemes.length}/${BoardThemeCatalog.all.length}'),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: AppTheme.panelDecoration,
      child: Row(children: [
        Expanded(child: Text(label, style: const TextStyle(
          color: AppColors.textMed, fontWeight: FontWeight.w600))),
        Text(value, style: const TextStyle(
          color: AppColors.textHi, fontWeight: FontWeight.w800, fontSize: 15)),
      ]),
    );
  }
}
