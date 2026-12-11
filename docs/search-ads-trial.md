# Apple Search Ads denemesi (Sekine)

> **ERTELENDİ (21 Kas 2026, kullanıcı kararı — Games oturumu üzerinden iletildi):** Reklama şimdilik para harcanmayacak. Apple Ads'in önerdiği CPT ~1,20 $ (bu planın varsaydığı 0,10–0,15 $'ın ~10 katı) ile 10 $ ≈ 8 tıklama / 3–5 indirme eder; ölçüm çıkmaz. Hesap açıldı, kampanya OLUŞTURULMADI. İleride aday: yalnız Sekine, Ramazan öncesi (Ocak sonu), 30–50 $, Basic (kurulum başına ödeme). Aşağıdaki plan o zamana kadar referans; CPT varsayımları güncellenmeli.

## Amaç ve dürüst beklenti
~10 $ ölçüm/araştırma bütçesi, Sort Café ile eşzamanlı. ASC son 90 gün: 5,5 bin gösterim, 234 ürün sayfası
görüntüleme, 44 ilk indirme + 31 yeniden indirme, 7 $ gelir, 2 IAP. İndirme başına gelir ≈ 0,09 $ (çok küçük
örnek). Reklam büyük olasılıkla kendini ödemez; amaç CPI ve sayfa dönüşümünü ölçmek.

> **Ramazan CPP ONAYLANDI (23 Kas 2026):** "Ramazan 2027" — https://apps.apple.com/tr/app/id6796900944?ppid=03fddfa9-f4ed-46b2-bf39-6900fa02fc63 (reklam varyasyonu / doğrudan bağlantı için).

## Kampanya tipi: Advanced (Basic değil)
Basic anahtar kelime seçtirmez, Custom Product Page bağlatmaz ve anahtar kelime raporu vermez; 10 $'lık bir
ölçümde hangi aramanın indirme getirdiğini görmek asıl çıktı. Advanced'in minimum harcaması yok; toplam bütçe
sınırı konulabilir. Sort Café ile aynı kurulum = karşılaştırılabilir sonuç.

## Kurulum
- Ülke/mağaza: yalnız Türkiye. Yerleşim: Search Results. Cihaz: iPhone.
- Kampanya toplam bütçesi 10 $, günlük sınır 0,70 $ (≈14 gün).
- Tek reklam grubu, yalnız Exact Match; Search Match KAPALI (bütçe alakasız sorgulara gitmesin).
- Anahtar kelimeler (exact): ezan vakti, namaz vakti, namaz vakitleri, ezan saatleri, imsakiye, imsakiye 2027,
  ramazan imsakiyesi, iftar vakti, sahur vakti, kıble, kıble pusulası, diyanet namaz vakitleri.
- Rakip uygulama marka adlarına teklif VERİLMEZ (marka şikayeti riski + küçük bütçe).
- Teklif: başlangıç max CPT 0,10 $, üst sınır 0,15 $; CPA hedefi 0,25 $. Mantık: CPI = CPT ÷ (dokunma→indirme
  oranı); oran ~%40–50 ise 0,10 $ CPT ≈ 0,20–0,25 $ CPI. Apple'ın önerdiği teklif aralığı UI'da görülür; 0,15 $
  üstüne çıkılmaz. İlk 3–4 günde gösterim yoksa yalnız en çok aranan 3–4 kelimede 0,15 $'a çıkılır.
- Reklam varyasyonu: 1.9 yayında olduktan sonra oluşturulacak "Ramazan" Custom Product Page'e bağlanır; CPP
  onaylanmadan başlanırsa varsayılan ürün sayfası kullanılır.

## Zamanlama
1.9 yayında olduktan sonra başla (1.8'de Ramazan özellikleri yok; reklam yeni özellikleri vaat eden sayfaya
gitmeli). Sort Café ile aynı gün başlat. Not: Aralık'ta Ramazan kelimelerinin arama hacmi düşük olabilir; sonuç
"Ramazan öncesi taban" ölçümüdür. Eşik geçilirse ölçeklemenin doğru zamanı Ocak sonu–Ramazan (Ramazan ≈ 8 Şubat
2027).

