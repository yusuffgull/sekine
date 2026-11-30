# Handoff

> **1 Ara 2026:** **1.11 (16) ASC'ye YÜKLENDİ** (komut satırı exportArchive bu kez başarılı; arşiv `~/Library/Developer/Xcode/Archives/2026-12-01/`), `main` 880f162 (feat/111-polish-growth + feat/111-store-screenshots, `--no-ff`). İçerik: 1.11 cila + yeni 8 karelik mağaza seti + düzeltmeler (kazada "Sabah", ana ekran saatleri konumun saat diliminde, Güneş "şu anki vakit" vurgusu yok, oruç düğmesinde tek tik, kaza ekranı marka zemini). 248 test yeşil; Release ikilisinde DEBUG kodu yok. Sürüm notları `docs/release-notes-1.11.md`. **Sırada (kullanıcı onaylı):** ASC'de 1.11 sürümü → build 16 → What's New TR/EN/DE → 6.9"/6.5" görseller (`store/screenshots-marketing*`, sıra 1-hero…8-kaza) + Watch → Submit. Engel: ASC oturumu kapalı (kullanıcı girişi gerekli); 1.10 (15) inceleme durumu kontrol edilecek. main push edilmedi (public repo).

> **29 Kas 2026:** **1.11 (16) `feat/111-polish-growth` dalında hazır (merge/push YOK, 1.10 incelemesine dokunulmadı).** Çift geri sayım giderildi (Ramazan kartı aynı anı sayınca sonraki vakit kartı sayaçsız tek satır; ana ekran DEBUG fixture'da da aynı plan/saati kullanır), paylaşım kartlarına "App Store'da ücretsiz" alt bilgisi + mesaja App Store URL'si, oruç işaretleme puan isteği (konum uyarısı kapısıyla; tesbih yolu da aynı yardımcıya geçti), paywall: ömürlük değer notu StoreKit fiyat oranından (≥ 2), ürün başına Aile Paylaşımı (sabit "ikisi de aile paylaşımını destekler" iddiası kaldırıldı — sandbox'ta ömürlük ürün isFamilyShareable=false görünüyor, ASC'de kontrol et), Ramazan'da "Ramazan ayınız mübarek olsun". 245 test yeşil, watch + Release derleniyor. Sırada: diff review → merge → TestFlight; ASC'de yeni fiyatlar kullanıcıda.

> **28 Kas 2026:** **1.10 (15) App Review'a GÖNDERİLDİ** ("1 Item Submitted", Waiting for Review, ≤48 saat). Yükleme Xcode Organizer'dan kullanıcı tarafından yapıldı (komut satırı exportArchive Xcode hesap listesi boş göründüğü için başarısız oldu; arşiv `~/Library/Developer/Xcode/Archives/2026-11-26/`). ASC: TR/EN/DE What's New `docs/release-notes-1.10.md`'den girildi; yayın: onaydan sonra otomatik, herkese hemen, puan korunur. **Hâlâ açık:** gerçek cihazda sandbox satın alma/geri yükleme testi (inceleme sürerken TestFlight build 15 ile yapılabilir); main push edilmedi (public repo, onay gerekir); `.claude/worktrees/110-*` + `fix/110-*` dalları temizlenmedi.

> **26 Kas 2026:** Kullanıcı App Store reklamını başlattı ve "bulunan tüm sorunları gider, sürüm gönder" dedi. **1.10 (15) `fix/110-integration`'da tamam:** B1 (Diyanet planı korunur, yarış/yanlış konum koruması), B2 (akşam sahur mantığı, oruç takibi, son oruç), B3 (widget/komplikasyon gün sınırı + plan saat dilimi, reloadAllTimelines), B4 (dürüst paywall; tam ezan sesi bu sürümde YOK — kullanıcı kararı, buton Premium-kilitli ve ses dosyası olmadığı için gizli), B5 (Live Activity stale/update/end, 8 saat başlatma penceresi), M1 (4 PrivacyInfo.xcprivacy, kullanılmayan Always konum metni silindi, PRIVACY.md ezanvakti.emushaf.net), ödeme düzeltmeleri (ön plana gelişte entitlement taraması + 20 sn zaman aşımı, Premium bitince ses/tema düşer, revoke/expiry yeniden hesap, deneme etiketi offer verisinden, 3.1.2 metinleri, Watch ilk tarama yeniden deneme, restore'da "App Store'a ulaşılamadı"), yanlış şehir bildirimleri silinir. 230 test yeşil, watch + Release derleniyor; simülatörde DEBUG fixture ile 4 Ramazan anı doğrulandı (`-uiTestRamadanFixture standard -uiTestNow <ISO>`). 5 tur VISION (GPT) + 2 tur NATASHA + son turda bağımsız Claude incelemesi (GPT kotası dolduğu için) — KABUL. **Gerçek cihazda sandbox satın alma/geri yükleme testi YAPILMADI.** Sürüm notları: `docs/release-notes-1.10.md`.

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

