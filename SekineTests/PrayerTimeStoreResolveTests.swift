import XCTest
import UserNotifications
@testable import Sekine

/// B1: Diyanet planı korunur; karışık kaynaklı plan oluşmaz.
final class PrayerTimeStoreResolveTests: XCTestCase {

    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        return c
    }

    /// `start`'tan başlayan `count` günlük plan.
    private func schedule(source: String, districtID: String?, place: String = "Ankara",
                          lat: Double? = 39.93, lon: Double? = 32.86,
                          start: Date, count: Int, hicri: Bool) -> PrayerSchedule {
        let days: [PrayerDay] = (0..<count).map { i in
            let d0 = cal.date(byAdding: .day, value: i, to: start)!
            let t = PrayerTime(prayer: .fajr, date: d0.addingTimeInterval(4 * 3600))
            return PrayerDay(dayStart: d0, times: [t],
                             hicriDate: hicri ? "1 Ramazan 1448" : nil,
                             hicriMonth: hicri ? 9 : nil, hicriDay: hicri ? i + 1 : nil)
        }
        return PrayerSchedule(placeName: place, latitude: lat, longitude: lon,
                              timeZoneIdentifier: "Europe/Istanbul", source: source,
                              fetchedAt: Date(), days: days, diyanetDistrictID: districtID)
    }

    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private var dayStart: Date { cal.startOfDay(for: now) }
    private func loc(_ id: String? = "9541", name: String = "Ankara",
                     lat: Double? = 39.93, lon: Double? = 32.86) -> SavedLocation {
        SavedLocation(name: name, latitude: lat, longitude: lon, diyanetDistrictID: id)
    }

    func testDiyanetCoveringTodayIsKeptAgainstFallback() {
        let existing = schedule(source: "diyanet", districtID: "9541", start: dayStart, count: 20, hicri: true)
        let incoming = schedule(source: "aladhan-13", districtID: nil, start: dayStart, count: 30, hicri: false)
        XCTAssertEqual(PrayerTimeStore.resolve(existing: existing, incoming: incoming,
                                               requested: loc(), now: now), .keepExisting)
        // Hicri bilgi existing'de; resolve onu değiştirmez (apply çağrılmaz).
        XCTAssertNotNil(existing.days.first?.hicriDay)
    }

    func testConsecutiveFallbacksStillKeepDiyanet() {
        // Diyanet → yedek → (yeniden başlat: aynı önbellek) → yedek: her seferinde korunur.
        let existing = schedule(source: "diyanet", districtID: "9541", start: dayStart, count: 20, hicri: true)
        for source in ["aladhan-13", "local-adhan"] {
            let incoming = schedule(source: source, districtID: nil, start: dayStart, count: 30, hicri: false)
            XCTAssertEqual(PrayerTimeStore.resolve(existing: existing, incoming: incoming,
                                                   requested: loc(), now: now), .keepExisting)
        }
    }

    func testDiyanetUpdateReplacesDiyanet() {
        let existing = schedule(source: "diyanet", districtID: "9541", start: dayStart, count: 5, hicri: true)
        let incoming = schedule(source: "diyanet", districtID: "9541", start: dayStart, count: 30, hicri: true)
        XCTAssertEqual(PrayerTimeStore.resolve(existing: existing, incoming: incoming,
                                               requested: loc(), now: now), .apply)
    }

    func testDiyanetNotCoveringTodayAppliesFallback() {
        let past = cal.date(byAdding: .day, value: -40, to: dayStart)!
        let existing = schedule(source: "diyanet", districtID: "9541", start: past, count: 20, hicri: true)
        let incoming = schedule(source: "aladhan-13", districtID: nil, start: dayStart, count: 30, hicri: false)
        XCTAssertEqual(PrayerTimeStore.resolve(existing: existing, incoming: incoming,
                                               requested: loc(), now: now), .apply)
    }

    func testDifferentDistrictAppliesFallback() {
        let existing = schedule(source: "diyanet", districtID: "1111", start: dayStart, count: 20, hicri: true)
        let incoming = schedule(source: "aladhan-13", districtID: nil, start: dayStart, count: 30, hicri: false)
        XCTAssertEqual(PrayerTimeStore.resolve(existing: existing, incoming: incoming,
                                               requested: loc("9541"), now: now), .apply)
    }

    func testLegacyCacheWithoutDistrictIDFallsBackToCoordinates() {
        let existing = schedule(source: "diyanet", districtID: nil, start: dayStart, count: 20, hicri: true)
        let incoming = schedule(source: "aladhan-13", districtID: nil, start: dayStart, count: 30, hicri: false)
        XCTAssertEqual(PrayerTimeStore.resolve(existing: existing, incoming: incoming,
                                               requested: loc(), now: now), .keepExisting)
        XCTAssertEqual(PrayerTimeStore.resolve(existing: existing, incoming: incoming,
                                               requested: loc(lat: 41.0, lon: 29.0), now: now), .apply)
    }

    func testNoExistingApplies() {
        let incoming = schedule(source: "aladhan-13", districtID: nil, start: dayStart, count: 30, hicri: false)
        XCTAssertEqual(PrayerTimeStore.resolve(existing: nil, incoming: incoming,
                                               requested: loc(), now: now), .apply)
    }

    func testOldCacheWithoutDistrictFieldStillDecodes() throws {
        let s = schedule(source: "diyanet", districtID: "9541", start: dayStart, count: 1, hicri: true)
        let enc = JSONEncoder(); enc.dateEncodingStrategy = .iso8601
        var obj = try JSONSerialization.jsonObject(with: enc.encode(s)) as! [String: Any]
        obj.removeValue(forKey: "diyanetDistrictID")
        let dec = JSONDecoder(); dec.dateDecodingStrategy = .iso8601
        let back = try dec.decode(PrayerSchedule.self, from: JSONSerialization.data(withJSONObject: obj))
        XCTAssertNil(back.diyanetDistrictID)
    }
}

