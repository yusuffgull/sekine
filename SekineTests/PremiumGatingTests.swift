import XCTest
import StoreKit
import UserNotifications
@testable import Sekine

/// Premium kapısı: Premium kapanınca kayıtlı Premium tema/ses yok sayılır (ayar silinmez),
/// deneme metni offer verisinden üretilir, Store'un yeniden deneme/uygunluk davranışı.
@MainActor
final class PremiumGatingTests: XCTestCase {

    // MARK: - Tema / ses

    func testPremiumThemeFallsBackWhenNotPremium() {
        XCTAssertEqual(ColorTheme.effective(.visne, isPremium: false), .zumrut)
        XCTAssertEqual(ColorTheme.effective(.visne, isPremium: true), .visne)
        XCTAssertEqual(ColorTheme.effective(.zumrut, isPremium: false), .zumrut)
    }

    func testPremiumSoundFallsBackWhenNotPremium() {
        XCTAssertEqual(NotificationSound.ezan.effective(isPremium: false), .default)
        XCTAssertEqual(NotificationSound.ezan.effective(isPremium: true), .ezan)
        XCTAssertEqual(NotificationSound.chime.effective(isPremium: false), .chime)
    }

    private func config(sound: NotificationSound,
                        perPrayer: [Prayer: NotificationSound] = [:]) -> SchedulerConfig {
        SchedulerConfig(
            enabledPrayers: Set(Prayer.ordered.filter(\.isNotifiable)),
            sound: sound, perPrayerSounds: perPrayer, silent: false, preReminderMinutes: 0,
            breakThroughFocus: false, fridayReminder: false, fridayReminderHour: 9,
            specialDayGreetings: false, dailyVerse: false, dailyVerseHour: 8)
    }

    func testSchedulerConfigGatingDropsPremiumSoundsOnlyWhenFree() {
        let c = config(sound: .ezan, perPrayer: [.fajr: .chime])
        let free = c.gated(isPremium: false)
        XCTAssertEqual(free.sound, .default)
        XCTAssertTrue(free.perPrayerSounds.isEmpty)
        let paid = c.gated(isPremium: true)
        XCTAssertEqual(paid.sound, .ezan)
        XCTAssertEqual(paid.perPrayerSounds[.fajr], .chime)
    }

    /// Scheduler gerçekten kapıdan geçiriyor: ücretsizken `.ezan` seçili config'in içeriği
    /// `.default` config'inkiyle aynı, Premium iken farklı.
    func testSchedulerAppliesPremiumGate() async throws {
        func fingerprints(_ c: SchedulerConfig, premium: Bool) async -> Set<String> {
            let center = SoundMockCenter()
            let scheduler = RollingScheduler(center: center, isPremiumProvider: { premium })
            await scheduler.reschedule(from: Self.schedule(), config: c)
            return Set(center.added.compactMap { $0.content.userInfo["fingerprint"] as? String })
        }
        let free = await fingerprints(config(sound: .ezan), premium: false)
        let baseline = await fingerprints(config(sound: .default), premium: false)
        let paid = await fingerprints(config(sound: .ezan), premium: true)
        XCTAssertFalse(free.isEmpty)
        XCTAssertEqual(free, baseline)
        XCTAssertNotEqual(free, paid)
    }

