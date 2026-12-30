import SwiftUI
import Combine

/// Onglet الرئيسية / Accueil, premier onglet : nom de l'application,
/// dates hijri et grégorienne, mosquée Guyancourt, prochaine prière
/// avec compte à rebours, horaires du jour en résumé, accès rapides
/// aux sections, hadith du jour. Réutilise PrayerService et LocalData.
struct HomeView: View {
    @Binding var selectedTab: Int
    @StateObject private var service = PrayerService()
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @AppStorage("city") private var city = "Guyancourt"
    @AppStorage("country") private var country = "France"
    @AppStorage("methodId") private var methodId = 12

    @State private var now = Date()
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var dailyHadith: Hadith {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return LocalData.hadiths[day % LocalData.hadiths.count]
    }

    private var gregorianDate: String {
        let formatter = DateFormatter()
        formatter.locale = L.language.locale
        formatter.dateStyle = .full
        return formatter.string(from: now)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.isTV ? 36 : 20) {
                    headerCard
                    nextPrayerCard
                    todayCard
                    quickAccess
                    dailyHadithCard
                }
                .padding(Theme.isTV ? 60 : 20)
            }
            .islamicScreen()
            .navigationTitle(L.t("الرئيسية", "Accueil"))
        }
        .task {
            if service.prayers.isEmpty {
                await service.loadDefault(city: city, country: country, methodId: methodId)
            }
        }
        .onReceive(ticker) { now = $0 }
        .onChange(of: appLanguage) { _ in
            Task { await service.loadDefault(city: city, country: country, methodId: methodId) }
        }
        .onReceive(NotificationCenter.default.publisher(
            for: .prayerSettingsChanged)) { _ in
            Task { await service.loadDefault(city: city, country: country, methodId: methodId) }
        }
    }

    private var headerCard: some View {
        VStack(spacing: 10) {
            DomeHeader()
            Text(L.t("الأذان والقرآن الكريم", "L'Adhan et le Saint Coran"))
                .font(Theme.titleFont)
                .foregroundStyle(Theme.accent)
                .multilineTextAlignment(.center)
            Text(service.placeName.isEmpty
                 ? L.t("مسجد Guyancourt UMG", "Mosquée Guyancourt UMG")
                 : service.placeName)
                .font(Theme.bodyFont.bold())
            if !service.hijriDate.isEmpty {
                Text(service.hijriDate)
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.gold)
            }
            Text(gregorianDate)
                .font(Theme.bodyFont)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private var nextPrayerCard: some View {
        VStack(spacing: 10) {
            if service.isLoading && service.prayers.isEmpty {
                ProgressView(L.t("جارٍ جلب المواقيت…", "Chargement des horaires…"))
                    .font(Theme.bodyFont)
            } else if let next = service.nextPrayer(from: now) {
                Text(L.t("الصلاة القادمة", "Prochaine prière"))
                    .font(Theme.bodyFont.bold())
                    .foregroundStyle(Theme.gold)
                Text("\(next.name)  \(next.timeString)")
                    .font(Theme.isTV ? .system(size: 56, weight: .bold) : .largeTitle.bold())
                    .monospacedDigit()
                Text(L.t("متبقٍ \(countdown(to: next))",
                         "Dans \(countdown(to: next))"))
                    .font(Theme.isTV ? .system(size: 64, weight: .bold, design: .rounded)
                                     : .system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.accent)
                    .monospacedDigit()
                if let iqama = next.iqamaString {
                    Text(L.t("الإقامة \(iqama)", "Iqama \(iqama)"))
                        .font(Theme.bodyFont)
                        .foregroundStyle(Theme.emerald)
                        .monospacedDigit()
                }
            } else if let error = service.errorMessage {
                Text(error)
                    .font(Theme.bodyFont)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private var todayCard: some View {
        VStack(spacing: 12) {
            Label(L.t("مواقيت اليوم", "Horaires du jour"), systemImage: "clock.fill")
                .font(Theme.bodyFont.bold())
                .foregroundStyle(Theme.accent)
                .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(service.prayers) { prayer in
                let isNext = service.nextPrayer(from: now)?.id == prayer.id
                HStack {
                    Text(prayer.name)
                        .fontWeight(isNext ? .bold : .regular)
                    Spacer()
                    if let iqama = prayer.iqamaString {
                        Text(L.t("الإقامة \(iqama)", "Iqama \(iqama)"))
                            .foregroundStyle(Theme.emerald)
                            .monospacedDigit()
                    }
                    Text(prayer.timeString)
                        .fontWeight(.bold)
                        .monospacedDigit()
                }
                .font(Theme.isTV ? .system(size: 36) : .title3)
                .padding(.vertical, 4)
                .foregroundStyle(isNext ? Theme.accent : Theme.inkOnCream)
            }
            if !service.jumuaTimes.isEmpty {
                HStack {
                    Text(L.t("صلاة الجمعة", "Prière du vendredi"))
                        .fontWeight(.bold)
                    Spacer()
                    Text(service.jumuaTimes.joined(separator: "  •  "))
                        .fontWeight(.bold)
                        .monospacedDigit()
                }
                .font(Theme.isTV ? .system(size: 36) : .title3)
                .foregroundStyle(Theme.gold)
            }
            Button {
                selectedTab = 1
            } label: {
                Label(L.t("كل المواقيت", "Tous les horaires"),
                      systemImage: "moon.stars.fill")
                    .font(Theme.bodyFont)
            }
            .buttonStyle(.bordered)
            .tint(Theme.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private var quickAccess: some View {
        VStack(spacing: 14) {
            Label(L.t("أقسام التطبيق", "Sections de l'application"),
                  systemImage: "square.grid.2x2.fill")
                .font(Theme.bodyFont.bold())
                .foregroundStyle(Theme.accent)
                .frame(maxWidth: .infinity, alignment: .leading)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                      spacing: 14) {
                quickButton(tab: 2, icon: "book.fill",
                            title: L.t("القرآن والتلاوة", "Coran et récitations"))
                quickButton(tab: 3, icon: "text.book.closed.fill",
                            title: L.t("الأحاديث", "Hadiths"))
                quickButton(tab: 4, icon: "hands.sparkles.fill",
                            title: L.t("الأذكار", "Adhkar"))
                quickButton(tab: 5, icon: "gearshape.fill",
                            title: L.t("الإعدادات", "Réglages"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private func quickButton(tab: Int, icon: String, title: String) -> some View {
        Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: Theme.isTV ? 52 : 32))
                    .foregroundStyle(Theme.gold)
                Text(title)
                    .font(Theme.bodyFont.bold())
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.isTV ? 32 : 18)
            .background(Theme.accent.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18)
                .stroke(Theme.gold.opacity(0.5), lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }

    private var dailyHadithCard: some View {
        VStack(spacing: 12) {
            Label(L.t("حديث اليوم", "Hadith du jour"), systemImage: "sun.max.fill")
                .font(Theme.bodyFont.bold())
                .foregroundStyle(Theme.gold)
            Text("«\(dailyHadith.text)»")
                .font(Theme.isTV ? .system(size: 40, weight: .medium)
                                 : .title3.weight(.medium))
                .lineSpacing(Theme.isTV ? 16 : 8)
                .multilineTextAlignment(.center)
                .environment(\.layoutDirection, .rightToLeft)
            Text("\(dailyHadith.narrator) - \(dailyHadith.source)")
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.emerald)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.isTV ? 44 : 22)
        .creamCard(cornerRadius: 24)
    }

    private func countdown(to prayer: PrayerTime) -> String {
        var target = prayer.date
        if target <= now {
            target = Calendar.current.date(byAdding: .day, value: 1, to: target) ?? target
        }
        let seconds = max(0, Int(target.timeIntervalSince(now)))
        return String(format: "%02d:%02d:%02d",
                      seconds / 3600, (seconds % 3600) / 60, seconds % 60)
    }
}
