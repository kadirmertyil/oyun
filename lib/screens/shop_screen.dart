import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../models/player_data.dart';
import '../services/iap_service.dart';
import '../widgets/animated_button.dart';
import '../widgets/coin_chip.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  @override
  void initState() {
    super.initState();
    final iap = context.read<IapService>();
    iap.purchaseMessage.addListener(_onMsg);
  }

  void _onMsg() {
    final iap = context.read<IapService>();
    final msg = iap.purchaseMessage.value;
    if (msg == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    iap.purchaseMessage.value = null;
  }

  @override
  void dispose() {
    context.read<IapService>().purchaseMessage.removeListener(_onMsg);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iap = context.watch<IapService>();
    final player = context.watch<PlayerData>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('MAĞAZA'),
        actions: [
          const Padding(padding: EdgeInsets.only(right: 12), child: Center(child: CoinChip())),
        ],
      ),
      body: Container(
        decoration: AppTheme.backgroundGradient,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SectionTitle('💰 Coin Paketleri'),
              _CoinPackTile(id: AppConfig.iapCoinsSmall,  amount: 500,   label: 'Küçük Paket', highlight: false),
              _CoinPackTile(id: AppConfig.iapCoinsMedium, amount: 1500,  label: 'Orta Paket', highlight: true,  badge: 'POPÜLER'),
              _CoinPackTile(id: AppConfig.iapCoinsLarge,  amount: 4000,  label: 'Büyük Paket', highlight: false, badge: '%30 EKSTRA'),
              _CoinPackTile(id: AppConfig.iapCoinsMega,   amount: 12000, label: 'Mega Paket', highlight: true,  badge: 'EN İYİ DEĞER'),

              const SizedBox(height: 20),
              _SectionTitle('🎁 Özel Teklifler'),
              _PremiumTile(
                title: 'Reklamları Kaldır',
                subtitle: 'Banner ve geçiş reklamları kaldırılır.\nÖdüllü reklamlar (coin & revive) kalır.',
                icon: Icons.block_rounded,
                productId: AppConfig.iapRemoveAds,
                purchased: player.removeAdsPurchased,
              ),
              _PremiumTile(
                title: 'Premium Tema Paketi',
                subtitle: 'Tüm renk temalarını kalıcı olarak aç.',
                icon: Icons.palette_rounded,
                productId: AppConfig.iapPremiumThemes,
                purchased: player.premiumThemesPurchased,
              ),

              const SizedBox(height: 20),
              if (!iap.isAvailable)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.panelDecoration,
                  child: const Text(
                    'Mağaza şu an kullanılamıyor. Cihaz hesabını kontrol et.',
                    style: TextStyle(color: AppColors.textMed),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: iap.restorePurchases,
                child: const Text('Satın Almaları Geri Yükle'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(text, style: const TextStyle(color: AppColors.textHi, fontSize: 18, fontWeight: FontWeight.w800)),
    );
  }
}

class _CoinPackTile extends StatelessWidget {
  const _CoinPackTile({
    required this.id, required this.amount, required this.label,
    this.highlight = false, this.badge,
  });
  final String id;
  final int amount;
  final String label;
  final bool highlight;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final iap = context.watch<IapService>();
    final product = iap.findProduct(id);
    final price = product?.price ?? '-';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: highlight
          ? const LinearGradient(colors: [AppColors.accent, AppColors.accent2])
          : LinearGradient(colors: [AppColors.panel, AppColors.panelLight]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.monetization_on_rounded, color: AppColors.gold, size: 32),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(badge!, style: const TextStyle(
                      color: Colors.black87, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  ),
                Text('$amount Coin', style: const TextStyle(
                  color: AppColors.textHi, fontSize: 18, fontWeight: FontWeight.w800)),
                Text(label, style: const TextStyle(color: AppColors.textMed)),
              ],
            ),
          ),
          AnimatedButton(
            onTap: product == null ? null : () => iap.buy(id),
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(price, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _PremiumTile extends StatelessWidget {
  const _PremiumTile({
    required this.title, required this.subtitle,
    required this.icon, required this.productId,
    required this.purchased,
  });
  final String title, subtitle;
  final IconData icon;
  final String productId;
  final bool purchased;

  @override
  Widget build(BuildContext context) {
    final iap = context.watch<IapService>();
    final product = iap.findProduct(productId);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.panelDecoration,
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.accent, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.textHi, fontWeight: FontWeight.w800, fontSize: 15)),
                Text(subtitle, style: const TextStyle(color: AppColors.textMed, fontSize: 12)),
              ],
            ),
          ),
          if (purchased)
            const Padding(padding: EdgeInsets.symmetric(horizontal: 10),
              child: Icon(Icons.check_circle_rounded, color: AppColors.success, size: 28))
          else
            AnimatedButton(
              onTap: product == null ? null : () => iap.buy(productId),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(product?.price ?? '-', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            ),
        ],
      ),
    );
  }
}
