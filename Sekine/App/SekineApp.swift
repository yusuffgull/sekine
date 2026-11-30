import SwiftUI
import CoreLocation
#if DEBUG
import Adhan
#endif

@main
struct SekineApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    @StateObject private var settings = AppSettings()
    @StateObject private var store: PrayerTimeStore
    @StateObject private var notifications = NotificationManager()
    @StateObject private var location = LocationManager()
    @StateObject private var locationDirectory = DiyanetDirectory()
    @StateObject private var iap = Store()
    @StateObject private var adhan = AdhanPlayer()
    @StateObject private var kaza = KazaTracker()
    @StateObject private var fasting = FastingTracker()
    @StateObject private var watchSession = WatchSessionManager()

    @Environment(\.scenePhase) private var scenePhase

    /// Composition root: uygulama genelinde TEK kanonik `RollingScheduler` burada
    /// yaratılır. `PrayerTimeStore` (constructor parametresi) ve `AppDelegate`/
    /// `BackgroundRefresh` (aşağıda `appDelegate.scheduler` ataması ile) AYNI instance'ı
    /// paylaşır — hiçbiri kendi instance'ını yaratmaz (bkz. `RollingScheduler`
    /// dokümantasyonu, "çoklu-instance race" misyon notu).
    ///
    /// Sıralama önemli: `@UIApplicationDelegateAdaptor` bu struct'ın init'i sırasında
    /// (kendi varsayılan ifadesiyle) zaten `AppDelegate` instance'ını yaratmış olur —
    /// UIKit `didFinishLaunchingWithOptions`'ı YALNIZCA bu init tamamlandıktan SONRA
    /// (uygulama gerçekten başlatılırken) çağırır. Bu yüzden burada `appDelegate.scheduler`
    /// atamak, `AppDelegate.application(_:didFinishLaunchingWithOptions:)` içinde
    /// `BackgroundRefresh.register(scheduler:)` çağrılmadan ÖNCE garantili olarak tamamlanır.
    init() {
        #if DEBUG
        RamadanFixture.realisticTimes = RamadanFixture.adhanTimes
        RamadanFixture.installIfRequested()   // store init'inden ÖNCE: önbelleği okusun
        RamadanFixture.installSelectedLocation()
        #endif
        let scheduler = RollingScheduler()
        _store = StateObject(wrappedValue: PrayerTimeStore(scheduler: scheduler))
        appDelegate.scheduler = scheduler
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(store)
                .environmentObject(notifications)
                .environmentObject(location)
                .environmentObject(iap)
                .environmentObject(adhan)
                .environmentObject(kaza)
                .environmentObject(locationDirectory)
                .environmentObject(fasting)
                .tint(Palette.accent)
                .preferredColorScheme(settings.theme.colorScheme)
                .task { await bootstrap() }
                .onReceive(NotificationCenter.default.publisher(for: .iftarLiveActivityPreferenceChanged)) { _ in syncLiveActivity() }
        }
        // Premium durumu değişince (bitti/iade/satın alma) bildirim sesleri yeni kapıyla yeniden zamanlanır.
        .onChange(of: iap.isPremium) { _, _ in Task { await bootstrap() } }
        // İlk açılışta plan bootstrap'tan SONRA yüklenebilir: plan gelince de senkronla.
        .onChange(of: store.schedule?.fetchedAt) { _, _ in syncLiveActivity() }
        // Konum değişince plan seçili konuma ait olmaktan çıkar: Live Activity hemen bitsin/yenilensin.
        .onChange(of: settings.location) { _, _ in syncLiveActivity() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                // Abonelik sessizce bitebilir (StoreKit event göndermez): entitlement taraması
                // yalnızca Store.init()'te değil, uygulama her öne geldiğinde de çalışır.
                Task { await iap.refreshEntitlements() }
                Task {
                    await bootstrap()
                    syncLiveActivity()
                }
                BackgroundRefresh.schedule()
            }
        }
    }

    /// Ramazan'da oruç sürerken iftar Live Activity'sini başlatır/bitirir (bkz. manager).
    private func syncLiveActivity() {
        // Plan seçili konuma ait değilse nil → Live Activity başlatılmaz, açıksa biter.
        var schedule = IftarLiveActivityManager.schedule(store.schedule, matching: settings.location)
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-uiTestRamadan") {
            schedule = schedule?.forcingRamadanForUITest()
        }
        #endif
        // Başlatma yalnızca ön planda; arka planda yalnız güncelle/bitir.
        let canStart = scenePhase == .active
        // Yer adı HER ZAMAN planla tutarlı (saatler o planın şehrine ait).
        let placeName = schedule?.placeName ?? ""
        let enabled = settings.iftarLiveActivity
        Task { await IftarLiveActivityManager.syncAsync(schedule: schedule, placeName: placeName, enabled: enabled, canStart: canStart) }
    }

    /// App açılışında/öne gelince: izin durumunu tazele, veri varsa kapsamı
    /// kontrol et ve bildirimleri yeniden zamanla.
    private func bootstrap() async {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-uiTestSeedKaza") { kaza.seedForUITest() }
        if ProcessInfo.processInfo.arguments.contains("-uiTestSeedIstanbul"),
           settings.location == nil {
            settings.location = SavedLocation(name: "İstanbul", latitude: 41.0082,
                                              longitude: 28.9784, diyanetDistrictID: "9541")
            settings.hasCompletedOnboarding = true
        }
        // Diaspora görseli: gerçek Diyanet Berlin verisi (ezanvakti ilçe 11002).
        if ProcessInfo.processInfo.arguments.contains("-uiTestSeedBerlin") {
            settings.location = SavedLocation(name: "Berlin", latitude: 52.5200,
                                              longitude: 13.4050, diyanetDistrictID: "11002")
            settings.hasCompletedOnboarding = true
        }
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-uiTestFontScale"), i + 1 < args.count,
           let scale = FontScale(rawValue: args[i + 1]) {
            settings.fontScale = scale
        }
        if let i = args.firstIndex(of: "-uiTestColorTheme"), i + 1 < args.count,
           let theme = ColorTheme(rawValue: args[i + 1]) {
            settings.colorTheme = theme
        }
        if ProcessInfo.processInfo.arguments.contains("-uiTestForceLocationCheck") {
            settings.lastLocationCheckAt = nil
        }
        if ProcessInfo.processInfo.arguments.contains("-uiTestRenderLiveActivity") {
            LiveActivitySnapshot.write()
        }
        if ProcessInfo.processInfo.arguments.contains("-uiTestSeedFasting"),
           let plan = RamadanFixture.schedule,
           let day = plan.day(containing: RamadanInfo.displayNow()), let n = day.hicriDay {
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = plan.timeZone
            fasting.seedForUITest(today: RamadanInfo.displayNow(), dayNumber: n, calendar: cal)
        }
        if let i = args.firstIndex(of: "-uiTestNotificationSound"), i + 1 < args.count,
           NotificationSound(rawValue: args[i + 1]) != nil {
            settings.notificationSound = args[i + 1]
        }
        // Widget'lar da aynı "demo anı"nı göstersin (yalnızca DEBUG; bkz. DebugClock).
        DebugClock.publish(offset: UITestClock.offset)
        #endif
        await notifications.refreshStatus()
        if let loc = settings.location {
            await store.ensureData(for: loc, settings: settings)
            await checkForLocationDrift(currentLocation: loc)
        }
        watchSession.configure(settings: settings, iap: iap)
    }

    /// Kullanıcı seyahat ettiyse (ör. İstanbul → Sakarya) konumun sessizce
    /// bayatlamasını önler: günde en fazla bir kez, GPS'i tekrar okuyup Diyanet
    /// ilçesi değiştiyse `pendingLocationSuggestion`'a yazar (UI onay ister,
    /// otomatik değiştirmez). Yeni izin istemez — onboarding'de zaten alınmıştır.
    private func checkForLocationDrift(currentLocation: SavedLocation) async {
        guard location.authorizationStatus == .authorizedWhenInUse
                || location.authorizationStatus == .authorizedAlways else { return }
        if let last = settings.lastLocationCheckAt, Date().timeIntervalSince(last) < 86_400 { return }
        settings.lastLocationCheckAt = Date()

        guard let result = try? await location.resolveAndMatchDiyanetLocation(directory: locationDirectory),
              result.matched
        else { return }

        // Kayıtlı konumun koordinatı yoksa (geocode başarısızdı) GPS'ten gelen gerçek
        // koordinatı sessizce doldur — Aladhan/lokal fallback ve kıble tekrar çalışsın.
        if currentLocation.coordinate == nil,
           result.location.diyanetDistrictID == currentLocation.diyanetDistrictID {
            settings.location?.latitude = result.location.latitude
            settings.location?.longitude = result.location.longitude
            return
        }

        guard result.location.diyanetDistrictID != currentLocation.diyanetDistrictID,
              result.location.diyanetDistrictID != settings.declinedLocationDistrictID,
              Self.isMeaningfulMove(from: currentLocation, to: result.location)
        else { return }
        settings.pendingLocationSuggestion = result.location
    }

    /// Konum önerisi için ilçe değişikliği TEK BAŞINA yetmez: GPS ~1 km hassasiyetle
    /// çalıştığından, ilçe sınırına yakın oturan kullanıcı evindeyken bile komşu ilçeye
    /// düşebilir. Anlamlı bir mesafe de şart koşulur.
    ///
    /// Eşik 25 km: Türkiye enlemlerinde ~21 km boylam farkı ≈ 1 dakika vakit farkı, yani
    /// altında kalan hareketlerde vakitler pratikte aynı; GPS gürültüsü (~1-3 km) çok
    /// altında kalır, gerçek şehirlerarası seyahat rahatça geçer.
    /// Kayıtlı koordinat yoksa mesafe bilinemez → ilçe değişikliği tek sinyal olarak kalır.
    static func isMeaningfulMove(from previous: SavedLocation, to detected: SavedLocation) -> Bool {
        guard let previousCoordinate = previous.coordinate,
              let detectedCoordinate = detected.coordinate else { return true }
        let a = CLLocation(latitude: previousCoordinate.latitude, longitude: previousCoordinate.longitude)
        let b = CLLocation(latitude: detectedCoordinate.latitude, longitude: detectedCoordinate.longitude)
        return a.distance(from: b) >= locationDriftThresholdMeters
    }

    static let locationDriftThresholdMeters: CLLocationDistance = 25_000
}

