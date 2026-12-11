# Handoff

## CURRENT TASK
**1.11 (17) App Review'da** (11 Ara 2026 gönderildi, Waiting for Review; yayın onaydan sonra otomatik,
herkese hemen, puan korunur). Yayında: 1.10 (15); 1.9 (14) öncesi. Yeni kod işi başlatılmadı
(kullanıcı kararı); sıradaki iş inceleme sonucu + aşağıdaki NEXT.

## DONE
Ayrıntı: `git log`, `docs/decisions.md`, `PLAN.md`.
- 11 Ara 2026 (oturum 2) — Mağaza görselleri cilalandı (`store/screenshots-marketing*`, main'de): bağımsız
  eleştirmen puanı 8,47 → **8,58, en düşük kare 8,1 (GEÇTİ, bar 8,5 / taban 8,0)**. 1.11'de ASC'de ESKİ set var
  (inceleme sırasında kilitli); yeni set bir sonraki sürümde yüklenecek. Repo temizliği (Sekine 2.xcodeproj, eski
  worktree, build çıktıları) ve doküman sadeleştirmesi yapıldı.
- 11 Ara 2026 — 1.11 (17) yüklendi ve App Review'a gönderildi: What's New TR/EN/DE
  (`docs/release-notes-1.11.md`), 8 yeni görsel (1-hero…8-kaza, 1320×2868; 6.3"/6.5" ve EN/DE
  "Using Existing Assets" ile bu seti kullanıyor), Apple Watch'ta 3 çerçeveli gerçek ekran (ana, kıble, zikir).
- 7 Ara 2026 — build 17 arşivlendi; build 16 (1 Ara) 6 inceleme düzeltmesini içermediği için geçersiz, gönderilmedi.
- 29 Kas 2026 — 1.11 cila: tek geri sayım, paylaşım kartında App Store bağlantısı, oruç işaretlemede puan
  isteği, paywall ömürlük değer notu + ürün başına Aile Paylaşımı, Vitir, kaza "Sabah".
- 28 Kas 2026 — 1.10 (15) App Review'a gönderildi (B1–B5 + M1 + ödeme düzeltmeleri; spec
  `docs/1.10-ramadan-readiness-plan.md`, notlar `docs/release-notes-1.10.md`); şimdi yayında.
- 23 Kas 2026 — "Ramazan 2027" CPP onaylandı:
  https://apps.apple.com/tr/app/id6796900944?ppid=03fddfa9-f4ed-46b2-bf39-6900fa02fc63
- 21 Kas 2026 — 1.9 (14) yayında; 5 In-App Event onaylı (Regaib, Miraç, Berat, Ramazan'a Hazırlık,
  Ramazan Başladı — tarihler `docs/in-app-events.md`); Promo Text Ramazan metni canlı; Apple Ads ertelendi.
- 20 Kas 2026 — App Privacy: Coarse Location (not linked, App Functionality, no tracking); Age Rating 4+
  doğrulandı; Çin anakarası dağıtımı kapatıldı (Security Assessment/AIGC belgesi yok, geri alınabilir), Vietnam açık;
  Featuring nomination "Sekine 1.9 - Ramazan 2027" gönderildi.
- 15 Kas 2026 — `sekine://<sekme>` deep link (In-App Event için ASC zorunlu; kandiller `sekine://home`,
  Ramazan `sekine://monthly`).

## NEXT
1. **[kullanıcı] `main` push** — public repo, açık onay gerekir (otomatik push kuralı dışında).
2. **[kullanıcı] Gerçek cihazda sandbox satın alma + geri yükleme** (yıllık + ömürlük) — hiç yapılmadı.
3. **[kullanıcı] ASC fiyatları** ₺249,99 (yıllık) / ₺999,99 (ömürlük).
4. **[kullanıcı] ASC ömürlük IAP açıklaması** hâlâ bağış metni ("Büyük destek — çok teşekkürler.") →
   ör. "Temalar, Apple Watch, çoklu konum — tek seferlik." Bir sonraki sürümle incelemeye.
   Ömürlük ürün kodda Aile Paylaşımı kapalı (7e257b6); ASC ayarıyla uyumunu kontrol et.
