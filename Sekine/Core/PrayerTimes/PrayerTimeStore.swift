import Foundation
import WidgetKit

/// Uygulamanın vakit beyni: cache'i yükler, gerektiğinde indirir (Diyanet → Aladhan →
/// lokal fallback zinciri), diske yazar ve bildirimleri yeniden zamanlar.
@MainActor
final class PrayerTimeStore: ObservableObject {
    @Published private(set) var schedule: PrayerSchedule?
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    /// Öncelik sırası: birebir Diyanet → Aladhan (yaklaşık, konum) → lokal hesap (çevrimdışı).
    private let providers: [PrayerTimeProvider]
    private let scheduler: RollingScheduler
    /// Artan istek kimliği: await sonrası eski (geçersiz kalmış) bir isteğin sonucu uygulanmasın.
    private var latestRequestID = 0

    /// `scheduler`: uygulama genelinde TEK kanonik instance enjekte edilir (composition
    /// root `SekineApp.init()`) — bu tip kendi instance'ını YARATMAZ. Varsayılan değer
    /// yalnızca watchOS hedefi (kendi ayrı `WatchBackgroundRefresh`'i olan, iOS'un
    /// `BackgroundRefresh`'iyle instance paylaşmayan bağımsız bir süreç) için korunur.
    init(providers: [PrayerTimeProvider] = [
        DiyanetProvider(), AladhanProvider(), LocalCalculationProvider()
    ], scheduler: RollingScheduler = RollingScheduler()) {
        self.providers = providers
        self.scheduler = scheduler
        self.schedule = PrayerCache.load()
    }

    // MARK: - Türetilmiş görünümler

    var today: PrayerDay? { schedule?.day(containing: Date()) }
    var nextTime: PrayerTime? { schedule?.nextTime(after: Date()) }
    var currentTime: PrayerTime? { schedule?.currentTime(at: Date()) }

    // MARK: - Veri yaşam döngüsü

    func ensureData(for location: SavedLocation, settings: AppSettings) async {
        if needsRefresh(for: location) {
            await refresh(location: location, settings: settings)
        } else {
            await rescheduleNotifications(settings: settings)
        }
    }

    /// Yeni gelen planın mevcut plana karşı nasıl işleneceği.
    enum Resolution: Equatable {
        /// Gelen plan mevcudun yerine yazılır.
        case apply
        /// Mevcut Diyanet planı aynen korunur; gelen (yedek kaynak) plan atılır.
        case keepExisting
    }

    /// Saf karar: Diyanet planı AYNI konum için BUGÜNÜ kapsıyorsa, Diyanet dışı bir kaynak
    /// onun yerine yazılmaz ve onunla birleştirilmez — bir planda hiçbir zaman iki kaynak olmaz
    /// (aylık/paylaşım etiketleri ve gün anahtarları bozulmasın). Aksi halde gelen plan uygulanır.
    nonisolated static func resolve(existing: PrayerSchedule?, incoming: PrayerSchedule,
                        requested: SavedLocation, now: Date) -> Resolution {
        guard let existing,
              existing.source == "diyanet",
              incoming.source != "diyanet",
              isSameLocation(existing, requested),
              existing.day(containing: now) != nil
        else { return .apply }
        return .keepExisting
    }

    /// Plan istenen konuma mı ait? İkisinde de Diyanet ilçe ID'si varsa onu karşılaştırır;
    /// yoksa koordinat, koordinat da yoksa yer adı kimlik olarak kullanılır.
    nonisolated static func isSameLocation(_ schedule: PrayerSchedule, _ location: SavedLocation) -> Bool {
        if let scheduleID = schedule.diyanetDistrictID, let locationID = location.diyanetDistrictID {
            return scheduleID == locationID
        }
        if let scheduleLat = schedule.latitude, let scheduleLon = schedule.longitude,
           let lat = location.latitude, let lon = location.longitude {
            return abs(scheduleLat - lat) < 0.01 && abs(scheduleLon - lon) < 0.01
        }
        // Koordinat yoksa (geocode başarısız) yer adı kimlik olarak kullanılır.
        return schedule.placeName == location.name
    }

    /// Hiçbir sağlayıcı koordinatsız + Diyanet ilçe ID'siz (eski kayıtlı) konumu yenileyemez.
    nonisolated static func isProcessable(_ location: SavedLocation) -> Bool {
        location.diyanetDistrictID != nil || location.coordinate != nil
    }

