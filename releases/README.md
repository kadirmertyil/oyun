# 📱 APK İndirme Linkleri

GitHub'da bu klasördeki bir APK'yı indirmek için dosyaya tıklayıp sağ üstteki **"View raw"** veya **"Download"** butonuna bas.

## 🆕 v2.0.0-beta2 (Önerilen)

Pause menu, karakter seçim ekranı, profile içi karakter linki eklendi.

| Dosya | Boyut | Hedef Cihaz |
|-------|-------|-------------|
| [universal.apk](v2.0.0-beta2/BlockBlast-v2.0.0-beta2-universal.apk) | **26.7 MB** | ⭐ Tüm Android cihazlar (en güvenli) |
| [arm64-v8a.apk](v2.0.0-beta2/BlockBlast-v2.0.0-beta2-arm64-v8a.apk) | **12.3 MB** | Modern Android telefonlar (önerilir) |
| [armeabi-v7a.apk](v2.0.0-beta2/BlockBlast-v2.0.0-beta2-armeabi-v7a.apk) | **11.8 MB** | Eski Android telefonlar (32-bit) |
| [x86_64.apk](v2.0.0-beta2/BlockBlast-v2.0.0-beta2-x86_64.apk) | **12.4 MB** | Android emülatörler |

## v2.0.0-beta1 (eski)

İlk APK build. Pause menu yok, karakter seçim ekranı yok.

| Dosya | Boyut |
|-------|-------|
| [universal](v2.0.0/BlockBlast-v2.0.0-universal.apk) | 26.7 MB |
| [arm64-v8a](v2.0.0/BlockBlast-v2.0.0-arm64-v8a.apk) | 12.3 MB |
| [armeabi-v7a](v2.0.0/BlockBlast-v2.0.0-armeabi-v7a.apk) | 11.8 MB |
| [x86_64](v2.0.0/BlockBlast-v2.0.0-x86_64.apk) | 12.4 MB |

---

### 📲 Android'e Yükleme

1. APK'yı telefonuna indir.
2. Ayarlar → Güvenlik → "Bilinmeyen kaynaklara izin ver"
3. APK'ya tıkla → "Yükle"

### ⚙️ Notlar

- Bu APK **debug keystore** ile imzalı; Play Store'a yüklemek için release keystore ile yeniden imzala (`SETUP_GUIDE.md`).
- Test reklam ID'leri ile derlendi (`AppConfig.useTestAds = true`). Yayına çıkmadan önce gerçek AdMob ID'lerini koy.
- APK boyutu ~12-27MB. **100MB+ APK için**, `assets/` klasörlerine (sounds, music, lottie, images) gerçek dosya eklemen gerekir; kod tarafı zaten hazır ve referansları okuyor.

### 🎮 v2.0.0 Özellikleri

- 6 oyun modu: Klasik, 200-bölüm Macera, Time Attack, Zen, Günlük Meydan Okuma, Boss Savaşı (8 boss)
- Battle Pass (100 tier, free + premium)
- Şans Çarkı (10 dilim, bedava + reklam + gem ile)
- Görev sistemi: günlük 3 + haftalık 5
- 12 karakter (skor/coin/XP/gem buff'lı)
- 20+ skin paleti, 8 arka plan teması, 16 avatar
- 9 power-up (Bomb, Hammer, Shuffle, Undo, Line, Swap, Freeze, Rainbow, Magnet)
- Coin + Gem + Enerji ekonomisi
- 35+ achievement
- Bot leaderboard simulasyonu
- Pause menu (v2.0.0-beta2+)
- Karakter seçim ekranı (v2.0.0-beta2+)
- TR + EN lokalizasyon
- AdMob (Banner, Interstitial, Rewarded, Rewarded Interstitial) + IAP entegre
