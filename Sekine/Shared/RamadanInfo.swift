import Foundation

/// Ramazan modu için saf (UI'sız, ağsız) hesap. Ramazan'ı TARİH TABLOSUNDAN değil,
/// Diyanet'in kendi hicri verisinden (`PrayerDay.hicriMonth == 9`) tanır — böylece
/// ay başı/sonu Diyanet ilanıyla kayarsa (ru'yet) bu da otomatik doğru kalır ve hiçbir
/// yerde elle girilmiş bir Ramazan tarihi yoktur. Hicri veri yalnızca Diyanet
/// kaynağında dolu (Aladhan/yerel fallback'te `nil`) → o durumlarda Ramazan modu
/// SESSİZCE kapalı kalır, asla tahmin edilmez.
struct RamadanInfo: Equatable {
    static let ramadanHicriMonth = 9

    enum Phase: Equatable {
        /// Oruç sürüyor: hedef akşam (iftar) vakti.
        case untilIftar
        /// Oruç dışı (gece): hedef bir sonraki imsak (sahurun bitişi).
        case untilSahurEnd
    }

    /// Ramazan'ın kaçıncı günü (1–30), Diyanet'in hicri gününden. Akşam fazında
    /// (`isEveningOfPreviousDay`) bugünün değil YARININ (sahuru yapılacak oruç günü) numarasıdır.
    let dayNumber: Int
    let phase: Phase
    let target: Date
    /// true: bugünün iftarı geçti; `dayNumber`/`target` ertesi günün orucuna (sahur sonu) ait.
    /// Başlık "N. GÜNÜN SAHURU" gibi açık olmalı; oruç satırı bu günü KULLANMAZ (bkz. `fastingDay`).
    let isEveningOfPreviousDay: Bool

    init(dayNumber: Int, phase: Phase, target: Date, isEveningOfPreviousDay: Bool = false) {
        self.dayNumber = dayNumber
        self.phase = phase
        self.target = target
        self.isEveningOfPreviousDay = isEveningOfPreviousDay
    }

    /// Widget/complication başlığı: akşam fazında dayNumber YARINKİ oruç günüdür; düz
    /// "N. gün" demek yanlış iddia olur → "N. günün sahuru" (RamadanCard ile tutarlı).
    var dayTitle: String { isEveningOfPreviousDay ? "\(dayNumber). günün sahuru" : "\(dayNumber). gün" }
    /// `dayTitle`'ın büyük harfli (Türkçe locale) hâli: "N. GÜNÜN SAHURU".
    var dayTitleUppercased: String { dayTitle.uppercased(with: Locale(identifier: "tr_TR")) }

    /// `now` Ramazan'daysa geri sayım bilgisi; değilse (ya da güvenle hesaplanamıyorsa) nil.
    /// Hesaplanamayan durumlar: bugün planda yok, hicri veri yok, akşamdan sonra TAM ertesi
    /// takvim günü planda/Ramazan değil — hepsinde YANLIŞ bir sayı göstermek yerine nil döner.
    static func current(schedule: PrayerSchedule, now: Date) -> RamadanInfo? {
        guard let today = schedule.day(containing: now),
              let maghrib = today.time(for: .maghrib)
        else { return nil }

        if today.hicriMonth == ramadanHicriMonth, let hicriDay = today.hicriDay,
           let fajr = today.time(for: .fajr) {
            if now < fajr {
                return RamadanInfo(dayNumber: hicriDay, phase: .untilSahurEnd, target: fajr)
            }
            if now < maghrib {
                return RamadanInfo(dayNumber: hicriDay, phase: .untilIftar, target: maghrib)
            }
        }
        // İftardan sonra: hedef TAM ertesi takvim gününün imsağı — yalnızca o gün planda,
        // Ramazan'da (hicriMonth 9) ve hicri günü biliniyorsa. "En yakın sonraki gün" ARANMAZ
        // (plan boşluğu varsa yanlış gün gösterilirdi). Ramazan'dan önceki akşam (Şaban'ın
        // son günü) da böylece "1. günün sahuru" olarak çıkar; 1 Şevval akşamı nil.
        guard now >= maghrib, let tomorrow = nextCalendarDay(after: now, in: schedule),
              tomorrow.hicriMonth == ramadanHicriMonth,
              let tomorrowDay = tomorrow.hicriDay,
              let nextFajr = tomorrow.time(for: .fajr)
        else { return nil }
        return RamadanInfo(dayNumber: tomorrowDay, phase: .untilSahurEnd, target: nextFajr,
                           isEveningOfPreviousDay: true)
    }

    /// Oruç satırının (buton/toplam/payda) günü: bugün Ramazan ve imsak geçtiyse bugünün
    /// hicri günü; imsaktan önce (gece) ya da Ramazan dışıysa nil. `current.dayNumber`
    /// akşam/gece fazında ertesi güne kayabildiği için oruç takibi ONU KULLANMAZ.
    static func fastingDay(schedule: PrayerSchedule, now: Date) -> Int? {
        guard let today = schedule.day(containing: now),
              today.hicriMonth == ramadanHicriMonth,
              let hicriDay = today.hicriDay,
              let fajr = today.time(for: .fajr),
              now >= fajr
        else { return nil }
        return hicriDay
    }