// MARK: - Store düzeyi: yarış ve tümü-başarısız

private struct StubProvider: PrayerTimeProvider {
    let sourceIdentifier: String
    let handler: @Sendable (SavedLocation) async throws -> PrayerSchedule
    func fetchSchedule(for location: SavedLocation) async throws -> PrayerSchedule {
        try await handler(location)
    }
}

private final class CountingCenter: NotificationScheduling, @unchecked Sendable {
    private let lock = NSLock()
    private var _adds = 0
    var adds: Int { lock.lock(); defer { lock.unlock() }; return _adds }
    func pendingNotificationRequests() async -> [UNNotificationRequest] { [] }
    func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {}
    func add(_ request: UNNotificationRequest) async throws {
        lock.lock(); _adds += 1; lock.unlock()
    }
}

/// Bekleyen istekleri tutan ve kaldırmaları kaydeden sahte merkez (F1 testleri).
private final class PendingCenter: NotificationScheduling, @unchecked Sendable {
    private let lock = NSLock()
    private var pending: [String: UNNotificationRequest] = [:]
    var ids: Set<String> { lock.lock(); defer { lock.unlock() }; return Set(pending.keys) }
    func seed(_ ids: [String]) {
        lock.lock(); defer { lock.unlock() }
        for id in ids {
            let content = UNMutableNotificationContent()
            content.body = "x"
            pending[id] = UNNotificationRequest(identifier: id, content: content, trigger: nil)
        }
    }
    func pendingNotificationRequests() async -> [UNNotificationRequest] {
        lock.lock(); defer { lock.unlock() }; return Array(pending.values)
    }
    func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {
        lock.lock(); defer { lock.unlock() }
        for id in identifiers { pending.removeValue(forKey: id) }
    }
    func add(_ request: UNNotificationRequest) async throws {
        lock.lock(); pending[request.identifier] = request; lock.unlock()
    }
}

@MainActor
final class PrayerTimeStoreRefreshTests: XCTestCase {

    nonisolated private func plan(place: String, lat: Double) -> PrayerSchedule {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        let d0 = cal.startOfDay(for: Date())
        let days = (0..<3).map { i -> PrayerDay in
            let s = cal.date(byAdding: .day, value: i, to: d0)!
            return PrayerDay(dayStart: s, times: Prayer.ordered.enumerated().map { idx, p in
                PrayerTime(prayer: p, date: s.addingTimeInterval(Double(5 + idx * 3) * 3600))
            })
        }
        return PrayerSchedule(placeName: place, latitude: lat, longitude: 30,
                              timeZoneIdentifier: "Europe/Istanbul", source: "aladhan-13",
                              fetchedAt: Date(), days: days)
    }

