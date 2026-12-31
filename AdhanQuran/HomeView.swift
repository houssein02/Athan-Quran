import SwiftUI
import Combine

/// Onglet الرئيسية / Accueil, premier onglet, dans le style de la photo
/// choisie par Hosit : fond vert émeraude très foncé, titre arabe
/// crème/doré, mosquée dorée, grande carte crème (date hijri,
/// Guyancourt, prochaine prière énorme, compte à rebours en 3 boîtes
/// vertes), lignes de prière vert foncé bord doré, accès rapides,
/// hadith du jour. Réutilise PrayerService et LocalData.
/// Indices onglets : 0 Accueil, 1 Prière, 2 Coran, 3 التلاوة Écoute,
/// 4 Hadiths, 5 Adhkar, 6 Réglages.
struct HomeView: View {
    @Binding var selectedTab: Int
    @AppStorage("moreDestination") private var moreDestination = 0
    @StateObject private var service = PrayerService()
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @AppStorage("city") private var city = "Guyancourt"
    @AppStorage("country") private var country = "France"
    @AppStorage("methodId") private var methodId = 12

    @State private var now = Date()
    @Namespace private var focusNamespace
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var dailyHadith: Hadith {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return LocalData.hadiths[day % LocalData.hadiths.count]
    }

    private var gregorianDate: String {
        let formatter = DateFormatter()
        formatter.locale = L.language.locale
        formatter.setLocalizedDateFormatFromTemplate("EEEEdMMMMyyyy")
        return formatter.string(from: now)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.isTV ? 36 : 20) {
                    IslamicHeader(titleAr: "Athan Pro",
                                  titleFr: "Athan Pro")
                    NextPrayerHeroCard(
                        placeName: service.placeName.isEmpty
                            ? L.t("مسجد Guyancourt UMG", "Mosquée Guyancourt UMG")
                            : service.placeName,
                        hijriDate: service.hijriDate,
                        gregorianDate: gregorianDate,
                        next: service.nextPrayer(from: now),
                        now: now,
                        isLoading: service.isLoading && service.prayers.isEmpty,
                        errorMessage: service.errorMessage)
                        .tvDefaultFocus(in: focusNamespace)
                    todaySection
                    quickAccess
                    dailyHadithCard
                }
                .padding(.horizontal, Theme.isTV ? 60 : 16)
                .padding(.vertical, Theme.isTV ? 40 : 16)
                .tvFocusScope(focusNamespace)
            }
            .islamicScreen()
            .navigationTitle(L.t("الرئيسية", "Accueil"))
            .inlineNavTitle()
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

    /// مواقيت الصلاة : lignes vert foncé bord doré comme la photo,
    /// prochaine prière surlignée, vendredi, source Mawaqit.
    private var todaySection: some View {
        VStack(spacing: Theme.isTV ? 20 : 12) {
            HStack(alignment: .bottom) {
                GoldSectionTitle(titleAr: "مواقيت الصلاة", titleFr: "Horaires de prière")
                Button {
                    selectedTab = 1
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                        Text(L.t("كل المواقيت", "Tous les horaires"))
                    }
                    .font(Theme.isTV ? .system(size: 30, weight: .semibold)
                                     : .subheadline.weight(.semibold))
                    .foregroundStyle(Theme.goldPale)
                    .padding(.horizontal, Theme.isTV ? 24 : 14)
                    .padding(.vertical, Theme.isTV ? 12 : 8)
                    .overlay(Capsule().stroke(Theme.gold.opacity(0.7), lineWidth: 1.2))
                }
                .buttonStyle(TVFocusButtonStyle())
            }
            ForEach(service.prayers) { prayer in
                PrayerRowView(
                    prayer: prayer,
                    isNext: service.nextPrayer(from: now)?.id == prayer.id)
            }
            if !service.jumuaTimes.isEmpty {
                HStack(spacing: Theme.isTV ? 24 : 14) {
                    PrayerIconCircle(prayerId: "Dhuhr", size: Theme.isTV ? 88 : 54)
                    Text(L.t("صلاة الجمعة", "Prière du vendredi"))
                        .font(Theme.isTV ? .system(size: 44, weight: .bold)
                                         : .title3.bold())
                        .foregroundStyle(Theme.goldPale)
                    Spacer()
                    Text(service.jumuaTimes.joined(separator: "  •  "))
                        .font(.system(size: Theme.isTV ? 48 : 24, weight: .bold,
                                      design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Theme.inkOnRow)
                        .environment(\.layoutDirection, .leftToRight)
                }
                .prayerRowLayoutDirection()
                .padding(.horizontal, Theme.isTV ? 30 : 16)
                .padding(.vertical, Theme.isTV ? 22 : 12)
                .background(Theme.rowBackgroundAlt)
                .clipShape(RoundedRectangle(cornerRadius: Theme.isTV ? 26 : 18))
                .overlay(RoundedRectangle(cornerRadius: Theme.isTV ? 26 : 18)
                    .stroke(Theme.goldBright, lineWidth: 1.8))
                .tvFocusable(cornerRadius: Theme.isTV ? 26 : 18)
            }
            if !service.sourceLabel.isEmpty {
                Text(service.sourceLabel)
                    .font(Theme.isTV ? .system(size: 28) : .footnote)
                    .foregroundStyle(Theme.inkOnGreen.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .tvFocusable()
            }
        }
    }

    private var quickAccess: some View {
        VStack(spacing: Theme.isTV ? 22 : 14) {
            GoldSectionTitle(titleAr: "أقسام التطبيق", titleFr: "Sections de l'application")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()),
                                GridItem(.flexible())],
                      spacing: Theme.isTV ? 22 : 12) {
                quickButton(tab: 1, icon: "moon.stars.fill",
                            title: L.t("المواقيت", "Prière"))
                quickButton(tab: 2, icon: "book.fill",
                            title: L.t("القرآن", "Coran"))
                quickButton(tab: 3, icon: "waveform",
                            title: L.t("التلاوة", "Écoute"))
                quickButton(tab: 4, icon: "text.book.closed.fill",
                            title: L.t("الأحاديث", "Hadiths"))
                quickButton(tab: 5, icon: "hands.sparkles.fill",
                            title: L.t("الأذكار", "Adhkar"))
                #if os(iOS)
                quickButton(tab: 7, icon: "calendar",
                            title: L.t("التقويم", "Calendrier"))
                #endif
                quickButton(tab: 6, icon: "gearshape.fill",
                            title: L.t("الإعدادات", "Réglages"))
            }
        }
    }

    private func quickButton(tab: Int, icon: String, title: String) -> some View {
        Button {
            #if os(iOS)
            // iPhone : hadiths, adhkar, calendrier et réglages sont
            // dans l'onglet المزيد (4), ouverts directement.
            if tab >= 4 {
                moreDestination = tab
                selectedTab = 4
            } else {
                selectedTab = tab
            }
            #else
            selectedTab = tab
            #endif
        } label: {
            VStack(spacing: Theme.isTV ? 16 : 10) {
                ZStack {
                    Circle().fill(Theme.rowBackgroundAlt)
                    Circle().stroke(Theme.goldBright, lineWidth: 1.6)
                    Image(systemName: icon)
                        .font(.system(size: Theme.isTV ? 48 : 28, weight: .semibold))
                        .foregroundStyle(Theme.goldPale)
                }
                .frame(width: Theme.isTV ? 110 : 64, height: Theme.isTV ? 110 : 64)
                Text(title)
                    .font(Theme.isTV ? .system(size: 34, weight: .bold)
                                     : .headline)
                    .foregroundStyle(Theme.inkOnRow)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.isTV ? 30 : 16)
            .background(Theme.rowBackground)
            .clipShape(RoundedRectangle(cornerRadius: Theme.isTV ? 26 : 18))
            .overlay(RoundedRectangle(cornerRadius: Theme.isTV ? 26 : 18)
                .stroke(Theme.gold.opacity(0.55), lineWidth: 1.2))
        }
        .buttonStyle(TVFocusButtonStyle())
    }

    private var dailyHadithCard: some View {
        VStack(spacing: Theme.isTV ? 20 : 12) {
            Label(L.t("حديث اليوم", "Hadith du jour"), systemImage: "sun.max.fill")
                .font(Theme.isTV ? .system(size: 38, weight: .bold)
                                 : .title3.bold())
                .foregroundStyle(Theme.gold)
            GoldOrnamentDivider()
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
        .creamCard(cornerRadius: Theme.isTV ? 36 : 28)
        .tvFocusable(cornerRadius: Theme.isTV ? 36 : 28)
    }
}
