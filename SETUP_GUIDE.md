# 🛠️ Kurulum & Yayınlama Rehberi (Adım Adım)

Bu rehber, oyunu sıfır bilgiyle alıp Google Play & App Store'da yayınlamak için tasarlandı.

## İçindekiler
1. [Geliştirme Ortamı Kurulumu](#1-geliştirme-ortamı)
2. [Projeyi İlk Kez Çalıştırma](#2-projeyi-çalıştırma)
3. [AdMob Hesap Açma & Reklam Birimleri](#3-admob)
4. [Reklam ID'lerini Yerleştirme](#4-reklam-idleri)
5. [In-App Purchase Ürünleri](#5-iap)
6. [İkon ve Splash Ekran](#6-ikon-splash)
7. [Android Yayın](#7-android-yayın)
8. [iOS Yayın](#8-ios-yayın)
9. [Privacy Policy](#9-privacy-policy)
10. [Test Listesi](#10-test-listesi)

---

## 1. Geliştirme Ortamı

```bash
# Flutter kur
# https://docs.flutter.dev/get-started/install
flutter --version       # 3.19+ olmalı
flutter doctor          # Tüm yeşil olmalı

# Android Studio + Android SDK + bir Android emulator
# Mac'te ek: Xcode 15+ + iOS Simulator + CocoaPods (sudo gem install cocoapods)
```

## 2. Projeyi Çalıştırma

```bash
flutter pub get
flutter pub run flutter_native_splash:create
flutter pub run flutter_launcher_icons
flutter run                # Android emulator veya iOS sim'de açılır
```

İlk açılışta Google'ın **test reklam ID'leri** kullanılır → güvenle test edilebilir.

## 3. AdMob

1. [admob.google.com](https://admob.google.com) → Apps → **Add App** (Android için bir, iOS için bir tane oluştur).
2. Her uygulama altında **3 reklam birimi** oluştur:
   - **Banner**
   - **Interstitial**
   - **Rewarded**
3. App ID ve unit ID'leri kopyala. Şu format:
   - App ID: `ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX`
   - Unit ID: `ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX`

## 4. Reklam ID'leri

### a) `lib/core/config.dart`
```dart
// Yayına çıkarken bunu false yap:
static const bool useTestAds = false;

// Android
static const String androidBannerId      = "ca-app-pub-XXXX/XXXX";
static const String androidInterstitial  = "ca-app-pub-XXXX/XXXX";
static const String androidRewarded      = "ca-app-pub-XXXX/XXXX";

// iOS
static const String iosBannerId          = "ca-app-pub-XXXX/XXXX";
static const String iosInterstitial      = "ca-app-pub-XXXX/XXXX";
static const String iosRewarded          = "ca-app-pub-XXXX/XXXX";
```

### b) `android/app/src/main/AndroidManifest.xml`
```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX"/>
```

### c) `ios/Runner/Info.plist`
```xml
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX</string>
```

## 5. IAP

### Google Play Console (Android)
1. Uygulamayı oluştur.
2. **Monetize → Products → In-app products** altında şu ID'leri ekle:
   - `coins_small` (₺19,99 — 500 coin)
   - `coins_medium` (₺49,99 — 1500 coin)
   - `coins_large` (₺99,99 — 4000 coin)
   - `coins_mega` (₺249,99 — 12000 coin)
   - `remove_ads` (₺79,99 — Reklam kaldır, **non-consumable**)
   - `premium_themes` (₺59,99 — Tüm temaları aç, **non-consumable**)

> ID'ler `lib/core/config.dart` içindeki `iapProductIds` ile aynı olmalı.

### App Store Connect (iOS)
- Aynı 6 ürünü oluştur. Test için Sandbox tester hesabı kullan.

## 6. İkon & Splash

`assets/images/app_icon.png` (1024x1024) ve `assets/images/splash_logo.png` (en az 512x512) dosyalarını yerleştir, sonra:
```bash
flutter pub run flutter_launcher_icons
flutter pub run flutter_native_splash:create
```

> Tasarımcı yoksa Canva, Figma, ya da AI ile dakikalar içinde üretebilirsin.

## 7. Android Yayın

```bash
# Keystore oluştur (bir kere yeterli, kayıp olursa yayınlama imkansız!)
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`android/key.properties` (yeni dosya):
```
storePassword=…
keyPassword=…
keyAlias=upload
storeFile=/Users/sen/upload-keystore.jks
```

`android/app/build.gradle` zaten release imzasını okumak için yapılandırıldı.

```bash
flutter build appbundle --release
# Çıktı: build/app/outputs/bundle/release/app-release.aab
# Bunu Play Console → Production → Create new release ile yükle
```

## 8. iOS Yayın

```bash
flutter build ipa --release
# Mac'te Xcode → Window → Organizer → Distribute App → App Store Connect
# (veya Transporter ile .ipa yükle)
```

Apple Developer Programa ($99/yıl) gerekli.

## 9. Privacy Policy

AdMob ve IAP kullandığın için **mutlaka** Privacy Policy URL'i gerek. Şablon:

> Bu uygulama AdMob aracılığıyla reklam gösterir. AdMob, kullanıcı deneyimini iyileştirmek için reklam kimliği ve cihaz bilgilerini toplayabilir. Daha fazla bilgi için Google Reklam Politikası'na bakın. Uygulama içi satın alma işlemleri Google Play / Apple ödeme sistemleri üzerinden yapılır. Kişisel veri toplamıyoruz.

GitHub Pages, Notion, ya da bir blog ile yayınla, URL'i mağaza sayfasına ekle.

## 10. Test Listesi

- [ ] Test reklamlar her ekranda gösteriyor
- [ ] Rewarded reklam tamamlanınca coin/revive veriyor
- [ ] Interstitial 3-4 oyunda bir geliyor (config'den ayarlı)
- [ ] IAP test cihazında çalışıyor (Sandbox / License tester)
- [ ] "Reklam Kaldır" satın alındığında banner & interstitial gizleniyor
- [ ] Restore Purchases butonu (Settings'te) çalışıyor
- [ ] Sound & haptic ayarları kalıcı kaydediliyor
- [ ] Daily reward 24 saat sonra tekrar açılıyor
- [ ] Game Over → Revive (Reklam izle) → 1 kere kullanılabiliyor
- [ ] iOS 14+ ATT izni soruluyor

---

İyi yayınlar! 🚀
