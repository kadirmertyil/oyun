# 🎮 BlockBlast Mania

Devasa, bağımlılık yapan blok bulmaca oyunu. **6 oyun modu**, **200 macera bölümü**, **Battle Pass**, **Şans Çarkı**, **Boss savaşları** ve daha fazlası.

> Flutter + Provider, Google Mobile Ads + In-App Purchase entegre. Play Store'a hazır temel.

📥 **APK İndir:** [`releases/`](releases/) klasörüne bak.

---

## ✨ Özellikler

### 🎯 6 Oyun Modu
- **Klasik** — Sonsuz, klasik 8x8 wood-block
- **Macera** — 200 bölüm (10 chapter × 20 level), her birinde farklı hedef ve yıldızlama (1-3)
- **Time Attack** — 90 saniye en yüksek skor
- **Zen** — Süresiz, baskısız, sakin oyun
- **Günlük Meydan Okuma** — Tüm dünya aynı tahta (deterministic seed)
- **Boss Savaşı** — 8 farklı boss (Slime → Void Lord)

### 💎 Ekonomi & Monetizasyon
- **Çift para birimi:** Coin + Gem
- **Enerji sistemi:** 5 enerji, 20 dakikada bir dolar
- **IAP:** 4 coin paketi, 4 gem paketi, Starter Pack, Weekly Deal, Battle Pass, Remove Ads, VIP, Premium Themes
- **AdMob:** Banner + Interstitial + Rewarded + Rewarded Interstitial

### 🎁 İçerik
- **12 karakter** — her birinde farklı pasif buff (skor/coin/XP/gem)
- **20+ skin paleti** — Klasik, Neon, Galaxy, Aurora, Sakura, Ejderha, Buz...
- **8 arka plan teması**
- **16 avatar**
- **9 power-up:** Bomb, Hammer, Shuffle, Undo, Line, Swap, Freeze, Rainbow, Magnet

### 🏆 İlerleme
- **Battle Pass** — 100 tier, free + premium track, sezonluk
- **Görev sistemi** — Günlük 3 + Haftalık 5 görev, otomatik üretim
- **Şans Çarkı** — Günlük bedava spin + reklamla + gem ile
- **Profil & XP** — Seviye atla, ödül kazan
- **35+ achievement**
- **Leaderboard** — Bot oyuncularla deterministic global sıralama
- **Etkinlikler** — Hafta sonu 2x coin, Monthly Skin, Boss Marathon, Lucky Friday

### 🎵 UX
- TR + EN lokalizasyon
- Tutorial ekranı (6 adım)
- Pause menu
- Confetti, particle efektleri
- Vibration/haptic
- Müzik + 16+ SFX (asset slotları hazır)
- 9 lottie animasyon slotu

---

## 🚀 Hızlı Başlangıç

### APK ile dene
```
releases/v2.0.0-beta2/BlockBlast-v2.0.0-beta2-universal.apk
```
Telefona at, "bilinmeyen kaynaklardan yükle" ile yükle.

### Geliştirme
```bash
flutter pub get
flutter run
```

### Build
```bash
flutter build apk --release           # Universal
flutter build apk --release --split-per-abi  # 3 ABI ayrı
flutter build appbundle --release     # Play Store .aab
```

---

## 📚 Dokümantasyon

- [`SETUP_GUIDE.md`](SETUP_GUIDE.md) — AdMob, IAP, keystore kurulumu
- [`releases/README.md`](releases/README.md) — APK indirme linkleri
- [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) — Otomatik APK üreten CI

---

## 🏗️ Mimari

```
lib/
├── core/           # config, theme, audio, i18n, constants
├── models/         # game_state, player_data, level, quest, battle_pass,
│                   # character, boss, lucky_wheel, leaderboard, event
├── services/       # ads, iap, storage, quest, battle_pass, notification,
│                   # leaderboard, telemetry, tutorial
├── screens/        # 22 ekran: home, game, mode_select, adventure, boss,
│                   # battle_pass, lucky_wheel, quest, profile, leaderboard,
│                   # shop, daily_reward, achievements, events, inventory,
│                   # character_select, settings, splash, tutorial, ...
└── widgets/        # game_board, shape_tray, score_panel, power_up_bar,
                    # avatar, level_progress, lucky_wheel_widget, mode_card,
                    # quest_card, particle_burst, pause_overlay, ...
```

`Provider` ile state management, `SharedPreferences` ile kalıcılık.

---

## 📦 Bağımlılıklar (özet)
- `provider`, `shared_preferences`, `intl`, `path_provider`, `uuid`
- `google_mobile_ads`, `in_app_purchase`
- `audioplayers`, `vibration`
- `google_fonts`, `confetti`, `flutter_animate`, `lottie`, `shimmer`, `percent_indicator`
- `flutter_local_notifications`, `share_plus`, `url_launcher`

---

## 📱 Hedef Platformlar
- ✅ Android (minSdk 21 / Android 5.0+, targetSdk 34)
- ✅ iOS (yapılandırma gerek; AdMob & IAP kurulu)

---

## 🪙 Yayın Öncesi Yapılacaklar
1. `lib/core/config.dart` → `useTestAds = false` yap
2. AdMob konsolundan gerçek banner/interstitial/rewarded ID'lerini gir
3. Play Console / App Store Connect'te `AppConfig.allProductIds` IAP'larını oluştur
4. Release keystore üret (`SETUP_GUIDE.md` bölüm 4)
5. `assets/` klasörlerine gerçek görsel/ses/lottie dosyalarını ekle (APK boyutu için)

---

## 📄 Lisans
İstediğin şekilde kullan.
