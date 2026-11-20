# Handoff

> **21 Kas 2026 (4):** **1.9 App Store'da yayında** (TR ürün sayfası "Version 1.9"; iTunes lookup API önbellekten bir süre 1.8 döndürdü). **1.9 Promo Text Ramazan metnine güncellendi ve kaydedildi** (kullanıcı onaylı): "Ramazan 2027 imsakiyesi hazır: sahur hatırlatması, iftar sayacı ve widget. Reklam yok, takip yok; Diyanet vakitleri." Not: canlı sürümde Promo Text alanı ASC'de disabled görünür; yanındaki "Edit" ile modal açılır. Açık kalan: Ramazan CPP incelemesi (Waiting for Review); Ramazan sonrası Promo Text ve 1.10'da ekran sırası geri alınacak.

> **21 Kas 2026 (3):** **"Ramazan 2027" CPP App Review'a GÖNDERİLDİ** (kullanıcı inceledi ve onayladı; "1 Item Submitted", Waiting for Review, ≤48 saat). Apple Ads denemesi **ERTELENDİ** (kullanıcı kararı; CPT önerisi ~1,20 $, 10 $ ile ölçüm çıkmaz) — kampanya oluşturulmadı, bkz. `docs/search-ads-trial.md`. Bekleyen: 1.9 mağazada görünür görünmez 1.9 Promo Text → Ramazan metni (kullanıcı onaylı). `yusuffiratgul-com` yuvarlama cümlesi ZATEN YAYINDA: origin/main'de 8caa6ed olarak var (93b8702 ile aynı içerik), canlı sitede doğrulandı; push gerekmedi.

> **21 Kas 2026 (2):** Mağaza hâlâ 1.8 gösteriyor (1.9 onaylı, yayılıyor) → 1.9 Promo Text ASC'de KİLİTLİ; yayınlanınca Ramazan metni girilecek. **"Ramazan 2027" Custom Product Page TASLAK olarak kaydedildi** (incelemeye GÖNDERİLMEDİ): ekran sırası 6-ramadan, 1-home, 4-monthly, 3-qibla, 5-settings, 7-kaza (CPP 6.3" 1206×2622 istedi; `store/screenshots-marketing/` 1320×2868'den yeniden boyutlandırıldı, kopyalar repoda değil); keywords imsakiye/iftar/sahur/ramazan; promo Ramazan metni; deep link `sekine://monthly`. Sırada: kullanıcı onayıyla CPP "Add for Review".

> **21 Kas 2026:** **1.9 (14) ONAYLANDI → Ready for Distribution** (otomatik yayın). 5 In-App Event onaylandı, yayın takvimi: Regaib 28 Kas, Miraç 22 Ara, Ramazan'a Hazırlık 4 Oca, Berat 8 Oca, Ramazan Başladı 25 Oca. Apple Ads hesabı açıldı; kampanya formu dolduruldu (TR, Search Results, Manage Bids, günlük 0,70 $, 12 exact kelime, Search Match kapalı, CPT 0,10 $) ama KAYDEDİLMEDİ — Apple önerilen CPT 1,20 $ (plan 0,10–0,15 $ varsaymıştı); 0,25 $ CPI eşiği bu fiyatla gerçekçi değil, plan kullanıcıyla yeniden değerlendirilecek. Sırada (kullanıcı onayıyla): Promo Text Ramazan metni, "Ramazan" CPP, `yusuffiratgul-com` 93b8702 push.

> **20 Kas 2026 (5):** Apple Search Ads denemesi hazırlandı (`docs/search-ads-trial.md`); para harcanmadı, kampanya açılmadı. **1.9 açıklamasının ilk satırı kullanıcı onayıyla değiştirildi ve kaydedildi** ("Reklamsız ve takipsiz ezan vakti. Diyanet uyumlu vakitler, Ramazan imsakiyesi, sahur ve iftar hatırlatması."; 1.9 yayınlanınca görünür). Apple Ads hesabı henüz yok (ui.ads.apple.com kurulum ekranı kullanıcıya açık bırakıldı). Bekleyenler: (b) 1.9 yayınlandıktan sonra Promo Text + Ramazan CPP (kullanıcı onayıyla), (c) kullanıcı Search Ads hesabını/ödemeyi/kampanyayı açar, Sort Café ile aynı gün.

