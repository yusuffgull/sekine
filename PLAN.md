# PLAN

Yol haritası: `/Users/yusufgul/.claude/plans/sekinenin-app-store-analytics-immutable-firefly.md`
(gerekçe: `docs/decisions.md` 2026-09-23). Devir durumu: `docs/handoff.md`.

## Durum (29 Eyl 2026)
**Yayında: 1.7 (10).** **1.8 (11) 8 Eki 2026'da incelemeye gönderildi** (Kur'an bağlantısı, rating politikası, gizlilik/konum metin düzeltmeleri, ITSAppUsesNonExemptEncryption=NO). **1.7 (10) ASC'ye yüklendi (29 Eyl 2026, komut satırından archive+upload), İNCELEMEYE GÖNDERİLDİ (30 Eyl 2026: 1.7 + Premium Yearly + abonelik grubu; Apple ≤48 saat, e-posta ile bildirir)** — `main`'de, sürüm numarası
yükseltildi. İçeriği:
- Yıllık abonelik (₺149.99, 7 gün deneme) + ömürlük yan yana; StoreKit entitlement
  katmanı baştan yazıldı, restore zaman aşımı düzeltmesi.
- Yurtdışı konum (ülke seçici, GPS ile ülke tespiti) + **kritik saat dilimi düzeltmesi**
  (yurtdışı vakitler artık sabit `Europe/Istanbul` ile hesaplanmıyor).
- Ramazan modu (sahur/iftar sayacı), oruç günü takibi, iftar Live Activity (kilit ekranı +
  Dynamic Island, uygulama içi anahtarla).
- Kaza namazı takibi (sayaç + seri ücretsiz, geçmiş istatistik premium).
- Paylaşılabilir vakit kartı (filigranlı).
- Bildirim planlayıcı (`RollingScheduler`) baştan yazıldı: sessiz bildirim kaybı ve
  çoklu-instance race kapandı; ezan sesi seçici + LocationManager race düzeltmeleri.
- Watch onboarding'e ülke seçici; tek `DiyanetDirectory` örneği.
- ASO: yeni keywords/promo text/ekran görüntüsü sırası (Faz 0).

## Ramazan 2027 (18 Eki 2026) — ayrıntı: `docs/ramadan-2027-plan.md`
- [x] R0 HijriEstimate · [x] R2 sahur/iftar bildirimi · [x] R3 imsakiye + paylaşım kartı · [x] R5a Ramazan widget
- [x] Watch komplikasyonu · [x] DST/gece yarısı sahur/başarısız-replace testleri (15 Kas, park dalından)
- [x] Kıble hizalanma titreşimi (±5°/±10° histerezis) → 1.9 (14)
- [x] In-App Event deep link'i `sekine://<sekme>` (ASC zorunlu tuttu; 1.8'de scheme yoktu) → 1.9 (13)
- [~] Diyanet-dışı kaynakta Ramazan bildirimi — PARK (VISION RET) · [~] R1 bütçe tahsisçisi — YAPILMAYACAK (19 Eki)
- [x] Cihaz doğrulaması (TestFlight 1.9 (14)): bildirim, widget, komplikasyon, Live Activity, BG yenileme, deep link
- [x] Mağaza (20 Kas gönderildi): 1.9 (14) + 5 In-App Event aynı gönderimde "Add for Review" (cihaz testi sonrası)
- [x] App Privacy: Coarse Location, not linked, App Functionality, no tracking (20 Kas yayınlandı) · [x] Featuring gönderildi (20 Kas) · [x] build 13 → 1.9'a bağlandı

## Gönderim öncesi kalan (kullanıcı)
- [ ] Gerçek cihazda sandbox satın alma + restore (yıllık ve ömürlük)
- [x] ASC'de yıllık abonelik oluşturuldu (29 Eyl 2026, Claude/Chrome): grup `Sekine Premium`, `com.sekineapp.sekine.premium.yearly`, ₺149.99 (US $2.99, EUR €2.99 otomatik), 7 gün ücretsiz deneme, Aile Paylaşımı AÇIK (geri alınamaz), 175 ülke. **Kalan:** inceleme ekran görüntüsü (paywall, ürün yüklüyken gerçek cihazdan) + 1.7 sürümüne bağlama; ürün sandbox'ta görünmesi birkaç saat sürebilir
- [ ] Yurtdışı konum vakitlerini (Almanya/Hollanda) Diyanet sitesiyle karşılaştır
- [ ] Dynamic Island'ı cihazda gözle kontrol et
- [ ] Archive → ASC → What's New → Submit (adımlar: `docs/store-submission.md`)