    func testStaleResultFromOldLocationDoesNotOverwriteNewLocation() async {
        let a = SavedLocation(name: "A", latitude: 40, longitude: 30)
        let b = SavedLocation(name: "B", latitude: 41, longitude: 30)
        let gate = AsyncStream<Void>.makeStream()
        let provider = StubProvider(sourceIdentifier: "aladhan-13") { [self] loc in
            if loc.name == "A" { for await _ in gate.stream { break } }
            return plan(place: loc.name, lat: loc.latitude!)
        }
        let center = CountingCenter()
        let store = PrayerTimeStore(providers: [provider], scheduler: RollingScheduler(center: center))
        let settings = AppSettings()
        settings.location = a
        let first = Task { await store.refresh(location: a, settings: settings) }
        await Task.yield()
        settings.location = b
        await store.refresh(location: b, settings: settings)
        XCTAssertEqual(store.schedule?.placeName, "B")
        gate.continuation.yield()
        await first.value
        XCTAssertEqual(store.schedule?.placeName, "B", "Eski konumun geç sonucu yeni konumu ezmemeli")
    }

    func testAllProvidersFailWithDifferentLocationSchedulesNothing() async {
        let a = SavedLocation(name: "A", latitude: 40, longitude: 30)
        let b = SavedLocation(name: "B", latitude: 41, longitude: 30)
        let ok = StubProvider(sourceIdentifier: "aladhan-13") { [self] loc in
            plan(place: loc.name, lat: loc.latitude!)
        }
        let center = CountingCenter()
        let seeded = PrayerTimeStore(providers: [ok], scheduler: RollingScheduler(center: center))
        let settings = AppSettings()
        settings.location = a
        await seeded.refresh(location: a, settings: settings)
        XCTAssertEqual(seeded.schedule?.placeName, "A")

        let failing = StubProvider(sourceIdentifier: "aladhan-13") { _ in throw PrayerProviderError.emptyResult }
        let center2 = CountingCenter()
        let store = PrayerTimeStore(providers: [failing], scheduler: RollingScheduler(center: center2))
        settings.location = b
        await store.refresh(location: b, settings: settings)
        XCTAssertEqual(center2.adds, 0, "Yanlış şehrin eski planıyla bildirim kurulmamalı")
        XCTAssertNotNil(store.errorMessage)
    }

    /// Ortak giriş: plan seçili konuma ait değilse (ayarlar ekranı / watch arka plan yolu da
    /// buradan geçer) bildirim kurulmaz; aitse kurulur.
    func testRescheduleNotificationsRefusesScheduleOfOtherLocation() async {
        let a = SavedLocation(name: "A", latitude: 40, longitude: 30)
        let b = SavedLocation(name: "B", latitude: 41, longitude: 30)
        let ok = StubProvider(sourceIdentifier: "aladhan-13") { [self] loc in
            plan(place: loc.name, lat: loc.latitude!)
        }
        let center = CountingCenter()
        let store = PrayerTimeStore(providers: [ok], scheduler: RollingScheduler(center: center))
        let settings = AppSettings()
        settings.location = a
        await store.refresh(location: a, settings: settings)
        let afterRefresh = center.adds
        XCTAssertGreaterThan(afterRefresh, 0)

        settings.location = b   // plan hâlâ A'ya ait
        await store.rescheduleNotifications(settings: settings)
        XCTAssertEqual(center.adds, afterRefresh, "Başka şehrin planıyla bildirim kurulmamalı")

        settings.location = a
        await store.rescheduleNotifications(settings: settings)
        XCTAssertGreaterThan(center.adds, afterRefresh, "Plan konuma aitse bildirim kurulmalı")
    }

    func testScheduleMatchingLocationPureDecision() {
        let a = SavedLocation(name: "A", latitude: 40, longitude: 30)
        let b = SavedLocation(name: "B", latitude: 41, longitude: 30)
        let p = plan(place: "A", lat: 40)
        XCTAssertNotNil(PrayerTimeStore.schedule(p, matching: a))
        XCTAssertNil(PrayerTimeStore.schedule(p, matching: b))
        XCTAssertNil(PrayerTimeStore.schedule(p, matching: nil))
        XCTAssertNil(PrayerTimeStore.schedule(nil, matching: a))
    }

