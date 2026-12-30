import SwiftUI

struct ContentView: View {
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @State private var selectedTab = 0

    var body: some View {
        #if os(iOS)
        // iPhone : 5 onglets maximum. Avec 7 onglets, iOS crée son
        // propre onglet « Plus » système qui ajoute sa flèche retour
        // à celle de l'application : deux flèches retour dans les
        // ahadith (capture de Hosit). Hadiths, Adhkar, Calendrier et
        // Réglages vivent donc dans notre onglet المزيد, une seule
        // flèche retour partout.
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label(L.t("الرئيسية", "Accueil"), systemImage: "house.fill") }
                .tag(0)
            PrayerView()
                .tabItem { Label(L.t("المواقيت", "Horaires"), systemImage: "moon.stars.fill") }
                .tag(1)
            QuranView()
                .tabItem { Label(L.t("القرآن", "Coran"), systemImage: "book.fill") }
                .tag(2)
            RecitationView()
                .tabItem { Label(L.t("التلاوة", "Écoute"), systemImage: "waveform") }
                .tag(3)
            MoreView()
                .tabItem { Label(L.t("المزيد", "Plus"), systemImage: "ellipsis.circle.fill") }
                .tag(4)
        }
        .tint(Theme.gold)
        .buttonStyle(TVFocusButtonStyle())
        #else
        // Apple TV inchangée : 7 onglets pilotables à la télécommande.
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label(L.t("الرئيسية", "Accueil"), systemImage: "house.fill") }
                .tag(0)
            PrayerView()
                .tabItem { Label(L.t("المواقيت", "Horaires"), systemImage: "moon.stars.fill") }
                .tag(1)
            QuranView()
                .tabItem { Label(L.t("القرآن", "Coran"), systemImage: "book.fill") }
                .tag(2)
            RecitationView()
                .tabItem { Label(L.t("التلاوة", "Écoute"), systemImage: "waveform") }
                .tag(3)
            HadithView()
                .tabItem { Label(L.t("الأحاديث", "Hadiths"), systemImage: "text.book.closed.fill") }
                .tag(4)
            AdhkarView()
                .tabItem { Label(L.t("الأذكار", "Adhkar"), systemImage: "hands.sparkles.fill") }
                .tag(5)
            SettingsView()
                .tabItem { Label(L.t("الإعدادات", "Réglages"), systemImage: "gearshape.fill") }
                .tag(6)
        }
        .tint(Theme.gold)
        .buttonStyle(TVFocusButtonStyle())
        #endif
    }
}

#if os(iOS)
/// Onglet المزيد iPhone : الأحاديث، الأذكار، التقويم، الإعدادات.
/// Une seule NavigationStack, donc une seule flèche retour.
/// Les accès rapides de l'Accueil peuvent ouvrir directement une
/// section via "moreDestination" (4 hadiths, 5 adhkar, 6 réglages,
/// 7 calendrier).
struct MoreView: View {
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @AppStorage("moreDestination") private var moreDestination = 0
    @State private var path: [Int] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 14) {
                    DomeHeader()
                    moreRow(tag: 4, icon: "text.book.closed.fill",
                            titleAr: "الأحاديث النبوية", titleFr: "Hadiths du Prophète",
                            subtitleAr: "صحيح البخاري ومسلم كاملان أولًا",
                            subtitleFr: "Bukhari et Muslim complets en premier")
                    moreRow(tag: 5, icon: "hands.sparkles.fill",
                            titleAr: "الأذكار - حصن المسلم", titleFr: "Adhkar - Hisn Al-Muslim",
                            subtitleAr: "جميع الأذكار مع العداد",
                            subtitleFr: "Tous les adhkar avec compteur")
                    moreRow(tag: 7, icon: "calendar",
                            titleAr: "التقويم الهجري والميلادي",
                            titleFr: "Calendrier hijri et grégorien",
                            subtitleAr: "الشهر الهجري مع الأيام الميلادية والمناسبات",
                            subtitleFr: "Mois hijri, jours grégoriens et fêtes")
                    moreRow(tag: 6, icon: "gearshape.fill",
                            titleAr: "الإعدادات", titleFr: "Réglages",
                            subtitleAr: "الإشعارات والمظهر والمؤذن والمدينة",
                            subtitleFr: "Notifications, apparence, muezzin, ville")
                }
                .padding(20)
            }
            .islamicScreen()
            .navigationTitle(L.t("المزيد", "Plus"))
            .navigationDestination(for: Int.self) { tag in
                switch tag {
                case 4: HadithView(embedded: true)
                case 5: AdhkarView(embedded: true)
                case 7: HijriCalendarView()
                default: SettingsView(embedded: true)
                }
            }
        }
        .onAppear { openRequestedDestination() }
        .onChange(of: moreDestination) { _ in openRequestedDestination() }
    }

    private func openRequestedDestination() {
        guard moreDestination != 0 else { return }
        path = [moreDestination]
        moreDestination = 0
    }

    private func moreRow(tag: Int, icon: String, titleAr: String, titleFr: String,
                         subtitleAr: String, subtitleFr: String) -> some View {
        NavigationLink(value: tag) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(Theme.gold)
                    .frame(width: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text(L.t(titleAr, titleFr))
                        .font(.title3.bold())
                    Text(L.t(subtitleAr, subtitleFr))
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkOnCream.opacity(0.7))
                }
                Spacer()
                Image(systemName: L.isFrench ? "chevron.right" : "chevron.left")
                    .foregroundStyle(Theme.gold)
            }
            .padding(18)
            .creamCard(cornerRadius: 20)
        }
        .buttonStyle(TVFocusButtonStyle())
    }
}