## CURRENT TASK — 1.10 Ramazan hazırlık düzeltmeleri (21 Kas 2026)
Ramazan reklamından önce yapılan denetim (statik kod + 158 test yeşil) 5 engel buldu (`PLAN.md` → "1.10 — Ramazan hazırlık denetimi bulguları"). Düzeltme planı VISION (GPT) incelemesinden geçti: ilk sürüm RET, tüm itirazlar alınarak **Revizyon 2** yazıldı → `docs/1.10-ramadan-readiness-plan.md` (SPEC, tek doğru kaynak). Uygulama BAŞLAMADI: iki ajan başlatılmıştı, kullanıcı context temizliği istediği için dosyaya yazmadan durduruldu. Kodda hiçbir değişiklik yok; `main` = 1.9 (14) yayındaki hâli + doküman commit'leri. Hedef: 1.10 en geç ~10 Oca 2027'de App Review'a, 15 Oca'da mağazada; reklam 1.10 yayından sonra.

## DONE
- 1.9 (14) yayında (21 Kas). 5 In-App Event onaylı (Regaib 28 Kas yayın, Miraç, Berat, Ramazan'a Hazırlık, Ramazan Başladı). Promo Text Ramazan metni (canlı). 1.9 açıklaması ilk satırı yenilendi. App Privacy: Coarse Location. Age Rating doğrulandı (4+). Çin anakarası dağıtımı kapalı, Vietnam açık.
- "Ramazan 2027" Custom Product Page ONAYLANDI (23 Kas): https://apps.apple.com/tr/app/id6796900944?ppid=03fddfa9-f4ed-46b2-bf39-6900fa02fc63
- Apple Ads hesabı açıldı; reklam ERTELENDİ (CPT önerisi ~1,20 $), kampanya yok — `docs/search-ads-trial.md`.
- Ramazan hazırlık denetimi + revize 1.10 planı (`docs/1.10-ramadan-readiness-plan.md`).
- Google Takvim hatırlatmaları: 23 Kas, 28 Kas, 8 Oca, 25 Oca, 11 Mar (PLAN.md "Tarihli mağaza işleri").

## NEXT
Ortak kurallar (her madde): worktree/branch `fix/ramadan-readiness-1-10` (main'den aç), spec = `docs/1.10-ramadan-readiness-plan.md`. Dini veri: emin değilsen nil/gösterme, ASLA tahmin. Build/test: `xcodegen generate && xcodebuild test -project Sekine.xcodeproj -scheme Sekine -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -derivedDataPath /tmp/sekine-dd` (`-project` şart; repo kökündeki izlenmeyen "Sekine 3.xcodeproj" klasörüne dokunma; DerivedData ~/Documents dışında). Baseline 158 test yeşil. Dokunma: `docs/decisions.md` geçmiş girdileri, ASC/mağaza, push.
1. **[Codex-ready] B4 Paywall dürüstlüğü** — `Sekine/Features/Premium/PaywallView.swift:14-20` listesinden "Tam ezan sesi (birden fazla müezzin)", "uygulama ikonları", "Dua, zikir ve Esmaül Hüsna" çıkar; yalnız gerçek Premium kalır (temalar, Apple Watch, çoklu konum, vakit başına ses, kaza geçmiş istatistikleri). `SettingsView.swift:~83` "Tam ezan… tek seferlik" metni; `WatchPaywallView.swift:17` (ömürlük VEYA yıllık); "7 gün ücretsiz deneme" yalnız `isEligibleForIntroOffer` true ise (PaywallView:92, :174); README.md + docs/store-submission.md "ezan sesi Premium" iddiaları. Kabul: grep "ezan sesi|müezzin" uygulama kodunda Premium iddiası yok; testler yeşil.
2. **[Codex-ready] M1 PrivacyInfo.xcprivacy** — Sekine, SekineWidget, SekineWatch, SekineWatchComplications için; UserDefaults CA92.1 (+app group 1C8F.1), diğer required-reason API'leri grep'le; app'te CoarseLocation (not linked, not tracking, App Functionality). project.yml'e ekle. Kabul: `plutil -lint` temiz; derlenmiş .app/.appex içinde dosya var.
3. **[Codex-ready] Sürüm** — project.yml MARKETING_VERSION 1.10, CURRENT_PROJECT_VERSION 15.
4. **[Codex-ready, T3 — sonra VISION/Claude diff review ŞART] B2 RamadanInfo akşam kuralı + oruç takibi** — spec B2 aynen (takvimde TAM yarın; Bayram arifesi akşamı nil; Ramazan öncesi akşam "1. günün sahuru"; `fastingDay` buton+toplam+payda; "son orucu tamamlandı" yalnız yarın = 1 Şevval). Dosyalar: `Sekine/Shared/RamadanInfo.swift`, `Sekine/Features/Home/RamadanCard.swift`, testler `SekineTests/RamadanInfoTests*`. Kabul: spec'teki tüm test senaryoları.
5. **[Codex-ready, T3 — review ŞART] B1 Diyanet planı korunur** — spec B1 aynen (karışık kaynaklı plan YOK; `diyanetDistrictID`; istek yarışı; farklı konumun eski verisiyle bildirim kurma). Dosyalar: `Sekine/Core/PrayerTimes/PrayerTimeStore.swift` (refresh :43, apply :101, needsRefresh :107), `Sekine/Shared/PrayerDay.swift`, `DiyanetProvider.swift`. Kabul: saf `resolve` fonksiyonu + ardışık-yedek testi dahil spec testleri.
6. **[Codex-ready] B3 Widget/komplikasyon** — 00:00 + imsak + akşam timeline sınırları (saf fonksiyon + test), `HH:mm` formatter'ları plan saat dilimiyle (RamadanCard.swift:83, RamadanWidget.swift:73, RamadanComplication.swift:121), `apply` sonrası `WidgetCenter.shared.reloadAllTimelines()` (iPhone ve Watch kendi kaydında).
7. **[Codex-ready, review ŞART] B5 İftar Live Activity** — spec B5 (isStale görünümü tüm sunumlarda, async bekleyen sync, içerik farklıysa update, yalnız iftar−now ≤ 8 sa iken başlat, BG yalnız günceller/bitirir). Dosyalar: `Sekine/Core/LiveActivity/IftarLiveActivityManager.swift`, `SekineWidget/IftarLiveActivity.swift`, `Sekine/Shared/IftarActivityAttributes.swift`, `Sekine/App/BackgroundRefresh.swift`.
8. **[Codex-ready] DEBUG tarihli Ramazan fixture'ı** — spec "Doğrulama altyapısı": `-uiTestRamadanFixture` + `-uiTestNow`, Şaban 29→Ramazan 1–30→1 Şevval, paylaşılan önbelleğe yazar (widget okusun), yalnız `#if DEBUG`.
9. **[needs user] Gerçek cihazda satın alma + geri yükleme** (yıllık + ömürlük, sandbox) — hiç yapılmadı.
10. **[needs user] ASC: ömürlük IAP açıklaması** şu an "Büyük destek — çok teşekkürler." (bağış metni) → ör. "Temalar, Apple Watch, çoklu konum — tek seferlik." 1.10 ile incelemeye.
11. **[needs user] 1.10 TestFlight cihaz testi → arşiv/yükleme → Add for Review** (adımlar `docs/store-submission.md`); hedef ≤ 10 Oca 2027.
12. **[needs user] Reklam kararı** (25 Oca takvim hatırlatması) — ancak 1.10 yayından sonra.

## BLOCKERS
Kod tarafında yok. Kullanıcı gerektirenler: NEXT 9–12.

## BEST AGENT NOW
Codex CLI: NEXT 1–3, 6, 8 (düşük/orta risk). NEXT 4, 5, 7 de Codex yapabilir ama dini veri/T3 → bitince Claude (VISION ile) diff review ŞART, review'suz merge edilmez. NEXT 9–12 kullanıcı.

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
