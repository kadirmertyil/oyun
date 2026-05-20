import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../models/character.dart';
import '../models/player_data.dart';
import '../services/iap_service.dart';
import '../widgets/animated_button.dart';
import '../widgets/coin_chip.dart';
import '../widgets/section_header.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, this.initialTab = 0});
  final int initialTab;
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 6, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    final iap = context.read<IapService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('MAĞAZA'),
        actions: [Padding(padding: const EdgeInsets.only(right: 12), child: Center(child: CurrencyBar(showEnergy: false)))],
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          indicatorColor: AppColors.gold,
          labelColor: AppColors.gold,
          unselectedLabelColor: AppColors.textMed,
          tabs: const [
            Tab(text: '💰 Coin'),
            Tab(text: '💎 Elmas'),
            Tab(text: '🎁 Paket'),
            Tab(text: '🎨 Skin'),
            Tab(text: '🌌 Tema'),
            Tab(text: '⚡ Booster'),
          ],
        ),
      ),
      body: Container(
        decoration: AppTheme.backgroundFor(player.selectedTheme),
        child: TabBarView(
          controller: _tab,
          children: [
            _CoinTab(iap: iap),
            _GemTab(iap: iap),
            _BundleTab(iap: iap, player: player),
            _SkinTab(player: player),
            _ThemeTab(player: player),
            _BoosterTab(player: player),
          ],
        ),
      ),
    );
  }
}

class _CoinTab extends StatelessWidget {
  const _CoinTab({required this.iap});
  final IapService iap;
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: AppConfig.coinPackages.entries.map((e) {
        final product = iap.findProduct(e.key);
        return _ShopCard(
          icon: Icons.monetization_on_rounded,
          iconColor: AppColors.gold,
          title: '${e.value} Coin',
          subtitle: product?.price ?? '...',
          onTap: () => iap.buy(e.key),
        );
      }).toList(),
    );
  }
}

class _GemTab extends StatelessWidget {
  const _GemTab({required this.iap});
  final IapService iap;
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: AppConfig.gemPackages.entries.map((e) {
        final product = iap.findProduct(e.key);
        return _ShopCard(
          icon: Icons.diamond_rounded,
          iconColor: AppColors.gem,
          title: '${e.value} Elmas',
          subtitle: product?.price ?? '...',
          onTap: () => iap.buy(e.key),
        );
      }).toList(),
    );
  }
}

class _BundleTab extends StatelessWidget {
  const _BundleTab({required this.iap, required this.player});
  final IapService iap;
  final PlayerData player;
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ShopCard(icon: Icons.card_giftcard, iconColor: AppColors.accent2,
          title: 'Starter Pack', subtitle: iap.findProduct(AppConfig.iapStarterPack)?.price ?? '...',
          onTap: () => iap.buy(AppConfig.iapStarterPack)),
        _ShopCard(icon: Icons.local_offer, iconColor: AppColors.warning,
          title: 'Haftalık Fırsat', subtitle: iap.findProduct(AppConfig.iapWeeklyDeal)?.price ?? '...',
          onTap: () => iap.buy(AppConfig.iapWeeklyDeal)),
        _ShopCard(icon: Icons.block_rounded, iconColor: AppColors.danger,
          title: 'Reklamları Kaldır', subtitle: iap.findProduct(AppConfig.iapRemoveAds)?.price ?? '...',
          badge: player.removeAdsPurchased ? 'ALINDI' : null,
          onTap: player.removeAdsPurchased ? null : () => iap.buy(AppConfig.iapRemoveAds)),
        _ShopCard(icon: Icons.workspace_premium, iconColor: AppColors.gold,
          title: 'VIP Üyelik (30 gün)', subtitle: iap.findProduct(AppConfig.iapVip)?.price ?? '...',
          badge: player.vipMember ? 'AKTİF' : null,
          onTap: player.vipMember ? null : () => iap.buy(AppConfig.iapVip)),
      ],
    );
  }
}

