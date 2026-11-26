import ActivityKit
import Foundation

/// Ramazan'da oruç sürerken (imsak→akşam) iftar sayacı Live Activity'sini başlatır,
/// günceller, iftar anında/Ramazan dışında sonlandırır. Karar `RamadanInfo`'dan (Diyanet
/// hicri verisi); veri yoksa hiçbir şey başlatılmaz. Kullanıcı Live Activity'leri iOS
/// Ayarlar'dan kapatmışsa (`areActivitiesEnabled == false`) sessizce hiçbir şey yapmaz.
@MainActor
enum IftarLiveActivityManager {
    /// Başlatma penceresi — ÜRÜN DAVRANIŞI: iOS 17'de bir Live Activity en fazla ~8 saat
    /// aktif kalır. Daha erken başlatılırsa sistem aktiviteyi iftardan ÖNCE bitirir ve
    /// sayaç kaybolur; bu yüzden yalnızca iftara ≤ 8 saat kala başlatılır.
    nonisolated static let startWindow: TimeInterval = 8 * 3600

    /// Aktivitenin gösterdiği içerik (iftar saati, gün, yer).
    struct Content: Equatable {
        var dayNumber: Int
        var placeName: String
        var iftar: Date
    }

    /// Karar mantığı (ağsız, saf): şimdi ne yapılmalı?
    enum Action: Equatable {
        case none
        case start(Content)
        case update(Content)
        case endAll
    }

    /// - Parameters:
    ///   - active: Açık aktivitenin mevcut içeriği (yoksa nil).
    ///   - canStart: Yalnızca ön plandan true (arka plan asla başlatmaz).
    nonisolated static func action(
        schedule: PrayerSchedule?, placeName: String, now: Date, active: Content?,
        canStart: Bool, enabled: Bool = true
    ) -> Action {
        guard enabled, let schedule, let info = RamadanInfo.current(schedule: schedule, now: now),
              info.phase == .untilIftar, info.target > now else {
            return active != nil ? .endAll : .none
        }
        let desired = Content(dayNumber: info.dayNumber, placeName: placeName, iftar: info.target)
        if let active { return active == desired ? .none : .update(desired) }
        guard canStart, info.target.timeIntervalSince(now) <= startWindow else { return .none }
        return .start(desired)
    }

    /// Saf karar: plan seçili konuma aitse plan, değilse nil. nil, `action`'da "bitir/başlatma"
    /// demektir — eski şehrin iftar saati yeni şehir adıyla (ya da hiç) gösterilmez.
    nonisolated static func schedule(_ schedule: PrayerSchedule?, matching location: SavedLocation?) -> PrayerSchedule? {
        PrayerTimeStore.schedule(schedule, matching: location)
    }

    /// Stale metin seçimi (saf): sayaç mı, "İftar vakti" mi.
    nonisolated static func showsCountdown(isStale: Bool) -> Bool { !isStale }

    /// Ön plan: başlatır/günceller/bitirir. `await` eder (çağıran bitişi bekleyebilir).
    static func syncAsync(schedule: PrayerSchedule?, placeName: String, enabled: Bool,
                          now: Date = Date(), canStart: Bool = true) async {
        await run(schedule: schedule, placeName: placeName, enabled: enabled, now: now, canStart: canStart)
    }

    /// Arka plan: yalnız günceller/bitirir, ASLA başlatmaz. Yer adı PLANDAN alınır (arka
    /// planda kullanıcı konumu okunmaz): açık aktivitenin eski şehir etiketi yeni şehrin
    /// iftar saatine yapışmasın; eski (dayNumber 0) aktivite de içerik farklı sayılıp güncellenir.
    static func syncBackground(schedule: PrayerSchedule?, enabled: Bool, now: Date = Date()) async {
        await run(schedule: schedule, placeName: schedule?.placeName ?? "",
                  enabled: enabled, now: now, canStart: false)
    }

    private static func run(schedule: PrayerSchedule?, placeName: String, enabled: Bool,
                            now: Date, canStart: Bool) async {
        let active = Activity<IftarActivityAttributes>.activities
        let current = active.first.map {
            Content(dayNumber: $0.content.state.dayNumber, placeName: $0.content.state.placeName,
                    iftar: $0.content.state.iftar)
        }
        let decided = action(schedule: schedule, placeName: placeName, now: now, active: current,
                             canStart: canStart, enabled: enabled)
        #if DEBUG
        NSLog("IftarLiveActivity: karar=\(decided) aktif=\(active.count) plan=\(schedule == nil ? "yok" : "var")")
        #endif
        switch decided {
        case .none:
            break
        case .endAll:
            for a in active { await a.end(nil, dismissalPolicy: .immediate) }
        case .update(let c):
            for a in active.dropFirst() { await a.end(nil, dismissalPolicy: .immediate) }
            await active.first?.update(content(c))
        case .start(let c):
            guard ActivityAuthorizationInfo().areActivitiesEnabled else {
                #if DEBUG
                NSLog("IftarLiveActivity: Live Activity'ler kapalı (areActivitiesEnabled=false)")
                #endif
                return
            }
            do {
                let a = try Activity.request(attributes: IftarActivityAttributes(),
                                             content: content(c), pushType: nil)
                #if DEBUG
                NSLog("IftarLiveActivity: başlatıldı id=\(a.id) gün=\(c.dayNumber)")
                #endif
            } catch {
                #if DEBUG
                NSLog("IftarLiveActivity: başlatılamadı: \(error)")
                #endif
            }
        }
    }

    private static func content(_ c: Content) -> ActivityContent<IftarActivityAttributes.ContentState> {
        ActivityContent(
            state: .init(iftar: c.iftar, dayNumber: c.dayNumber, placeName: c.placeName),
            staleDate: c.iftar)
    }
}

extension Notification.Name {
    /// Ayarlar'da iftar sayacı anahtarı değişince (uygulama yeniden senkronlar).
    static let iftarLiveActivityPreferenceChanged = Notification.Name("iftarLiveActivityPreferenceChanged")
}
