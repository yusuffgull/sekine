# Sekine — Namaz Vakti (iOS)

Sade, reklamsız, gizliliğe saygılı bir namaz vakti uygulaması. Türkiye / Diyanet
odaklı; her yaştan kullanıcı, özellikle yaşlılar için büyük ve anlaşılır arayüz.

## Neden Sekine?

Pazardaki namaz vakti uygulamalarının en çok şikayet aldığı noktalar, Sekine'nin
tasarım ilkeleri hâline geldi:

- **Bildirimler durmaz.** iOS'un 64-bildirim penceresi kayan zamanlayıcı (rolling
  scheduler) + arka plan yenileme + app açılışı tazelemesiyle sürekli doldurulur.
- **Sıfır reklam, sıfır takip.** Hiçbir reklam/analytics SDK'sı yok.
- **Çevrimdışı çalışır & gizli.** Vakitler ilk kurulumda bir kez indirilip cihazda
  saklanır; konumunuz cihazda işlenir, servislere yalnızca yeriniz iletilir.
- **Diyanet uyumlu.** Vakit kaynağı birebir Diyanet (ezanvakti/namazvakti.diyanet.gov.tr
  aynası), yedek Aladhan `method=13`; mimari kaynak-bağımsızdır (bkz. `docs/decisions.md`).
- **Widget.** Ana ekranda, kilit ekranında ve StandBy'da sonraki vakit + geri sayım.
- **Apple Watch.** Bağımsız çalışan watchOS uygulaması ve komplikasyonlar.

## Teknoloji

- SwiftUI, iOS 17+, native.
- Bağımlılık: yalnızca `adhan-swift` (çevrimdışı fallback hesabı için).
- Proje dosyası **XcodeGen** ile üretilir (`project.yml` kaynaktır).

## Geliştirme

```bash
brew install xcodegen         # bir kez
xcodegen generate             # Sekine.xcodeproj üretir
open Sekine.xcodeproj
```

Komut satırından derleme/test:

```bash
xcodebuild -project Sekine.xcodeproj -scheme Sekine \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  CODE_SIGNING_ALLOWED=NO build   # veya test
```

## Yol Haritası

- **Yayında (1.10):** vakitler, geri sayım, aylık ve çok aylık (yaklaşık, etiketli) imsakiye,
  kıble, bildirimler, widget'lar; ücretsiz Zikir sekmesi; Apple Watch uygulaması; yurtdışı konum;
  Ramazan modu (sahur/iftar sayacı ve hatırlatmaları, Ramazan imsakiyesi, oruç takibi, Live
  Activity); kaza namazı takibi; paylaşılabilir vakit kartı; isteğe bağlı Premium (ömürlük veya
  yıllık) + bağış.
- **Sıradaki (1.11):** cila ve düzeltmeler (App Review'da).
- **Sonra:** ezan sesi, Kur'an (lisans çözülünce), Android.

Ayrıntı: `PLAN.md`.

## Destek & Gizlilik

- **Destek:** Soru ve geri bildirim için yusuff.gull@icloud.com
- **Gizlilik Politikası:** [PRIVACY.md](PRIVACY.md) — Sekine hiçbir kişisel veri toplamaz,
  saklamaz veya paylaşmaz.

## Lisans

MIT — bkz. `LICENSE`.
