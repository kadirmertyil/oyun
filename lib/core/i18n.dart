/// Hafif yerleşik lokalizasyon (TR/EN). Anahtar -> dil -> string.
class I18n {
  I18n._();

  static String _locale = 'tr';
  static String get locale => _locale;
  static void setLocale(String l) { _locale = l == 'en' ? 'en' : 'tr'; }

  static String t(String key) {
    final m = _all[key];
    if (m == null) return key;
    return m[_locale] ?? m['tr'] ?? key;
  }

  static String tf(String key, Map<String, dynamic> args) {
    var s = t(key);
    args.forEach((k, v) => s = s.replaceAll('{$k}', v.toString()));
    return s;
  }

  static const Map<String, Map<String, String>> _all = {
    // Genel
    'app.title': {'tr': 'BlockBlast Mania', 'en': 'BlockBlast Mania'},
    'btn.play': {'tr': 'OYNA', 'en': 'PLAY'},
    'btn.continue': {'tr': 'DEVAM ET', 'en': 'CONTINUE'},
    'btn.back': {'tr': 'GERİ', 'en': 'BACK'},
    'btn.close': {'tr': 'KAPAT', 'en': 'CLOSE'},
    'btn.claim': {'tr': 'ÖDÜLÜ AL', 'en': 'CLAIM'},
    'btn.spin': {'tr': 'ÇEVİR', 'en': 'SPIN'},
    'btn.buy': {'tr': 'AL', 'en': 'BUY'},
    'btn.shop': {'tr': 'MAĞAZA', 'en': 'SHOP'},
    'btn.no_thanks': {'tr': 'Hayır, Teşekkürler', 'en': 'No, Thanks'},
    'btn.watch_ad': {'tr': 'REKLAM İZLE', 'en': 'WATCH AD'},
    'btn.retry': {'tr': 'Tekrar Dene', 'en': 'Retry'},
    'btn.start': {'tr': 'BAŞLA', 'en': 'START'},

    // Home
    'home.high_score': {'tr': 'REKOR', 'en': 'BEST'},
    'home.daily_ready': {'tr': 'GÜNLÜK ÖDÜL HAZIR!', 'en': 'DAILY REWARD READY!'},
    'home.adventure': {'tr': 'MACERA', 'en': 'ADVENTURE'},
    'home.battlepass': {'tr': 'BATTLE PASS', 'en': 'BATTLE PASS'},
    'home.spin': {'tr': 'ŞANS ÇARKI', 'en': 'LUCKY WHEEL'},
    'home.quests': {'tr': 'GÖREVLER', 'en': 'QUESTS'},
    'home.leaderboard': {'tr': 'LİDER TABLOSU', 'en': 'LEADERBOARD'},
    'home.profile': {'tr': 'PROFİL', 'en': 'PROFILE'},
    'home.events': {'tr': 'ETKİNLİKLER', 'en': 'EVENTS'},
    'home.modes': {'tr': 'OYUN MODLARI', 'en': 'GAME MODES'},

    // Game
    'game.score': {'tr': 'SKOR', 'en': 'SCORE'},
    'game.combo': {'tr': 'COMBO', 'en': 'COMBO'},
    'game.game_over': {'tr': 'OYUN BİTTİ', 'en': 'GAME OVER'},
    'game.new_record': {'tr': 'YENİ REKOR!', 'en': 'NEW RECORD!'},
    'game.revive_ad': {'tr': 'REKLAM İZLE & DEVAM ET', 'en': 'WATCH AD & CONTINUE'},
    'game.tap_to_continue': {'tr': 'Devam etmek için dokun', 'en': 'Tap to continue'},

    // Quests
    'quest.daily_title': {'tr': 'Günlük Görevler', 'en': 'Daily Quests'},
    'quest.weekly_title': {'tr': 'Haftalık Görevler', 'en': 'Weekly Quests'},
    'quest.refresh_in': {'tr': 'Yenilenmeye {h}sa {m}dk', 'en': 'Refreshes in {h}h {m}m'},

    // Battle Pass
    'bp.title': {'tr': 'Battle Pass — Sezon {n}', 'en': 'Battle Pass — Season {n}'},
    'bp.tier': {'tr': 'Seviye {t}', 'en': 'Tier {t}'},
    'bp.unlock': {'tr': 'Premium Aç', 'en': 'Unlock Premium'},
    'bp.free': {'tr': 'Ücretsiz', 'en': 'Free'},
    'bp.premium': {'tr': 'Premium', 'en': 'Premium'},

    // Shop
    'shop.coins': {'tr': '💰 Coin Paketleri', 'en': '💰 Coin Packs'},
    'shop.gems': {'tr': '💎 Elmas Paketleri', 'en': '💎 Gem Packs'},
    'shop.bundles': {'tr': '🎁 Özel Paketler', 'en': '🎁 Special Bundles'},
    'shop.skins': {'tr': '🎨 Skin Mağazası', 'en': '🎨 Skin Shop'},
    'shop.themes': {'tr': '🌌 Arka Plan Temaları', 'en': '🌌 Background Themes'},
    'shop.boosters': {'tr': '⚡ Güç Eklentileri', 'en': '⚡ Power-Ups'},

    // Lucky wheel
    'wheel.title': {'tr': 'Şans Çarkı', 'en': 'Lucky Wheel'},
    'wheel.free_spin': {'tr': 'BEDAVA ÇEVİR', 'en': 'FREE SPIN'},
    'wheel.gem_spin': {'tr': '{g} elmas ile çevir', 'en': 'Spin for {g} gems'},
    'wheel.ad_spin': {'tr': 'Reklam izleyerek çevir', 'en': 'Watch ad to spin'},

    // Profile
    'profile.level': {'tr': 'Seviye', 'en': 'Level'},
    'profile.xp': {'tr': '{x}/{n} XP', 'en': '{x}/{n} XP'},
    'profile.stats': {'tr': 'İstatistikler', 'en': 'Stats'},
    'profile.games_played': {'tr': 'Oynanan Oyun', 'en': 'Games Played'},
    'profile.lines_cleared': {'tr': 'Temizlenen Sıra', 'en': 'Lines Cleared'},
    'profile.best_combo': {'tr': 'En İyi Combo', 'en': 'Best Combo'},
    'profile.total_score': {'tr': 'Toplam Skor', 'en': 'Total Score'},

    // Settings
    'settings.sound': {'tr': 'Ses Efektleri', 'en': 'Sound Effects'},
    'settings.music': {'tr': 'Müzik', 'en': 'Music'},
    'settings.haptic': {'tr': 'Titreşim', 'en': 'Vibration'},
    'settings.notif': {'tr': 'Bildirimler', 'en': 'Notifications'},
    'settings.lang': {'tr': 'Dil', 'en': 'Language'},
    'settings.lang_tr': {'tr': 'Türkçe', 'en': 'Turkish'},
    'settings.lang_en': {'tr': 'İngilizce', 'en': 'English'},
    'settings.restore': {'tr': 'Satın Almaları Geri Yükle', 'en': 'Restore Purchases'},

    // Misc
    'msg.coins_added': {'tr': '+{n} coin kazandın!', 'en': '+{n} coins gained!'},
    'msg.gems_added': {'tr': '+{n} elmas kazandın!', 'en': '+{n} gems gained!'},
    'msg.locked': {'tr': 'Henüz kilitli', 'en': 'Locked'},
    'msg.not_enough': {'tr': 'Yetersiz para birimi', 'en': 'Not enough currency'},
    'msg.purchased': {'tr': 'Başarıyla alındı!', 'en': 'Purchased!'},
    'msg.failed': {'tr': 'İşlem başarısız', 'en': 'Operation failed'},
  };
}
