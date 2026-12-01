import XCTest
@testable import Sekine

#if DEBUG
/// Mağaza görsellerinde kullanılan DEBUG `istanbul` fixture'ı (Adhan Turkey), Diyanet'in
/// yayımladığı İstanbul vakitleriyle ±2 dk uyumlu olmalı — pazarlama görselinde yanlış vakit olmaz.
final class StoreFixtureTimesTests: XCTestCase {
    func testAdhanTurkeyMatchesDiyanetIstanbul() throws {
        let tz = TimeZone(identifier: "Europe/Istanbul")!
        var cal = Calendar(identifier: .gregorian); cal.timeZone = tz
        let day = cal.date(from: DateComponents(year: 2026, month: 12, day: 11))!
        let times = try XCTUnwrap(RamadanFixture.adhanTimes(dayStart: day, timeZone: tz))
        // Diyanet İstanbul, 11 Aralık 2026 (ezanvakti, ilçe 9541).
        let diyanet: [Prayer: (Int, Int)] = [.fajr: (6, 40), .sunrise: (8, 12), .dhuhr: (13, 2),
                                             .asr: (15, 22), .maghrib: (17, 43), .isha: (19, 9)]
        for (prayer, hm) in diyanet {
            let t = try XCTUnwrap(times.first { $0.prayer == prayer }).date
            let c = cal.dateComponents([.hour, .minute], from: t)
            let delta = abs((c.hour! * 60 + c.minute!) - (hm.0 * 60 + hm.1))
            XCTAssertLessThanOrEqual(delta, 2, "\(prayer) fixture \(c.hour!):\(c.minute!) vs Diyanet \(hm)")
        }
    }
}
#endif
