import SwiftUI

/// Kaza namazı takibi. Ücretsiz: sayaçlar + seri. Premium: geçmiş istatistik.
/// Tamamen yerel — hiçbir veri cihaz dışına çıkmaz (bkz. `KazaTracker`).
struct KazaView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var kaza: KazaTracker
    @EnvironmentObject private var store: Store

    @State private var showPaywall = false
    @State private var editingItem: KazaItem?
    @State private var editText = ""

    var body: some View {
        List {
            if kaza.currentStreak > 0 {
                streakBanner
            }
            Section {
                ForEach(KazaTracker.items) { item in
                    row(for: item)
                }
            } header: {
                Text("Kalan Kaza")
            } footer: {
                Text("Sayıyı düzenlemek için üzerine dokunun. \"Kıldım\" her kayıtta borcu 1 azaltır ve seriye işler.")
            }

            if store.isPremium {
                statsSection
            } else {
                Section {
                    Button { showPaywall = true } label: {
                        Label("Geçmiş istatistik (Premium)", systemImage: "chart.bar.fill")
                            .foregroundStyle(Palette.gold)
                    }
                }
            }
        }
        // Uygulamanın diğer ekranları gibi marka zemini (sistem grisi değil).
        .scrollContentBackground(.hidden)
        .background(Palette.background.ignoresSafeArea())
        .navigationTitle("Kaza Takibi")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .alert(
            editingItem?.displayName ?? "",
            isPresented: Binding(
                get: { editingItem != nil },
                set: { if !$0 { editingItem = nil } }
            )
        ) {
            TextField("Kalan sayı", text: $editText)
                .keyboardType(.numberPad)
            Button("İptal", role: .cancel) { editingItem = nil }
            Button("Kaydet") {
                if let item = editingItem, let value = Int(editText) {
                    kaza.setRemaining(item, to: value)
                }
                editingItem = nil
            }
        } message: {
            Text("Bu namaz için kalan kaza sayısını girin.")
        }
    }

    private var streakBanner: some View {
        Section {
            Label("\(kaza.currentStreak) günlük seri", systemImage: "flame.fill")
                .font(SekineFont.row(settings.fontScale))
                .foregroundStyle(Palette.accent)
        }
    }

    private func row(for item: KazaItem) -> some View {
        HStack {
            Image(systemName: item.systemImage)
                .foregroundStyle(Palette.accent)
                .frame(width: 26)
            Text(item.displayName)
                .foregroundStyle(Palette.textPrimary)
                // Ayırıcı her satırda namaz adından başlasın (sun.min.fill gibi dar ikonlarda
                // sistem tahmini satırı tam genişliğe çekiyordu).
                .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
            Spacer()
            Button {
                editingItem = item
                editText = String(kaza.remaining(for: item))
            } label: {
                Text("\(kaza.remaining(for: item))")
                    .font(.system(size: 20, weight: .semibold, design: .rounded).monospacedDigit())
                    .foregroundStyle(Palette.textPrimary)
                    .frame(minWidth: 36)
            }
            .buttonStyle(.plain)
            Button {
                kaza.logCompletion(item)
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            } label: {
                Text("Kıldım")
                    .font(.footnote.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(Palette.accent)
            .disabled(kaza.remaining(for: item) == 0)
        }
        .padding(.vertical, 2)
    }

    private var statsSection: some View {
        Section {
            statRow("Bu hafta", kaza.completions(inLast: 7))
            statRow("Bu ay", kaza.completions(inLast: 30))
            statRow("Toplam kayıtlı", kaza.completions(inLast: 36500))
        } header: {
            Text("İstatistik")
        }
    }

    private func statRow(_ title: String, _ count: Int) -> some View {
        HStack {
            Text(title).foregroundStyle(Palette.textPrimary)
            Spacer()
            Text("\(count)").foregroundStyle(Palette.textSecondary).monospacedDigit()
        }
    }
}
