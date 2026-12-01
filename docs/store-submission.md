# App Store Gönderim Rehberi

Uygulama **yayında**. Bu dosya artık ilk-gönderim rehberi değil, **her güncelleme için**
tekrarlanan adımların ve değişmeyen referans bilgilerin listesi.

## Sabitler (değişmez)
- **Apple ID:** 6796900944 · **Team:** 33L468BTR2
- **Bundle ID'ler:** `com.sekineapp.sekine` (app), `.widget`, `.watchkitapp`,
  `.watchkitapp.complications`, `.tests`
- **App Group:** `group.com.sekineapp.sekine`
- **Privacy Policy URL:** https://github.com/yusuffgull/sekine/blob/main/PRIVACY.md
- **Support URL:** https://github.com/yusuffgull/sekine
- **App Privacy:** "Data Not Collected" (backend yok, analytics yok, reklam yok; konum
  yalnızca cihazda kullanılır, vakit servisine yalnızca il/ilçe veya koordinat gider)
- **Kategori:** Yaşam Tarzı · **Yaş sınırı:** 4+
- Signing otomatik; `DEVELOPMENT_TEAM` `project.yml`'de tanımlı, elle ayar gerekmez.

## Her güncellemede
1. **Versiyon/build:** `project.yml` → `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION`.
   Yayına çıkmış bir versiyona yeni build EKLENEMEZ → yayındaysa versiyonu yükselt.
   Gömülü Watch app'in sürümü iOS ile aynı olmalı (XcodeGen `settings.base`'ten geliyor).
2. `xcodegen generate` → `./scripts/verify-xcode-cloud.sh` (derleme + CI senaryosu).
3. (Komut satırı alternatifi: `xcodebuild archive -scheme Sekine -destination generic/platform=iOS -archivePath X -allowProvisioningUpdates`, sonra `-exportArchive` + exportOptions `{method: app-store-connect, destination: upload, teamID: 33L468BTR2}`.)
   Xcode → scheme **Sekine** + "Any iOS Device" → Product → Archive → Distribute App →
   App Store Connect. (Şemalar `project.yml`'de tanımlı; yanlış şemayla extension
   arşivlememeye dikkat.)
4. ASC'de yeni sürümü oluştur → build'i seç → **What's New** yaz.
5. İlk kez eklenen IAP'ler bir app sürümüyle birlikte gönderilmek zorundadır; zaten
   onaylanmış IAP'leri tekrar iliştirmeye gerek yok.
6. **Submit for Review.**

## Ekran görüntüleri
- **iPhone 6.9" zorunlu** (1320×2868) → `store/screenshots/`; 6.5" (1284×2778) →
  `store/screenshots-6.5/`.