/// Calendrier hijri avec calendrier normal (iPhone, onglet المزيد) :
/// mois hijri (Umm al-Qura) en grille, chaque case donne le jour
/// hijri en grand et le jour grégorien en petit, aujourd'hui marqué,
/// navigation mois précédent/suivant, retour à aujourd'hui, fêtes
/// islamiques marquées d'un point doré et listées sous le mois.
/// Le français ne concerne que les menus ; les noms de mois et de
/// fêtes restent en arabe. Les dates de fêtes peuvent différer d'un
/// jour selon l'observation du croissant.
struct HijriCalendarView: View {
    @AppStorage("appLanguage") private var appLanguage = "ar"
    /// Premier jour du mois hijri affiché.
    @State private var displayedMonth: Date = HijriCalendarView.startOfHijriMonth(Date())
    @State private var selectedDay: Date = Calendar.current.startOfDay(for: Date())

    private static let hijri = Calendar(identifier: .islamicUmmAlQura)
    private static let gregorian = Calendar(identifier: .gregorian)

    private static func startOfHijriMonth(_ date: Date) -> Date {
        let comps = hijri.dateComponents([.year, .month], from: date)
        return hijri.date(from: comps) ?? date
    }

    private var hijriMonthName: String {
        let month = Self.hijri.component(.month, from: displayedMonth)
        let year = Self.hijri.component(.year, from: displayedMonth)
        let names = ["محرم", "صفر", "ربيع الأول", "ربيع الآخر", "جمادى الأولى",
                     "جمادى الآخرة", "رجب", "شعبان", "رمضان", "شوال",
                     "ذو القعدة", "ذو الحجة"]
        return "\(names[min(max(month - 1, 0), 11)]) \(year) هـ"
    }

