#if os(iOS)
import ActivityKit
import SwiftUI

/// Ramazan iftar geri sayımı Live Activity'si — uygulama ve widget uzantısı ortak
/// kullanır (bu yüzden Shared). Geri sayım `Text(timerInterval:)` ile SİSTEM tarafından
/// çizilir: uygulama arka planda çalışmasa da saniye saniye akar, güncelleme gerekmez.
struct IftarActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// İftar (akşam) anı.
        var iftar: Date
        /// Ramazan günü ve yer ContentState'te: aktivite açıkken değişirse `update` ile
        /// güncellenebilsin (attributes değişmezdir).
        var dayNumber: Int
        var placeName: String

        init(iftar: Date, dayNumber: Int, placeName: String) {
            self.iftar = iftar
            self.dayNumber = dayNumber
            self.placeName = placeName
        }

        /// Geriye uyumlu decode: eski sürümün başlattığı aktivite yalnız `iftar` taşır.
        /// Eksik alanlar dayNumber 0 / placeName "" olur (0 = "bilinmiyor"; görünümler
        /// gün numarası göstermez, manager içeriği farklı sayıp günceller).
        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            iftar = try c.decode(Date.self, forKey: .iftar)
            dayNumber = try c.decodeIfPresent(Int.self, forKey: .dayNumber) ?? 0
            placeName = try c.decodeIfPresent(String.self, forKey: .placeName) ?? ""
        }
    }
}

/// Stale (iftar anı geçmiş, sistem güncelleyemediyse) durumunda sayaç yerine gösterilen
/// metinler. Görünüm `Date.now` karşılaştırmasına güvenmez; yalnızca `context.isStale`.
enum IftarActivityText {
    static func title(isStale: Bool) -> String { isStale ? "İftar vakti" : "İftara kalan" }
    static func subtitle(isStale: Bool, dayNumber: Int, placeName: String) -> String {
        if isStale { return "Hayırlı iftarlar" }
        // dayNumber 0 = eski payload (bilinmiyor): yanlış "0. gün" iddiası yapma.
        guard dayNumber > 0 else { return placeName.isEmpty ? "Ramazan" : "Ramazan · \(placeName)" }
        return placeName.isEmpty ? "Ramazan \(dayNumber). gün" : "Ramazan \(dayNumber). gün · \(placeName)"
    }
    static let compactStale = "İftar vakti"
    /// Expanded / kilit ekranı stale tek satır.
    static let expandedStale = "İftar vakti · Hayırlı iftarlar"
}

/// Kilit ekranı / bildirim gövdesi. Ayrı bir görünüm: `ImageRenderer` ile ekran görüntüsü
/// alınıp yerleşim doğrulanabilsin diye widget'tan bağımsız (Shared'de).
struct IftarLockScreenView: View {
    let dayNumber: Int
    let placeName: String
    let iftar: Date
    var isStale: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "sunset.fill")
                .font(.system(size: 30))
                .foregroundStyle(Color(red: 0.85, green: 0.72, blue: 0.40))
            VStack(alignment: .leading, spacing: 2) {
                Text(IftarActivityText.title(isStale: isStale))
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                Text(IftarActivityText.subtitle(isStale: isStale, dayNumber: dayNumber, placeName: placeName))
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 8)
            if isStale {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(Color(red: 0.85, green: 0.72, blue: 0.40))
            } else {
                Text(timerInterval: Date.now...max(iftar, Date.now.addingTimeInterval(1)), countsDown: true)
                    .font(.system(size: 32, weight: .bold, design: .rounded).monospacedDigit())
                    .multilineTextAlignment(.trailing)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .layoutPriority(1)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
    }
}
#endif