    func refresh(location: SavedLocation, settings: AppSettings) async {
        latestRequestID += 1
        let requestID = latestRequestID
        isLoading = true
        errorMessage = nil
        defer { if requestID == latestRequestID { isLoading = false } }

        /// İstek başka bir istekle veya konum değişikliğiyle geçersiz kaldıysa sonucu uygulama.
        func isStale() -> Bool {
            if requestID != latestRequestID { return true }
            if let current = settings.location, location != current { return true }
            return false
        }

        var lastError: Error?
        for provider in providers where provider.canHandle(location) {
            do {
                let result = try await provider.fetchSchedule(for: location)
                if isStale() { return }
                switch Self.resolve(existing: schedule, incoming: result,
                                    requested: location, now: Date()) {
                case .keepExisting:
                    errorMessage = "Diyanet'e şu an ulaşılamadı; kayıtlı Diyanet vakitleri kullanılıyor."
                case .apply:
                    apply(result)
                    // Diyanet dışı bir kaynağa düştüysek kullanıcıyı bilgilendir.
                    if result.source != "diyanet" {
                        errorMessage = "Diyanet vakitleri alınamadı; yaklaşık vakitler gösteriliyor. Bağlantı gelince güncellenecek."
                    }
                }
                await rescheduleNotifications(settings: settings)
                return
            } catch {
                lastError = error
                continue
            }
        }
        if isStale() { return }
        errorMessage = Self.isProcessable(location)
            ? ((lastError as? PrayerProviderError)?.errorDescription
                ?? "Vakitler yüklenemedi. İnternet bağlantınızı kontrol edin.")
            : "Konumunuz güncellenmeli: Ayarlar'dan şehrinizi yeniden seçin."
        // Önbellek başka bir konuma aitse o eski şehrin vakitleriyle bildirim KURMA;
        // üstelik eski şehrin bekleyen bildirimleri de silinir (yanlış vakitle çalmasınlar).
        if let schedule, !Self.isSameLocation(schedule, location) {
            await scheduler.removeAllAppNotifications()
            return
        }
        await rescheduleNotifications(settings: settings)
    }

    /// Saf karar: plan seçili konuma aitse plan, değilse (ya da konum yoksa) nil.
    nonisolated static func schedule(_ schedule: PrayerSchedule?, matching location: SavedLocation?) -> PrayerSchedule? {
        guard let schedule, let location, isSameLocation(schedule, location) else { return nil }
        return schedule
    }

    func rescheduleNotifications(settings: AppSettings) async {
        // TEK ortak giriş (ayarlar, watch arka plan, refresh hepsi buradan geçer): plan seçili
        // konuma ait değilse eski şehrin vakitleriyle bildirim KURMA — sessizce yanlış vakit olmaz.
        guard var schedule = Self.schedule(schedule, matching: settings.location) else {
            // Eski şehrin bekleyen bildirimleri çalmaya devam etmesin (kullanıcı bildirimleri
            // kapatmış olsa bile): uygulamanın kendi tüm bildirimleri kaldırılır.
            await scheduler.removeAllAppNotifications()
            // İşlenemeyen konumda "şehrinizi yeniden seçin" mesajı öncelikli kalır.
            if let location = settings.location, Self.isProcessable(location) {
                errorMessage = "Seçili konum için vakitler henüz alınamadı; bildirimler bağlantı gelince kurulacak."
            }
            return
        }
        #if DEBUG
        // Cihaz testi: Ramazan dışında sahur/iftar bildirimlerini görmek için (yalnızca DEBUG).
        if ProcessInfo.processInfo.arguments.contains("-uiTestRamadan") {
            schedule = schedule.forcingRamadanForUITest()
        }
        #endif
        let enabled = Set(Prayer.ordered.filter { settings.isNotificationEnabled(for: $0) })
        let config = SchedulerConfig(
            enabledPrayers: enabled,
            sound: NotificationSound(rawValue: settings.notificationSound) ?? .default,
            perPrayerSounds: settings.perPrayerSounds,
            silent: settings.silentNotifications,
            preReminderMinutes: settings.preReminderMinutes,
            breakThroughFocus: settings.breakThroughFocus,
            fridayReminder: settings.fridayReminder,
            fridayReminderHour: settings.fridayReminderHour,
            specialDayGreetings: settings.specialDayGreetings,
            dailyVerse: settings.dailyVerse,
            dailyVerseHour: settings.dailyVerseHour,
            ramadanReminders: settings.ramadanReminders,
            sahurLeadMinutes: settings.sahurLeadMinutes)
        let result = await scheduler.reschedule(from: schedule, config: config)
        if !result.isFullSuccess {
            print("PrayerTimeStore: reschedule kısmen başarısız — istenen \(result.requested), " +
                  "eklendi \(result.added), başarısız \(result.failed), ertelendi \(result.deferred).")
        }
    }

    // MARK: - Yardımcılar

    private func apply(_ schedule: PrayerSchedule) {
        self.schedule = schedule
        PrayerCache.save(schedule)
        // Widget/komplikasyonlar aynı App Group önbelleğinden okur; iPhone ve Watch
        // her biri kendi kaydından sonra kendi timeline'ını tazeler.
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// Yeniden indirme gerekiyor mu? (konum değişti, kaynak yükseltilebilir, kapsam bitiyor)
    private func needsRefresh(for location: SavedLocation) -> Bool {
        guard let schedule else { return true }
        let sameLocation = Self.isSameLocation(schedule, location)
        if !sameLocation { return true }
        // Diyanet ID'si var ama cache Diyanet değilse, birebir veriye yükselt.
        if location.diyanetDistrictID != nil, schedule.source != "diyanet" { return true }
        // Diyanet ~1 aylık pencere döner; kapsam 12 günün altına düşünce tazele
        // (bildirim penceresi ~12 gün → hep dolu kalsın).
        guard let lastDay = schedule.days.map(\.dayStart).max() else { return true }
        return lastDay.timeIntervalSinceNow < 12 * 24 * 3600
    }
}