    /// "Ramazan'ın son orucu tamamlandı" yalnızca: bugün Ramazan, iftar geçti ve TAM yarın
    /// planda olup 1 Şevval (hicriMonth 10, hicriDay 1). Veri eksikse false (metin gösterilmez).
    static func isLastFastCompleted(schedule: PrayerSchedule, now: Date) -> Bool {
        guard let today = schedule.day(containing: now),
              today.hicriMonth == ramadanHicriMonth,
              let maghrib = today.time(for: .maghrib), now >= maghrib,
              let tomorrow = nextCalendarDay(after: now, in: schedule)
        else { return false }
        return tomorrow.hicriMonth == 10 && tomorrow.hicriDay == 1
    }

    /// Ana ekranda Ramazan kartı ile "Sonraki vakit" kartı AYNI anı mı sayıyor (iftar = Akşam,
    /// sahur sonu = İmsak)? Öyleyse büyük geri sayım yalnızca Ramazan kartında kalır; sonraki
    /// vakit kartı vakti sayaçsız gösterir (aynı sayaç alt alta iki kez görünmesin).
    static func sharesCountdownTarget(_ info: RamadanInfo?, nextPrayerDate: Date?) -> Bool {
        guard let info, let nextPrayerDate else { return false }
        return abs(info.target.timeIntervalSince(nextPrayerDate)) < 1
    }

    /// Bugün (planın saat diliminde) Diyanet hicri verisine göre Ramazan mı? Hicri veri yalnız
    /// Diyanet kaynağında dolu → Aladhan/yerel hesapta ya da veri yoksa false (asla tahmin yok).
    static func isRamadanToday(schedule: PrayerSchedule, now: Date) -> Bool {
        guard let today = schedule.day(containing: now) else { return false }
        return today.hicriMonth == ramadanHicriMonth && today.hicriDay != nil
    }

    /// Planın saat diliminde `now`'ın TAM ertesi takvim günü (planda yoksa nil).
    private static func nextCalendarDay(after now: Date, in schedule: PrayerSchedule) -> PrayerDay? {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = schedule.timeZone
        guard let next = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: now)) else { return nil }
        return schedule.day(containing: next)
    }

    /// `HH:mm`, PLANIN saat diliminde (cihaz saat dilimi değil: cihaz Berlin, konum İstanbul).
    static func timeString(_ date: Date, in timeZone: TimeZone) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "tr_TR")
        f.timeZone = timeZone
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    /// Uygulamadaki Ramazan kartı/sayaç hesaplarının "şimdi"si. Release'de gerçek zaman;
    /// DEBUG'da `-uiTestNow <ISO8601>` verilmişse o ana sabitlenip gerçek zamanla akar.
    static func displayNow(_ real: Date = Date()) -> Date {
        #if DEBUG
        return real.addingTimeInterval(UITestClock.offset)
        #else
        return real
        #endif
    }

    /// Ramazan henüz başlamadıysa, planda görünen ilk Ramazan gününe kaç gün kaldığı
    /// (yarın = 1). Bugün zaten Ramazan'daysa ya da planda Ramazan günü yoksa nil.
    /// Yalnızca yüklü pencere (~32 gün) içinde bakabilir — pencere dışı için nil.
    static func daysUntilStart(schedule: PrayerSchedule, now: Date) -> Int? {
        guard let today = schedule.day(containing: now),
              today.hicriMonth != ramadanHicriMonth
        else { return nil }
        let upcoming: [PrayerDay] = schedule.days.filter { day in
            day.dayStart > today.dayStart && day.hicriMonth == ramadanHicriMonth
        }
        guard let firstRamadan = upcoming.min(by: { $0.dayStart < $1.dayStart }) else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = schedule.timeZone
        return cal.dateComponents([.day], from: today.dayStart, to: firstRamadan.dayStart).day
    }
}

#if DEBUG
extension PrayerSchedule {
    /// `-uiTestRamadan` doğrulaması için: tüm günleri Ramazan 12. günü gibi işaretler.
    func forcingRamadanForUITest() -> PrayerSchedule {
        let mapped = days.map { day in
            PrayerDay(dayStart: day.dayStart, times: day.times,
                      hicriDate: "12 Ramazan 1448", hicriMonth: 9, hicriDay: 12,
                      qiblaTime: day.qiblaTime)
        }
        return PrayerSchedule(placeName: placeName, latitude: latitude, longitude: longitude,
                              timeZoneIdentifier: timeZoneIdentifier, source: source,
                              fetchedAt: fetchedAt, days: mapped)
    }
}
#endif