- **ASC'ye yüklenecek asıl görseller artık bunlar — cihaz çerçeveli + başlıklı:**
  `./scripts/generate-store-screenshots.sh` → `store/screenshots-marketing/` (1320×2868,
  6.9" boyutuna hazır) + `store/screenshots-marketing-6.5/` (1284×2778, aynı render'dan
  resize). Ham `store/screenshots/`'daki çerçevesiz görüntüleri kaynak alır, WKWebView
  tabanlı HTML/CSS render (`scripts/html-to-png.swift`) ile işler, marka rengi arka plan
  (#1F6E5C, AccentColor) + Türkçe başlık ekler. Başlık metinleri script içinde tanımlı —
  yeni ekran eklenirse script'e yeni bir `render` çağrısı eklenir. Apple, gerçek uygulama
  içeriğini gösteren çerçeveli/metinli ekran görüntülerine izin verir (yaygın pratik).
- **Sıra (2026-09-23'te değişti):** `1-home, 2-onboarding, 3-qibla, 4-monthly, 5-settings`.
  Arama sonucunda yalnızca ilk 2-3 görsel görünür; eskiden 1. sırada onboarding (marka
  tanıtımı) vardı, gerçek uygulama ekranı (ana ekran) 2. sıraya kadar görünmüyordu. ASC'de
  görsellerin sırası dosya adından değil elle sürükle-bırak'tan gelir — yükleme sırasında
  bu sıra takip edilecek.
- **Apple Watch zorunlu** (binary Watch app içerdiği için) — 422×514 (Ultra 3) kabul edilir.
- Yakalama: `xcrun simctl io booted screenshot ekran.png`. Premium-kilitli ekranlar için
  DEBUG launch argümanları: `-uiTestSeedIstanbul`, `-uiTestForcePremium`, `-uiTestTab <id>`,
  `-uiTestShowPaywall`, `-uiTestScrollTo <id>`.
- Kıble ekranını simülatörde çekme — manyetometre olmadığı için "pusula yok" boş-durumu
  görünür.

## 1.11 mağaza görselleri (2026-11-30, 8 kare)
- Ham: `scripts/capture-store-raw.sh <udid> <Sekine.app>` (iPhone 17 Pro Max sim) →
  `store/screenshots/raw-*.png`. Tek demo anı: günlük kareler (1, 4, 5, 6, 8; 7 Berlin) gerçek Diyanet
  İstanbul verisiyle `-uiTestNow 2026-12-10T10:30:00+03:00` (durum çubuğu 10:30, sıradaki Öğle
  13:02, ~2 sa 31 dk). Ramazan kareleri (2, 3) DEBUG `-uiTestRamadanFixture istanbul` +
  `-uiTestNow 2027-02-20T16:30:00+03:00` + `-uiTestSeedFasting` (13. gün, 12 / 13, "Bugün oruç
  tuttum ✓", iftar 18:51). Uygulama DEBUG'da ofseti App Group'a yazar (`DebugClock`), widget ve
  Watch komplikasyonları aynı geri sayımı gösterir; `raw-widgets-home.png` widget'lar ana ekrana
  elle eklendikten sonra script bitiminde çekilir. Watch: Ultra 3 sim, `-uiTestSeedIstanbul
  -uiTestForcePremium -uiTestNow …` → `store/screenshots-watch/watch-home.png` (watchOS sim saati
  değiştirilemediği için 5-watch.html saati 10:30 ile kapatır).
- 3-bildirim: kilit ekranı HTML kompozisyon — gerçek `IftarLockScreenView` render'ı (Live
  Activity, Dynamic Island'da eşzamanlı değil) + RollingScheduler'ın gerçek İkindi metni +
  Ayarlar'dan "Hafif Çıngırak" ses seçimi (telefonun dışında ayrı panel). Ezan sesi (`ezan.caf`) henüz pakette yok; görselde
  ezan sesi vaadi YOK.
- Pazarlama: `scripts/generate-store-screenshots.sh` → `fastlane/html-screens/frames/*.html`
  (1–3 tek panorama: gündüz → iftar → gece, altın "gün yayı" imzası). ASC sırası:
  1-hero, 2-ramazan, 3-bildirim, 4-aylik, 5-widget (widget + Apple Watch, 14:40), 6-zikir, 7-kible, 8-kaza
  (1-3 panorama; sonra krem/koyu sırayla). Tüm telefon karelerinde aynı çerçeve + Dynamic Island
  (base.css). 5-widget kendi anı: 14:40, İkindi öncesi; ana ekran markalı duvar kâğıdında HTML ile kurulur (gerçek widget render'ları + gerçek Sekine simgesi + üçüncü taraf telifi olmayan düz simgeler); Watch yakalaması da 14:40 (`-uiTestNow …T14:40:00+03:00`). Kıble kartındaki saat uygulamanın o günkü "Kıble saati" değerinden (gerçek tarihe bağlı) elle girilir (`store-frames.py`).
  Kare HTML'leri `scripts/store-frames.py` ile üretilir (yerleşim/metin oradan değişir).
  3 ve 7 iki panelli; 4-aylik gerçek
  Diyanet Berlin verisi (`-uiTestSeedBerlin`, ezanvakti ilçe 11002).
  Ramazan kareleri (2, 3) sezon dışında da gösterilebilir; tarih 2027 Ramazan'ıdır.

## Mağaza metinleri

**ASO metadata (arama ağırlığı: App Name > Subtitle > Keywords; Description aramada
kullanılmaz):**
- **App Name:** `Sekine: Ezan ve Namaz Vakti`
- **Subtitle:** `Kıble, İmsakiye, Ezan Saatleri`
- **Keywords (2026-09-23 güncellendi):**
  `vakitleri,saati,imsakiye,iftar,sahur,ramazan,kuran,kıble,pusula,diyanet,dua,zikirmatik,tesbih,hicri,cuma`
  Eskisi App Name'de zaten geçen `ezan,namaz,vakit` kelimelerini tekrarlıyor ve Apple
  bunları başlıktan ayrıca indeksliyor — boşa alan kaplıyordu. Ayrıca düşük hacimli
  `sabah,öğle,ikindi,akşam,yatsı` çıkarıldı, yerine rakip yorum analizinde talep görülen
  `ramazan,iftar,sahur,kuran` ve sevilen özellik kelimeleri (`zikirmatik,tesbih`) eklendi.
  Gerekçe: `/Users/yusufgul/.claude/plans/sekinenin-app-store-analytics-immutable-firefly.md`.
- **Promotional Text (build gerektirmez, ASC'den anında güncellenir):**
  `Reklam yok, uygunsuz içerik yok, takip yok. Diyanet vakitleri, ailenizin tüm
  büyüklerine gönül rahatlığıyla.`

**Açıklama:**
> Sekine; namaz vakitlerini sade, huzurlu ve güvenilir biçimde sunar.
>
> • Reklamsız — hiçbir reklam, hiçbir dikkat dağıtıcı yok.
> • Gizli — kimlik bilgisi toplanmaz, hiçbir takip yok.
> • Diyanet uyumlu — Türkiye vakitleri, çevrimdışı çalışır.
> • Güvenilir bildirimler — vakit bildirimleri düzenli yenilenir, susmaz.
> • Widget'lar — ana ekran, kilit ekranı ve StandBy'da sonraki vakit ve geri sayım.
> • Kıble pusulası ve aylık imsakiye.
> • Zikir — tesbih, Esmaül Hüsna ve dualar. Ücretsiz.
> • Apple Watch uygulaması ve komplikasyonlar.
> • Her yaşa uygun — büyük, net, anlaşılır tasarım.
>
> Reklam yok. Dilerseniz tek seferlik Premium veya yıllık abonelik ile destek olabilirsiniz.

**Neden bu metinler:** Rakip uygulamaların (9 uygulama, 327 yorum) şikayet analizinde
açık ara #1 şikayet reklam (uygunsuz reklam, açılışta tam ekran reklam yüzünden
uzun süreli kullanıcı kaybı). Sekine'nin reklamsız olması en güçlü fark, description ve
promo text bunu öne çıkarıyor.

**1.7 What's New (taslak):**
> • Yıllık abonelik seçeneği (7 gün ücretsiz deneme); ömürlük Premium aynen duruyor.
> • Yurtdışı konum desteği ve doğru saat dilimi.
> • Ramazan modu: sahur/iftar sayacı, oruç takibi, iftar Live Activity.
> • Kaza namazı takibi.
> • Vakit kartını paylaşma.
> • Bildirimlerin güvenilirliği ve satın alma geri yükleme iyileştirmeleri.

## Review notları (App Review'a)
- Hesap/giriş gerektirmez, test hesabı gerekli değildir.
- Konum izni: yalnızca namaz vakti hesabı için, cihazda kullanılır; sunucuya kimlik
  bilgisi göndermez.
- Uygulama ücretsizdir; isteğe bağlı IAP: "Sekine Premium" (ömür boyu, tek seferlik,
  `com.sekineapp.sekine.premium.lifetime`; yıllık abonelik `com.sekineapp.sekine.premium.yearly`, 7 gün deneme) ve 3 bağış (`tip.small/medium/large`,
  consumable). IAP'siz de uygulama tam işlevseldir (Zikir sekmesi, vakitler, bildirimler
  ücretsiz) — premium yalnızca ek temalar, Apple Watch, çoklu konum, vakit başına
  bildirim sesi ve kaza geçmiş istatistikleri gibi ekstraları açar.
- Apple Watch companion app dahildir (`SekineWatch`), iPhone'dan bağımsız da çalışır
  (`WKRunsIndependentlyOfCompanionApp: true`).

## Geçmişte çözülen gönderim sorunları (tekrarında referans)
- **90474 (iPad orientation)** → `TARGETED_DEVICE_FAMILY=1` her hedefte AYRI yazılmalı;
  XcodeGen proje-base ayarı target seviyesini ezmiyor.
- **codesign "resource fork/detritus"** → DerivedData'yı iCloud'lu `~/Documents` dışına ver.
  (Xcode GUI varsayılanı `~/Library` kullandığı için GUI'de bu sorun çıkmaz.)
- **ASC "Username/Password required"** → App Review'da "Sign-in required" kutusu kapatılmalı.
- **Watch App ID capability hatası** → `watchkitapp` ve `.complications` App ID'lerinde
  App Groups (+ Watch app'te Time Sensitive Notifications) Developer portal'da açık olmalı;
  aksi halde Xcode Cloud'un export adımı imzalama hatası verir.

## Yeni özellik görselleri (2026-09-26)
- `store/screenshots/6-ramadan.png` + `7-kaza.png` ham (6.9", 9:41 status bar, `simctl status_bar
  override`), `generate-store-screenshots.sh` ile pazarlama görseline çevrildi.
- **Kaza (7)** ASC'ye yüklenebilir: iç tutarlı örnek veri (`-uiTestSeedKaza`).
- **Ramazan (6) YÜKLENMEDİ:** DEBUG `-uiTestRamadan` ile simüle (hicri "12 Ramazan" ama cihaz tarihi
  Eylül, vakitler Eylül'ün) → miladi tarih/saatler tutarsız, yanıltıcı olabilir. **Ramazan'da
  (≈8 Şub 2027) gerçek veriyle yeniden çek**, ondan sonra yükle; sezon başında 2. sıraya al.
- Çekim ipucu: değerlendirme istemi çıkmasın diye `-growth.significantOpenCount 0` argümanı;
  `simctl io screenshot` çıktısını /tmp'ye al, sonra kopyala (repo yoluna doğrudan yazmak
  "Operation not permitted" verebilir).
- **ASC 1.7 taslağı durumu (2026-09-26):** 6 görsel yüklü (6.5"); ASC'deki fiili sıra: 1-home,
  2-qibla, 3-onboarding, 4-monthly, 5-settings, 6-kaza (çoklu yüklemede sıra dosya sırasıyla
  gelmez; istenirse ASC'de sürükleyerek değiştir). Ramazan görseli yüklenmedi (yukarıya bak).


## 1.9 metin taslağı (Ramazan 2027 — build + cihaz doğrulamasından SONRA girilir)

**What's New (TR):**
> • Ramazan: sahur hatırlatması ve iftar bildirimi (Ayarlar → Ek Hatırlatmalar'dan açılıp kapatılır).
> • Ramazan imsakiyesi: 30 günlük sahur/iftar tablosu, aile gruplarına paylaşılabilir kart.
> • Sahur ve iftar geri sayımı için widget ve Apple Watch komplikasyonu.
> • Konum gizliliği: vakit servisine yalnızca yaklaşık (~1 km) konum gönderilir.

**Açıklamaya eklenecek madde (Ramazan modu satırının yerine):**
> • Ramazan — sahur hatırlatması, iftar bildirimi ve sayacı, 30 günlük imsakiye, oruç takibi.

**Not:** Sahur/iftar bildirimleri yalnızca Diyanet'in kesin hicri verisinin bulunduğu konumlarda çalışır
(Diyanet yurtdışı şehirleri dahil); metinde "her konumda" iddiası YOK. Tahmini (Diyanet-dışı) kaynak için
Ramazan bildirimi park edildi (docs/ramadan-2027-plan.md).