## Sonraki işler (Ramazan 2027 ≈ 8 Şub — hedef: 15 Ocak'ta mağazada)
- [x] **Çok aylık/yıllık imsakiye** (`feat/approx-calendar`, 1.8): yakın 32 gün Diyanet, ötesi
      çevrimiçi "yaklaşık" (soluk satır, iftar +3 dk pay). Bildirim/widget/Ramazan sayacına karışmaz.
      Kalan: Aralık/Mart/Haziran'da `scripts/compare-sources.py` ile mevsim ölçümü tekrarı.
- [x] **Kur'an:** metin gömülmedi (lisans); Zikir sekmesinde resmî Diyanet sitesine (kuran.diyanet.gov.tr) bağlantı satırı eklendi (1.8). Gömülü Kur'an+meal için Diyanet'ten yazılı izin hâlâ gerekir.
- [ ] **Ezan sesi** — kullanıcı ElevenLabs anahtarını hazırlayınca dinleme testi; 3–5 kişilik
      dinleyici paneli kapısı; olmazsa yerel müezzin kaydı. Kod kapısı hazır: dosya
      (`ezan.caf`, `ezan-full.m4a` → `Sekine/Resources/Audio/`) eklenince aktifleşir.
- [ ] **In-App Events** — metinler hazır (`docs/in-app-events.md`); tarih doğrulama + ASC girişi kullanıcıda
- [x] Featuring nomination (20 Kas gönderildi), Search Ads (10–30$/ay)
- [ ] Diaspora için İngilizce/Almanca keyword yerelleştirmesi (ASC, kod dışı)
- [ ] 2–3 hafta sonra ASC Analytics: dönüşüm (hedef ≥%1.6), "ezan vakti" sırası (baseline ~70)

## 1.11 (16) — cila + büyüme (29 Kas 2026, dal `feat/111-polish-growth`, merge/push YOK)
- [x] Ana ekran çift geri sayım: Ramazan kartı aynı anı sayıyorsa sonraki vakit kartı sayaçsız tek satır
- [x] Paylaşım kartları: "App Store'da ücretsiz" alt bilgisi + ShareLink mesajında App Store URL
- [x] Puan isteği: "Bugün oruç tuttum" işaretlenince olumlu an (eşik + konum uyarısı kapısı)
- [x] Paywall: ömürlük "≈ N yıllık abonelik fiyatına" (StoreKit fiyatlarından, oran ≥ 2), deneme kapsülü, ürün başına Aile Paylaşımı (isFamilyShareable), Ramazan'da selam satırı
- [x] build 16 yüklendi (1 Ara) — GEÇERSİZ: 6 inceleme düzeltmesini içermiyor, gönderilmeyecek
- [x] build 17 arşivlendi (7 Ara): 6 inceleme düzeltmesi + Vitir + aylık başlık düzeltmesi
- [x] build 17 ASC'ye yüklendi (11 Ara)
- [x] ASC: 1.11 sürümü, build 17, What's New TR/EN/DE, 8 görsel → App Review'a gönderildi (11 Ara)
- [ ] ASC fiyatları (₺249,99 / ₺999,99) — kullanıcı

