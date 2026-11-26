import XCTest
import SwiftUI
@testable import Sekine

@MainActor
final class IftarLiveActivityTests: XCTestCase {
    private var cal: Calendar = {
        var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Istanbul")!; return c
    }()
    private func date(_ h: Int, _ m: Int) -> Date {
        cal.date(from: DateComponents(timeZone: cal.timeZone, year: 2027, month: 2, day: 9, hour: h, minute: m))!
    }
    private func schedule(hicriMonth: Int?) -> PrayerSchedule {
        func t(_ p: Prayer, _ h: Int, _ m: Int) -> PrayerTime { PrayerTime(prayer: p, date: date(h, m)) }
        let day = PrayerDay(dayStart: date(0, 0),
            times: [t(.fajr, 5, 30), t(.sunrise, 7, 0), t(.dhuhr, 13, 10), t(.asr, 16, 10), t(.maghrib, 18, 25), t(.isha, 19, 50)],
            hicriMonth: hicriMonth, hicriDay: hicriMonth == nil ? nil : 2)
        return PrayerSchedule(placeName: "T", latitude: nil, longitude: nil,
            timeZoneIdentifier: cal.timeZone.identifier, source: "t", fetchedAt: Date(), days: [day])
    }

    private typealias M = IftarLiveActivityManager
    private func act(_ s: PrayerSchedule?, _ now: Date, active: M.Content? = nil,
                     canStart: Bool = true, enabled: Bool = true, place: String = "T") -> M.Action {
        M.action(schedule: s, placeName: place, now: now, active: active, canStart: canStart, enabled: enabled)
    }
    private var content: M.Content { M.Content(dayNumber: 2, placeName: "T", iftar: date(18, 25)) }