> **20 Kas 2026 (4):** ASC Age Rating yeni sorular doğrulandı (Shared Location = No, Dating and Relationships = No, diğerleri No/None, 4+; değişiklik yapılmadı). Kullanıcı onayıyla **China mainland dağıtımı kapatıldı** (175 → 174, "Processing to Not Available"): Security Assessment + AIGC beyanı eksik, belge yok; geri alınabilir. App Compliance formları DOLDURULMADI. **Vietnam açık bırakıldı** (Game License yalnızca oyunlar için, Sekine oyun değil).

> **20 Kas 2026 (3):** Kullanıcı TestFlight cihaz testini onayladı. **1.9 (14) + 5 In-App Event App Review'a GÖNDERİLDİ** (tek gönderim, "6 Items Submitted", Waiting for Review). Yayın: onaydan sonra otomatik, tüm kullanıcılara hemen, puan korunur. Sırada: inceleme sonucu (e-posta); onaylanınca `yusuffiratgul-com`'daki yuvarlama cümlesi commit'i (93b8702) push edilebilir (kullanıcı onayıyla).

> **20 Kas 2026 (2):** TestFlight'ta "Dahili" iç test grubu yoktu (uygulama görünmüyordu); oluşturuldu, kullanıcı eklendi (Invited), otomatik dağıtım açık. Kıble hizalanma titreşimi `main`'de (`QiblaAlignment`: ±5° giriş, ±10° çıkış; yalnız gerçek pusula + doğrulanmış açı varken; 158 test yeşil). 1.9 (13) bunu içermez → **1.9 (14) yüklendi** (20 Kas 14:46, main d7c771f), işlendi ve **1.9 sürümüne bağlandı** (13 yerine, kaydedildi). Sırada: TestFlight cihaz testi 1.9 (14) → 1.9 + 5 etkinlik "Add for Review" (kullanıcı onayıyla).

> **20 Kas 2026:** Featuring nomination "Sekine 1.9 - Ramazan 2027" Apple'a GÖNDERİLDİ (Submitted). Build 13 işlendi ve 1.9 sürümüne bağlandı (build 12 yerine, kaydedildi). App Privacy YAYINLANDI: Coarse Location, Data Not Linked to You, yalnız App Functionality, tracking yok. Sırada: TestFlight cihaz testi 1.9 (13) → 1.9 + 5 etkinlik "Add for Review" (kullanıcı onayıyla).

> **15 Kas 2026:** ASC In-App Event'ler "Add for Review"da **Event deep link zorunlu** hatası verdi; uygulamada URL scheme yoktu. `sekine://<sekme>` eklendi (`MainTabView.tab(for:)`, bilinmeyen → Bugün; simülatörde sıcak+soğuk açılış doğrulandı), build **1.9 (13)**. Park dalından DST/gece-yarısı-sahur/başarısız-replace testleri + `RollingScheduler` `clock` enjeksiyonu main'e alındı (153 test yeşil). ASC: 5 etkinliğe deep link kaydedildi (kandiller `sekine://home`, Ramazan ikisi `sekine://monthly`), hâlâ DRAFT — 1.9 (13) ile aynı gönderimde incelemeye gidecek (yayındaki 1.8 linki açamaz). Featuring nomination "Sekine 1.9 - Ramazan 2027" (App Enhancements, yayın 14 Ara, iPhone+watchOS) TASLAK, metin kullanıcı onayı bekliyor. App Privacy hâlâ "Data Not Collected" (Coarse Location kararı kullanıcıda). Sırada: 1.9 (13) build'ini 1.9'a bağla → TestFlight cihaz testi → 1.9 + etkinlikler "Add for Review". Regaib yayın tarihi 28 Kas; onay gecikirse etkinlik geç görünür, tarih kayması kabul.