#if DEBUG
/// `-uiTestNow 2027-02-07T20:00:00+03:00`: uygulama içi "şimdi"yi o ana kaydırır (ofset
/// ilk kullanımda sabitlenir; saat sonra normal akar).
enum UITestClock {
    static let offset: TimeInterval = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-uiTestNow"), i + 1 < args.count,
              let target = parse(args[i + 1]) else { return 0 }
        return target.timeIntervalSince(Date())
    }()

    static func parse(_ s: String) -> Date? {
        let plain = ISO8601DateFormatter()
        if let d = plain.date(from: s) { return d }
        let frac = ISO8601DateFormatter()
        frac.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return frac.date(from: s)
    }
}

/// `-uiTestRamadanFixture <senaryo>`: 2027 Ramazan'ına gerçekçi, tarihli plan üretir
/// (Şaban 20 → Ramazan → 1 Şevval sonrası, Europe/Istanbul) ve PAYLAŞILAN önbelleğe yazar
/// (widget de okur). Senaryolar: standard (29 gün, 1 Şevval = 9 Mar), thirty (30 gün,
/// 1 Şevval = 10 Mar), nohicri (hicri alanlar nil), notomorrow (plan 8 Mar'da biter),
/// gap (7 Şub'ın ertesi günü 8 Şub planda yok, 9 Şub'dan devam eder), istanbul (standard
/// ile aynı takvim, ama vakitler güne göre değişen gerçekçi hesap — mağaza görselleri için;
/// hesabı uygulama hedefi `realisticTimes` ile sağlar, yoksa sabit vakitlere düşer).
/// Kullanım: `-uiTestRamadanFixture standard -uiTestNow 2027-02-07T20:00:00+03:00`.
///
/// SINIR (bilinçli): bu argümanlar yalnızca ANA UYGULAMA sürecine verilir; widget/Live Activity
/// uzantı süreçleri launch argümanı almaz. Fixture bu yüzden planı paylaşılan önbelleğe yazarak
/// widget'a ulaştırır; `-uiTestNow` ise widget'ta GEÇERLİ değildir (widget gerçek saati kullanır).
/// Tümü DEBUG'a özgüdür, release'te etkisizdir.
enum RamadanFixture {
    static var scenario: String? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-uiTestRamadanFixture"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }

    static var isActive: Bool { scenario != nil }

    /// Bellek içi kopya: store gerçek ağdan yenilerse görünüm yine fixture'ı kullanır.
    static let schedule: PrayerSchedule? = scenario.flatMap { build(scenario: $0) }

    /// `istanbul` senaryosu için günün vakitleri (gün başı, saat dilimi → 6 vakit). Paylaşılan
    /// kodda Adhan yok; uygulama hedefi `schedule`'a ilk erişimden ÖNCE atar.
    static var realisticTimes: ((Date, TimeZone) -> [PrayerTime]?)?

    static func installIfRequested() {
        if let schedule { PrayerCache.save(schedule) }
    }

    static func build(scenario: String) -> PrayerSchedule? {
        let known = ["standard", "thirty", "nohicri", "notomorrow", "gap", "istanbul"]
        guard known.contains(scenario) else { return nil }
        let tz = TimeZone(identifier: "Europe/Istanbul")!
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        func at(_ d: Date, _ h: Int, _ m: Int) -> Date {
            cal.date(bySettingHour: h, minute: m, second: 0, of: d)!
        }
        let first = cal.date(from: DateComponents(timeZone: tz, year: 2027, month: 1, day: 29))!
        let ramadanLength = scenario == "thirty" ? 30 : 29
        let monthNames = [8: "Şaban", 9: "Ramazan", 10: "Şevval"]
        var days: [PrayerDay] = []
        for offset in 0..<42 {
            let start = cal.date(byAdding: .day, value: offset, to: first)!
            // offset 0 = 29 Oca = Şaban 20; 10 = 8 Şub = 1 Ramazan.
            var month = 8, day = 20 + offset
            if offset >= 10 {
                let r = offset - 10 + 1
                if r <= ramadanLength { month = 9; day = r }
                else { month = 10; day = r - ramadanLength }
            }
            if scenario == "notomorrow", offset > 38 { break }       // 8 Mar son gün
            if scenario == "gap", offset == 10 { continue }          // 8 Şub yok
            func t(_ p: Prayer, _ h: Int, _ m: Int) -> PrayerTime { PrayerTime(prayer: p, date: at(start, h, m)) }
            let fixed = [t(.fajr, 5, 45), t(.sunrise, 7, 10), t(.dhuhr, 13, 15),
                         t(.asr, 16, 10), t(.maghrib, 18, 20), t(.isha, 19, 40)]
            let times = scenario == "istanbul" ? (realisticTimes?(start, tz) ?? fixed) : fixed
            days.append(PrayerDay(
                dayStart: start,
                times: times,
                hicriDate: scenario == "nohicri" ? nil : "\(day) \(monthNames[month] ?? "") 1448",
                hicriMonth: scenario == "nohicri" ? nil : month,
                hicriDay: scenario == "nohicri" ? nil : day))
        }
        return PrayerSchedule(
            placeName: "İstanbul", latitude: 41.0082, longitude: 28.9784,
            timeZoneIdentifier: tz.identifier, source: "diyanet", fetchedAt: Date(), days: days)
    }
}
#endif