#if DEBUG
extension RamadanFixture {
    /// `istanbul` senaryosu: fixture konumu için Adhan (Turkey metodu) ile günlük vakitler.
    /// Yalnızca görsel gerçekçilik içindir (Diyanet tablosundan birkaç dakika sapabilir).
    static func adhanTimes(dayStart: Date, timeZone: TimeZone) -> [PrayerTime]? {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        let dc = cal.dateComponents([.year, .month, .day], from: dayStart)
        guard let pt = PrayerTimes(coordinates: Coordinates(latitude: 41.0082, longitude: 28.9784),
                                   date: dc, calculationParameters: CalculationMethod.turkey.params)
        else { return nil }
        return [.init(prayer: .fajr, date: pt.fajr), .init(prayer: .sunrise, date: pt.sunrise),
                .init(prayer: .dhuhr, date: pt.dhuhr), .init(prayer: .asr, date: pt.asr),
                .init(prayer: .maghrib, date: pt.maghrib), .init(prayer: .isha, date: pt.isha)]
    }

    /// Fixture planının ait olduğu konum (plan ile aynı ad/koordinat/ilçe).
    static func location(for schedule: PrayerSchedule) -> SavedLocation {
        SavedLocation(name: schedule.placeName, latitude: schedule.latitude,
                      longitude: schedule.longitude, diyanetDistrictID: schedule.diyanetDistrictID)
    }

