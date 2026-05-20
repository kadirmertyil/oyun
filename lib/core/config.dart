import 'dart:io' show Platform;

/// Tüm üçüncü taraf entegrasyon ayarları + ekonomi sabitleri burada toplanır.
class AppConfig {
  AppConfig._();

  // ---------------------------------------------------------------------------
  // YAYIN MODU — yayın öncesi false yap.
  // ---------------------------------------------------------------------------
  static const bool useTestAds = true;
  static const bool debugMenu = false;

  // ---------------------------------------------------------------------------
  // GOOGLE TEST ID'LERİ
  // ---------------------------------------------------------------------------
  static const String _testAndroidBanner       = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testAndroidInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const String _testAndroidRewarded     = 'ca-app-pub-3940256099942544/5224354917';
  static const String _testAndroidRewardedInt  = 'ca-app-pub-3940256099942544/5354046379';
  static const String _testAndroidNative       = 'ca-app-pub-3940256099942544/2247696110';
  static const String _testIosBanner           = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testIosInterstitial     = 'ca-app-pub-3940256099942544/4411468910';
  static const String _testIosRewarded         = 'ca-app-pub-3940256099942544/1712485313';
  static const String _testIosRewardedInt      = 'ca-app-pub-3940256099942544/6978759866';
  static const String _testIosNative           = 'ca-app-pub-3940256099942544/3986624511';

  // ---------------------------------------------------------------------------
  // GERÇEK REKLAM ID'LERİ — TODO: AdMob konsolundan kopyala
  // ---------------------------------------------------------------------------
  static const String androidBanner       = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String androidInterstitial = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String androidRewarded     = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String androidRewardedInt  = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String androidNative       = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String iosBanner           = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String iosInterstitial     = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String iosRewarded         = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String iosRewardedInt      = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String iosNative           = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';

  // ---------------------------------------------------------------------------
  // Reklam Sıklığı (oyuncuyu kaçırmadan max gelir)
  // ---------------------------------------------------------------------------
  static const int interstitialEveryGames = 3;
  static const int interstitialMinGames = 2;
  static const Duration interstitialMinInterval = Duration(seconds: 90);

  // ---------------------------------------------------------------------------
  // Para birimleri ve ekonomi
  // ---------------------------------------------------------------------------
  static const int startingCoins = 200;
  static const int startingGems = 30;
  static const int startingEnergy = 5;
  static const int maxEnergy = 5;
  static const Duration energyRechargeTime = Duration(minutes: 20);
  static const int dailyRewardBaseCoins = 50;
  static const int dailyRewardMaxCoins = 500;
  static const int rewardedAdCoins = 30;
  static const int rewardedAdGems = 3;
  static const int reviveCost = 150;
  static const int reviveGemCost = 15;
  static const int powerUpBombCost = 80;
  static const int powerUpLineCost = 60;
  static const int powerUpUndoCost = 50;
  static const int powerUpShuffleCost = 40;
  static const int powerUpHammerCost = 70;
  static const int powerUpSwapCost = 90;
  static const int powerUpFreezeCost = 100;
  static const int powerUpRainbowCost = 120;
  static const int powerUpMagnetCost = 110;
  static const int comboCoinReward = 10;

  /// XP & seviyeler
  static const int xpPerCellPlaced = 1;
  static const int xpPerLineClear = 30;
  static const int xpPerCombo = 25;
  static const int xpPerLevelUp = 100;
  static const int seasonXpToCoinsRatio = 2;

  // ---------------------------------------------------------------------------
  // IAP Ürün ID'leri — Play Console / App Store Connect'te aynı olmalı
  // ---------------------------------------------------------------------------
  static const String iapCoinsSmall   = 'coins_small';
  static const String iapCoinsMedium  = 'coins_medium';
  static const String iapCoinsLarge   = 'coins_large';
  static const String iapCoinsMega    = 'coins_mega';
  static const String iapGemsSmall    = 'gems_small';
  static const String iapGemsMedium   = 'gems_medium';
  static const String iapGemsLarge    = 'gems_large';
  static const String iapGemsMega     = 'gems_mega';
  static const String iapStarterPack  = 'starter_pack';
  static const String iapWeeklyDeal   = 'weekly_deal';
  static const String iapBattlePass   = 'battle_pass_premium';
  static const String iapRemoveAds    = 'remove_ads';
  static const String iapPremiumThemes = 'premium_themes';
  static const String iapBundleAllSkins = 'bundle_all_skins';
  static const String iapVip          = 'vip_membership';

  /// Tüketilebilir ürünler (consumable)
  static const Set<String> consumableIds = {
    iapCoinsSmall, iapCoinsMedium, iapCoinsLarge, iapCoinsMega,
    iapGemsSmall, iapGemsMedium, iapGemsLarge, iapGemsMega,
    iapStarterPack, iapWeeklyDeal, iapBattlePass,
  };

  /// Kalıcı ürünler (non-consumable)
  static const Set<String> nonConsumableIds = {
    iapRemoveAds, iapPremiumThemes, iapBundleAllSkins, iapVip,
  };

  static Set<String> get allProductIds => {...consumableIds, ...nonConsumableIds};

  /// Coin paketleri
  static const Map<String, int> coinPackages = {
    iapCoinsSmall: 500,
    iapCoinsMedium: 1500,
    iapCoinsLarge: 4000,
    iapCoinsMega: 12000,
  };

  /// Gem paketleri
  static const Map<String, int> gemPackages = {
    iapGemsSmall: 60,
    iapGemsMedium: 180,
    iapGemsLarge: 480,
    iapGemsMega: 1500,
  };

  /// Starter / Bundle paketleri (coins + gems + skins)
  /// Map<productId, {coins, gems, items}>
  static const Map<String, Map<String, dynamic>> bundlePackages = {
    iapStarterPack: {
      'coins': 1500,
      'gems': 100,
      'items': ['skin_neon', 'avatar_warrior'],
    },
    iapWeeklyDeal: {
      'coins': 4000,
      'gems': 250,
      'items': ['skin_galaxy', 'theme_aurora'],
    },
    iapBattlePass: {
      'coins': 0,
      'gems': 0,
      'items': ['battle_pass_premium'],
    },
  };

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  static String get bannerAdUnitId {
    if (useTestAds) return Platform.isIOS ? _testIosBanner : _testAndroidBanner;
    return Platform.isIOS ? iosBanner : androidBanner;
  }

  static String get interstitialAdUnitId {
    if (useTestAds) return Platform.isIOS ? _testIosInterstitial : _testAndroidInterstitial;
    return Platform.isIOS ? iosInterstitial : androidInterstitial;
  }

  static String get rewardedAdUnitId {
    if (useTestAds) return Platform.isIOS ? _testIosRewarded : _testAndroidRewarded;
    return Platform.isIOS ? iosRewarded : androidRewarded;
  }

  static String get rewardedInterstitialAdUnitId {
    if (useTestAds) return Platform.isIOS ? _testIosRewardedInt : _testAndroidRewardedInt;
    return Platform.isIOS ? iosRewardedInt : androidRewardedInt;
  }

  static String get nativeAdUnitId {
    if (useTestAds) return Platform.isIOS ? _testIosNative : _testAndroidNative;
    return Platform.isIOS ? iosNative : androidNative;
  }
}
