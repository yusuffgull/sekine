import ActivityKit
import SwiftUI
import WidgetKit

/// Ramazan iftar sayacı Live Activity'si (kilit ekranı + Dynamic Island).
/// Not: sistem çerçevesi bu ortamda görülemedi; yerleşim `IftarLockScreenView`
/// üzerinden ImageRenderer ile doğrulandı, Dynamic Island cihazda gözle kontrol edilmeli.
struct IftarLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IftarActivityAttributes.self) { context in
            IftarLockScreenView(
                dayNumber: context.state.dayNumber,
                placeName: context.state.placeName,
                iftar: context.state.iftar,
                isStale: context.isStale)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "sunset.fill").font(.title2)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if context.isStale {
                        Text(IftarActivityText.compactStale)
                            .frame(maxWidth: 90, alignment: .trailing)
                    } else {
                        Text(timerInterval: Date.now...max(context.state.iftar, Date.now.addingTimeInterval(1)),
                             countsDown: true)
                            .monospacedDigit()
                            .frame(maxWidth: 90, alignment: .trailing)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.isStale
                         ? IftarActivityText.expandedStale
                         : context.state.dayNumber > 0
                            ? "İftara kalan · Ramazan \(context.state.dayNumber). gün"
                            : "İftara kalan")
                        .font(.footnote)
                }
            } compactLeading: {
                Image(systemName: "sunset.fill")
            } compactTrailing: {
                if context.isStale {
                    // Yalnız ikon değil: sığdığı kadar metin.
                    Text("İftar").font(.caption2.weight(.semibold))
                } else {
                    Text(timerInterval: Date.now...max(context.state.iftar, Date.now.addingTimeInterval(1)),
                         countsDown: true)
                        .monospacedDigit()
                        .frame(maxWidth: 52)
                }
            } minimal: {
                if context.isStale {
                    Text("İftar").font(.system(size: 9, weight: .semibold)).minimumScaleFactor(0.5)
                } else {
                    Image(systemName: "sunset.fill")
                }
            }
        }
    }
}
