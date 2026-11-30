import XCTest
@testable import Sekine

/// Ana ekran tarih/saat metinleri planın (konumun) saat diliminde olmalı, cihazınkinde değil.
final class HomeTimeZoneTests: XCTestCase {
    func testHomeDateUsesPlanTimeZone() {
        // 10 Ara 2026 22:30 UTC: İstanbul'da 11 Aralık 01:30, Berlin'de hâlâ 10 Aralık 23:30.
        let instant = ISO8601DateFormatter().date(from: "2026-12-10T22:30:00Z")!
        XCTAssertEqual(HomeView.dateString(instant, in: TimeZone(identifier: "Europe/Berlin")!),
                       "10 Aralık Perşembe")
        XCTAssertEqual(HomeView.dateString(instant, in: TimeZone(identifier: "Europe/Istanbul")!),
                       "11 Aralık Cuma")
    }

    func testPrayerTimeTextUsesPlanTimeZone() {
        // Berlin Öğle 12:04 yerel = 11:04 UTC; İstanbul'daki cihazda da 12:04 görünmeli.
        let dhuhr = ISO8601DateFormatter().date(from: "2026-12-10T11:04:00Z")!
        XCTAssertEqual(RamadanInfo.timeString(dhuhr, in: TimeZone(identifier: "Europe/Berlin")!), "12:04")
    }
}