## 1.10 — Ramazan hazırlık denetimi bulguları (21 Kas 2026; reklamdan ÖNCE düzeltilmeli)
> Statik kod denetimi + 158 test yeşil. Hepsi kodda doğrulandı. **Spec (VISION incelemeli, Rev. 2): `docs/1.10-ramadan-readiness-plan.md`. 26 Kas 2026: B1–B5 + M1 + ödeme düzeltmeleri UYGULANDI (226 test yeşil, VISION/NATASHA incelemeli; ayrıntı `docs/handoff.md` 26 Kas).** **28 Kas 2026: 1.10 (15) App Review'a gönderildi (230 test yeşil).** Hedef: 1.10 en geç ~10 Oca incelemeye, 15 Oca mağazada; reklam 1.10 yayından sonra.
**BLOCKER**
- [x] B1 Diyanet önbelleği yedek kaynakla eziliyor: `PrayerTimeStore.apply()` koşulsuz kaydediyor (PrayerTimeStore.swift:101); Diyanet bir kez cevap vermezse Aladhan (hicri yok, akşam 1–3 dk erken) üstüne yazılır → Ramazan kartı/sahur/iftar/widget/Live Activity kapanır, sahur bildirimleri silinir. Düzeltme: bugünü kapsayan Diyanet verisi yedekle değiştirilmez; yedek yalnız eksik günler için.
- [x] B2 Son iftardan sonra (Bayram arifesi akşamı) Bayram sabahı için "imsağa kalan" sayacı: `RamadanInfo.current` ertesi günün hâlâ Ramazan olduğunu kontrol etmiyor (RamadanInfo.swift:43). Test yok.
- [x] B3 Widget/komplikasyon gece yarısı güncellenmiyor (RamadanWidget.swift:30, RamadanComplication.swift:29 yalnız imsak/akşam entry'si; `WidgetCenter` hiç çağrılmıyor) → 00:00–imsak arası gün numarası uygulamayla farklı; Ramazan'ın ilk gecesi widget "1 gün kaldı" derken sahur bildirimi gelir.
- [x] B4 Paywall olmayan/ücretsiz şeyleri satıyor (PaywallView.swift:15-17): "Tam ezan sesi (birden fazla müezzin)" — ses dosyası YOK; "uygulama ikonları" ücretsiz; "Dua, zikir ve Esmaül Hüsna" ücretsiz (mağaza da ücretsiz diyor). App Review 2.3/3.1 + iade riski.
- [x] B5 İftar Live Activity iftarda bitmiyor: kilit ekranında donmuş "0:00" uygulama açılana kadar kalır (IftarLiveActivityManager.swift). Reklamda gösterilecek özellik.
**RISK / yapılmalı**
- [ ] PrivacyInfo.xcprivacy yok (UserDefaults vb. required-reason API beyanı).
- [ ] Gerçek cihazda satın alma + geri yükleme (yıllık + ömürlük) — HİÇ yapılmadı (kullanıcı).
- [ ] Oruç takibinde geçmiş günü düzeltme yok; 00:00–imsak arası "bugün tuttum" ertesi güne yazılıyor (FastingTracker.swift:21).
- [ ] Testler: Diyanet→yedek ezilme, Ramazan 29/30→Bayram, widget timeline, Live Activity bitişi.
- [ ] Çökme verisi yok (ASC "Not Enough Data") — reklam trafiğinde körüz.
**Doğrulandı (OK):** Ramazan/gün no yalnız Diyanet hicrisinden; hicri yoksa tahmin YOK; Bayram günü kart yok; DST 2027'de Ramazan sonrası; 64 bildirim sınırı gerçek sayıyla; Diyanet tarihleri (8 Şub başlangıç, 5 Mar Kadir, 9 Mar Bayram) etkinliklerle uyumlu; mağaza metnindeki özelliklerin hepsi kodda var (Watch uygulaması Premium).

## Tarihli mağaza işleri (unutulmasın — 21 Kas 2026)
> Her madde kendi tarihinde yapılır; yapınca işaretle ve `docs/handoff.md`'ye not düş.
> Google Takvim'de hatırlatmalar var (21 Kas 2026 eklendi, 10:00, bildirimli): 23 Kas CPP sonucu · 28 Kas Regaib · 8 Oca 1.10 ekran sırası kararı · 25 Oca Apple Ads değerlendirme · 11 Mar Ramazan metinlerini geri al (1 gün önce de uyarır). Tarih değişirse takvimi de güncelle.
- [x] **~23 Kas 2026** — ONAYLANDI (23 Kas), URL `docs/search-ads-trial.md`'de. "Ramazan 2027" CPP inceleme sonucu (e-posta, ≤48 saat). Reddedilirse sebebe göre düzelt; onaylanırsa CPP URL'sini (ASC → Custom Product Pages → Copy Link) `docs/search-ads-trial.md`'ye yaz.
- [ ] **28 Kas 2026** — Regaib Kandili etkinliği ürün sayfasında görünüyor mu kontrol et (ilk In-App Event).
- [ ] **≤ 15 Oca 2027 (1.10 ile)** — Varsayılan ürün sayfası ekran sırası Ramazan dönemi için: 1-home, **6-ramadan**, 3-qibla, 4-monthly, 5-settings, 7-kaza (gerekçe: `docs/search-ads-trial.md` → Ürün sayfası cilası). Ekran sırası sürüm gerektirir; 1.10 yoksa CPP yeterli, bu madde atlanır. **28 Kas: 1.10 ekran sırası değiştirilmeden gönderildi; Ramazan dönemi Ramazan CPP'ye bırakıldı ya da sonraki sürümde yapılır.**
- [ ] **Ocak sonu 2027** — (opsiyonel) Apple Ads yeniden değerlendirme: yalnız Sekine, 30–50 $, Basic (bkz. `docs/search-ads-trial.md` ERTELENDİ notu). Kullanıcı kararı.
- [ ] **Ramazan Bayramı'ndan sonraki gün (≈ 10–11 Mart 2027; tarihi Diyanet takviminden doğrula)** — Ramazan'a özel mağaza metinlerini geri al:
  - 1.9/canlı sürüm **Promo Text** → eski metin: "Reklam yok, uygunsuz içerik yok, takip yok. Diyanet vakitleri, ailenizin tüm büyüklerine gönül rahatlığıyla." (canlı, build gerekmez; ASC'de alan soluk görünür → yanındaki **Edit**).
  - **Açıklama ilk satırı** ("…Ramazan imsakiyesi, sahur ve iftar hatırlatması.") bir sonraki sürümde Ramazan'sız hâle getirilir (ör. "Reklamsız ve takipsiz ezan vakti. Diyanet uyumlu vakitler, kıble ve imsakiye.") — açıklama sürüme bağlı.
  - **Varsayılan ekran sırası** (1.10'da değiştiyse) sonraki sürümde 6-ramadan ikinci sıradan çıkarılır.
  - **"Ramazan 2027" CPP** reklama/linke bağlı değilse olduğu gibi kalabilir; bağlıysa bağlantıyı kaldır. Silme kullanıcı kararı.

## Backlog (kullanıcı kararı bekliyor — 8 Eki 2026'da ertelendi)
- **Ezan sesi:** ElevenLabs adayları üretildi (`docs/handoff.md`); kullanıcı dinleyip seçecek, doğruluğu bir hocaya onaylatılacak, Starter plan (indirme+ticari lisans) gerekir. Dosya gelince `Sekine/Resources/Audio/` → kod kapısı açılır.
- **Android:** 12 tester × 14 gün kapalı test (kişisel hesap) + stack kararı; Gate #1 ≈17 Eki. Plan: `/Users/yusufgul/.claude/plans/uygulamalar-n-asc-analytcs-ve-mighty-dream.md`.

## Bilinen riskler / açık
- Gerçek cihaz gerektirenler: uzun süreli bildirim + BG-refresh güvenilirliği, Watch bildirim
  dedup'ı, kıble pusulası (magnetometre).
- Konum seçimi Diyanet'in tüm ülkelerini kapsar (Ayarlar, onboarding, Watch, GPS); ek kaynak/karşılaştırma gerekmiyor (kullanıcı kararı 29 Eyl).
- Abonelik sessiz süre dolumu ancak sonraki açılış/restore taramasında fark edilir (bilinçli).
- Kalan kozmetik StoreKit riskleri #1/#2/#3/#5 (`docs/decisions.md`, düşük öncelik).
- `project.yml` / `ci_scripts/` değişince push'tan ÖNCE `./scripts/verify-xcode-cloud.sh`.

## Kapanmış kapılar
- [x] AB erişilebilirliği (non-trader, global) — 20 Ağu 2026
- [x] ASC Paid Applications Agreement — 20 Ağu 2026
- [x] 4 IAP ürünü (1.3 ile onaylı)
- [x] **20/B istisna belgesi + özel ticari banka hesabı ASC'ye eklendi — 29 Eyl 2026**
      (geçici hesap değişti; gelir zincirinin önünde engel kalmadı)
- [x] Faz 0 ASO: ASC'de 1.7 taslağı açıldı, yeni metin/görseller girildi

## Yayınlanan sürümler
- **1.0** — vakitler, geri sayım, aylık imsakiye, kıble, bildirimler, widget; Diyanet birebir.
- **1.1** — UX: bildirim metinleri, DynamicType, aylık otomatik yükleme, 434 il/ilçe adı düzeltmesi.
- **1.2** — Time-Sensitive + "Odak modunda da uyar", kilit ekranı/StandBy widget'ları, hicri
  tarih, bildirim güvenilirliği (iki-geçişli bütçe, gece BGProcessingTask), Cuma/kandil/ayet.
- **1.3** — StoreKit 2 (Ömürlük Premium + bağış), tam ezan mekanizması, premium temalar,
  ücretsiz Zikir sekmesi, çoklu konum, **Apple Watch app + komplikasyonlar**.
- **1.4** — rating isteme, konum otomatik güncelleme, GPS butonu, bağış butonu race düzeltmesi.
- **1.5 (8)** (27 Ağu) — kıble asla doğrulanmamış koordinattan çizilmez; drift uyarısına 25 km eşiği.
- **1.6 (9)** (28 Ağu) — "yeni sürüm mevcut" bildirimi (`AppUpdateChecker`).