> **19 Eki 2026:** ASC 1.9 (Prepare for Submission): TR/EN/DE Açıklama + What's New + TR Promo Text girildi (eski "cihazdan çıkmaz" cümlesi düzeltildi), lisans sözleşmesi kabul edildi, 6.5" Ramazan görseli yüklü. **1.9 (12) arşivlendi ve ASC'ye YÜKLENDİ** (komut satırı, `main` eb7db73'ten; park edilen `feat/ramadan-estimated-notifications` dalı İÇERMEZ). İNCELEMEYE GÖNDERİLMEDİ. Sırada: build işlenince 1.9'a bağla, TestFlight'ta cihaz testi (bildirim/widget/komplikasyon/Live Activity), App Privacy beyanı kararı (Coarse Location önerildi, kullanıcı onayı bekliyor), sonra "Add for Review". In-App Event'ler taslak (Kasım başı gönderilecek).
>
> **18 Eki 2026 — Ramazan 2027 hazırlığı (plan: `docs/ramadan-2027-plan.md`), hepsi `main`'de, 148 test yeşil:** R0 `HijriEstimate`; R2 sahur hatırlatması + iftar/imsak metinleri (yalnız Diyanet-kesin hicri; NATASHA+VISION düzeltmeleri uygulandı); R3 Ramazan imsakiyesi (Aylık ekranda 🌙, ≈ etiketli tahmini günler, paylaşım kartı); R5 sahur/iftar widget'ı (`RamadanWidget`, küçük + kilit ekranı). **Sıradaki:** (a) Diyanet-dışı kaynakta Ramazan bildirimi (HijriEstimate + "Ramazan başladı mı?" kullanıcı onayı), (b) bildirim bütçe tahsisçisi (R1 tam) + DST/saat dilimi testleri, (c) Watch komplikasyonu, (d) gerçek cihaz doğrulaması (bildirim, widget, Live Activity), (e) mağaza: Ramazan ASO + In-App Event'ler, 1.9 build/arşiv. **Kullanıcı (ASC):** lisans sözleşmesini kabul et; 1.9 kaydında Açıklama "Gizli" satırı + What's New + App Privacy kontrolü. ASC'de 1.9 "Prepare for Submission" açık, 6.5" Ramazan görseli yüklendi. Site push edildi (30c48c9); yuvarlama cümlesi commit'i (93b8702) 1.9 yayınlanınca push edilecek.
>
> **14 Eki 2026 — 1.9 (12) hazırlığı (branch `fix/aladhan-coordinate-rounding`, main'e merge edildi, push YOK):** Aladhan koordinatı ~1 km'ye yuvarlanıyor; gizlilik metinleri (Info.plist/Watch plist, PRIVACY, README, in-app, Kıble) düzeltildi; 124 test yeşil; NATASHA review uygulandı. **Engelli (kullanıcı eli gerekli):** (1) `yusuffiratgul-com` push — 3 commit local; ilk 2'si (`dcd9a74` dahil) hemen yayınlanabilir, 3.sü (yuvarlama cümlesi) 1.9 yayınlanınca; (2) ASC'de 1.9 kaydı + 6.5" Ramazan/Kaza ekran görüntüsü + App Privacy cevapları (Location: coarse, not linked, no tracking); (3) 1.9 arşiv/yükleme/submit. Sıradaki kod işi: çok aylık imsakiye.
>
> **13 Eki 2026:** ASC listesinde Sekine 1.8 "Ready for Distribution" (onaylandı, otomatik yayında). Düzenlenebilir sürüm yok: 6.5" ekran görüntüsü (Ramazan/Kaza yüklenmedi) ve diğer metadata düzeltmeleri için 1.9 kaydı gerekir. `yusuffiratgul-com` repo'sunda gizlilik düzeltmesi 2 commit local, push bekliyor (kullanıcı onayı).
>
> **8 Eki 2026:** 1.8 (11) App Review'a gönderildi (Waiting for Review). İçerik: Zikir sekmesinde kuran.diyanet.gov.tr bağlantısı, rating politikası, konum/gizlilik metinleri (PRIVACY.md + site + Info.plist), export compliance anahtarı. 5 In-App Event hâlâ DRAFT (gönderilmedi). Backlog: ezan sesi, Android.

## CURRENT TASK — 1.7 hazır değil: build yok (30 Eyl 2026)
ASC'de **1.7 "Prepare for Submission"** kaydı var ama **Build bölümü boş**: metadata (Türkçe "Yenilikler",
keyword'ler, açıklama, ekran görüntüleri) ASO turunda dolduruldu, kod tarafı yüklenmedi. `project.yml` hâlâ
1.6 (9). 1.6'dan sonra `main`'de yayınlanmamış düzeltmeler birikti: `6ec1846` RollingScheduler baştan yazımı
(sessiz bildirim kaybı), `0cebaeb` StoreKit entitlement güvenilirliği, `9b6e71b` Ezan seçici fallback/konum
yarışı, `c5be592` ASO (reklamsız mesajı, keyword). Bunlar T3 (para akışı + bildirim): 1.7 (10) bump →
`xcodegen generate` + `./scripts/verify-xcode-cloud.sh` → NATASHA review → arşiv/yükle → ASC'de build seç → submit.
**Yapıldı (30 Eyl):** ASC 1.7'de Support URL = https://yusuffiratgul.com/sekine/, Marketing URL =
https://yusuffiratgul.com/, Privacy Policy URL = https://yusuffiratgul.com/sekine/#gizlilik (eskiden GitHub
PRIVACY.md / repo). Site kaynağı: `~/Documents/repos/yusuffiratgul-com` (GitHub Pages). İletişim e-postası artık
yusuff.gull@icloud.com (KANONİK iletişim maili — kullanıcı kararı 3 Eki 2026; README/PRIVACY güncellendi, ASC iletişim alanları ayrıca kontrol edilecek).
**Kullanıcı aksiyonu hâlâ gerekli:** Featuring nomination, Apple Search Ads. Sonraki kod işi: Faz 1 (yıllık abonelik).

---

## CURRENT TASK — 1.7 (10) App Review'da (30 Eyl 2026'da gönderildi; sonuç e-postayla)
**29 Eyl 2026.** `integration/all-features` `main`'e alındı (Faz 1–3 kod işlerinin hepsi),
sürüm `project.yml`'de 1.7 (10). Kapsam ve gönderim öncesi kullanıcı adımları: `PLAN.md`.
Gerekçeler: `docs/decisions.md` (2026-09-23 → 09-27). Yol haritası:
`/Users/yusufgul/.claude/plans/sekinenin-app-store-analytics-immutable-firefly.md`.

**29 Eyl gecesi:** cihaz sandbox testi yapıldı (yıllık $2.99 + ömürlük paywall'da göründü); yıllık abonelik
ASC'de oluşturuldu (bkz. PLAN.md); 1.7 (10) `xcodebuild archive` + `-exportArchive` (method app-store-connect,
destination upload, automatic signing, `-allowProvisioningUpdates`) ile yüklendi — bu yöntem Xcode GUI'siz çalışıyor.
30 Eyl 00:10: build işlendi, ihracat beyanı 'None of the algorithms' (kullanıcı onayıyla), 1.7'ye bağlandı; iOS App 1.7 + Premium Yearly ASC 'Draft Submission'da. GÖNDERİLDİ (30 Eyl, kullanıcı onayıyla; abonelik grubu da taslağa eklenmek zorundaydı). Onaylanınca sürüm otomatik yayınlanır. Reddedilirse: bildirim e-postasını oku, paywall/abonelik metni ve Guideline 3.1.2 ilk şüpheli. Not: sürüm 'Automatically release' — onaydan sonra kendiliğinden yayına çıkar.
Yayında olan son sürüm 1.6 (9). Bilinçli yapılmayanlar (kullanıcı kararı bekliyor):
çok aylık imsakiye (onaylı, sıradaki kod işi), Kur'an+meal (lisans), AI ezan (hesap/anahtar).

## DONE
Sürüm bazlı özet `PLAN.md`'de. Buraya yalnızca tekrar araştırılması pahalı olan bağlam:

- **Faz E4 (Apple Watch)** — Core kodu değişmeden watch hedefinde derlendi. Uygulama
  sırasında çözülen 3 gerçek sorun: `UNNotificationSound(named:)` watchOS'ta yok (sistem
  sesine düşülüyor), Swift 6 concurrency (nonisolated erişim), bildirim izni her açılışta
  isteniyordu (artık yalnızca onboarding'te). WatchConnectivity `xcrun simctl pair` ile
  uçtan uca doğrulandı. Watch app'in TAMAMI premium kilidinde (bilinçli tasarım) →
  ekran görüntüsü almak için `-uiTestForcePremium` gerekiyor.
- **Xcode Cloud CI** çalışır durumda; Build + Test kurulumu 24 Ağu 2026'da yeşil doğrulandı
  (ilk kez testler de CI'da koşuyor). Build 1'den 19'a kadar hiç yeşil
  build yoktu; Xcode Cloud hiç kullanılmıyordu, tüm gönderimler Xcode GUI'den elle
  yapılıyordu. `ci_scripts/ci_post_clone.sh` her çalışmada `xcodegen generate` + paket
  resolve yapıyor ve Xcode Cloud'un zorladığı `IDEPackageOnlyUseVersionsFromResolvedFile`/
  `IDEDisableAutomaticPackageResolution` defaults'larını temizliyor. Detay:
  `docs/decisions.md` (2026-08-20). **Kural: `project.yml`/`ci_scripts/` değişince
  push'tan önce `./scripts/verify-xcode-cloud.sh` çalıştır.**
  Workflow **Archive/export yapmıyor**, yalnızca Build + Test koşuyor (24 Ağu 2026 kararı,
  bkz. `docs/decisions.md`): export edilen üç dağıtım paketi hiç kullanılmıyordu ve
  imzalama yüzünden CI'ı sürekli kırmızı tutuyordu. Release arşivi Xcode'dan elle alınır.
  **Workflow'un güncel hâli** (ASC'de tutuluyor, repoda değil — sıfırlanırsa referans):
  · Test - iOS → Platform iOS, Scheme `Sekine`, Required to Pass, Test (Use Scheme Setting),
    Destination "Recommended iPhones" / Latest from Selected Xcode
  · Build - iOS → Platform iOS, Scheme `Sekine`, Build For "Any iOS Device"
  · Post-Actions: BOŞ (TestFlight/App Store dağıtımı yok — imzalama hatası buradan geliyordu)
  Tek `Sekine` şeması iPhone + Widget + Watch + komplikasyonları birlikte derler (Watch
  gömülü bağımlılık); ayrı watchOS action'a gerek yok.

## NEXT
00. **ASC durumu (4 Eki 2026):** 1.8 sürümü oluşturuldu (Prepare for Submission, build YOK): TR/EN-UK/DE metin+keywords girildi, TR Promotional Text yeniden girildi, review e-postası icloud, App Information EN-UK/DE ad+alt başlık girildi. 5 In-App Event DRAFT olarak hazır (hiçbiri incelemeye eklenmedi): Regaib 10-12 Ara (yayın 28 Kas), Miraç 4-6 Oca (22 Ara), Berat 22-24 Oca (8 Oca), Ramazan'a Hazırlık 18 Oca-8 Şub (4 Oca, Premiere), Ramazan Başladı 8 Şub-9 Mar (25 Oca, Major Update). Görseller `./scripts/generate-event-images.sh` → `store/events/`. Tarihler Umm al-Qura (Diyanet ±1 gün) — başlamadan teyit et; "Add for Review" + gönderim kullanıcı onayıyla.
0. **AI ezan (30 Eyl):** ElevenLabs Free planda (10k kredi) Music v2 ile 2 aday üretildi ("The Call of Hijaz", "Adhan in Hijaz Makam", elevenlabs.io/app/music/history). Ajan ses dinleyemez → kalite kararı kullanıcı + 3-5 kişilik panel. Free planda MUSIC İNDİRİLEMİYOR ve ticari kullanım yok (arayüz: "indirme ve ticari kullanım için upgrade"); gömmek için ücretli plan (Starter $6/ay) gerekir — kullanıcı satın alır. Onay çıkarsa: `ezan.caf` (≤30sn) + `ezan-full.m4a` → `Sekine/Resources/Audio/`, kod kapısı otomatik açılır.
1. Kullanıcı: sandbox satın alma/restore testi, ASC yıllık abonelik ürünü, yurtdışı vakit
   karşılaştırması → Archive → 1.7'yi Submit (bkz. `PLAN.md`).
2. **Çok-ay/yıllık imsakiye:** yakın 32 gün Diyanet-birebir + ötesi çevrimiçi "yaklaşık"
   (etiketli). Önce kaynak kararı (Aladhan method=13 vs Awqat Salah+proxy) ve ölçümü genişlet
   (çok şehir/mevsim/yurt dışı); **iftar için güvenlik payı şart**. Bkz. decisions 2026-09-27.
3. Kur'an+meal: kullanıcıyla tartışma (seçenekler decisions 2026-09-27; öneri: önce resmî
   siteye bağlantı + Diyanet izin yazışması). AI ezan: kullanıcı ElevenLabs anahtarını hazırlayınca.
