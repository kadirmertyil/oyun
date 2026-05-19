# 🎮 BlockBlast Mania

Sürükle–bırak blok bulmaca oyunu. **Bağımlılık yapan combo sistemi**, **günlük ödüller**, **rozetler**, **mağaza**, **AdMob (Banner + Interstitial + Rewarded)** ve **In-App Purchase** ile tamamen monetize edilmiş, Android & iOS uyumlu Flutter projesi.

> "Tek el daha…" hissini hedefleyen, hyper-casual + puzzle hibrit bir mobil oyundur. Her yaşa hitap eder.

---

## ✨ Özellikler

### Oyun Mekaniği
- 8x8 tahta, 3'lü parça tepsisi (Tetris/Wood Block tarzı)
- Sürükle-bırak yerleştirme, satır/sütun/3x3 kare temizleme
- **Combo zinciri** + skor çarpanı (x2, x3, x4…)
- Yumuşak animasyonlar, partikül efektleri, konfeti
- Endless mod – oyun yalnızca tahta dolup hamle kalmazsa biter

### Bağımlılık Mekanikleri
- 🎁 **Günlük ödül zinciri** (7 gün, kaçırırsan zincir biter — geri gelmek zorunda hisseder)
- 🏆 **Achievements / Rozetler** (skor, combo, oynama serisi)
- 🔥 **Streak** (üst üste oynanan gün sayısı)
- 💎 **Coin ekonomisi** (oyundan kazan, mağazadan harca)
- 🛒 **Power-up'lar**: Bomb, Line Clear, Undo, Shuffle (coin/ad ile)
- 🎨 **Tema/skin** (mağazadan)
- ❤️ **Revive**: Game Over'da reklam izleyerek devam et

### Monetizasyon
- 📺 **Banner Ad** – Ana ekran, oyun ekranı altında
- 🔁 **Interstitial Ad** – Her N oyunda bir
- 🎬 **Rewarded Ad** – Coin ödülü, power-up, revive, çift günlük ödül
- 💳 **In-App Purchase**:
  - Coin paketleri (Küçük / Orta / Büyük / Mega)
  - Reklam Kaldır (No-Ads premium)
  - Premium Tema Paketi
- ⚙️ Reklam ID'leri ve ürün ID'leri tek dosyadan ayarlanır (`lib/core/config.dart`)

### Teknik
- Tek kod tabanı: **Flutter** (Android + iOS)
- Provider ile state management
- SharedPreferences ile yerel kayıt
- Google Mobile Ads + Apple ATT (iOS 14+ için tracking izni hazır)
- Sıfır crash hedefi — null-safe, tüm async hata yakalamalı
- Türkçe UI (kolay lokalize edilebilir)

---

## 🚀 Hızlı Başlangıç

### Gereksinimler
- Flutter SDK ≥ 3.19
- Android Studio (Android için) / Xcode 15+ (iOS için)
- AdMob hesabı, App Store / Play Store geliştirici hesabı

### Kurulum
```bash
flutter pub get
flutter pub run flutter_native_splash:create
flutter pub run flutter_launcher_icons
flutter run
```

### AdMob & IAP Ayarları
> **Sadece bu adımı yapmanız yeterli — geri kalan her şey hazır.**

1. **`lib/core/config.dart`** dosyasını aç.
2. AdMob App ID'ni, Banner / Interstitial / Rewarded reklam birim ID'lerini gir.
3. IAP ürün ID'lerini Play Console / App Store Connect'te oluşturduğun ID'lerle değiştir.
4. **Android:** `android/app/src/main/AndroidManifest.xml` içindeki `APPLICATION_ID` meta-data'sına AdMob App ID'ni yaz.
5. **iOS:** `ios/Runner/Info.plist` içindeki `GADApplicationIdentifier` değerine AdMob iOS App ID'ni yaz.

> Detaylı talimat: **[SETUP_GUIDE.md](SETUP_GUIDE.md)**

### Yayınlama
- `flutter build appbundle` → Google Play
- `flutter build ipa` → App Store
- Detaylı yayınlama akışı `SETUP_GUIDE.md` içinde anlatıldı.

---

## 📁 Proje Yapısı

```
lib/
├── main.dart                 # Giriş noktası
├── app.dart                  # MaterialApp + Provider kökü
├── core/
│   ├── config.dart           # ⚙️ AdMob/IAP ID'leri burada
│   ├── constants.dart        # Sabitler
│   ├── theme.dart            # Renk paleti, tema
│   ├── audio_manager.dart    # Ses & haptic
│   └── haptics.dart
├── models/
│   ├── block_shape.dart      # Parça tanımları (19 farklı şekil)
│   ├── game_state.dart       # Oyun durumu (provider)
│   ├── player_data.dart      # Coin, rozet, ayar (provider)
│   └── shop_item.dart
├── services/
│   ├── ads_service.dart      # Banner / Interstitial / Rewarded
│   ├── iap_service.dart      # In-App Purchase
│   └── storage_service.dart  # Yerel kayıt
├── screens/
│   ├── splash_screen.dart
│   ├── home_screen.dart
│   ├── game_screen.dart
│   ├── game_over_screen.dart
│   ├── shop_screen.dart
│   ├── settings_screen.dart
│   ├── daily_reward_screen.dart
│   └── achievements_screen.dart
└── widgets/
    ├── game_board.dart
    ├── shape_tray.dart
    ├── score_panel.dart
    ├── power_up_bar.dart
    ├── coin_chip.dart
    └── animated_button.dart
```

---

## 🛡️ Yasal & Politika

- Privacy Policy şablonu için `SETUP_GUIDE.md` içinde örnek var.
- iOS 14+ App Tracking Transparency (ATT) izni isteme akışı entegre.
- COPPA/Family policy uyumu için AdMob kontrolünden ayar yapılmalı (rehber dosyada).

## 📄 Lisans
MIT
