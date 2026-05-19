import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme.dart';
import '../models/player_data.dart';
import '../services/iap_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final iap = context.read<IapService>();
    return Scaffold(
      appBar: AppBar(title: const Text('AYARLAR')),
      body: Container(
        decoration: AppTheme.backgroundGradient,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Section('Ses & Titreşim'),
              _SwitchTile(
                title: 'Ses Efektleri',
                value: player.soundEnabled,
                onChanged: player.setSoundEnabled,
                icon: Icons.volume_up_rounded,
              ),
              _SwitchTile(
                title: 'Müzik',
                value: player.musicEnabled,
                onChanged: player.setMusicEnabled,
                icon: Icons.music_note_rounded,
              ),
              _SwitchTile(
                title: 'Titreşim',
                value: player.hapticEnabled,
                onChanged: player.setHapticEnabled,
                icon: Icons.vibration_rounded,
              ),
              const SizedBox(height: 16),
              _Section('Hesap'),
              _ActionTile(
                title: 'Satın Almaları Geri Yükle',
                icon: Icons.restore_rounded,
                onTap: iap.restorePurchases,
              ),
              const SizedBox(height: 16),
              _Section('Bilgi'),
              _ActionTile(
                title: 'Gizlilik Politikası',
                icon: Icons.privacy_tip_rounded,
                onTap: () => _open('https://example.com/privacy'),
              ),
              _ActionTile(
                title: 'Kullanım Koşulları',
                icon: Icons.description_rounded,
                onTap: () => _open('https://example.com/terms'),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: Text('BlockBlast Mania v1.0.0',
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