    /// F1: plan seçili konuma ait değilse eski şehrin bekleyen bildirimleri silinir
    /// (yalnız uygulamanın kendi identifier'ları), kullanıcıya mesaj gösterilir.
    func testRescheduleWithMismatchedPlanRemovesOwnPendingAndShowsMessage() async {
        let a = SavedLocation(name: "A", latitude: 40, longitude: 30)
        let b = SavedLocation(name: "B", latitude: 41, longitude: 30)
        let ok = StubProvider(sourceIdentifier: "aladhan-13") { [self] loc in
            plan(place: loc.name, lat: loc.latitude!)
        }
        let center = PendingCenter()
        let store = PrayerTimeStore(providers: [ok], scheduler: RollingScheduler(center: center))
        let settings = AppSettings()
        settings.location = a
        await store.refresh(location: a, settings: settings)
        center.seed(["fajr-main-123", "friday-weekly", "yabanci.baska.ozellik"])
        XCTAssertTrue(center.ids.contains { $0.hasPrefix(RollingScheduler.v2Prefix) })

        settings.location = b   // plan hâlâ A'ya ait
        await store.rescheduleNotifications(settings: settings)
        XCTAssertEqual(center.ids, ["yabanci.baska.ozellik"], "Yalnız yabancı kayıt kalmalı")
        XCTAssertEqual(store.errorMessage,
            "Seçili konum için vakitler henüz alınamadı; bildirimler bağlantı gelince kurulacak.")
    }

    /// F1: tüm sağlayıcılar başarısız + önbellek başka şehre ait → eski bildirimler silinir.
    func testFailedRefreshWithOtherCityCacheRemovesPendingNotifications() async {
        let a = SavedLocation(name: "A", latitude: 40, longitude: 30)
        let b = SavedLocation(name: "B", latitude: 41, longitude: 30)
        let ok = StubProvider(sourceIdentifier: "aladhan-13") { [self] loc in
            plan(place: loc.name, lat: loc.latitude!)
        }
        let center = PendingCenter()
        let seeded = PrayerTimeStore(providers: [ok], scheduler: RollingScheduler(center: center))
        let settings = AppSettings()
        settings.location = a
        await seeded.refresh(location: a, settings: settings)
        XCTAssertFalse(center.ids.isEmpty)

        let failing = StubProvider(sourceIdentifier: "aladhan-13") { _ in throw PrayerProviderError.emptyResult }
        let store = PrayerTimeStore(providers: [failing], scheduler: RollingScheduler(center: center))
        settings.location = b
        await store.refresh(location: b, settings: settings)
        XCTAssertTrue(center.ids.isEmpty, "A şehrinin bildirimleri B seçiliyken kalmamalı")
    }

    /// F4: koordinatsız + ilçe ID'siz eski konum → açık "yeniden seç" mesajı.
    func testUnprocessableLegacyLocationShowsReselectMessage() async {
        let legacy = SavedLocation(name: "Eski", latitude: nil, longitude: nil)
        let failing = StubProvider(sourceIdentifier: "aladhan-13") { _ in throw PrayerProviderError.emptyResult }
        let store = PrayerTimeStore(providers: [failing], scheduler: RollingScheduler(center: PendingCenter()))
        let settings = AppSettings()
        settings.location = legacy
        await store.refresh(location: legacy, settings: settings)
        XCTAssertEqual(store.errorMessage, "Konumunuz güncellenmeli: Ayarlar'dan şehrinizi yeniden seçin.")
        XCTAssertTrue(PrayerTimeStore.isProcessable(SavedLocation(name: "X", latitude: 1, longitude: 2)))
        XCTAssertTrue(PrayerTimeStore.isProcessable(SavedLocation(name: "X", latitude: nil, longitude: nil, diyanetDistrictID: "9541")))
        XCTAssertFalse(PrayerTimeStore.isProcessable(legacy))
    }

    /// VISION tur 5 P2a: önbellek YOKKEN de işlenemeyen konumda "yeniden seç" mesajı,
    /// rescheduleNotifications'ın "bağlantı gelince kurulacak" mesajıyla ezilmemeli.
    func testUnprocessableLocationWithoutCacheKeepsReselectMessage() async {
        let base = AppGroup.containerURL
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        try? FileManager.default.removeItem(at: base.appendingPathComponent(AppGroup.scheduleFileName))
        XCTAssertNil(PrayerCache.load())
        let legacy = SavedLocation(name: "Eski", latitude: nil, longitude: nil)
        let failing = StubProvider(sourceIdentifier: "aladhan-13") { _ in throw PrayerProviderError.emptyResult }
        let store = PrayerTimeStore(providers: [failing], scheduler: RollingScheduler(center: PendingCenter()))
        XCTAssertNil(store.schedule)
        let settings = AppSettings()
        settings.location = legacy
        await store.refresh(location: legacy, settings: settings)
        XCTAssertEqual(store.errorMessage, "Konumunuz güncellenmeli: Ayarlar'dan şehrinizi yeniden seçin.")
        await store.rescheduleNotifications(settings: settings)
        XCTAssertEqual(store.errorMessage, "Konumunuz güncellenmeli: Ayarlar'dan şehrinizi yeniden seçin.")
    }
}