5. **Tarihli mağaza işleri** — `PLAN.md` → "Tarihli mağaza işleri" (Ramazan sonrası metinleri geri alma vb.).
6. **Reklam kararı** — 25 Oca 2027 takvim hatırlatması; bkz. `docs/search-ads-trial.md`.
7. **Park dalı** `feat/ramadan-estimated-notifications` (3 commit, main'e alınmadı, VISION RET) — silme;
   gerekçe `docs/ramadan-2027-plan.md`.
8. **Sonraki sürüm görselleri** — yeni seti ASC'ye yükle. Kalan iyileştirme (isteğe bağlı): 5-widget dock altı gri
   şerit, 7-kıble alttaki boş ekran, 2-ramazan başlığı fayda odaklı değil. Uygulama UI kusurları (yeniden çekim
   gerektirir): kaza sayıları sağa hizalı değil + İkindi altı tam genişlik çizgi (KazaView), aylık sütun başlıklarında
   "Güneş" tam/diğerleri kısaltma.

## BLOCKERS
Kod tarafında yok. NEXT 1–4 kullanıcı eli gerektirir; 1.11 inceleme sonucu bekleniyor.

## BEST AGENT NOW
Claude (JARVIS) — açık işler kullanıcı/ASC kararları; yeni kod işi yok. Mekanik bakım Codex/Ollama yapabilir.

## Referans notları (sık aranan, tekrar araştırmaya gerek yok)

> Apple ID/Team, bundle ID'ler, gönderim adımları, mağaza metinleri ve geçmişte çözülen
> gönderim hataları → `docs/store-submission.md`.

**Build/test:** `xcodegen generate && xcodebuild test -project Sekine.xcodeproj -scheme Sekine
-destination 'platform=iOS Simulator,name=iPhone 17 Pro' -derivedDataPath /tmp/sekine-dd`
(DerivedData iCloud'lu ~/Documents dışında). Komut satırı exportArchive Xcode hesap listesi boşsa
başarısız olabilir → Xcode Organizer'dan yükle.

**DEBUG bayrakları:** `-uiTestRamadan` (DEBUG'da bildirim zamanlayıcıyı da besler: sahur/iftar
bildirimleri Ramazan dışında cihazda test edilebilir; Release'de etkisiz), `-uiTestRamadanFixture
<senaryo> -uiTestNow <ISO>` (tarihli Ramazan fixture'ı, widget da okur).

**ASC:** canlı sürümde Promo Text alanı soluk görünür → yanındaki "Edit" ile modal açılır.

**Repo görünürlüğü PUBLIC kalmalı:** Support URL + Privacy Policy URL repo'ya bağlı (ASC
gereksinimi); private yapılırsa App Store'daki linkler kırılır. Bilinçli karar.

**AB erişilebilirliği:** 27 AB ülkesinde "Cannot Sell" idi (DSA Trader Status eksikti) →
kullanıcı "non-trader" seçti, global erişilebilirlik açıldı (20 Ağu 2026). Kapandı.

**ASC Paid Applications Agreement + banka:** imzalandı (20 Ağu 2026); 20/B istisna belgesiyle
açılan özel ticari hesap ASC'ye eklendi (29 Eyl 2026). Kapandı.

**Ezan ses dosyaları — ERTELENDİ:** CC0 adaylar (Madinah Fajr Azan - Sheikh Faisal Numan,
archive.org; Beautiful adhan.ogg, Wikimedia); "makam-bazlı 5 vakit" seti (İlhan Tok / Abc Müzik)
ticari lisans gerektirir. Gerekirse `ezan.caf` (≤30sn) + `ezan-full.m4a` → `Sekine/Resources/Audio/`;
dosya eklenince özellik otomatik aktifleşir. 1.10'dan beri paywall'da ezan sesi vaadi yok.

**İl/ilçe verisi:** kaynak ezanvakti.emushaf.net (Diyanet aynası), bazı isimler ASCII-hasarlı,
İstanbul'da ~20 ilçe eksik (merkez 9541 altında). Çözüm `Sekine/Core/Location/LocationOverrides.json`
(434 ad düzeltmesi + İstanbul ilçe alias'ları). Diğer illerde toptan ilçe eklenmedi (geniş illerde
yanlış vakit riski) — talep gelirse il-bazlı doğrulanarak eklenmeli.
