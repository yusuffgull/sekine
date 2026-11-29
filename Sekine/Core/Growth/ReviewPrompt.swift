import Foundation
import StoreKit
import SwiftUI

/// App Store puan isteme politikası (yalnızca iOS uygulaması).
///
/// Kural: kullanıcı en az `minOpens` kez açmış VE en az `minActiveDays` FARKLI günde kullanmış
/// olmalı (aynı gün 5 açılış "düzenli kullanım" sayılmaz); sürüm başına en fazla bir kez sorulur.
/// Olumlu bir anın hemen ardından (ör. tesbih turu bitince) bu eşikle sorulur; böyle bir an hiç
/// yaşanmayan kullanıcılar için `fallbackActiveDays` farklı günden sonra açılışta sorulur.
/// Olumlu anlar: tesbih turu bitti (`TesbihView`), Ramazan'da "Bugün oruç tuttum" işaretlendi
/// (`RamadanCard`). Konum değişikliği uyarısı açıkken hiçbir yoldan sorulmaz.
struct ReviewPrompt {
    static let minOpens = 5
    static let minActiveDays = 3
    static let fallbackActiveDays = 7

    private let defaults: UserDefaults
    private let openCountKey = "growth.significantOpenCount"
    private let activeDaysKey = "growth.activeDays"
    private let askedVersionKey = "growth.reviewAskedVersion"

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    var openCount: Int { defaults.integer(forKey: openCountKey) }
    var activeDayCount: Int { (defaults.stringArray(forKey: activeDaysKey) ?? []).count }

    /// Her uygulama açılışında çağrılır.
    func recordOpen(now: Date = Date(), calendar: Calendar = .current) {
        defaults.set(openCount + 1, forKey: openCountKey)
        let c = calendar.dateComponents([.year, .month, .day], from: now)
        let key = String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
        var days = defaults.stringArray(forKey: activeDaysKey) ?? []
        if !days.contains(key) {
            days.append(key)
            defaults.set(Array(days.suffix(60)), forKey: activeDaysKey)
        }
    }

    /// `positiveMoment`: çağıran az önce olumlu bir şey yaşandığını (tur bitti vb.) söylüyor.
    func shouldAsk(version: String, positiveMoment: Bool) -> Bool {
        guard defaults.string(forKey: askedVersionKey) != version else { return false }
        guard openCount >= Self.minOpens else { return false }
        let needed = positiveMoment ? Self.minActiveDays : Self.fallbackActiveDays
        return activeDayCount >= needed
    }

    /// Olumlu an yolu: konum değişikliği uyarısı (modal) açık/bekliyorsa ASLA sorma — ikisi
    /// aynı anda açılırsa rating diyalogu konum uyarısını yutuyor (bkz. `MainTabView`).
    func shouldAskAtPositiveMoment(version: String, locationPromptPending: Bool) -> Bool {
        guard !locationPromptPending else { return false }
        return shouldAsk(version: version, positiveMoment: true)
    }

    /// Yalnızca gerçekten sorduğumuzda yazılır; atladıysak sonraki fırsatta tekrar denenebilsin.
    func markAsked(version: String) { defaults.set(version, forKey: askedVersionKey) }

    static var currentVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }
}

extension ReviewPrompt {
    /// Olumlu andan sonra (animasyon/haptic kesilmesin diye) kısa gecikmeyle sorar. Eşik ve
    /// konum-uyarısı kapısı gecikmeden ÖNCE ve SONRA kontrol edilir (`stillPositive` de sonra); yalnız gerçekten
    /// sorulduğunda `markAsked` yazılır.
    @MainActor
    static func askAfterPositiveMoment(
        settings: AppSettings, requestReview: RequestReviewAction, delay: Duration = .seconds(1.2),
        stillPositive: @MainActor () -> Bool = { true }
    ) async {
        let prompt = ReviewPrompt()
        let version = currentVersion
        guard prompt.shouldAskAtPositiveMoment(
            version: version, locationPromptPending: settings.pendingLocationSuggestion != nil) else { return }
        try? await Task.sleep(for: delay)
        // Olumlu an gecikme sırasında geri alındıysa (ör. oruç işareti kaldırıldı) sorma.
        guard stillPositive() else { return }
        guard prompt.shouldAskAtPositiveMoment(
            version: version, locationPromptPending: settings.pendingLocationSuggestion != nil) else { return }
        prompt.markAsked(version: version)
        requestReview()
    }
}
