import SwiftUI
import Combine

/// Onglet مواقيت الصلاة / Prière, dans le style de la photo choisie par
/// Hosit : fond vert émeraude très foncé, mosquée dorée, grande carte
/// crème (Guyancourt, date hijri, prochaine prière, compte à rebours
/// en 3 boîtes vertes), bouton adhan doré, lignes de prière vert foncé
/// bord doré avec iqama, vendredi, source Mawaqit.
struct PrayerView: View {
    @StateObject private var service = PrayerService()
    @EnvironmentObject private var audio: AudioPlayerManager
    @EnvironmentObject private var notifications: NotificationManager

    @AppStorage("city") private var city = "Guyancourt"
    @AppStorage("country") private var country = "France"
    @AppStorage("methodId") private var methodId = 12
    @AppStorage("adhanIndex") private var adhanIndex = 0
    @AppStorage("adhanEnabled") private var adhanEnabled = true
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("appLanguage") private var appLanguage = "ar"

    @State private var now = Date()
    /// Petit calendrier iPhone (comme Android) : date choisie et
    /// mois affiché. Apple TV inchangée, toujours aujourd'hui.
    @State private var selectedDate = Calendar.current.startOfDay(for: Date())
    @State private var displayedMonth = Calendar.current.date(
        from: Calendar.current.dateComponents([.year, .month], from: Date())) ?? Date()
    @State private var selectedDayPrayers: [PrayerTime] = []
    @State private var selectedDayJumua: [String] = []
    @Namespace private var focusNamespace
    @State private var lastAdhanPrayerId: String?
    @State private var adhanScreenPrayer: PrayerTime?
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    /// Date grégorienne affichée : aujourd'hui, ou date choisie
    /// dans le petit calendrier. Chiffres normaux aussi en arabe.
    private var gregorianDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L.isFrench ? "fr" : "ar-u-nu-latn")
        formatter.setLocalizedDateFormatFromTemplate("EEEEdMMMMyyyy")
        return formatter.string(from: isTodaySelected ? now : selectedDate)
    }

    private var isTodaySelected: Bool {
        Calendar.current.isDate(selectedDate, inSameDayAs: now)
    }

    /// Horaires affichés : ceux du jour (compte à rebours,
    /// notifications, adhan), ou ceux de la date choisie.
    private var displayedPrayers: [PrayerTime] {
        isTodaySelected ? service.prayers : selectedDayPrayers
    }

    private var displayedJumua: [String] {
        isTodaySelected ? service.jumuaTimes : selectedDayJumua
    }

    private var displayedHijriDate: String {
        isTodaySelected ? service.hijriDate
            : PrayerCalculator.hijriDateString(date: selectedDate)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.isTV ? 36 : 20) {
                    IslamicHeader(titleAr: "مواقيت الصلاة",
                                  titleFr: "Horaires de prière")
                    NextPrayerHeroCard(
                        placeName: service.placeName.isEmpty
                            ? "\(city), \(country)" : service.placeName,
                        hijriDate: displayedHijriDate,
                        gregorianDate: gregorianDate,
                        // Compte à rebours seulement aujourd'hui.
                        next: isTodaySelected ? service.nextPrayer(from: now) : nil,
                        now: now,
                        isLoading: service.isLoading && service.prayers.isEmpty,
                        errorMessage: isTodaySelected ? service.errorMessage : nil)
                    #if os(iOS)
                    PrayerMiniCalendar(selectedDate: $selectedDate,
                                       displayedMonth: $displayedMonth)
                    #endif
                    adhanButton
                        .tvDefaultFocus(in: focusNamespace)
                    if service.isLoading && !service.prayers.isEmpty {
                        ProgressView(L.t("جارٍ جلب المواقيت…", "Chargement des horaires…"))
                            .font(Theme.bodyFont)
                            .tint(Theme.goldBright)
                    }
                    prayerList
                    if !displayedJumua.isEmpty {
                        jumuaRow
                    }
                    if !service.sourceLabel.isEmpty {
                        VStack(spacing: 8) {
                            Text(service.sourceLabel)
                                .font(Theme.isTV ? .system(size: 28) : .footnote)
                                .foregroundStyle(Theme.inkOnGreen.opacity(0.85))
                                .multilineTextAlignment(.center)
                            Link(L.t("صفحة المسجد على Mawaqit", "Page de la mosquée sur Mawaqit"), destination: MawaqitService.mosquePageURL)
                                .font(Theme.isTV ? .system(size: 28) : .footnote.weight(.semibold))
                                .foregroundStyle(Theme.goldPale)
                        }
                    }
                }
                .padding(.horizontal, Theme.isTV ? 60 : 16)
                .padding(.vertical, Theme.isTV ? 40 : 16)
                .tvFocusScope(focusNamespace)
            }
            .islamicScreen()
            .navigationTitle(L.t("مواقيت الصلاة", "Horaires de prière"))
            .inlineNavTitle()
        }
        .task {
            if service.prayers.isEmpty {
                await service.loadDefault(city: city, country: country, methodId: methodId)
            }
        }
        .onReceive(ticker) { date in
            now = date
            checkAdhanTime(date)
        }
        .onChange(of: selectedDate) { _ in
            refreshSelectedDay()
        }
        .onChange(of: service.prayers) { prayers in
            notifications.scheduleNextPrayers(prayers, enabled: notificationsEnabled)
            refreshSelectedDay()
        }
        .onChange(of: notificationsEnabled) { enabled in
            if enabled { notifications.requestAuthorization() }
            notifications.scheduleNextPrayers(service.prayers, enabled: enabled)
        }
        .onReceive(NotificationCenter.default.publisher(
            for: .prayerSettingsChanged)) { note in
            if (note.object as? String) == "currentLocation" {
                service.loadByCurrentLocation(methodId: methodId)
            } else {
                Task {
                    await service.loadDefault(
                        city: city, country: country, methodId: methodId)
                }
            }
            // Reprogramme aussi si les horaires ne changent pas
            // (réglages notifications modifiés dans l'onglet Réglages).
            notifications.scheduleNextPrayers(
                service.prayers, enabled: notificationsEnabled)
            refreshSelectedDay()
        }
        .onChange(of: appLanguage) { _ in
            Task { await service.loadDefault(city: city, country: country, methodId: methodId) }
            refreshSelectedDay()
        }
        .onChange(of: notifications.pendingAdhan) { prayer in
            if let prayer {
                adhanScreenPrayer = prayer
                notifications.pendingAdhan = nil
            }
        }
        .overlay {
            if let prayer = adhanScreenPrayer {
                AdhanFullScreenView(prayer: prayer, adhanIndex: adhanIndex) {
                    adhanScreenPrayer = nil
                }
            }
        }
    }

    /// Bouton adhan doré plein, texte vert foncé, comme la pastille
    /// الأذان lumineuse de la photo.
    private var adhanButton: some View {
        Button {
            if audio.isPlaying {
                audio.stop()
            } else {
                audio.playAdhan(index: adhanIndex)
            }
        } label: {
            Label(audio.isPlaying ? L.t("إيقاف الأذان", "Arrêter l'adhan") : L.t("تشغيل الأذان", "Écouter l'adhan"),
                  systemImage: audio.isPlaying ? "stop.fill" : "speaker.wave.2.fill")
                .font(Theme.isTV ? .system(size: 38, weight: .bold) : .title3.bold())
                .foregroundStyle(Theme.inkDeep)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.isTV ? 26 : 16)
                .background(LinearGradient(
                    colors: [Theme.goldPale, Theme.goldBright],
                    startPoint: .top, endPoint: .bottom))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Theme.goldPale, lineWidth: 1.4))
                .shadow(color: Theme.goldBright.opacity(0.45), radius: 12, y: 4)
        }
        .buttonStyle(TVFocusButtonStyle())
    }

    private var prayerList: some View {
        VStack(spacing: Theme.isTV ? 20 : 12) {
            ForEach(displayedPrayers) { prayer in
                PrayerRowView(
                    prayer: prayer,
                    isNext: isTodaySelected
                        && service.nextPrayer(from: now)?.id == prayer.id)
            }
        }
    }

    /// Recalcule les horaires de la date choisie (iPhone, hors
    /// ligne). Aujourd'hui reste géré par le service comme avant.
    private func refreshSelectedDay() {
        #if os(iOS)
        guard !isTodaySelected else {
            selectedDayPrayers = []
            selectedDayJumua = []
            return
        }
        let day = service.dayPrayers(for: selectedDate, city: city,
                                     country: country, methodId: methodId)
        selectedDayPrayers = day.prayers
        selectedDayJumua = day.jumuaTimes
        #endif
    }

    private var jumuaRow: some View {
        HStack(spacing: Theme.isTV ? 24 : 14) {
            PrayerIconCircle(prayerId: "Dhuhr", size: Theme.isTV ? 88 : 54)
            Text(L.t("صلاة الجمعة", "Prière du vendredi"))
                .font(Theme.isTV ? .system(size: 44, weight: .bold)
                                 : .title3.bold())
                .foregroundStyle(Theme.goldPale)
            Spacer()
            Text(displayedJumua.joined(separator: "  •  "))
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

    private func checkAdhanTime(_ date: Date) {
        guard adhanEnabled, !audio.isPlaying else { return }
        for prayer in service.prayers where prayer.id != "Sunrise" {
            let diff = abs(date.timeIntervalSince(prayer.date))
            if diff < 1.5, lastAdhanPrayerId != "\(prayer.id)-\(prayer.timeString)" {
                lastAdhanPrayerId = "\(prayer.id)-\(prayer.timeString)"
                adhanScreenPrayer = prayer
            }
        }
    }
}

#if os(iOS)
/// Petit calendrier de l'onglet Horaires, comme Android : flèches
/// < >, bouton اليوم / Aujourd'hui, jours lundi à dimanche,
/// chiffres normaux. Choisir une date affiche ses horaires.
private struct PrayerMiniCalendar: View {
    @Binding var selectedDate: Date
    @Binding var displayedMonth: Date
    @AppStorage("appLanguage") private var appLanguage = "ar"

    private var calendar: Calendar { Calendar(identifier: .gregorian) }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L.isFrench ? "fr" : "ar-u-nu-latn")
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: displayedMonth)
    }

    private var weekdayNames: [String] {
        L.isFrench
            ? ["lun", "mar", "mer", "jeu", "ven", "sam", "dim"]
            : ["الإثنين", "الثلاثاء", "الأربعاء", "الخميس",
               "الجمعة", "السبت", "الأحد"]
    }

    /// Cases du mois : vide avant le 1er (lundi = première colonne).
    private var cells: [Date?] {
        let first = calendar.date(
            from: calendar.dateComponents([.year, .month], from: displayedMonth))
            ?? displayedMonth
        let leading = (calendar.component(.weekday, from: first) + 5) % 7
        let days = calendar.range(of: .day, in: .month, for: first)?.count ?? 30
        return Array(repeating: nil, count: leading)
            + (0..<days).map {
                calendar.date(byAdding: .day, value: $0, to: first)
            }
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                arrowButton(L.t(">", "<"),
                            label: L.t("الشهر السابق", "Mois précédent")) {
                    moveMonth(-1)
                }
                Text(monthTitle)
                    .font(.headline.bold())
                    .foregroundStyle(Theme.goldPale)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
                arrowButton(L.t("<", ">"),
                            label: L.t("الشهر التالي", "Mois suivant")) {
                    moveMonth(1)
                }
                Button(L.t("اليوم", "Aujourd'hui")) {
                    let today = Date()
                    selectedDate = calendar.startOfDay(for: today)
                    displayedMonth = calendar.date(
                        from: calendar.dateComponents([.year, .month], from: today))
                        ?? today
                }
                .font(.subheadline.bold())
                .foregroundStyle(Theme.inkDeep)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(LinearGradient(
                    colors: [Theme.goldPale, Theme.goldBright],
                    startPoint: .top, endPoint: .bottom))
                .clipShape(Capsule())
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6),
                                     count: 7),
                      spacing: 6) {
                ForEach(Array(weekdayNames.enumerated()), id: \.offset) { _, name in
                    Text(name)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.goldPale.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { _, day in
                    if let day {
                        dayButton(day)
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
        }
        .padding(14)
        .background(Theme.rowBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18)
            .stroke(Theme.goldBright.opacity(0.55), lineWidth: 1.2))
    }

    private func arrowButton(_ title: String, label: String,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(Theme.goldPale)
                .frame(width: 44, height: 36)
                .overlay(Capsule().stroke(Theme.goldBright.opacity(0.7),
                                          lineWidth: 1.2))
        }
        .accessibilityLabel(label)
    }

    private func dayButton(_ day: Date) -> some View {
        let isSelected = calendar.isDate(day, inSameDayAs: selectedDate)
        let isToday = calendar.isDateInToday(day)
        return Button {
            selectedDate = calendar.startOfDay(for: day)
        } label: {
            Text("\(calendar.component(.day, from: day))")
                .font(.body.weight(isSelected || isToday ? .bold : .regular))
                .monospacedDigit()
                .foregroundStyle(isSelected ? Theme.inkDeep : Theme.inkOnRow)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(isSelected
                    ? AnyShapeStyle(LinearGradient(
                        colors: [Theme.goldPale, Theme.goldBright],
                        startPoint: .top, endPoint: .bottom))
                    : AnyShapeStyle(Color.clear))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10)
                    .stroke(Theme.goldBright,
                            lineWidth: isToday && !isSelected ? 1.6 : 0))
        }
        .accessibilityLabel(day.formatted(
            date: .complete, time: .omitted))
    }

    private func moveMonth(_ months: Int) {
        if let moved = calendar.date(byAdding: .month, value: months,
                                     to: displayedMonth) {
            displayedMonth = calendar.date(
                from: calendar.dateComponents([.year, .month], from: moved))
                ?? moved
        }
    }
}
#endif
