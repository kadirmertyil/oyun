import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../models/player_data.dart';
import '../services/ads_service.dart';

/// Adaptif boyutlu banner reklam. removeAds satın alınmışsa hiç render etmez.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final player = context.read<PlayerData>();
    if (player.removeAdsPurchased || player.vipMember) return;
    final ads = context.read<AdsService>();
    final ad = ads.createBanner();
    ad.load();
    _ad = ad;
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerData>();
    if (player.removeAdsPurchased || player.vipMember || _ad == null) return const SizedBox.shrink();
    if (!_loaded) {
      return const SizedBox(height: 50);
    }
    return Container(
      alignment: Alignment.center,
      width: _ad!.size.width.toDouble(),
      height: _ad!.size.height.toDouble(),
      child: AdWidget(ad: _ad!),
    );
  }
}