    private static func schedule() -> PrayerSchedule {
        let tz = TimeZone(identifier: "Europe/Istanbul")!
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        let start = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: Date()))!
        let times = Prayer.ordered.enumerated().map { i, p in
            PrayerTime(prayer: p, date: cal.date(byAdding: .hour, value: 5 + i * 3, to: start)!)
        }
        return PrayerSchedule(placeName: "T", latitude: nil, longitude: nil,
                              timeZoneIdentifier: tz.identifier, source: "local-adhan",
                              fetchedAt: Date(), days: [PrayerDay(dayStart: start, times: times)])
    }

    // MARK: - Deneme metni

    func testTrialLabelFromOfferData() {
        XCTAssertEqual(Store.trialLabel(isEligible: true, isFreeTrial: true, periodValue: 7, periodUnit: .day),
                       "7 gün ücretsiz deneme")
        XCTAssertEqual(Store.trialLabel(isEligible: true, isFreeTrial: true, periodValue: 1, periodUnit: .week),
                       "1 hafta ücretsiz deneme")
        XCTAssertEqual(Store.trialLabel(isEligible: true, isFreeTrial: true, periodValue: 1, periodUnit: .month),
                       "1 ay ücretsiz deneme")
    }

    func testTrialLabelNilWhenNotEligibleOrNotFreeTrial() {
        XCTAssertNil(Store.trialLabel(isEligible: false, isFreeTrial: true, periodValue: 7, periodUnit: .day))
        XCTAssertNil(Store.trialLabel(isEligible: true, isFreeTrial: false, periodValue: 7, periodUnit: .day))
        XCTAssertNil(Store.trialLabel(isEligible: true, isFreeTrial: true, periodValue: 0, periodUnit: .day))
    }

    /// Ürün yokken (uygunluk bilinmiyor) etiket nil kalır — eski değer taşınmaz.
    func testIntroEligibilityRefreshWithoutProductLeavesNoTrial() async {
        let store = makeStore()
        await store.refreshIntroOfferEligibility()
        XCTAssertNil(store.yearlyTrialLabel)
    }

    // MARK: - Watch/ilk açılış: boş tarama hemen notOwned yazmaz

    func testEmptyFirstScanRetriesBeforeDecidingNotOwned() async {
        let store = makeStore()
        XCTAssertEqual(store.entitlementState, .loading)
        var calls = 0
        store.entitlementsScanProvider = {
            calls += 1
            return (foundOwnedEntitlement: calls >= 3, sawUnverifiedEntitlement: false)
        }
        await store.refreshEntitlements()
        XCTAssertEqual(store.entitlementState, .owned)
        XCTAssertEqual(calls, 3)
    }

    func testPersistentlyEmptyFirstScanEventuallyBecomesNotOwned() async {
        let store = makeStore()
        var calls = 0
        store.entitlementsScanProvider = { calls += 1; return (false, false) }
        await store.refreshEntitlements()
        XCTAssertEqual(store.entitlementState, .notOwned)
        XCTAssertEqual(calls, 1 + store.emptyScanMaxRetries)
    }

    func testOwnedWithTransientEmptyScanDoesNotDropImmediately() async {
        let store = makeStore()
        store.applyVerifiedTransactionInfo(VerifiedTransactionInfo(productID: Store.lifetimeID, isRevoked: false))
        var calls = 0
        var statesDuringScan: [EntitlementState] = []
        store.entitlementsScanProvider = {
            calls += 1
            statesDuringScan.append(store.entitlementState)
            return (foundOwnedEntitlement: calls >= 2, sawUnverifiedEntitlement: false)
        }
        await store.refreshEntitlements()
        XCTAssertEqual(store.entitlementState, .owned)
        XCTAssertEqual(calls, 2)
        XCTAssertEqual(statesDuringScan, [.owned, .owned], "boş tarama sırasında state düşmemeli")
    }

    func testOwnedWithPersistentlyEmptyScanEventuallyBecomesNotOwned() async {
        let store = makeStore()
        store.applyVerifiedTransactionInfo(VerifiedTransactionInfo(productID: Store.lifetimeID, isRevoked: false))
        var calls = 0
        store.entitlementsScanProvider = { calls += 1; return (false, false) }
        await store.refreshEntitlements()
        XCTAssertEqual(store.entitlementState, .notOwned)
        XCTAssertEqual(calls, 1 + store.emptyScanMaxRetries)
    }

    private func makeStore() -> Store {
        (UserDefaults(suiteName: AppGroup.identifier) ?? .standard).removeObject(forKey: PremiumCache.key)
        let store = Store()
        store.entitlementsScanProvider = { (false, false) }
        store.emptyScanRetryDelay = .zero
        return store
    }
}

