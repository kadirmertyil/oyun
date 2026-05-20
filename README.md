# NEXORA — Cascade the Cosmos

> Tek dokunuşla galaksiyi patlat. Aynı renkli kristalleri zincirle, **NOVA**'yı uyandır, evrenin enerjisini biriktirip **CASCADE** ile tek renkli her şeyi sil.

NEXORA, sıfırdan inşa edilmiş, neon-uzay temalı, **özgün** bir kaskad bulmaca oyunudur. Hiçbir asset bağımlılığı yoktur — logo, gem'ler, partiküller ve arka plan tamamen Flutter `CustomPainter` ile çizilir.

---

## ✨ Oyun mekaniği

| Mekanik       | Açıklama |
|---------------|----------|
| **Tap to clear** | Bir gem'e dokun → bağlı (4 yönlü) aynı renkli tüm gem'ler temizlenir. Minimum grup boyutu **2**. |
| **Skor**     | `n × (n-1) × 10 × kombo`. Daha büyük zincir = patlayıcı puan. |
| **Combo**    | Bir hamleden başka bir gem zinciri otomatik tetiklenirse kombo katlanır. |
| **NOVA**     | Tek hamlede **6+** zincir kırınca dokunduğun konuma yıldız NOVA gem'i doğar. NOVA'ya dokun → tüm satır + sütun temizlenir. |
| **Energy**   | Her zincir enerji barını doldurur. Dolduğunda ★ butonu canlanır. |
| **CASCADE**  | ★'a basıp sonra herhangi bir gem'e dokun: **tüm board'daki o renk silinir**. |
| **Game over** | Geçerli hamle (2+ aynı renk komşu) kalmadığında evren çöker. |

### Renkler
5 farklı neon ton: **cyan**, **magenta**, **amber**, **mint**, **coral**. Her gem altıgen kesimli, parıltılı, içeride faset/çentik animasyonlu çizilir.

---

## 🚀 Çalıştırma

```bash
flutter pub get
flutter run
```

Hedef platformlar:
- **Android** — `flutter build apk --release`
- **iOS** — `flutter build ipa`
- **Web** — `flutter build web --release` (test edildi, başarılı)

Kontrol edildi:
- `flutter analyze` → **No issues found.**
- `flutter build web --release` → ✓ Built `build/web`

---

## 📁 Proje yapısı

```
lib/
├── main.dart                     # Giriş noktası, sistem teması
├── app.dart                      # AppScope (lightweight DI), MaterialApp
├── core/
│   ├── constants.dart            # Tek noktada oyun ayarları
│   └── theme.dart                # Renk paleti, ThemeData
├── models/
│   └── game_state.dart           # Tüm oyun mantığı (flood fill, NOVA, gravity, refill)
├── services/
│   └── storage_service.dart      # SharedPreferences (high score)
├── screens/
│   ├── splash_screen.dart
│   ├── home_screen.dart          # Logo + istatistikler + How to play
│   ├── game_screen.dart          # Tahta + HUD + CASCADE butonu
│   └── game_over_screen.dart
└── widgets/
    ├── nexora_logo.dart          # Animasyonlu logo (CustomPainter)
    ├── cosmic_background.dart    # Arka plan + yıldız alanı
    ├── gem_widget.dart           # Tek gem (altıgen + parıltı)
    ├── game_board.dart           # 6×9 grid render + tap mantığı
    └── score_panel.dart          # Score / Best / Combo / Energy bar
```

---

## 🛠 Tasarım kararları

- **Tek bağımlılık**: `shared_preferences`. Reklam SDK'leri, IAP, audio paketleri **kaldırıldı** — bunlar konfigürasyon hatası riski yaratan ve kullanıcının ayrı kurulum yapmasını gerektiren sorunlardı.
- **InheritedWidget tabanlı DI** (Provider yerine). Daha az bağımlılık, daha az hata yüzeyi.
- **Tek async-zinciri**: `GameState.handleTap` her atomik kullanıcı eylemini tek bir `_isProcessing` flag'i ile koruyor. Çift tıklama / yarış koşulu yok.
- **Sınır kontrolü her okumada**: `cellAt`, `_floodFill`, `_inBounds`. `IndexOutOfRange` imkansız.
- **Game over algılama**: tüm board'da `>= 2` aynı renk komşu yoksa **veya** CASCADE yetisi hazır değilse oyun biter. CASCADE hazırsa oyuncu sıkışıklığı kırabilir.
- **Sıfır asset bağımlılığı**: PNG launcher ikonu yok; uygulama çalışır. Kullanıcı isterse kendi `mipmap/ic_launcher`'ını üretebilir.

---

## 📸 Logo

Tamamen kodla çizilen, animasyonlu altı köşeli yıldız: dış halka SweepGradient ile döner, iç çekirdek nabız atar, dış glow kozmik atmosferi tamamlar. Kelime işareti `NEXORA` ShaderMask gradyanlı, harf aralığı `letterSpacing: 12` ile mimari hava verir.

## 📄 Lisans
MIT
