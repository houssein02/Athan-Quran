import SwiftUI
import Combine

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
    @State private var lastAdhanPrayerId: String?
    @State private var adhanScreenPrayer: PrayerTime?
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.isTV ? 36 : 20) {
                    header
                    if service.isLoading {
                        ProgressView(L.t("جارٍ جلب المواقيت…", "Chargement des horaires…"))
                            .font(Theme.bodyFont)
                    }
                    if let error = service.errorMessage {
                        Text(error)
                            .font(Theme.bodyFont)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }
                    prayerList
                    if !service.jumuaTimes.isEmpty {
                        HStack {
                            Text(L.t("صلاة الجمعة", "Prière du vendredi"))
                                .font(Theme.isTV ? .system(size: 40, weight: .semibold) : .title3.bold())
                            Spacer()
                            Text(service.jumuaTimes.joined(separator: "  •  "))
                                .font(Theme.isTV ? .system(size: 44, weight: .bold, design: .rounded) : .title2.bold())
                                .monospacedDigit()
                        }
                        .padding(Theme.isTV ? 28 : 16)
                        .foregroundStyle(Theme.inkOnCream)
                        .background(Theme.goldLight.opacity(0.55))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .overlay(RoundedRectangle(cornerRadius: 18)
                            .stroke(Theme.gold, lineWidth: 2))
                    }
                    if !service.sourceLabel.isEmpty {
                        VStack(spacing: 8) {
                            Text(service.sourceLabel)
                                .font(Theme.isTV ? .system(size: 28) : .footnote)
                                .multilineTextAlignment(.center)
                            Link(L.t("صفحة المسجد على Mawaqit", "Page de la mosquée sur Mawaqit"), destination: MawaqitService.mosquePageURL)
                                .font(Theme.isTV ? .system(size: 28) : .footnote)
                                .foregroundStyle(Theme.goldLight)
                        }
                    }
                }
                .padding(Theme.isTV ? 60 : 20)
            }
            .islamicScreen()
            .navigationTitle(L.t("مواقيت الصلاة", "Horaires de prière"))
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

    private var header: some View {
        VStack(spacing: 10) {
            DomeHeader()
            Text(service.placeName.isEmpty ? "\(city), \(country)" : service.placeName)
                .font(Theme.titleFont)
                .foregroundStyle(Theme.accent)
            if !service.hijriDate.isEmpty {
                Text(service.hijriDate)
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.gold)
            }
            if let next = service.nextPrayer(from: now) {
                Text(L.t("الصلاة القادمة: \(next.name) \(next.timeString)", "Prochaine prière : \(next.name) \(next.timeString)"))
                    .font(Theme.isTV ? .system(size: 40, weight: .semibold) : .title2.bold())
                Text(L.t("متبقٍ \(countdown(to: next))", "Dans \(countdown(to: next))"))
                    .font(Theme.isTV ? .system(size: 64, weight: .bold, design: .rounded) : .system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.accent)
                    .monospacedDigit()
            }
            Button {
                if audio.isPlaying {
                    audio.stop()
                } else {
                    audio.playAdhan(index: adhanIndex)
                }
            } label: {
                Label(audio.isPlaying ? L.t("إيقاف الأذان", "Arrêter l'adhan") : L.t("تشغيل الأذان", "Écouter l'adhan"),
                      systemImage: audio.isPlaying ? "stop.fill" : "play.fill")
                    .font(Theme.bodyFont)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
        .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
    }

    private var prayerList: some View {
        VStack(spacing: 12) {
            ForEach(service.prayers) { prayer in
                let isNext = service.nextPrayer(from: now)?.id == prayer.id
                HStack {
                    Text(prayer.name)
                        .font(Theme.isTV ? .system(size: 40, weight: .semibold) : .title3.bold())
                    Spacer()
                    if let iqama = prayer.iqamaString {
                        Text(L.t("الإقامة \(iqama)", "Iqama \(iqama)"))
                            .font(Theme.isTV ? .system(size: 32) : .subheadline)
                            .foregroundStyle(Theme.emerald)
                            .monospacedDigit()
                    }
                    Text(prayer.timeString)
                        .font(Theme.isTV ? .system(size: 44, weight: .bold, design: .rounded) : .title2.bold())
                        .monospacedDigit()
                }
                .padding(Theme.isTV ? 28 : 16)
                .foregroundStyle(Theme.inkOnCream)
                .background(isNext ? Theme.goldLight.opacity(0.55) : Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(isNext ? Theme.gold : Theme.gold.opacity(0.35), lineWidth: 2)
                )
            }
        }
    }

    private func countdown(to prayer: PrayerTime) -> String {
        var target = prayer.date
        if target <= now {
            target = Calendar.current.date(byAdding: .day, value: 1, to: target) ?? target
        }
        let seconds = max(0, Int(target.timeIntervalSince(now)))
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, secs)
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