    /// Fixture aktifken onboarding'i tamamlanmış say ve seçili konumu fixture planının konumu
    /// yap (aksi halde konum-eşleşme kapıları planı reddeder). `AppSettings` henüz yaratılmadı:
    /// aynı App Group anahtarlarına doğrudan yazılır. Yalnızca DEBUG.
    static func installSelectedLocation() {
        guard let schedule else { return }
        let defaults = UserDefaults(suiteName: AppGroup.identifier) ?? .standard
        if let data = try? JSONEncoder().encode(location(for: schedule)) {
            defaults.set(data, forKey: "settings.location")
        }
        defaults.set(true, forKey: "settings.onboarded")
    }
}
#endif

#if DEBUG
/// `-uiTestRenderLiveActivity`: iftar Live Activity'nin kilit ekranı gövdesini (gerçek
/// `IftarLockScreenView`) mağaza görseli için PNG olarak Documents'a yazar. Sistem çerçevesi
/// (kilit ekranı kartı / Dynamic Island) ekran görüntüsünde kompozisyonla eklenir.
@MainActor
enum LiveActivitySnapshot {
    static func write() {
        // Fixture + `-uiTestNow` varsa ana ekranla aynı an: kalan süre = o günün akşamı − şimdi.
        var dayNumber = 13
        var remaining: TimeInterval = 2 * 3600 + 45 * 60
        if let plan = RamadanFixture.schedule, let day = plan.day(containing: RamadanInfo.displayNow()),
           let maghrib = day.time(for: .maghrib) {
            dayNumber = day.hicriDay ?? dayNumber
            remaining = maghrib.timeIntervalSince(RamadanInfo.displayNow())
        }
        let view = IftarLockScreenView(dayNumber: dayNumber, placeName: "İstanbul",
                                       iftar: Date().addingTimeInterval(remaining))
            .frame(width: 370)
            .environment(\.colorScheme, .dark)
            .foregroundStyle(.white)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 3
        guard let data = renderer.uiImage?.pngData(),
              let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        else { return }
        try? data.write(to: dir.appendingPathComponent("live-activity.png"))
    }
}
#endif
