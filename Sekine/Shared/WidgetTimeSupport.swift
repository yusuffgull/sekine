import Foundation
#if DEBUG
import WidgetKit
#endif

/// Widget/komplikasyon yüzeyleri için saf yardımcılar: planın saat dilimiyle saat biçimleme
/// ve Ramazan timeline sınırları. (Cihaz saat dilimi ≠ konum saat dilimi olabilir.)
enum WidgetTimeSupport {
    /// "HH:mm" — cihazın değil, verilen (planın) saat diliminde.
    static func hm(_ date: Date, in timeZone: TimeZone) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "tr_TR")
        f.timeZone = timeZone
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    /// Ramazan timeline sınırları: `now`'ın bulunduğu günden başlayarak `dayCount` günün
    /// (plan saat diliminde) 00:00'ı + imsak + akşam anları. Yalnızca `now`'dan sonrakiler,
    /// sıralı ve tekrarsız.
    static func ramadanBoundaries(schedule: PrayerSchedule, now: Date, dayCount: Int = 3) -> [Date] {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = schedule.timeZone
        let today = cal.startOfDay(for: now)
        var result: [Date] = []
        for offset in 0..<dayCount {
            guard let start = cal.date(byAdding: .day, value: offset, to: today) else { continue }
            result.append(start)
            if let day = schedule.day(containing: start) {
                if let fajr = day.time(for: .fajr) { result.append(fajr) }
                if let maghrib = day.time(for: .maghrib) { result.append(maghrib) }
            }
        }
        return Array(Set(result.filter { $0 > now })).sorted()
    }
}

#if DEBUG
/// Mağaza görselleri: uygulama `-uiTestNow` ile bir "demo anı"na kaydırıldığında, widget
/// uzantısı (launch argümanı almaz) aynı anı App Group'taki ofsetten okur. Release'te yok.
enum DebugClock {
    static let key = "debug.clockOffset"
    static var offset: TimeInterval {
        UserDefaults(suiteName: AppGroup.identifier)?.double(forKey: key) ?? 0
    }

    /// Uygulama (iOS / watchOS) açılışta çağırır; widget/komplikasyon zaman çizelgeleri yenilenir.
    static func publish(offset: TimeInterval) {
        let defaults = UserDefaults(suiteName: AppGroup.identifier)
        if offset == 0 { defaults?.removeObject(forKey: key) } else { defaults?.set(offset, forKey: key) }
        WidgetCenter.shared.reloadAllTimelines()
    }
}
#endif
