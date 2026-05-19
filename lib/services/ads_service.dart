import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/config.dart';
import '../models/player_data.dart';

/// Google Mobile Ads sarmalayıcısı.
/// - Banner: HomeScreen / GameScreen alt kısmında
/// - Interstitial: belirli oyun aralıklarında, player.removeAds=false ise
/// - Rewarded: revive, çift coin, ekstra power-up için
class AdsService {
  AdsService({required this.playerData});

  final PlayerData playerData;

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;

  bool _interstitialReady = false;
  bool _rewardedReady = false;

  bool get isInterstitialReady => _interstitialReady;
  bool get isRewardedReady => _rewardedReady;
  bool get adsEnabled => !playerData.removeAdsPurchased;

  Future<void> preload() async {
    if (!adsEnabled) return;
    _loadInterstitial();
    _loadRewarded();
  }

  // ---------------------------------------------------------------- BANNER
  /// UI tarafında doğrudan oluşturulup dispose ediliyor (BannerAdWidget gibi).
  BannerAd createBanner({AdSize size = AdSize.banner}) {
    return BannerAd(
      adUnitId: AppConfig.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdFailedToLoad: (ad, err) {
          debugPrint('[Ads] Banner failed: $err');
          ad.dispose();
        },
      ),
    );
  }

  // ---------------------------------------------------------------- INTERSTITIAL
  void _loadInterstitial() {
    if (!adsEnabled) return;
    InterstitialAd.load(
      adUnitId: AppConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          _interstitialReady = true;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitial = null;
              _interstitialReady = false;
              _loadInterstitial();
            },
            onAdFailedToShowFullScreenContent: (ad, err) {
              ad.dispose();
              _interstitial = null;
              _interstitialReady = false;
              _loadInterstitial();
            },
          );
        },
        onAdFailedToLoad: (err) {
          debugPrint('[Ads] Interstitial failed: $err');
          _interstitialReady = false;
          // 30sn sonra tekrar dene
          Future.delayed(const Duration(seconds: 30), _loadInterstitial);
        },
      ),
    );
  }

  /// Oyun başına çağrılır; sıklığa göre gösterip true/false döner.
  Future<bool> maybeShowInterstitial({required int gamesPlayed}) async {
    if (!adsEnabled) return false;
    if (gamesPlayed < AppConfig.interstitialMinGames) return false;
    if (gamesPlayed % AppConfig.interstitialEveryGames != 0) return false;
    if (!_interstitialReady || _interstitial == null) {
      _loadInterstitial();
      return false;
    }
    try {
      await _interstitial!.show();
      return true;
    } catch (e) {
      debugPrint('[Ads] Interstitial show error: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------- REWARDED
  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: AppConfig.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          _rewardedReady = true;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _rewarded = null;
              _rewardedReady = false;
              _loadRewarded();
            },
            onAdFailedToShowFullScreenContent: (ad, err) {
              ad.dispose();
              _rewarded = null;
              _rewardedReady = false;
              _loadRewarded();
            },
          );
        },
        onAdFailedToLoad: (err) {
          debugPrint('[Ads] Rewarded failed: $err');
          _rewardedReady = false;
          Future.delayed(const Duration(seconds: 30), _loadRewarded);
        },
      ),
    );
  }

  /// Rewarded reklamı göster ve kullanıcı izlerse callback çağır
  Future<bool> showRewarded({required VoidCallback onRewarded}) async {
    if (!_rewardedReady || _rewarded == null) {
      _loadRewarded();
      return false;
    }
    bool earned = false;
    try {
      await _rewarded!.show(
        onUserEarnedReward: (ad, reward) {
          earned = true;
          onRewarded();
        },
      );
    } catch (e) {
      debugPrint('[Ads] Rewarded show error: $e');
      return false;
    }
    return earned;
  }

  void disposeAll() {
    _interstitial?.dispose();
    _rewarded?.dispose();
  }

  bool get isMobile => Platform.isAndroid || Platform.isIOS;
}