## Başarı eşiği (Sort Café ile aynı)
İndirme başına maliyet < 0,25 $ VE ödemeye dönüşüm > %2,5 → devam; değilse dur.

## Ölçüm ve sınırları (önemli)
- CPI, dokunma oranı, dokunma→indirme oranı, kelime bazında: Search Ads raporu.
- Uygulamada AdServices/atıf entegrasyonu YOK (kodda doğrulandı). Bu yüzden hangi ödemenin reklamdan geldiği
  kesin bilinemez. Ödeme dönüşümü ancak yaklaşık: kampanya penceresindeki yeni ödeme yapan kullanıcılar ÷ o
  penceredeki toplam indirme (ASC Analytics + Satış raporu), önceki 90 günün tabanıyla karşılaştırılarak.
- İstatistiksel uyarı: 10 $ / 0,25 $ ≈ en fazla 40 indirme. %2,5 dönüşüm = 1 ödeyen kullanıcı. 0 veya 1 ödeme
  gürültüdür; ödeme eşiği bu bütçeyle güvenilir karar vermez. Karar CPI'ya göre verilir, ödeme dönüşümü yalnız
  yön gösterir. Ödeme dönüşümüyle karar için kabaca ≥200 indirme gerekir.
- Kullanıcı işleri (ajan yapmaz): Search Ads hesabı, ödeme yöntemi, kampanyayı açma/harcamayı başlatma.

## Ürün sayfası cilası

### Açıklamanın ilk satırı — YAPILDI (20 Kas 2026, 1.9 ile canlı)
- Açıklamanın ilk satırları (aramada kullanılmaz ama "daha fazla"dan önce görünen tek metin).
  - Mevcut ilk satır: "Sekine; namaz vakitlerini sade, huzurlu ve güvenilir biçimde sunar."
  - Önerilen ilk iki satır: "Reklamsız ve takipsiz ezan vakti. Diyanet uyumlu vakitler, Ramazan imsakiyesi, sahur
    ve iftar hatırlatması." — sonra mevcut madde listesi aynen kalır.
  - 1.9'un açıklaması; 1.9 yayınlanınca canlıya çıkar, 1.8'i etkilemez.

### 1.9 yayınlandıktan sonra (build gerektirmez) — YAPILDI (Promo Text 21 Kas, CPP 23 Kas onaylı)
- Promotional Text (canlı, anında).
  - Mevcut: "Reklam yok, uygunsuz içerik yok, takip yok. Diyanet vakitleri, ailenizin tüm büyüklerine gönül
    rahatlığıyla."
  - Önerilen: "Ramazan 2027 imsakiyesi hazır: sahur hatırlatması, iftar sayacı ve widget. Reklam yok, takip yok;
    Diyanet vakitleri." (116 karakter, sınır 170).
  - 1.9 yayınlanmadan değiştirilmez çünkü 1.8'de bu özellikler yok.
- "Ramazan" Custom Product Page: ekran sırası 6-ramadan, 1-home, 4-monthly (imsakiye); Ramazan odaklı promo metni
  (yukarıdaki). CPP Apple incelemesinden geçer ve yalnız yayındaki sürümde olan özellikleri gösterebilir → 1.9
  yayınından sonra. Görseller hazır: `store/screenshots-marketing-6.5/` ve `store/screenshots-marketing/`.

### Sonraki sürüm gerektirir (1.10) — 1.10 sırayı değiştirmedi; 1.11 setinde 2-ramazan 2. sırada
- Varsayılan sayfadaki ilk 3 ekran (reklamda arama sonucunda görünen 3 portre görsel). Canlı 1.8 sırası: 1-home
  ("Reklamsız. Takipsiz. Sadece namaz vakti."), 3-qibla, 2-onboarding. Önerilen: 1-home, 6-ramadan, 3-qibla
  (onboarding en zayıf; Ocak–Mart Ramazan dönemi için 6-ramadan ikinci sıraya). Ramazan sonrası 6-ramadan geri
  alınır.
- Alt başlık "Kıble, İmsakiye, Ezan Saatleri" ve keywords değiştirilmez: zaten iftar/sahur/imsakiye/ramazan
  keywords'te; değişiklik ölçümü bozar.