    func testStartsWithinEightHoursOfIftar() {
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(12, 0)), .start(content))
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(10, 25)), .start(content)) // tam 8 saat
    }
    func testDoesNotStartMoreThanEightHoursBeforeIftar() {
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(10, 24)), .none)
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(6, 0)), .none)
    }
    func testBackgroundNeverStarts() {
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(12, 0), canStart: false), .none)
    }
    func testNoChangeWhenActiveContentSame() {
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(12, 0), active: content), .none)
    }
    func testUpdatesWhenActiveContentDiffers() {
        var old = content; old.iftar = date(18, 10)
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(12, 0), active: old), .update(content))
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(12, 0), active: content, place: "Y"),
                       .update(M.Content(dayNumber: 2, placeName: "Y", iftar: date(18, 25))))
        // Arka plan da günceller.
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(12, 0), active: old, canStart: false), .update(content))
    }
    func testLegacyActiveContentWithoutDayIsUpdated() {
        // Eski payload: dayNumber 0 / placeName "" → içerik farklı → update (yanlış gün kalmasın).
        let legacy = M.Content(dayNumber: 0, placeName: "", iftar: date(18, 25))
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(12, 0), active: legacy, canStart: false), .update(content))
    }
    func testScheduleOfOtherLocationEndsActivityAndNeverStarts() {
        // `schedule(hicriMonth:)` yer adı "T", koordinat yok → konum kimliği ad.
        let own = SavedLocation(name: "T", latitude: nil, longitude: nil)
        let other = SavedLocation(name: "Başka", latitude: nil, longitude: nil)
        let plan = schedule(hicriMonth: 9)
        // Eşleşen konum: normal akış.
        XCTAssertEqual(act(M.schedule(plan, matching: own), date(12, 0)), .start(content))
        // Eşleşmeyen konum: başlatma yok.
        XCTAssertEqual(act(M.schedule(plan, matching: other), date(12, 0)), .none)
        // Açık aktivite varsa bitirilir (eski şehrin saati yeni şehirde kalmaz).
        XCTAssertEqual(act(M.schedule(plan, matching: other), date(12, 0), active: content), .endAll)
        // Konum yoksa doğrulanamaz → bitir/başlatma.
        XCTAssertEqual(act(M.schedule(plan, matching: nil), date(12, 0), active: content), .endAll)
    }
    func testBackgroundPlaceNameComesFromPlanNotActiveActivity() {
        // Plan yer adı farklıysa (kullanıcı şehir değiştirdi) arka plan update eder.
        let old = M.Content(dayNumber: 2, placeName: "Eski Şehir", iftar: date(18, 25))
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(12, 0), active: old, canStart: false, place: "T"),
                       .update(content))
    }
    func testLegacyPayloadDecodesWithDefaults() throws {
        let iftar = date(18, 25)
        // Eski sürüm yalnız `iftar` kodlardı.
        struct Old: Codable { var iftar: Date }
        let data = try JSONEncoder().encode(Old(iftar: iftar))
        let state = try JSONDecoder().decode(IftarActivityAttributes.ContentState.self, from: data)
        XCTAssertEqual(state.iftar, iftar)
        XCTAssertEqual(state.dayNumber, 0)
        XCTAssertEqual(state.placeName, "")
        // Yeni payload tam round-trip.
        let new = IftarActivityAttributes.ContentState(iftar: iftar, dayNumber: 5, placeName: "Ankara")
        let back = try JSONDecoder().decode(IftarActivityAttributes.ContentState.self,
                                            from: try JSONEncoder().encode(new))
        XCTAssertEqual(back, new)
    }
    func testSubtitleHidesDayWhenUnknown() {
        XCTAssertEqual(IftarActivityText.subtitle(isStale: false, dayNumber: 0, placeName: ""), "Ramazan")
        XCTAssertEqual(IftarActivityText.subtitle(isStale: false, dayNumber: 0, placeName: "T"), "Ramazan · T")
        XCTAssertFalse(IftarActivityText.subtitle(isStale: false, dayNumber: 0, placeName: "T").contains("0."))
        XCTAssertEqual(IftarActivityText.expandedStale, "İftar vakti · Hayırlı iftarlar")
    }
    func testEndsAfterIftar() {
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(20, 0), active: content), .endAll)
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(18, 25), active: content), .endAll)
        XCTAssertEqual(act(schedule(hicriMonth: 9), date(20, 0)), .none)
    }
    func testNeverStartsOutsideRamadanOrWithoutHicriData() {
        XCTAssertEqual(act(schedule(hicriMonth: 8), date(12, 0)), .none)
        XCTAssertEqual(act(schedule(hicriMonth: nil), date(12, 0)), .none)
        // Önbellek yokken açık aktivite de bitirilir.
        XCTAssertEqual(act(nil, date(12, 0), active: content), .endAll)
        XCTAssertEqual(act(nil, date(12, 0)), .none)
    }
    func testDisabledPreferenceEndsOrNeverStarts() {
        let s = schedule(hicriMonth: 9)
        XCTAssertEqual(act(s, date(12, 0), enabled: false), .none)
        XCTAssertEqual(act(s, date(12, 0), active: content, enabled: false), .endAll)
    }
    func testStaleTextSelection() {
        XCTAssertFalse(M.showsCountdown(isStale: true))
        XCTAssertTrue(M.showsCountdown(isStale: false))
        XCTAssertEqual(IftarActivityText.title(isStale: true), "İftar vakti")
        XCTAssertEqual(IftarActivityText.subtitle(isStale: true, dayNumber: 2, placeName: "T"), "Hayırlı iftarlar")
        XCTAssertEqual(IftarActivityText.title(isStale: false), "İftara kalan")
        XCTAssertEqual(IftarActivityText.subtitle(isStale: false, dayNumber: 2, placeName: "T"), "Ramazan 2. gün · T")
    }
    func testLockScreenViewRenders() throws {
        let view = IftarLockScreenView(dayNumber: 12, placeName: "İstanbul",
                                       iftar: Date().addingTimeInterval(3 * 3600 + 25 * 60))
            .frame(width: 370, height: 84)
            .background(Color.white)
        let r = ImageRenderer(content: view); r.scale = 3
        let img = try XCTUnwrap(r.uiImage)
        try? img.pngData()?.write(to: URL(fileURLWithPath: "/tmp/iftar-lockscreen.png"))
        XCTAssertGreaterThan(img.size.width, 300)
    }
}
