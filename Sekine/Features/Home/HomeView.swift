import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: PrayerTimeStore
    @EnvironmentObject private var iap: Store
    @EnvironmentObject private var adhan: AdhanPlayer

    @State private var showPaywall = false
    @State private var shareImage: UIImage?

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    header
                    if store.today != nil || fixtureActive {
                        // Ramazan kartı ve sonraki-vakit kartı TEK zaman çizelgesinden beslenir.
                        TimelineView(.periodic(from: .now, by: 1)) { context in
                            let now = RamadanInfo.displayNow(context.date)
                            VStack(spacing: 20) {
                                if let schedule = ramadanSchedule {
                                    RamadanCard(schedule: schedule, now: now)
                                }
                                nextPrayerCard(now: now)
                            }
                        }
                        todayList
                    } else if store.isLoading {
                        ProgressView("Vakitler yükleniyor…")
                            .padding(.top, 60)
                    } else {
                        emptyState
                    }
                    if let error = store.errorMessage {
                        Text(error)
                            .font(SekineFont.caption(settings.fontScale))
                            .foregroundStyle(Palette.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    shareButton
                    adhanButton
                }
                .padding()
            }
            .refreshable {
                if let loc = settings.location {
                    await store.refresh(location: loc, settings: settings)
                }
            }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .task(id: store.today?.dayStart) { renderShareImage() }
        .onAppear {
            #if DEBUG
            // Ekran doğrulaması: kartı diske yazar (bkz. docs/decisions.md 2026-09-24).
            if ProcessInfo.processInfo.arguments.contains("-uiTestExportShareCard") {
                renderShareImage()
                if let data = shareImage?.pngData() {
                    try? data.write(to: FileManager.default.temporaryDirectory
                        .appendingPathComponent("sekine-share-card.png"))
                }
            }
            #endif
        }
    }

    /// Bugünün vakit kartı: ücretsiz, her zaman filigranlı (organik büyüme).
    @ViewBuilder private var shareButton: some View {
        if let shareImage {
            ShareLink(
                item: Image(uiImage: shareImage),
                message: Text(ShareCopy.message("Bugünün namaz vakitleri")),
                preview: SharePreview("Bugünün vakitleri", image: Image(uiImage: shareImage))
            ) {
                Label("Bugünün vakitlerini paylaş", systemImage: "square.and.arrow.up")
                    .font(SekineFont.row(settings.fontScale))
                    .foregroundStyle(Palette.accent)
            }
        }
    }

    private func renderShareImage() {
        guard let schedule = ramadanSchedule,
              let day = schedule.day(containing: RamadanInfo.displayNow()) else { shareImage = nil; return }
        shareImage = ShareCardRenderer.image(
            placeName: settings.location?.name ?? schedule.placeName,
            day: day, timeZone: schedule.timeZone)
    }

    /// Ana ekranın planı (Ramazan kartı, sonraki vakit, liste aynı plandan). Release'de
    /// `store.schedule`'un kendisi. DEBUG'da `-uiTestRamadan` ile tüm günler Ramazan'mış gibi
    /// işaretlenir (ekran doğrulaması için; gerçek veride hicri ay 9 gerekir).
    private var ramadanSchedule: PrayerSchedule? {
        #if DEBUG
        if let fixture = RamadanFixture.schedule { return fixture }
        #endif
        guard let schedule = store.schedule else { return nil }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-uiTestRamadan") {
            return schedule.forcingRamadanForUITest()
        }
        #endif
        return schedule
    }

    /// DEBUG `-uiTestRamadanFixture`: plan 2027'de olduğundan `store.today` (gerçek tarih) nil
    /// kalır; Ramazan kartı yine de çizilsin.
    private var fixtureActive: Bool {
        #if DEBUG
        return RamadanFixture.isActive
        #else
        return false
        #endif
    }

    private var header: some View {
        VStack(spacing: 4) {
            if let name = settings.location?.name {
                Label(name, systemImage: "mappin.circle.fill")
                    .font(SekineFont.row(settings.fontScale))
                    .foregroundStyle(Palette.accent)
            }
            Text(Self.dateString(RamadanInfo.displayNow(), in: planTimeZone))
                .font(SekineFont.caption(settings.fontScale))
                .foregroundStyle(Palette.textSecondary)
            // Ramazan kartıyla AYNI plandan (DEBUG zorlamasında da tutarlı görünsün).
            if let hicri = ramadanSchedule?.day(containing: RamadanInfo.displayNow())?.hicriDate ?? store.today?.hicriDate {
                Text(hicri)
                    .font(SekineFont.caption(settings.fontScale))
                    .foregroundStyle(Palette.textSecondary.opacity(0.8))
            }
        }
        .padding(.top, 8)
    }

    /// Tam ezan çal (premium). Ezan ses dosyası bundle'da yoksa hiç gösterilmez.
    @ViewBuilder private var adhanButton: some View {
        if AdhanPlayer.isAvailable {
            Button {
                if iap.isPremium {
                    if adhan.isPlaying { adhan.stop() } else { adhan.play() }
                } else {
                    showPaywall = true
                }
            } label: {
                Label(adhan.isPlaying ? "Ezanı Durdur" : "Ezanı Çal",
                      systemImage: adhan.isPlaying ? "stop.circle.fill" : "play.circle.fill")
                    .font(SekineFont.row(settings.fontScale))
                    .foregroundStyle(iap.isPremium ? Palette.accent : Palette.gold)
            }
            .padding(.top, 4)
        }
    }

    // MARK: Sonraki vakit + canlı geri sayım
    /// Ramazan kartı aynı anı (iftar = Akşam, sahur sonu = İmsak) sayıyorsa büyük geri sayım
    /// orada kalır; bu kart tek satırlık sade bir "sonraki vakit" bilgisine iner (çift sayaç yok).
    @ViewBuilder
    private func nextPrayerCard(now: Date) -> some View {
        let next = ramadanSchedule?.nextTime(after: now)
        let ramadan = ramadanSchedule.flatMap { RamadanInfo.current(schedule: $0, now: now) }
        if let next, RamadanInfo.sharesCountdownTarget(ramadan, nextPrayerDate: next.date) {
            compactNextPrayer(next, ramadanPhase: ramadan?.phase)
        } else {
            fullNextPrayer(next, now: now)
        }
    }

    private func fullNextPrayer(_ next: PrayerTime?, now: Date) -> some View {
        VStack(spacing: 10) {
            Text("SONRAKİ VAKİT")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .tracking(2)
                .foregroundStyle(Palette.textSecondary)
            if let next {
                HStack(spacing: 10) {
                    Image(systemName: next.prayer.systemImage)
                    Text(next.prayer.displayName)
                }
                .font(SekineFont.hugeTime(settings.fontScale))
                .foregroundStyle(Palette.textPrimary)

                Text(hm(next.date))
                    .font(SekineFont.row(settings.fontScale))
                    .foregroundStyle(Palette.accent)

                Text(CountdownFormatter.string(from: now, to: next.date))
                    .font(SekineFont.countdown(settings.fontScale))
                    .foregroundStyle(Palette.textPrimary)
                    .contentTransition(.numericText())
                Text("kaldı")
                    .font(SekineFont.caption(settings.fontScale))
                    .foregroundStyle(Palette.textSecondary)
            } else {
                Text("Bugünün vakitleri tamamlandı.")
                    .font(SekineFont.row(settings.fontScale))
                    .foregroundStyle(Palette.textSecondary)
                    .padding(.vertical, 20)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 16)
        .sekineCard(active: true)
    }

    /// Sayaçsız sonraki vakit: geri sayım hemen üstteki Ramazan kartında.
    private func compactNextPrayer(_ next: PrayerTime, ramadanPhase: RamadanInfo.Phase?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: next.prayer.systemImage)
                .foregroundStyle(Palette.accent)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text("SONRAKİ VAKİT")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .tracking(1.5)
                    .foregroundStyle(Palette.textSecondary)
                Text(next.prayer.displayName)
                    .font(SekineFont.row(settings.fontScale).weight(.semibold))
                    .foregroundStyle(Palette.textPrimary)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(hm(next.date))
                    .font(SekineFont.row(settings.fontScale).monospacedDigit().weight(.bold))
                    .foregroundStyle(Palette.accent)
                Text(ramadanPhase == .untilIftar ? "İftar vakti" : "Sahur sonu")
                    .font(SekineFont.caption(settings.fontScale))
                    .foregroundStyle(Palette.textSecondary)
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .sekineCard(active: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Bugünün tüm vakitleri
    private var todayList: some View {
        let now = RamadanInfo.displayNow()
        let schedule = ramadanSchedule
        let today = schedule?.day(containing: now)
        let current = schedule?.currentTime(at: now)
        let next = schedule?.nextTime(after: now)
        return VStack(spacing: 0) {
            ForEach(Prayer.ordered) { prayer in
                if let time = today?.time(for: prayer) {
                    let isNext = next?.prayer == prayer &&
                        planCalendar.isDate(next?.date ?? .distantPast, inSameDayAs: now)
                    // Güneş doğduktan sonra içinde bulunulan bir namaz vakti yoktur (Güneş
                    // namaz vakti değil): o aralıkta yalnızca sıradaki vakit (Öğle) vurgulanır.
                    let isCurrent = current?.prayer == prayer && prayer.isNotifiable &&
                        planCalendar.isDate(current?.date ?? .distantPast, inSameDayAs: now)
                    HStack {
                        Image(systemName: prayer.systemImage)
                            .foregroundStyle(isNext ? Palette.accent : Palette.textSecondary)
                            .frame(width: 30)
                        Text(prayer.displayName)
                            .font(SekineFont.row(settings.fontScale))
                            .foregroundStyle(Palette.textPrimary)
                        Spacer()
                        Text(hm(time))
                            .font(SekineFont.row(settings.fontScale).monospacedDigit())
                            .foregroundStyle(isNext ? Palette.accent : Palette.textPrimary)
                    }
                    .fontWeight(isNext ? .bold : .regular)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 16)
                    .background(isCurrent ? Palette.cardActive : Color.clear)

                    if prayer != Prayer.ordered.last {
                        Divider().background(Palette.separator).padding(.leading, 60)
                    }
                }
            }
        }
        .sekineCard()
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "moon.stars")
                .font(.system(size: 48))
                .foregroundStyle(Palette.textSecondary)
            Text("Vakitler henüz yüklenmedi.")
                .font(SekineFont.row(settings.fontScale))
                .foregroundStyle(Palette.textSecondary)
            Button("Yenile") {
                if let loc = settings.location {
                    Task { await store.refresh(location: loc, settings: settings) }
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            .padding(.horizontal, 60)
        }
        .padding(.top, 60)
    }

    // MARK: Formatters
    /// Saat/tarih metinleri konumun (planın) saat diliminde — cihazınkinde değil. Widget,
    /// aylık tablo ve paylaşım kartıyla aynı kural: İstanbul'daki cihazda Berlin seçiliyse
    /// Berlin'in yerel vakitleri gösterilir.
    private var planTimeZone: TimeZone { ramadanSchedule?.timeZone ?? .current }
    private var planCalendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = planTimeZone
        return cal
    }
    private func hm(_ date: Date) -> String { RamadanInfo.timeString(date, in: planTimeZone) }

    static func dateString(_ date: Date, in timeZone: TimeZone) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "tr_TR")
        f.timeZone = timeZone
        f.dateFormat = "d MMMM EEEE"
        return f.string(from: date)
    }
}

/// Geri sayım metni: "2 sa 14 dk 30 sn" — yaşlı kullanıcı için açık.
enum CountdownFormatter {
    static func string(from now: Date, to target: Date) -> String {
        let total = max(0, Int(target.timeIntervalSince(now)))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 { return String(format: "%d sa %02d dk", h, m) }
        if m > 0 { return String(format: "%d dk %02d sn", m, s) }
        return String(format: "%d sn", s)
    }
}
