import WidgetKit
import SwiftUI

// MARK: - Timeline

struct SekineComplicationEntry: TimelineEntry {
    let date: Date
    let nextPrayer: Prayer?
    let nextDate: Date?
    /// Planın saat dilimi (saat metinleri cihazın değil, konumun saatiyle gösterilir).
    var timeZone: TimeZone = .current
    /// DEBUG mağaza görseli ofseti (bkz. `DebugClock`); Release'te her zaman 0.
    var clockOffset: TimeInterval = 0

    /// Geri sayım hedefi gerçek saate göre: ofset varsa aynı kalan süreyi gösterir.
    func timerTarget(_ d: Date) -> Date { d.addingTimeInterval(-clockOffset) }
}

private var complicationClockOffset: TimeInterval {
    #if DEBUG
    return DebugClock.offset
    #else
    return 0
    #endif
}

struct SekineComplicationProvider: TimelineProvider {
    func placeholder(in context: Context) -> SekineComplicationEntry {
        SekineComplicationEntry(date: .now, nextPrayer: .dhuhr, nextDate: Date().addingTimeInterval(3600))
    }

    func getSnapshot(in context: Context, completion: @escaping (SekineComplicationEntry) -> Void) {
        completion(makeEntry(at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SekineComplicationEntry>) -> Void) {
        let now = Date()
        var entries: [SekineComplicationEntry] = [makeEntry(at: now)]

        // Sonraki birkaç vakit sınırında yeni entry (next-prayer güncellensin).
        if let schedule = PrayerCache.load() {
            let offset = complicationClockOffset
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

    private func makeEntry(at date: Date) -> SekineComplicationEntry {
        // Watch-lokal cache: SekineWatch'ın kendi ağ isteğiyle doldurduğu App Group
        // container'ı — iPhone'un cache'i ile senkron DEĞİL (bkz. plan §1).
        guard let schedule = PrayerCache.load() else {
            return SekineComplicationEntry(date: date, nextPrayer: nil, nextDate: nil)
        }
        let offset = complicationClockOffset
        let next = schedule.nextTime(after: date.addingTimeInterval(offset))
        return SekineComplicationEntry(date: date, nextPrayer: next?.prayer, nextDate: next?.date,
                                        timeZone: schedule.timeZone, clockOffset: offset)
    }
}

// MARK: - Views

struct SekineComplicationView: View {
    @Environment(\.widgetFamily) private var family
    var entry: SekineComplicationEntry

    var body: some View {
        switch family {
        case .accessoryRectangular: rectangular
        case .accessoryInline: inline
        case .accessoryCorner: corner
        default: circular
        }
    }

    private var circular: some View {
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

    private var rectangular: some View {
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
                Text("Sekine'yi açın").font(.caption).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var inline: some View {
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

    /// Infograph tarzı watch yüzlerindeki köşe komplikasyonu — kısa metin + ikon.
    private var corner: some View {
        Image(systemName: entry.nextPrayer?.systemImage ?? "moon.stars.fill")
            .widgetLabel {
                if let d = entry.nextDate {
                    Text(hm(d))
                } else {
                    Text("--:--")
                }
            }
    }

    private func hm(_ date: Date) -> String {
        WidgetTimeSupport.hm(date, in: entry.timeZone)
    }
}

// MARK: - Widget

struct SekineComplication: Widget {
    let kind = "SekineComplication"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SekineComplicationProvider()) { entry in
            SekineComplicationView(entry: entry)
        }
        .configurationDisplayName("Sekine")
        .description("Sıradaki namaz vakti.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline, .accessoryCorner])
    }
}

@main
struct SekineWatchComplicationsBundle: WidgetBundle {
    var body: some Widget {
        SekineComplication()
        RamadanComplication()
    }
}
