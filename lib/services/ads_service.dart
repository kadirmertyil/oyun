import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/config.dart';
import '../models/player_data.dart';
import 'telemetry_service.dart';

/// Reklam yöneticisi: Banner, Interstitial, Rewarded, RewardedInterstitial.
class AdsService {
  AdsService({required this.playerData});

  final PlayerData playerData;

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  RewardedInterstitialAd? _rewardedInterstitial;
  DateTime? _lastInterstitialShown;
  bool _interstitialLoading = false;
  bool _rewardedLoading = false;
  bool _rewardedIntLoading = false;

  bool get _noAds => playerData.removeAdsPurchased || playerData.vipMember;

  Future<void> init() async {
    if (_noAds) return;
    _loadInterstitial();
    _loadRewarded();
    _loadRewardedInterstitial();
  }

  // ─── Banner ───────────────────────────────────────────────────────────────
  BannerAd createBanner() {
    return BannerAd(
      adUnitId: AppConfig.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => TelemetryService.instance.adImpression('banner'),
        onAdFailedToLoad: (ad, err) {
          debugPrint('[Ads] banner fail: ${err.message}');
          ad.dispose();
        },
      ),
    );
  }

  // ─── Interstitial ─────────────────────────────────────────────────────────
  void _loadInterstitial() {
    if (_noAds || _interstitialLoading) return;
    _interstitialLoading = true;
    InterstitialAd.load(
      adUnitId: AppConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          _interstitialLoading = false;
        },
        onAdFailedToLoad: (err) {
          debugPrint('[Ads] interstitial load fail: ${err.message}');
          _interstitialLoading = false;
        },
      ),
    );
  }

  /// Oyun sayısına ve süre aralığına göre interstitial göster.
  Future<void> maybeShowInterstitial({required int gamesPlayed}) async {
    if (_noAds) return;
    if (gamesPlayed < AppConfig.interstitialMinGames) return;
    if (gamesPlayed % AppConfig.interstitialEveryGames != 0) return;
    if (_lastInterstitialShown != null) {
      final elapsed = DateTime.now().difference(_lastInterstitialShown!);
      if (elapsed < AppConfig.interstitialMinInterval) return;
    }
    await _showInterstitial();
  }

  Future<void> _showInterstitial() async {
    if (_interstitial == null) { _loadInterstitial(); return; }
    _interstitial!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) { ad.dispose(); _interstitial = null; _loadInterstitial(); },
      onAdFailedToShowFullScreenContent: (ad, err) { ad.dispose(); _interstitial = null; _loadInterstitial(); },
    );
    await _interstitial!.show();
    _lastInterstitialShown = DateTime.now();
    TelemetryService.instance.adImpression('interstitial');
  }

  // ─── Rewarded ─────────────────────────────────────────────────────────────
  void _loadRewarded() {
    if (_rewardedLoading) return;
    _rewardedLoading = true;
    RewardedAd.load(
      adUnitId: AppConfig.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) { _rewarded = ad; _rewardedLoading = false; },
        onAdFailedToLoad: (err) {
          debugPrint('[Ads] rewarded load fail: ${err.message}');
          _rewardedLoading = false;
        },
      ),
    );
  }

  Future<void> showRewarded({required VoidCallback onRewarded}) async {
    if (_rewarded == null) { _loadRewarded(); return; }
    _rewarded!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) { ad.dispose(); _rewarded = null; _loadRewarded(); },
      onAdFailedToShowFullScreenContent: (ad, err) { ad.dispose(); _rewarded = null; _loadRewarded(); },
    );
    await _rewarded!.show(onUserEarnedReward: (_, reward) {
      onRewarded();
      TelemetryService.instance.adReward('rewarded', value: reward.amount);
    });
    TelemetryService.instance.adImpression('rewarded');
  }

  // ─── Rewarded Interstitial ────────────────────────────────────────────────
  void _loadRewardedInterstitial() {
    if (_rewardedIntLoading) return;
    _rewardedIntLoading = true;
    RewardedInterstitialAd.load(
      adUnitId: AppConfig.rewardedInterstitialAdUnitId,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) { _rewardedInterstitial = ad; _rewardedIntLoading = false; },
        onAdFailedToLoad: (err) {
          debugPrint('[Ads] rewarded_int load fail: ${err.message}');
          _rewardedIntLoading = false;
        },
      ),
    );
  }

  Future<void> showRewardedInterstitial({required VoidCallback onRewarded}) async {
    if (_rewardedInterstitial == null) { _loadRewardedInterstitial(); return; }
    _rewardedInterstitial!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) { ad.dispose(); _rewardedInterstitial = null; _loadRewardedInterstitial(); },
      onAdFailedToShowFullScreenContent: (ad, err) { ad.dispose(); _rewardedInterstitial = null; _loadRewardedInterstitial(); },
    );
    await _rewardedInterstitial!.show(onUserEarnedReward: (_, reward) {
      onRewarded();
      TelemetryService.instance.adReward('rewarded_interstitial', value: reward.amount);
    });
    TelemetryService.instance.adImpression('rewarded_interstitial');
  }

  /// Tüm reklam kaynaklarını temizle.
  void dispose() {
    _interstitial?.dispose();
    _rewarded?.dispose();
    _rewardedInterstitial?.dispose();
  }
}