private final class SoundMockCenter: NotificationScheduling, @unchecked Sendable {
    private(set) var added: [UNNotificationRequest] = []
    func pendingNotificationRequests() async -> [UNNotificationRequest] { [] }
    func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {}
    func add(_ request: UNNotificationRequest) async throws { added.append(request) }
}

/// 3.1.2 yasal metni: deneme varken ödeme deneme bitiminde, yokken satın alma onayında alınır.
final class PaywallDisclosureTests: XCTestCase {
    func testTrialVariantChargesAtTrialEnd() {
        let text = PaywallView.renewalDisclosure(trialLabel: "7 gün ücretsiz deneme", price: "₺100")
        XCTAssertTrue(text.contains("deneme bitiminde ödeme Apple ID hesabınızdan alınır"))
        XCTAssertFalse(text.contains("satın alma onayında"))
        XCTAssertTrue(text.contains("en az 24 saat önce iptal"))
    }
    func testNoTrialVariantChargesAtPurchaseConfirmation() {
        let text = PaywallView.renewalDisclosure(trialLabel: nil, price: "₺100")
        XCTAssertTrue(text.contains("ödeme, satın alma onayında Apple ID hesabınızdan alınır"))
        XCTAssertFalse(text.contains("deneme bitiminde"))
        XCTAssertTrue(text.contains("en az 24 saat önce iptal"))
    }
    func testDisclosureDoesNotClaimFamilySharing() {
        // Aile Paylaşımı ürün başına StoreKit isFamilyShareable'dan gösterilir, burada değil.
        for trial in ["7 gün ücretsiz deneme", nil] as [String?] {
            let text = PaywallView.renewalDisclosure(trialLabel: trial, price: "₺249,99")
            XCTAssertFalse(text.lowercased(with: Locale(identifier: "tr_TR")).contains("aile"))
            XCTAssertTrue(text.contains("otomatik yenilenir"))
        }
    }
}

/// Ömürlük değer notu: iki StoreKit fiyatından, oran ≥ 2 iken "≈ N yıllık abonelik fiyatına".
final class PaywallValueNoteTests: XCTestCase {
    private func note(_ lifetime: String, _ yearly: String) -> String? {
        PaywallView.lifetimeValueNote(lifetimePrice: Decimal(string: lifetime)!,
                                      yearlyPrice: Decimal(string: yearly)!)
    }
    func testTurkeyPricesGiveFourYears() {
        XCTAssertEqual(note("999.99", "249.99"), "≈ 4 yıllık abonelik fiyatına")
    }
    func testEuroPricesGiveThreeYears() {
        XCTAssertEqual(note("29.99", "9.99"), "≈ 3 yıllık abonelik fiyatına")
    }
    func testRoundsUpNeverUnderstatesLifetimePrice() {
        XCTAssertEqual(note("340", "100"), "≈ 4 yıllık abonelik fiyatına")
        XCTAssertEqual(note("360", "100"), "≈ 4 yıllık abonelik fiyatına")
        XCTAssertEqual(note("240", "100"), "≈ 2 yıllık abonelik fiyatına")
    }
    func testExactlyTwoIsShown() {
        XCTAssertEqual(note("200", "100"), "≈ 2 yıllık abonelik fiyatına")
    }
    func testBelowTwoIsHidden() {
        XCTAssertNil(note("199.99", "100"))
        XCTAssertNil(note("4.99", "149.99"), "ömürlük yıllıktan ucuzsa değer iddiası yok")
    }
    func testInvalidPricesAreHidden() {
        XCTAssertNil(note("999.99", "0"))
        XCTAssertNil(note("0", "249.99"))
    }
}

#if DEBUG
/// Fixture konumu, fixture planıyla "aynı konum" sayılmalı (yoksa konum kapıları planı reddeder).
final class RamadanFixtureLocationTests: XCTestCase {
    func testFixtureLocationMatchesFixtureSchedule() throws {
        let plan = try XCTUnwrap(RamadanFixture.build(scenario: "standard"))
        let location = RamadanFixture.location(for: plan)
        XCTAssertTrue(PrayerTimeStore.isSameLocation(plan, location))
        XCTAssertEqual(location.name, "İstanbul")
    }
}
#endif
