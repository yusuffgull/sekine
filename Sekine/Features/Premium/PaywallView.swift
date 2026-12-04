import SwiftUI
import StoreKit

/// Ömürlük "Sekine Premium" satın alma ekranı. Çekirdek ibadet özellikleri ücretsiz;
/// burada yalnızca zenginleştirmeler açılır.
struct PaywallView: View {
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var prayerStore: PrayerTimeStore
    @Environment(\.dismiss) private var dismiss

    @State private var isPurchasing = false
    @State private var purchasingProductID: String?

    private let features: [(String, String)] = [
        ("paintbrush.fill", "Ekstra temalar"),
        ("applewatch", "Apple Watch uygulaması"),
        ("mappin.and.ellipse", "Çoklu konum"),
        ("bell.badge.fill", "Vakit başına bildirim sesi"),
        ("chart.bar.fill", "Kaza geçmiş istatistikleri")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header
                    featureList
                    if store.isPremium {
                        ownedBadge
                    } else {
                        buyButton
                        restoreButton
                    }
                    footnote
                }
                .padding(24)
            }
            .background(Palette.background.ignoresSafeArea())
            .task { await store.refreshIntroOfferEligibility() }
            .navigationTitle("Sekine Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat") { dismiss() }
                }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 52))
                .foregroundStyle(Palette.accent)
            if isRamadanToday {
                // Mevsimsel selam; indirim/kampanya iddiası YOK (teklifler StoreKit'ten gelir).
                Text("Ramazan ayınız mübarek olsun")
                    .font(SekineFont.caption(settings.fontScale).weight(.semibold))
                    .foregroundStyle(Palette.gold)
                    .multilineTextAlignment(.center)
            }
            Text("Reklamsız ve gizli kalsın")
                .font(SekineFont.title(settings.fontScale))
                .foregroundStyle(Palette.textPrimary)
                .multilineTextAlignment(.center)
            Text("Namaz vakitleri, bildirimler ve kıble her zaman ücretsiz. Premium, uygulamayı destekler ve ekstra özellikleri açar.")
                .font(SekineFont.caption(settings.fontScale))
                .foregroundStyle(Palette.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    private var featureList: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(features, id: \.1) { icon, text in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: icon)
                        .foregroundStyle(Palette.accent)
                        .frame(width: 26)
                    Text(text)
                        .font(SekineFont.caption(settings.fontScale))
                        .foregroundStyle(Palette.textPrimary)
                    Spacer()
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .sekineCard()
    }

    @ViewBuilder private var buyButton: some View {
        if store.premiumProduct != nil || store.yearlyProduct != nil {
            VStack(spacing: 14) {
                if let yearly = store.yearlyProduct {
                    purchaseButton(
                        for: yearly,
                        title: "Yıllık — \(yearly.displayPrice)",
                        isPrimary: true,
                        badge: "Önerilen",
                        // Deneme yalnızca StoreKit'in tanıtım teklifi + uygunluğu varsa (trialLabel).
                        highlight: store.yearlyTrialLabel
                    )
                }
                if let lifetime = store.premiumProduct {
                    let valueNote = store.yearlyProduct.flatMap {
                        Self.lifetimeValueNote(lifetimePrice: lifetime.price, yearlyPrice: $0.price)
                    }
                    purchaseButton(
                        for: lifetime,
                        title: "Ömürlük — \(lifetime.displayPrice)",
                        // İkisi de sunulduğunda yıllık öne çıkar (birincil), ömürlük ikincil
                        // görünür. Yalnızca ömürlük varsa (ör. yıllık ürün henüz ASC'de
                        // onaylanmadan önce) tek başına birincil kalır.
                        isPrimary: store.yearlyProduct == nil,
                        badge: nil,
                        highlight: valueNote
                    )
                }
            }
        } else if store.isLoadingProducts {
            ProgressView().padding()
        } else {
            Text("Ürün şu an yüklenemedi. Daha sonra tekrar deneyin.")
                .font(SekineFont.caption(settings.fontScale))
                .foregroundStyle(Palette.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    /// `badge`: düz üst etiket; `highlight`: vurgulu kapsül (deneme / ömürlük değer notu).
    /// Aile Paylaşımı satırı yalnızca StoreKit `isFamilyShareable` true ise görünür.
    @ViewBuilder
    private func purchaseButton(
        for product: Product,
        title: String,
        isPrimary: Bool,
        badge: String?,
        highlight: String?
    ) -> some View {
        VStack(spacing: 6) {
            if badge != nil || highlight != nil {
                HStack(spacing: 6) {
                    if let badge {
                        Text(badge)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Palette.accent)
                    }
                    if let highlight {
                        Text(highlight)
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(Palette.accent)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Palette.accent.opacity(0.14), in: Capsule())
                    }
                }
                .multilineTextAlignment(.center)
            }
            Button {
                Task {
                    isPurchasing = true
                    purchasingProductID = product.id
                    let ok = await store.purchase(product)
                    isPurchasing = false
                    purchasingProductID = nil
                    if ok { dismiss() }
                }
            } label: {
                HStack {
                    if purchasingProductID == product.id { ProgressView().tint(.white) }
                    Text(purchasingProductID == product.id ? "İşleniyor…" : title)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(isPrimary ? AnyButtonStyleBox(PrimaryButtonStyle()) : AnyButtonStyleBox(SecondaryButtonStyle()))
            .disabled(isPurchasing)
            if product.isFamilyShareable {
                Label("Aile Paylaşımı ile ailenizle paylaşın", systemImage: "person.2.fill")
                    .font(.caption2)
                    .foregroundStyle(Palette.textSecondary)
            }
        }
    }

    /// Ömürlük, kaç yıllık aboneliğe denk? İki StoreKit fiyatından çalışma anında hesaplanır
    /// (fiyat uydurulmaz, sabit yazılmaz). Oran 2'nin altındaysa ya da fiyat geçersizse nil:
    /// o zaman değer iddiası da gösterilmez. Yukarı yuvarlanır (ömürlüğü asla olduğundan
    /// ucuz göstermez); ".99" fiyat sapmaları (4.0001 → 4) için 0.05 tolerans vardır.
    /// "≈" ile yaklaşık olduğu belirtilir.
    static func lifetimeValueNote(lifetimePrice: Decimal, yearlyPrice: Decimal) -> String? {
        guard lifetimePrice > 0, yearlyPrice > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: lifetimePrice / yearlyPrice).doubleValue
        guard ratio.isFinite, ratio >= 2 else { return nil }
        let years = Int((ratio - 0.05).rounded(.up))
        return "≈ \(years) yıllık abonelik fiyatına"
    }

    /// Bugün Diyanet hicri verisine göre Ramazan mı (tahmin yok; veri yoksa false).
    private var isRamadanToday: Bool {
        #if DEBUG
        if let fixture = RamadanFixture.schedule {
            return RamadanInfo.isRamadanToday(schedule: fixture, now: RamadanInfo.displayNow())
        }
        #endif
        guard let schedule = prayerStore.schedule else { return false }
        return RamadanInfo.isRamadanToday(schedule: schedule, now: RamadanInfo.displayNow())
    }

    private var restoreButton: some View {
        Button("Satın alımları geri yükle") {
            Task { await store.restore() }
        }
        .buttonStyle(SecondaryButtonStyle())
        .disabled(store.isRestoring)
    }

    private var ownedBadge: some View {
        Label("Premium aktif — teşekkürler!", systemImage: "checkmark.seal.fill")
            .font(SekineFont.row(settings.fontScale))
            .foregroundStyle(Palette.accent)
            .padding()
    }

    private var footnote: some View {
        VStack(spacing: 4) {
            if let err = store.purchaseError {
                Text(err).font(.footnote).foregroundStyle(.red).multilineTextAlignment(.center)
            }
            // Apple App Review otomatik yenilenen aboneliklerde bu bilgilerin (süre, fiyat,
            // otomatik yenilenme, deneme süresi) açıkça görünmesini şart koşar (Guideline 3.1.2).
            if store.yearlyProduct != nil {
                Text(Self.renewalDisclosure(trialLabel: store.yearlyTrialLabel,
                                            price: store.yearlyProduct?.displayPrice ?? ""))
                    .font(.footnote)
                    .foregroundStyle(Palette.textSecondary)
                    .multilineTextAlignment(.center)
            } else {
                Text("Tek seferlik ödeme, ömür boyu.")
                    .font(.footnote)
                    .foregroundStyle(Palette.textSecondary)
                    .multilineTextAlignment(.center)
            }
            // Guideline 3.1.2: abonelikli uygulamada işlevsel Kullanım Koşulları + Gizlilik linki şart.
            HStack(spacing: 16) {
                Link("Kullanım Koşulları", destination: Self.termsURL)
                Link("Gizlilik Politikası", destination: Self.privacyURL)
            }
            .font(.footnote)
        }
    }

    /// Yıllık abonelik yasal metni (saf, testli). Denemeli varyantta ödeme DENEME BİTİMİNDE
    /// alınır; denemesiz varyantta satın alma onayında — iki ifade birbiriyle çelişmemeli.
    /// Aile Paylaşımı burada iddia EDİLMEZ: ürün başına StoreKit `isFamilyShareable`'dan gösterilir.
    static func renewalDisclosure(trialLabel: String?, price: String) -> String {
        let common = "mevcut dönemin bitiminden en az 24 saat önce iptal edilmezse abonelik otomatik yenilenir. Aboneliği istediğiniz zaman App Store hesap ayarlarından yönetebilir veya iptal edebilirsiniz. Ömürlük seçenek tek seferlik ödemedir."
        if let trialLabel {
            return "Yıllık abonelik \(trialLabel) sonrası \(price)/yıl; deneme bitiminde ödeme Apple ID hesabınızdan alınır; \(common)"
        }
        return "Yıllık abonelik \(price)/yıl; ödeme, satın alma onayında Apple ID hesabınızdan alınır; \(common)"
    }

    private static let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    private static let privacyURL = URL(string: "https://github.com/yusuffgull/sekine/blob/main/PRIVACY.md")!
}
