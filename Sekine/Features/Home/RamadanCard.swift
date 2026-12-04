import SwiftUI
import StoreKit

/// Ramazan modu kartı: Ramazan'da sahur/iftar geri sayımı, Ramazan öncesi (yüklü
/// ~32 günlük pencere içinde) "Ramazan'a N gün kaldı" bandı. Hesap tamamen
/// `RamadanInfo`'da (saf, test edilmiş); bu görünüm yalnızca sunum. Ramazan değilse
/// ya da hicri veri yoksa hiçbir şey çizmez.
struct RamadanCard: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var fasting: FastingTracker
    @Environment(\.requestReview) private var requestReview
    let schedule: PrayerSchedule
    /// HomeView'ın tek paylaşılan zaman çizelgesinden gelir (`RamadanInfo.displayNow` uygulanmış);
    /// "sonraki vakit" kartıyla iftar/imsak anında bir tik bile ayrışmasın diye.
    let now: Date

    var body: some View {
        let fastingDay = RamadanInfo.fastingDay(schedule: schedule, now: now)
        if let info = RamadanInfo.current(schedule: schedule, now: now) {
            activeCard(info, fastingDay: fastingDay, now: now)
        } else if fastingDay != nil || RamadanInfo.isLastFastCompleted(schedule: schedule, now: now) {
            // Sayaç yok (ör. 1 Şevval akşamı) ama oruç satırı/son-oruç metni var.
            fastingOnlyCard(fastingDay: fastingDay, now: now)
        } else if let days = RamadanInfo.daysUntilStart(schedule: schedule, now: now) {
            countdownBanner(days: days)
        }
    }

    private func activeCard(_ info: RamadanInfo, fastingDay: Int?, now: Date) -> some View {
        VStack(spacing: 8) {
            // Akşam fazında dayNumber YARINKİ oruç günüdür → başlık bunu açıkça söyler.
            Text(info.isEveningOfPreviousDay
                 ? "RAMAZAN · \(info.dayNumber). GÜNÜN SAHURU"
                 : "RAMAZAN · \(info.dayNumber). GÜN")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .tracking(2)
                .foregroundStyle(Palette.gold)
            Text(info.phase == .untilIftar ? "İftara kalan süre" : "İmsağa (sahur sonu) kalan süre")
                .font(SekineFont.caption(settings.fontScale))
                .foregroundStyle(Palette.textSecondary)
            Text(CountdownFormatter.string(from: now, to: info.target))
                .font(SekineFont.countdown(settings.fontScale))
                .foregroundStyle(Palette.textPrimary)
                .contentTransition(.numericText())
            Label(RamadanInfo.timeString(info.target, in: schedule.timeZone),
                  systemImage: info.phase == .untilIftar ? "sunset.fill" : "moon.stars.fill")
                .font(SekineFont.row(settings.fontScale))
                .foregroundStyle(Palette.accent)
            if let fastingDay { fastingRow(fastingDay: fastingDay, now: now) }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .sekineCard()
        .accessibilityElement(children: .combine)
    }

    private func fastingOnlyCard(fastingDay: Int?, now: Date) -> some View {
        VStack(spacing: 8) {
            if RamadanInfo.isLastFastCompleted(schedule: schedule, now: now) {
                Text("Ramazan'ın son orucu tamamlandı.")
                    .font(SekineFont.row(settings.fontScale))
                    .foregroundStyle(Palette.gold)
            }
            if let fastingDay { fastingRow(fastingDay: fastingDay, now: now) }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 16)
        .sekineCard()
        .accessibilityElement(children: .combine)
    }

    /// "Bugün oruç tuttum" işareti + bu Ramazan'daki toplam. Gün, konumun saat diliminde;
    /// buton/toplam/payda hepsi `RamadanInfo.fastingDay` ve BUGÜNÜN anahtarıyla (akşam
    /// fazındaki yarın numarasıyla değil).
    private func fastingRow(fastingDay: Int, now: Date) -> some View {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = schedule.timeZone
        let fasted = fasting.isFasted(now, calendar: cal)
        let total = fasting.fastedCount(today: now, dayNumber: fastingDay, calendar: cal)
        return VStack(spacing: 4) {
            Button {
                fasting.toggle(now, calendar: cal)
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                // Oruç günü işaretlendi (geri alma değil): olumlu an → puan politikası (ReviewPrompt).
                if fasting.isFasted(now, calendar: cal) {
                    Task {
                        await ReviewPrompt.askAfterPositiveMoment(
                            settings: settings, requestReview: requestReview,
                            stillPositive: { fasting.isFasted(now, calendar: cal) })
                    }
                }
            } label: {
                // İşaretli durumu ikon taşır (checkmark.circle.fill); metne ayrıca ✓ eklenmez.
                Label("Bugün oruç tuttum",
                      systemImage: fasted ? "checkmark.circle.fill" : "circle")
                    .font(SekineFont.caption(settings.fontScale))
            }
            .buttonStyle(.bordered)
            .tint(Palette.gold)
            .accessibilityAddTraits(fasted ? .isSelected : [])
            Text("Bu Ramazan: \(total) / \(fastingDay) gün")
                .font(.footnote)
                .foregroundStyle(Palette.textSecondary)
        }
        .padding(.top, 6)
    }

    private func countdownBanner(days: Int) -> some View {
        Label("Ramazan'a \(days) gün kaldı", systemImage: "moon.stars.fill")
            .font(SekineFont.row(settings.fontScale))
            .foregroundStyle(Palette.gold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .sekineCard()
    }
}
