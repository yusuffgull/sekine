import XCTest
@testable import Sekine

final class WidgetTimeSupportTests: XCTestCase {
    private let istanbul = TimeZone(identifier: "Europe/Istanbul")!
    private let berlin = TimeZone(identifier: "Europe/Berlin")!

    private func date(_ s: String) -> Date { ISO8601DateFormatter().date(from: s)! }

    func testHmUsesGivenTimeZoneNotDevice() {
        // 15:30 UTC = 18:30 İstanbul (+3) = 16:30 Berlin (kış, +1)
        let d = date("2027-01-10T15:30:00Z")
        XCTAssertEqual(WidgetTimeSupport.hm(d, in: istanbul), "18:30")
        XCTAssertEqual(WidgetTimeSupport.hm(d, in: berlin), "16:30")
    }

    private func schedule(dayCount: Int) -> PrayerSchedule {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = istanbul
        let start = cal.startOfDay(for: date("2027-02-10T12:00:00Z"))
        let days: [PrayerDay] = (0..<dayCount).map { i in
            let ds = cal.date(byAdding: .day, value: i, to: start)!
            let times = [
                PrayerTime(prayer: .fajr, date: ds.addingTimeInterval(5 * 3600 + 30 * 60)),
                PrayerTime(prayer: .maghrib, date: ds.addingTimeInterval(18 * 3600)),
            ]
            return PrayerDay(dayStart: ds, times: times, hicriMonth: 9, hicriDay: i + 1)
        }
        return PrayerSchedule(placeName: "İstanbul", latitude: nil, longitude: nil,
                              timeZoneIdentifier: istanbul.identifier, source: "test",
                              fetchedAt: start, days: days)
    }

    func testBoundariesIncludePlanTimeZoneMidnightSortedUnique() {
        let s = schedule(dayCount: 5)
        // 2027-02-10 12:00 UTC = 15:00 İstanbul. Berlin'de aynı an 13:00; gece yarısı farkı belirleyici.
        let now = date("2027-02-10T12:00:00Z")
        let b = WidgetTimeSupport.ramadanBoundaries(schedule: s, now: now)
        XCTAssertEqual(b, b.sorted())
        XCTAssertEqual(Set(b).count, b.count)
        XCTAssertTrue(b.allSatisfy { $0 > now })
        // Bugünün akşamı (18:00 İst) var, bugünün imsağı (geçmiş) yok.
        let d0 = s.days[0].dayStart
        XCTAssertTrue(b.contains(d0.addingTimeInterval(18 * 3600)))
        XCTAssertFalse(b.contains(d0.addingTimeInterval(5.5 * 3600)))
        // Ertesi ve sonraki günün plan-TZ 00:00'ı dahil.
        XCTAssertTrue(b.contains(s.days[1].dayStart))
        XCTAssertTrue(b.contains(s.days[2].dayStart))
        // 3 gün sınırı: 4. günün 00:00'ı yok. Toplam: 1 + 3 + 3 = 7.
        XCTAssertFalse(b.contains(s.days[3].dayStart))
        XCTAssertEqual(b.count, 7)
    }

    func testBoundariesDeduplicateWhenPrayerEqualsMidnight() {
        var s = schedule(dayCount: 3)
        let d1 = s.days[1]
        let odd = PrayerDay(dayStart: d1.dayStart,
                            times: [PrayerTime(prayer: .fajr, date: d1.dayStart)],
                            hicriMonth: 9, hicriDay: 2)
        s = PrayerSchedule(placeName: s.placeName, latitude: nil, longitude: nil,
                           timeZoneIdentifier: s.timeZoneIdentifier, source: "test",
                           fetchedAt: s.fetchedAt, days: [s.days[0], odd, s.days[2]])
        let b = WidgetTimeSupport.ramadanBoundaries(schedule: s, now: date("2027-02-10T00:00:00Z"))
        XCTAssertEqual(Set(b).count, b.count)
    }
}
