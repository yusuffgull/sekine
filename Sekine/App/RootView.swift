import SwiftUI
import StoreKit

struct RootView: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        Group {
            if settings.hasCompletedOnboarding, settings.location != nil {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        // Yazı boyutu ayarı tüm ekranları (varsayılan fontlar dahil) etkiler.
        .dynamicTypeSize(settings.fontScale.dynamicTypeSize)
    }
}

struct MainTabView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: PrayerTimeStore
    @State private var selection: String = MainTabView.initialTab
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        TabView(selection: $selection) {
            HomeView()
                .tabItem { Label("Bugün", systemImage: "sun.max") }.tag("home")
            MonthlyView()
                .tabItem { Label("Aylık", systemImage: "calendar") }.tag("monthly")
            QiblaView()
                .tabItem { Label("Kıble", systemImage: "location.north.line") }.tag("qibla")
            SpiritualView()
                .tabItem { Label("Zikir", systemImage: "circle.grid.cross") }.tag("spiritual")
            SettingsView()
                .tabItem { Label("Ayarlar", systemImage: "gearshape") }.tag("settings")
        }
        .task { await maybeAskForReview() }
        // App Store In-App Event deep link'i: sekine://<sekme> (ör. sekine://monthly).
        .onOpenURL { url in selection = Self.tab(for: url) }
        .alert(
            "Konum değişti mi?",
            isPresented: Binding(
                get: { settings.pendingLocationSuggestion != nil },
                set: { if !$0 { settings.pendingLocationSuggestion = nil } }
            ),
            presenting: settings.pendingLocationSuggestion
        ) { suggestion in
            Button("Güncelle") {
                settings.location = suggestion
                Task { await store.refresh(location: suggestion, settings: settings) }
            }
            Button("Hayır", role: .cancel) {
                // Aynı ilçe için bir daha sorulmasın (bkz. AppSettings.declinedLocationDistrictID).
                settings.declinedLocationDistrictID = suggestion.diyanetDistrictID
                settings.pendingLocationSuggestion = nil
            }
        } message: { suggestion in
            Text("Şu an \(suggestion.name) konumunda görünüyorsunuz. Namaz vakitlerini buna göre güncelleyelim mi?")
        }
    }

    /// Açılış yolu yalnızca "yedek" politika için: 7 farklı günde kullanmış ama hiç olumlu an
    /// (ör. tesbih turu, bkz. `TesbihView`) tetiklememiş kullanıcıya sorar. Politika: `ReviewPrompt`.
    private func maybeAskForReview() async {
        let prompt = ReviewPrompt()
        prompt.recordOpen()
        let version = ReviewPrompt.currentVersion
        guard prompt.shouldAsk(version: version, positiveMoment: false) else { return }

        // Açılış ve konum sürüklenme kontrolü (SekineApp.bootstrap) otursun: ikisi aynı
        // anda modal açarsa rating diyalogu konum uyarısını yutuyor.
        try? await Task.sleep(for: .seconds(4))
        guard settings.pendingLocationSuggestion == nil else { return }

        prompt.markAsked(version: version)
        requestReview()
    }

    /// DEBUG'da ekran görüntüsü otomasyonu için başlangıç sekmesi seçilebilir.
    static var initialTab: String {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-uiTestTab"), i + 1 < args.count {
            return args[i + 1]
        }
        #endif
        return "home"
    }

    static let tabs: Set<String> = ["home", "monthly", "qibla", "spiritual", "settings"]

    /// Bilinmeyen/boş yol → Bugün sekmesi (deep link dışarıdan gelir, güvenilmez girdi).
    static func tab(for url: URL) -> String {
        guard url.scheme?.lowercased() == "sekine", let host = url.host?.lowercased(),
              tabs.contains(host) else { return "home" }
        return host
    }
}
