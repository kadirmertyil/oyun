import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/player_data.dart';
import '../services/iap_service.dart';
import '../services/tutorial_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final iap = context.read<IapService>();
    final tutorial = context.read<TutorialService>();
    return Scaffold(
      appBar: AppBar(title: const Text('AYARLAR')),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Section('Ses & Titreşim'),
              _SwitchTile(title: 'Ses Efektleri', value: player.soundEnabled,
                onChanged: player.setSoundEnabled, icon: Icons.volume_up_rounded),
              _SwitchTile(title: 'Müzik', value: player.musicEnabled,
                onChanged: player.setMusicEnabled, icon: Icons.music_note_rounded),
              _SwitchTile(title: 'Titreşim', value: player.hapticEnabled,
                onChanged: player.setHapticEnabled, icon: Icons.vibration_rounded),
              _SwitchTile(title: 'Bildirimler', value: player.notifEnabled,
                onChanged: player.setNotifEnabled, icon: Icons.notifications_rounded),

              const SizedBox(height: 16),
              _Section('Dil'),
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: AppTheme.panelDecoration,
                child: Row(
                  children: [
                    const Padding(padding: EdgeInsets.all(14), child: Icon(Icons.language_rounded, color: AppColors.textHi)),
                    Expanded(child: Text('Mevcut: ${player.locale.toUpperCase()}',
                      style: const TextStyle(color: AppColors.textHi, fontWeight: FontWeight.w600))),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'tr', label: Text('TR')),
                        ButtonSegment(value: 'en', label: Text('EN')),
                      ],
                      selected: {player.locale},
                      onSelectionChanged: (s) {
                        final lang = s.first;
                        player.setLocale(lang);
                        I18n.setLocale(lang);
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              _Section('Profil'),
              _ActionTile(
                title: 'Adımı Değiştir (${player.playerName})',
                icon: Icons.edit_rounded,
                onTap: () async {
                  final ctl = TextEditingController(text: player.playerName);
                  final res = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('İsim'),
                      content: TextField(controller: ctl, maxLength: 16,
                        decoration: const InputDecoration(hintText: 'Oyuncu adın')),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Vazgeç')),
                        FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: const Text('Kaydet')),
                      ],
                    ),
                  );
                  if (res != null) await player.setPlayerName(res);
                },
              ),

              const SizedBox(height: 16),
              _Section('Hesap & Veri'),
              _ActionTile(
                title: 'Satın Almaları Geri Yükle',
                icon: Icons.restore_rounded,
                onTap: iap.restorePurchases,
              ),
              _ActionTile(
                title: 'Tutorial\'ı Tekrar Göster',
                icon: Icons.help_outline_rounded,
                onTap: () async {
                  await tutorial.reset();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Bir sonraki açılışta tutorial gösterilecek.')),
                    );
                  }
                },
              ),
              _ActionTile(
                title: 'Profilimi Paylaş',
                icon: Icons.share_rounded,
                onTap: () async {
                  await Share.share(
                    'BlockBlast Mania\'da seviye ${player.level}, rekor ${player.highScore}! Sen de oyna 🎮',
                  );
                  await player.unlockAchievement('share_game');
                },
              ),

              const SizedBox(height: 16),
              _Section('Bilgi'),
              _ActionTile(title: 'Gizlilik Politikası', icon: Icons.privacy_tip_rounded,
                onTap: () => _open('https://example.com/privacy')),
              _ActionTile(title: 'Kullanım Koşulları', icon: Icons.description_rounded,
                onTap: () => _open('https://example.com/terms')),
              _ActionTile(title: 'Bize Ulaşın', icon: Icons.contact_support_rounded,
                onTap: () => _open('mailto:support@example.com')),
              _ActionTile(title: 'Beğen & Puan Ver', icon: Icons.star_rate_rounded,
                onTap: () => _open('https://play.google.com/store')),

              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: Text('BlockBlast Mania v2.0.0',
                    style: TextStyle(color: AppColors.textLow, fontSize: 12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    try { await launchUrl(uri, mode: LaunchMode.externalApplication); } catch (_) {}
  }
}

class _Section extends StatelessWidget {
  const _Section(this.t);
  final String t;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Text(t, style: const TextStyle(color: AppColors.textMed, fontWeight: FontWeight.w700, letterSpacing: 1)),
  );
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({required this.title, required this.value, required this.onChanged, required this.icon});
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: AppTheme.panelDecoration,
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.accent,
        title: Row(children: [
          Icon(icon, color: AppColors.textHi),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(color: AppColors.textHi, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.title, required this.icon, required this.onTap});
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: AppTheme.panelDecoration,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.textHi),
        title: Text(title, style: const TextStyle(color: AppColors.textHi, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMed),
      ),
    );
  }
}