4. Kullanıcı (kod dışı): In-App Events (`docs/in-app-events.md`, tarih doğrulama), Featuring
   (Aralık başına kadar), Search Ads, diaspora keyword yerelleştirmesi.
5. 2–3 hafta sonra ASC Analytics tekrar ölçüm.
6. Gerçek cihaz: uzun süreli bildirim + BG-refresh, Watch dedup, kıble pusulası.
7. Kalan kozmetik StoreKit riskleri #1/#2/#3/#5 (düşük öncelik).

## BLOCKERS
Yok.

## BEST AGENT NOW
Claude — ürün/veri kararı gerektiren işler sürüyor.

---

## Referans notları (sık aranan, tekrar araştırmaya gerek yok)

> Apple ID/Team, bundle ID'ler, gönderim adımları, mağaza metinleri ve geçmişte çözülen
> gönderim hataları → `docs/store-submission.md`.

**Repo görünürlüğü PUBLIC kalmalı:** Support URL + Privacy Policy URL repo'ya bağlı (ASC
gereksinimi); private yapılırsa App Store'daki linkler kırılır. Bilinçli karar.

**AB erişilebilirliği:** 27 AB ülkesinde "Cannot Sell" idi (DSA Trader Status eksikti) →
kullanıcı "non-trader" seçti, global erişilebilirlik açıldı, İspanya'dan test indirmesiyle
doğrulandı (20 Ağu 2026). Kapandı.

