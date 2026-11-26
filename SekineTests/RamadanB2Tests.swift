import XCTest
@testable import Sekine

/// B2: akşam fazı (yarının sahuru), `fastingDay`, son-oruç metni, oruç toplam/payda ve
/// DEBUG fixture. Gerçekçi 2027 takvimi: 1 Ramazan = 8 Şub, 1 Şevval = 9 Mar.
@MainActor
final class RamadanB2Tests: XCTestCase {
    func testDayTitleDistinguishesEveningPhase() {
        let t = Date()
        let day = RamadanInfo(dayNumber: 5, phase: .untilIftar, target: t)
        XCTAssertEqual(day.dayTitle, "5. gün")
        XCTAssertEqual(day.dayTitleUppercased, "5. GÜN")
        let evening = RamadanInfo(dayNumber: 6, phase: .untilSahurEnd, target: t, isEveningOfPreviousDay: true)
        XCTAssertEqual(evening.dayTitle, "6. günün sahuru")
        XCTAssertEqual(evening.dayTitleUppercased, "6. GÜNÜN SAHURU")
    }


    private let tz = TimeZone(identifier: "Europe/Istanbul")!
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = tz
        return c
    }

    private func date(_ month: Int, _ day: Int, _ h: Int, _ m: Int = 0) -> Date {
        cal.date(from: DateComponents(timeZone: tz, year: 2027, month: month, day: day, hour: h, minute: m))!
    }

    private func schedule(_ scenario: String = "standard") throws -> PrayerSchedule {
        try XCTUnwrap(RamadanFixture.build(scenario: scenario))
    }

    // MARK: current — akşam fazı

    func testEveningBeforeRamadanShowsFirstDaySahur() throws {
        let info = try XCTUnwrap(RamadanInfo.current(schedule: try schedule(), now: date(2, 7, 20)))
        XCTAssertEqual(info.dayNumber, 1)
        XCTAssertEqual(info.phase, .untilSahurEnd)
        XCTAssertEqual(info.target, date(2, 8, 5, 45))
        XCTAssertTrue(info.isEveningOfPreviousDay)
    }

    func testNormalEveningTargetsTomorrow() throws {
        let info = try XCTUnwrap(RamadanInfo.current(schedule: try schedule(), now: date(2, 12, 21)))
        XCTAssertEqual(info.dayNumber, 6)  // 12 Şub = 5. gün, yarın 6.
        XCTAssertTrue(info.isEveningOfPreviousDay)
        XCTAssertEqual(info.target, date(2, 13, 5, 45))
    }

    func testDaytimeIsNotEvening() throws {
        let info = try XCTUnwrap(RamadanInfo.current(schedule: try schedule(), now: date(2, 12, 12)))
        XCTAssertEqual(info.dayNumber, 5)
        XCTAssertEqual(info.phase, .untilIftar)
        XCTAssertFalse(info.isEveningOfPreviousDay)
    }

    func testLastRamadanEveningIsNilAndLastFastCompleted() throws {
        let s = try schedule()  // 8 Mar = 29. gün, yarın 1 Şevval
        let now = date(3, 8, 21)
        XCTAssertNil(RamadanInfo.current(schedule: s, now: now))
        XCTAssertTrue(RamadanInfo.isLastFastCompleted(schedule: s, now: now))
        XCTAssertEqual(RamadanInfo.fastingDay(schedule: s, now: now), 29)
    }

    func testThirtyDayRamadan() throws {
        let s = try schedule("thirty")
        XCTAssertEqual(RamadanInfo.current(schedule: s, now: date(3, 8, 21))?.dayNumber, 30)
        XCTAssertFalse(RamadanInfo.isLastFastCompleted(schedule: s, now: date(3, 8, 21)))
        XCTAssertNil(RamadanInfo.current(schedule: s, now: date(3, 9, 21)))
        XCTAssertTrue(RamadanInfo.isLastFastCompleted(schedule: s, now: date(3, 9, 21)))
    }

    func testLastFastTextNotBeforeIftar() throws {
        XCTAssertFalse(RamadanInfo.isLastFastCompleted(schedule: try schedule(), now: date(3, 8, 12)))
    }

    func testTomorrowMissingReturnsNilAndNoLastFastText() throws {
        let s = try schedule("notomorrow")
        let now = date(3, 8, 21)
        XCTAssertNil(RamadanInfo.current(schedule: s, now: now))
        XCTAssertFalse(RamadanInfo.isLastFastCompleted(schedule: s, now: now))
        XCTAssertEqual(RamadanInfo.fastingDay(schedule: s, now: now), 29)  // yalnız oruç satırı
    }

    func testDayAfterTomorrowPresentButTomorrowMissingIsNil() throws {
        // 7 Şub akşamı: 8 Şub planda yok, 9 Şub var → en yakın sonraki gün KULLANILMAZ.
        XCTAssertNil(RamadanInfo.current(schedule: try schedule("gap"), now: date(2, 7, 20)))
    }

    func testTomorrowWithoutHicriIsNilAndNoLastFastText() throws {
        let s = try schedule("nohicri")
        XCTAssertNil(RamadanInfo.current(schedule: s, now: date(2, 12, 21)))
        XCTAssertFalse(RamadanInfo.isLastFastCompleted(schedule: s, now: date(3, 8, 21)))
        XCTAssertNil(RamadanInfo.fastingDay(schedule: s, now: date(2, 12, 14)))
    }

    func testEveningBeforeShabanLastDayNotRamadan() throws {
        // 6 Şub akşamı: yarın Şaban 29 → nil.
        XCTAssertNil(RamadanInfo.current(schedule: try schedule(), now: date(2, 6, 21)))
    }

    // MARK: fastingDay

    func testFastingDayNilBetweenMidnightAndFajr() throws {
        let s = try schedule()
        XCTAssertNil(RamadanInfo.fastingDay(schedule: s, now: date(2, 12, 0, 0)))
        XCTAssertNil(RamadanInfo.fastingDay(schedule: s, now: date(2, 12, 5, 44)))
    }

    func testFastingDayAfterFajrIsToday() throws {
        let s = try schedule()
        XCTAssertEqual(RamadanInfo.fastingDay(schedule: s, now: date(2, 12, 5, 45)), 5)
        XCTAssertEqual(RamadanInfo.fastingDay(schedule: s, now: date(2, 12, 21)), 5)
    }

    func testFastingDayNilOutsideRamadan() throws {
        let s = try schedule()
        XCTAssertNil(RamadanInfo.fastingDay(schedule: s, now: date(2, 7, 20)))   // Şaban akşamı
        XCTAssertNil(RamadanInfo.fastingDay(schedule: s, now: date(3, 9, 12)))   // Şevval
    }

    // MARK: toplam / payda ikinci gün akşamı

    func testTotalAndDenominatorOnSecondDayEvening() throws {
        let s = try schedule()
        let now = date(2, 9, 21)  // 2. gün akşamı: current = 3. günün sahuru
        XCTAssertEqual(RamadanInfo.current(schedule: s, now: now)?.dayNumber, 3)
        let day = try XCTUnwrap(RamadanInfo.fastingDay(schedule: s, now: now))
        XCTAssertEqual(day, 2)
        let fasted: Set<String> = [
            FastingTracker.key(for: date(2, 8, 12), calendar: cal),
            FastingTracker.key(for: date(2, 9, 12), calendar: cal)]
        XCTAssertEqual(FastingTracker.fastedCount(in: fasted, today: now, dayNumber: day, calendar: cal), 2)
        // Eski hata: yarının numarası (3) penceresi 7 Şub'ı (Şaban) da kapsardı.
        XCTAssertEqual(FastingTracker.key(for: now, calendar: cal), "2027-02-09")
    }

    // MARK: Live Activity etkilenmez

    func testLiveActivityOnlyDuringFast() throws {
        let s = try schedule()
        typealias M = IftarLiveActivityManager
        let place = "İstanbul"
        let open = M.Content(dayNumber: 5, placeName: place, iftar: date(2, 12, 18, 20))
        // Akşam fazında (iftar sonrası / Ramazan öncesi akşam) başlatma yok, açıksa biter.
        XCTAssertEqual(M.action(schedule: s, placeName: place, now: date(2, 12, 21), active: nil, canStart: true), .none)
        XCTAssertEqual(M.action(schedule: s, placeName: place, now: date(2, 7, 20), active: nil, canStart: true), .none)
        XCTAssertEqual(M.action(schedule: s, placeName: place, now: date(2, 12, 21), active: open, canStart: true), .endAll)
        // Orucun içinde (iftara ≤ 8 saat) başlar.
        XCTAssertEqual(M.action(schedule: s, placeName: place, now: date(2, 12, 12), active: nil, canStart: true),
                       .start(open))
    }

    // MARK: saat dilimi + fixture

    func testTimeStringUsesPlanTimeZoneNotDevice() {
        let d = date(2, 12, 18, 20)  // 18:20 İstanbul = 16:20 Berlin
        XCTAssertEqual(RamadanInfo.timeString(d, in: tz), "18:20")
        XCTAssertEqual(RamadanInfo.timeString(d, in: TimeZone(identifier: "Europe/Berlin")!), "16:20")
    }

    func testFixtureCalendarIsRealistic() throws {
        let s = try schedule()
        XCTAssertEqual(s.day(containing: date(2, 7, 12))?.hicriMonth, 8)
        XCTAssertEqual(s.day(containing: date(2, 7, 12))?.hicriDay, 29)
        XCTAssertEqual(s.day(containing: date(2, 8, 12))?.hicriDay, 1)
        XCTAssertEqual(s.day(containing: date(2, 8, 12))?.hicriMonth, 9)
        XCTAssertEqual(s.day(containing: date(3, 9, 12))?.hicriMonth, 10)
        XCTAssertEqual(s.day(containing: date(3, 9, 12))?.hicriDay, 1)
        XCTAssertNil(RamadanFixture.build(scenario: "bogus"))
    }

    func testUITestClockParsesISO8601() {
        XCTAssertEqual(UITestClock.parse("2027-02-07T20:00:00+03:00"), date(2, 7, 20))
        XCTAssertNil(UITestClock.parse("yarin"))
    }
}
