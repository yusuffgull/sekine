import Foundation

/// App Group'taki Premium önbelleği (`Store`'un son GERÇEK doğrulanmış sonucunun kopyası).
/// StoreKit'e erişemeyen yerler (bildirim zamanlayıcı, arka plan görevi, widget, tema)
/// Premium kapısını buradan okur. Anahtar yoksa (hiç doğrulanmamış) ücretsiz sayılır.
enum PremiumCache {
    static let key = "settings.isPremium"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: AppGroup.identifier) ?? .standard
    }

    static var isPremium: Bool { defaults.bool(forKey: key) }
}
