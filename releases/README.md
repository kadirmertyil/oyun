# 📱 APK İndirme Linkleri

GitHub'da bu klasördeki bir dosyayı indirmek için, dosyaya tıklayıp sağ üstteki **"View raw"** veya **"Download"** butonuna bas.

## v2.0.0-beta1

| Dosya | Boyut | Hedef Cihaz |
|-------|-------|-------------|
| [BlockBlast-v2.0.0-universal.apk](v2.0.0/BlockBlast-v2.0.0-universal.apk) | **26.7 MB** | Tüm Android cihazlar (en güvenli, evrensel) |
| [BlockBlast-v2.0.0-arm64-v8a.apk](v2.0.0/BlockBlast-v2.0.0-arm64-v8a.apk) | **12.3 MB** | Modern Android telefonlar (önerilir) |
| [BlockBlast-v2.0.0-armeabi-v7a.apk](v2.0.0/BlockBlast-v2.0.0-armeabi-v7a.apk) | **11.8 MB** | Eski Android telefonlar (32-bit) |
| [BlockBlast-v2.0.0-x86_64.apk](v2.0.0/BlockBlast-v2.0.0-x86_64.apk) | **12.4 MB** | Android emülatörler |

### Android'e Yükleme

1. APK'yı telefonuna indir.
2. Ayarlar → Güvenlik → "Bilinmeyen kaynaklara izin ver" seçeneğini aktif et.
3. APK'ya tıkla, "Yükle" de.

### Notlar

- Bu APK **debug keystore** ile imzalı; Play Store'a yüklemek için release keystore ile yeniden imzalaman gerekir (`SETUP_GUIDE.md`'ye bak).
- Test reklam ID'leri ile derlendi (`AppConfig.useTestAds = true`). Yayına çıkmadan önce gerçek AdMob ID'lerini koy.
- APK boyutu ~12-27MB. **100MB+ APK için**, `assets/` klasörüne (sounds, music, lottie, images) gerçek görsel/ses dosyalarını eklemen gerekir; kod tarafı zaten hazır.
