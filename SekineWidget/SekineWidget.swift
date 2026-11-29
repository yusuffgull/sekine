import WidgetKit
import SwiftUI

// MARK: - Timeline

struct SekineEntry: TimelineEntry {
    let date: Date
    let placeName: String?
    let nextPrayer: Prayer?
    let nextDate: Date?
    let todayTimes: [PrayerTime]
    /// Planın saat dilimi (saat metinleri cihazın değil, konumun saatiyle gösterilir).
    var timeZone: TimeZone = .current
    /// DEBUG mağaza görseli ofseti (bkz. `DebugClock`); Release'te her zaman 0.
    var clockOffset: TimeInterval = 0

    /// Geri sayım hedefi gerçek saate göre: ofset varsa aynı kalan süreyi gösterir.
    func timerTarget(_ d: Date) -> Date { d.addingTimeInterval(-clockOffset) }
}

private var widgetClockOffset: TimeInterval {
    #if DEBUG
    return DebugClock.offset
    #else
    return 0
    #endif
}

struct SekineProvider: TimelineProvider {
    func placeholder(in context: Context) -> SekineEntry {
        SekineEntry(date: Date(), placeName: "İstanbul", nextPrayer: .dhuhr,
                    nextDate: Date().addingTimeInterval(3600), todayTimes: [])
    }

    func getSnapshot(in context: Context, completion: @escaping (SekineEntry) -> Void) {
        completion(makeEntry(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SekineEntry>) -> Void) {
        let now = Date()
        var entries: [SekineEntry] = [makeEntry(at: now)]

        // Sonraki birkaç vakit sınırında yeni entry (next-prayer güncellensin).
        if let schedule = PrayerCache.load() {
            let offset = widgetClockOffset
            let upcoming = schedule.days.flatMap(\.times)
                .filter { $0.date > now.addingTimeInterval(offset) }
                .sorted { $0.date < $1.date }
                .prefix(6)
            for t in upcoming {
                entries.append(makeEntry(at: t.date.addingTimeInterval(1 - offset)))
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func makeEntry(at date: Date) -> SekineEntry {
        guard let schedule = PrayerCache.load() else {
            return SekineEntry(date: date, placeName: nil, nextPrayer: nil,
                               nextDate: nil, todayTimes: [])
        }
        let offset = widgetClockOffset
        let logical = date.addingTimeInterval(offset)
        let next = schedule.nextTime(after: logical)
        let today = schedule.day(containing: logical)?.times ?? []
        return SekineEntry(date: date, placeName: schedule.placeName,
                           nextPrayer: next?.prayer, nextDate: next?.date, todayTimes: today,
                           timeZone: schedule.timeZone, clockOffset: offset)
    }
}

// MARK: - Views

struct SekineWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: SekineEntry

    /// Premium: seçili renk temasının accent'i; değilse varsayılan Zümrüt. (Premium perk.)
    private var accentColor: Color {
        let defaults = UserDefaults(suiteName: AppGroup.identifier) ?? .standard
        let theme = defaults.bool(forKey: "settings.isPremium") ? ColorTheme.current : .zumrut
        return Color(UIColor { trait in
            Self.uiColor(trait.userInterfaceStyle == .dark ? theme.accent.1 : theme.accent.0)
        })
    }

    private static func uiColor(_ v: UInt) -> UIColor {
        UIColor(red: CGFloat((v >> 16) & 0xFF) / 255,
                green: CGFloat((v >> 8) & 0xFF) / 255,
                blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }

    var body: some View {
        switch family {
        case .systemSmall: small
        case .accessoryCircular: accessoryCircular
        case .accessoryRectangular: accessoryRectangular
        case .accessoryInline: accessoryInline
        default: medium
        }
    }

    // MARK: Kilit ekranı / StandBy (accessory) görünümleri

    private var accessoryInline: some View {
        // Saat yanında tek satır: "İkindi 17:03"
        Label {
            if let name = entry.nextPrayer?.displayName, let d = entry.nextDate {
                Text("\(name) \(hm(d))")
            } else {
                Text("Namaz vakti")
            }
        } icon: {
            Image(systemName: entry.nextPrayer?.systemImage ?? "moon.stars.fill")
        }
    }

    private var accessoryCircular: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 1) {
                Image(systemName: entry.nextPrayer?.systemImage ?? "moon.stars.fill")
                    .font(.system(size: 13))
                if let d = entry.nextDate {
                    Text(hm(d)).font(.system(size: 13, weight: .semibold).monospacedDigit())
                }
            }
        }
        .widgetAccentable()
    }

    private var accessoryRectangular: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let name = entry.nextPrayer?.displayName, let d = entry.nextDate {
                Label(name, systemImage: entry.nextPrayer?.systemImage ?? "moon.stars.fill")
                    .font(.headline)
                    .widgetAccentable()
                HStack(spacing: 6) {
                    Text(hm(d)).font(.subheadline.bold().monospacedDigit())
                    Text(entry.timerTarget(d), style: .timer)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("Namaz vakti").font(.headline)
                Text("Konum seçin").font(.caption).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func hm(_ date: Date) -> String {
        WidgetTimeSupport.hm(date, in: entry.timeZone)
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let name = entry.nextPrayer?.displayName {
                Label(name, systemImage: entry.nextPrayer?.systemImage ?? "moon")
                    .font(.caption.bold())
                    .foregroundStyle(accentColor)
            }
            if let d = entry.nextDate {
                Text(hm(d)).font(.title2.bold())
                Text(entry.timerTarget(d), style: .timer).font(.caption).foregroundStyle(.secondary)
            } else {
                Text("Vakit yok").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if let p = entry.placeName {
                Text(p).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var medium: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("SONRAKİ").font(.caption2.bold()).foregroundStyle(.secondary)
                if let name = entry.nextPrayer?.displayName, let d = entry.nextDate {
                    Text(name).font(.headline).foregroundStyle(accentColor)
                    Text(hm(d)).font(.title.bold())
                    Text(entry.timerTarget(d), style: .timer).font(.caption).foregroundStyle(.secondary)
                } else {
                    Text("Vakit yok").foregroundStyle(.secondary)
                }
                Spacer()
            }
            Divider()
            VStack(alignment: .leading, spacing: 3) {
                ForEach(entry.todayTimes.filter { $0.prayer != .sunrise }) { t in
                    HStack {
                        Text(t.prayer.displayName).font(.caption2)
                        Spacer()
                        Text(hm(t.date)).font(.caption2.monospacedDigit().bold())
                    }
                }
            }
        }
    }
}

// MARK: - Widget

struct SekineWidget: Widget {
    let kind = "SekineWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SekineProvider()) { entry in
            SekineWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Namaz Vakti")
        .description("Sonraki vakit ve geri sayım.")
        .supportedFamilies([
            .systemSmall, .systemMedium,
            .accessoryCircular, .accessoryRectangular, .accessoryInline
        ])
    }
}

@main
struct SekineWidgetBundle: WidgetBundle {
    var body: some Widget {
        SekineWidget()
        RamadanWidget()
        IftarLiveActivity()
    }
}
