import 'dart:io' show Platform;

/// 🔧 Tüm üçüncü taraf entegrasyon ayarları burada toplanır.
/// AdMob ID'lerini ve IAP ürün ID'lerini değiştirmen yeterli.
class AppConfig {
  AppConfig._();

  // -----------------------------------------------------------------------
  // ⚠️ YAYIN ÖNCESİ FALSE YAP — yoksa Google reklam göstermez ve para kazanılmaz.
  // -----------------------------------------------------------------------
  static const bool useTestAds = true;

  // -----------------------------------------------------------------------
  // GOOGLE TEST ID'LERİ (sadece geliştirme için, otomatik kullanılır)
  // https://developers.google.com/admob/android/test-ads
  // -----------------------------------------------------------------------
  static const String _testAndroidBanner       = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testAndroidInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const String _testAndroidRewarded     = 'ca-app-pub-3940256099942544/5224354917';
  static const String _testIosBanner           = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testIosInterstitial     = 'ca-app-pub-3940256099942544/4411468910';
  static const String _testIosRewarded         = 'ca-app-pub-3940256099942544/1712485313';

  // -----------------------------------------------------------------------
  // GERÇEK REKLAM ID'LERİ — TODO: AdMob konsolundan kopyala
  // -----------------------------------------------------------------------
  static const String androidBanner       = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String androidInterstitial = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String androidRewarded     = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String iosBanner           = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String iosInterstitial     = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String iosRewarded         = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';

  // -----------------------------------------------------------------------
  // Reklam Sıklığı (oyuncuyu kaçırmadan max gelir)
  // -----------------------------------------------------------------------
  /// Kaç oyunda bir interstitial gösterilsin
  static const int interstitialEveryGames = 3;
  /// Oyun başında ilk interstitial için minimum oyun sayısı (2'den önce gösterme)
  static const int interstitialMinGames = 2;

  // -----------------------------------------------------------------------
  // Ekonomi
  // -----------------------------------------------------------------------
  static const int startingCoins = 100;
  static const int dailyRewardBaseCoins = 50;        // 1. gün
  static const int dailyRewardMaxCoins = 500;        // 7. gün
  static const int rewardedAdCoins = 30;             // Reklam izle => coin
  static const int reviveCost = 150;                 // Coin ile revive
  static const int powerUpBombCost = 80;
  static const int powerUpLineCost = 60;
  static const int powerUpUndoCost = 50;
  static const int powerUpShuffleCost = 40;
  static const int comboCoinReward = 10;             // Her combo level'i için bonus

  // -----------------------------------------------------------------------
  // IAP Ürün ID'leri — Play Console / App Store Connect'te aynı olmalı
  // -----------------------------------------------------------------------
  static const String iapCoinsSmall   = 'coins_small';
  static const String iapCoinsMedium  = 'coins_medium';
  static const String iapCoinsLarge   = 'coins_large';
  static const String iapCoinsMega    = 'coins_mega';
  static const String iapRemoveAds    = 'remove_ads';
  static const String iapPremiumThemes = 'premium_themes';

  /// Tüketilebilir ürünler (consumable) – satın alındıkça tekrar satılır
  static const Set<String> consumableIds = {
    iapCoinsSmall, iapCoinsMedium, iapCoinsLarge, iapCoinsMega,
  };

  /// Kalıcı ürünler (non-consumable)
  static const Set<String> nonConsumableIds = {
    iapRemoveAds, iapPremiumThemes,
  };

  static Set<String> get allProductIds => {...consumableIds, ...nonConsumableIds};

  /// Coin paketleri – satın alındığında oyuncunun coinine eklenecek miktar
  static const Map<String, int> coinPackages = {
    iapCoinsSmall: 500,
    iapCoinsMedium: 1500,
    iapCoinsLarge: 4000,
    iapCoinsMega: 12000,
  };

  // -----------------------------------------------------------------------
  // Helpers
  // -----------------------------------------------------------------------
  static String get bannerAdUnitId {
    if (useTestAds) {
      return Platform.isIOS ? _testIosBanner : _testAndroidBanner;
    }
    return Platform.isIOS ? iosBanner : androidBanner;
  }

  static String get interstitialAdUnitId {
    if (useTestAds) {
      return Platform.isIOS ? _testIosInterstitial : _testAndroidInterstitial;
    }
    return Platform.isIOS ? iosInterstitial : androidInterstitial;
  }

  static String get rewardedAdUnitId {
    if (useTestAds) {
      return Platform.isIOS ? _testIosRewarded : _testAndroidRewarded;
    }
    return Platform.isIOS ? iosRewarded : androidRewarded;
  }
}