    private var gregorianMonthLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L.isFrench ? "fr_FR" : "ar")
        formatter.dateFormat = "MMMM yyyy"
        let first = formatter.string(from: displayedMonth)
        let lastDay = Self.hijri.date(byAdding: .month, value: 1, to: displayedMonth)
            .map { $0.addingTimeInterval(-86400) } ?? displayedMonth
        let last = formatter.string(from: lastDay)
        return first == last ? first : "\(first) - \(last)"
    }

    /// Fêtes islamiques à date hijri fixe : (mois, jour, arabe, français).
    private static let holidays: [(Int, Int, String, String)] = [
        (1, 1, "رأس السنة الهجرية", "Nouvel an hijri"),
        (1, 10, "يوم عاشوراء", "Jour d'Achoura"),
        (3, 12, "المولد النبوي", "Mawlid"),
        (7, 27, "الإسراء والمعراج", "Isra et Miraj"),
        (9, 1, "أول رمضان", "Début du Ramadan"),
        (9, 27, "ليلة القدر (تقريبًا)", "Laylat al-Qadr (environ)"),
        (10, 1, "عيد الفطر", "Aïd al-Fitr"),
        (12, 9, "يوم عرفة", "Jour d'Arafat"),
        (12, 10, "عيد الأضحى", "Aïd al-Adha")
    ]

    private func holiday(on date: Date) -> (String, String)? {
        let month = Self.hijri.component(.month, from: date)
        let day = Self.hijri.component(.day, from: date)
        guard let found = Self.holidays.first(where: { $0.0 == month && $0.1 == day })
        else { return nil }
        return (found.2, found.3)
    }

    private var daysInMonth: [Date] {
        guard let range = Self.hijri.range(of: .day, in: .month, for: displayedMonth)
        else { return [] }
        return range.compactMap {
            Self.hijri.date(byAdding: .day, value: $0 - 1, to: displayedMonth)
        }
    }

    /// Cases vides avant le premier jour (semaine commençant dimanche).
    private var leadingBlanks: Int {
        Self.gregorian.component(.weekday, from: displayedMonth) - 1
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                monthHeader
                weekdayHeader
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6),
                                         count: 7), spacing: 6) {
                    ForEach(0..<leadingBlanks, id: \.self) { _ in
                        Color.clear.frame(height: 52)
                    }
                    ForEach(daysInMonth, id: \.self) { day in
                        dayCell(day)
                    }
                }
                selectedDayCard
                holidaysCard
                Text(L.t("التقويم الهجري أم القرى. قد تختلف المناسبات بيوم حسب رؤية الهلال.",
                         "Calendrier hijri Umm al-Qura. Les fêtes peuvent différer d'un jour selon l'observation du croissant."))
                    .font(.footnote)
                    .foregroundStyle(Theme.inkOnGreen.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            .padding(20)
        }
        .islamicScreen()
        .navigationTitle(L.t("التقويم الهجري والميلادي", "Calendrier hijri et grégorien"))
    }

    private var monthHeader: some View {
        HStack(spacing: 12) {
            Button {
                moveMonth(by: -1)
            } label: {
                Image(systemName: L.isFrench ? "chevron.left" : "chevron.right")
                    .font(.title3.bold())
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(L.t("الشهر السابق", "Mois précédent"))
            VStack(spacing: 2) {
                Text(hijriMonthName)
                    .font(.title2.bold())
                    .foregroundStyle(Theme.goldPale)
                Text(gregorianMonthLabel)
                    .font(.subheadline)
                    .foregroundStyle(Theme.inkOnGreen.opacity(0.85))
            }
            .frame(maxWidth: .infinity)
            Button {
                moveMonth(by: 1)
            } label: {
                Image(systemName: L.isFrench ? "chevron.right" : "chevron.left")
                    .font(.title3.bold())
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(L.t("الشهر التالي", "Mois suivant"))
        }
        .foregroundStyle(Theme.gold)
        .overlay(alignment: .bottom) {
            Button(L.t("اليوم", "Aujourd'hui")) {
                displayedMonth = Self.startOfHijriMonth(Date())
                selectedDay = Calendar.current.startOfDay(for: Date())
            }
            .font(.subheadline.bold())
            .buttonStyle(.bordered)
            .tint(Theme.gold)
            .offset(y: 44)
        }
        .padding(.bottom, 40)
    }

    private func moveMonth(by delta: Int) {
        if let next = Self.hijri.date(byAdding: .month, value: delta,
                                      to: displayedMonth) {
            displayedMonth = Self.startOfHijriMonth(next)
        }
    }

    private var weekdayHeader: some View {
        let daysAr = ["أحد", "اثنين", "ثلاثاء", "أربعاء", "خميس", "جمعة", "سبت"]
        let daysFr = ["dim.", "lun.", "mar.", "mer.", "jeu.", "ven.", "sam."]
        // En arabe (RTL), la grille se remplit de droite à gauche :
        // dimanche à droite, comme les calendriers arabes.
        return HStack(spacing: 6) {
            ForEach(0..<7, id: \.self) { index in
                Text(L.isFrench ? daysFr[index] : daysAr[index])
                    .font(.caption.bold())
                    .foregroundStyle(Theme.goldPale)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func dayCell(_ day: Date) -> some View {
        let hijriDay = Self.hijri.component(.day, from: day)
        let gregorianDay = Self.gregorian.component(.day, from: day)
        let isToday = Calendar.current.isDateInToday(day)
        let isSelected = Calendar.current.isDate(day, inSameDayAs: selectedDay)
        let hasHoliday = holiday(on: day) != nil
        return Button {
            selectedDay = Calendar.current.startOfDay(for: day)
        } label: {
            VStack(spacing: 1) {
                Text("\(hijriDay)")
                    .font(.headline)
                    .foregroundStyle(isToday ? Theme.inkDeep : Theme.inkOnGreen)
                Text("\(gregorianDay)")
                    .font(.caption2)
                    .foregroundStyle(isToday ? Theme.inkDeep.opacity(0.75)
                                             : Theme.inkOnGreen.opacity(0.65))
                Circle()
                    .fill(hasHoliday ? Theme.goldBright : Color.clear)
                    .frame(width: 6, height: 6)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(isToday
                        ? LinearGradient(colors: [Theme.goldPale, Theme.goldBright],
                                         startPoint: .top, endPoint: .bottom)
                        : LinearGradient(colors: [Theme.rowBackground,
                                                  Theme.rowBackground],
                                         startPoint: .top, endPoint: .bottom))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Theme.goldBright : Theme.gold.opacity(0.35),
                        lineWidth: isSelected ? 2.2 : 1))
        }
        .buttonStyle(TVFocusButtonStyle())
    }

    private var selectedDayCard: some View {
        let hijriFormatter = DateFormatter()
        hijriFormatter.calendar = Self.hijri
        hijriFormatter.locale = Locale(identifier: "ar")
        hijriFormatter.dateFormat = "EEEE d MMMM yyyy"
        let gregorianFormatter = DateFormatter()
        gregorianFormatter.locale = Locale(identifier: L.isFrench ? "fr_FR" : "ar")
        gregorianFormatter.dateStyle = .full
        return VStack(spacing: 6) {
            Text(hijriFormatter.string(from: selectedDay) + " هـ")
                .font(.title3.bold())
                .foregroundStyle(Theme.inkOnCream)
                .multilineTextAlignment(.center)
            Text(gregorianFormatter.string(from: selectedDay))
                .font(.subheadline)
                .foregroundStyle(Theme.inkOnCream.opacity(0.75))
                .multilineTextAlignment(.center)
            if let holiday = holiday(on: selectedDay) {
                Label(L.t(holiday.0, holiday.1), systemImage: "sparkles")
                    .font(.headline)
                    .foregroundStyle(Theme.gold)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .creamCard(cornerRadius: 20)
    }

    @ViewBuilder
    private var holidaysCard: some View {
        let monthHolidays = daysInMonth.compactMap { day -> (Date, String, String)? in
            guard let holiday = holiday(on: day) else { return nil }
            return (day, holiday.0, holiday.1)
        }
        if !monthHolidays.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(L.t("مناسبات هذا الشهر", "Fêtes de ce mois"))
                    .font(.headline)
                    .foregroundStyle(Theme.gold)
                ForEach(monthHolidays, id: \.0) { item in
                    HStack(spacing: 10) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(Theme.gold)
                        Text(L.t(item.1, item.2))
                            .font(.body.bold())
                            .foregroundStyle(Theme.inkOnCream)
                        Spacer()
                        Text(L.t("\(Self.hijri.component(.day, from: item.0)) \(hijriMonthName)",
                                 "\(Self.hijri.component(.day, from: item.0)) \(hijriMonthName)"))
                            .font(.subheadline)
                            .foregroundStyle(Theme.inkOnCream.opacity(0.7))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .creamCard(cornerRadius: 20)
        }
    }
}
#endif
