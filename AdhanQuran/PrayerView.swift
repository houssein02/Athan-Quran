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
    @Namespace private var focusNamespace
    @State private var lastAdhanPrayerId: String?
    @State private var adhanScreenPrayer: PrayerTime?
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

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
                    IslamicHeader(titleAr: "مواقيت الصلاة",
                                  titleFr: "Horaires de prière")
                    NextPrayerHeroCard(
                        placeName: service.placeName.isEmpty
                            ? "\(city), \(country)" : service.placeName,
                        hijriDate: service.hijriDate,
                        gregorianDate: gregorianDate,
                        next: service.nextPrayer(from: now),
                        now: now,
                        isLoading: service.isLoading && service.prayers.isEmpty,
                        errorMessage: service.errorMessage)
                    adhanButton
                        .tvDefaultFocus(in: focusNamespace)
                    if service.isLoading && !service.prayers.isEmpty {
                        ProgressView(L.t("جارٍ جلب المواقيت…", "Chargement des horaires…"))
                            .font(Theme.bodyFont)
                            .tint(Theme.goldBright)
                    }
                    prayerList
                    if !service.jumuaTimes.isEmpty {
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
        .onChange(of: service.prayers) { prayers in
            notifications.scheduleNextPrayers(prayers, enabled: notificationsEnabled)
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
        }
        .onChange(of: appLanguage) { _ in
            Task { await service.loadDefault(city: city, country: country, methodId: methodId) }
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
            ForEach(service.prayers) { prayer in
                PrayerRowView(
                    prayer: prayer,
                    isNext: service.nextPrayer(from: now)?.id == prayer.id)
            }
        }
    }

    private var jumuaRow: some View {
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
        }
        .environment(\.layoutDirection, .rightToLeft)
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
