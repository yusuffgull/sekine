import XCTest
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
}