**ASC Paid Applications Agreement + banka:** imzalandı (20 Ağu 2026); geçici hesap yerine
20/B istisna belgesiyle açılan özel ticari hesap ASC'ye eklendi (29 Eyl 2026). Kapandı.

**Ezan ses dosyaları — ERTELENDİ:** CC0 adaylar bulundu (Madinah Fajr Azan - Sheikh Faisal
Numan, archive.org; Beautiful adhan.ogg, Wikimedia) ama "makam-bazlı 5 ayrı vakit" seti
(İlhan Tok / Abc Müzik) ticari lisans gerektiriyor. Gerekirse: `ezan.caf` (≤30sn bildirim
tonu) + `ezan-full.m4a` (in-app tam ezan) → `Sekine/Resources/Audio/`; kod dosyalar eklenince
otomatik aktifleşir (gate açık, dosya yoksa özellik sessizce pasif).

**İl/ilçe verisi:** kaynak ezanvakti.emushaf.net (Diyanet aynası), bazı isimler ASCII-hasarlı
ve İstanbul'da ~20 ilçe eksik (merkez 9541 altında veriliyor). Çözüm:
`Sekine/Core/Location/LocationOverrides.json` — 434 ad düzeltmesi + İstanbul ilçe alias'ları
(aynı IlceID → aynı vakit, güvenli). Bilinçli karar: diğer illerde toptan ilçe eklenmedi
(Antalya/Muğla gibi coğrafi geniş illerde merkeze bağlamak yanlış vakit riski taşır) — talep
gelirse il-bazlı doğrulanarak eklenmeli.

## 29 Eki 2026 — cihaz testi bayrağı
`-uiTestRamadan` artık DEBUG'da bildirim zamanlayıcıyı da besliyor (`PrayerTimeStore.rescheduleNotifications`): Xcode DEBUG build'iyle cihaza kurulup bayrakla açılırsa sahur/iftar bildirimleri Ramazan dışında test edilebilir. TestFlight/Release build'inde etkisiz. Not: `Sekine 2.xcodeproj` yinelenen klasörü varken xcodebuild `-project Sekine.xcodeproj` ister.