class _SkinTab extends StatelessWidget {
  const _SkinTab({required this.player});
  final PlayerData player;
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: SkinCatalog.all.map((skin) {
        final owned = player.ownedSkins.contains(skin.id);
        final selected = player.selectedSkin == skin.id;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [skin.palette.first, skin.palette.last]),
            borderRadius: BorderRadius.circular(16),
            border: selected ? Border.all(color: AppColors.gold, width: 3) : null,
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(skin.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
              Text(skin.desc, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ])),
            if (selected)
              const Icon(Icons.check_circle, color: AppColors.gold, size: 28)
            else if (owned)
              TextButton(onPressed: () => player.setSelectedSkin(skin.id),
                child: const Text('SEÇ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)))
            else
              _PriceButton(coins: skin.priceCoins, gems: skin.priceGems,
                onTap: () async {
                  if (skin.priceGems > 0) {
                    if (await player.spendGems(skin.priceGems)) { await player.ownSkin(skin.id); }
                  } else {
                    if (await player.spendCoins(skin.priceCoins)) { await player.ownSkin(skin.id); }
                  }
                }),
          ]),
        );
      }).toList(),
    );
  }
}

class _ThemeTab extends StatelessWidget {
  const _ThemeTab({required this.player});
  final PlayerData player;
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: BoardThemeCatalog.all.map((theme) {
        final owned = player.ownedThemes.contains(theme.id);
        final selected = player.selectedTheme == theme.id;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: theme.bgGradient),
            borderRadius: BorderRadius.circular(16),
            border: selected ? Border.all(color: AppColors.gold, width: 3) : null,
          ),
          child: Row(children: [
            Expanded(child: Text(theme.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16))),
            if (selected)
              const Icon(Icons.check_circle, color: AppColors.gold, size: 28)
            else if (owned)
              TextButton(onPressed: () => player.setSelectedTheme(theme.id),
                child: const Text('SEÇ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)))
            else
              _PriceButton(coins: theme.priceCoins, gems: theme.priceGems,
                onTap: () async {
                  if (theme.priceGems > 0) {
                    if (await player.spendGems(theme.priceGems)) { await player.ownTheme(theme.id); }
                  } else {
                    if (await player.spendCoins(theme.priceCoins)) { await player.ownTheme(theme.id); }
                  }
                }),
          ]),
        );
      }).toList(),
    );
  }
}

class _BoosterTab extends StatelessWidget {
  const _BoosterTab({required this.player});
  final PlayerData player;
  @override
  Widget build(BuildContext context) {
    final items = [
      ('bomb', 'Bomba', Icons.bolt_rounded, AppConfig.powerUpBombCost),
      ('lineClear', 'Sıra Sil', Icons.cleaning_services_rounded, AppConfig.powerUpLineCost),
      ('shuffle', 'Karıştır', Icons.shuffle_rounded, AppConfig.powerUpShuffleCost),
      ('undo', 'Geri Al', Icons.undo_rounded, AppConfig.powerUpUndoCost),
      ('hammer', 'Çekiç', Icons.build_rounded, AppConfig.powerUpHammerCost),
      ('swap', 'Takas', Icons.swap_horiz_rounded, AppConfig.powerUpSwapCost),
      ('freeze', 'Dondur', Icons.ac_unit_rounded, AppConfig.powerUpFreezeCost),
      ('rainbow', 'Gökkuşağı', Icons.gradient_rounded, AppConfig.powerUpRainbowCost),
      ('magnet', 'Mıknatıs', Icons.adjust_rounded, AppConfig.powerUpMagnetCost),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: items.map((item) {
        final inv = player.inventory[item.$1] ?? 0;
        return _ShopCard(
          icon: item.$3, iconColor: AppColors.accent,
          title: '${item.$2} (Envanter: $inv)',
          subtitle: '${item.$4} coin',
          onTap: () async {
            if (await player.spendCoins(item.$4)) {
              await player.addPowerUp(item.$1, 1);
            }
          },
        );
      }).toList(),
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.icon, required this.iconColor, required this.title, required this.subtitle, this.onTap, this.badge});
  final IconData icon;
  final Color iconColor;
  final String title, subtitle;
  final VoidCallback? onTap;
  final String? badge;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppTheme.panelDecoration,
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: iconColor.withOpacity(0.18), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(title, style: const TextStyle(color: AppColors.textHi, fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textMed, fontSize: 12)),
        trailing: badge != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(8)),
              child: Text(badge!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 10)),
            )
          : const Icon(Icons.chevron_right_rounded, color: AppColors.textMed),
      ),
    );
  }
}

class _PriceButton extends StatelessWidget {
  const _PriceButton({required this.coins, required this.gems, required this.onTap});
  final int coins, gems;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isGem = gems > 0;
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: isGem ? AppColors.gem : AppColors.gold,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(isGem ? Icons.diamond_rounded : Icons.monetization_on, size: 14, color: Colors.white),
        const SizedBox(width: 4),
        Text('${isGem ? gems : coins}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
      ]),
    );
  }
}
