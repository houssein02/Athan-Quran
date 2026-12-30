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
                        ProgressView("جارٍ جلب المواقيت…")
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
                            Text("صلاة الجمعة")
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
                            Link("صفحة المسجد على Mawaqit", destination: MawaqitService.mosquePageURL)
                                .font(Theme.isTV ? .system(size: 28) : .footnote)
                                .foregroundStyle(Theme.goldLight)
                        }
                    }
                    settingsCard
                }
                .padding(Theme.isTV ? 60 : 20)
            }
            .islamicScreen()
            .navigationTitle("مواقيت الصلاة")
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
            Text(service.placeName.isEmpty ? "\(city)، \(country)" : service.placeName)
                .font(Theme.titleFont)
                .foregroundStyle(Theme.accent)
            if !service.hijriDate.isEmpty {
                Text(service.hijriDate)
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.gold)
            }
            if let next = service.nextPrayer(from: now) {
                Text("الصلاة القادمة: \(next.nameAr) \(next.timeString)")
                    .font(Theme.isTV ? .system(size: 40, weight: .semibold) : .title2.bold())
                Text("متبقٍ \(countdown(to: next))")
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
                Label(audio.isPlaying ? "إيقاف الأذان" : "تشغيل الأذان",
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
                    Text(prayer.nameAr)
                        .font(Theme.isTV ? .system(size: 40, weight: .semibold) : .title3.bold())
                    Spacer()
                    if let iqama = prayer.iqamaString {
                        Text("الإقامة \(iqama)")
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

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("الإعدادات")
                .font(Theme.isTV ? .system(size: 38, weight: .bold) : .headline)

            HStack {
                TextField("المدينة", text: $city)
                    .textFieldStyle(.roundedBorder)
                    .font(Theme.bodyFont)
                TextField("الدولة", text: $country)
                    .textFieldStyle(.roundedBorder)
                    .font(Theme.bodyFont)
            }

            Picker("طريقة الحساب", selection: $methodId) {
                ForEach(CalculationMethod.all) { method in
                    Text(method.nameAr).tag(method.id)
                }
            }
            .font(Theme.bodyFont)

            VStack(alignment: .leading, spacing: 10) {
                Text("اختيار المؤذن")
                    .font(Theme.bodyFont)
                    .fontWeight(.semibold)
                Text("اختر صوت الأذان من المؤذنين المعروفين. يُحفظ اختيارك ويُستعمل في الأذان اليدوي والتلقائي وشاشة الأذان الكاملة. اضغط زر التشغيل لسماع المؤذن قبل الاختيار.")
                    .font(Theme.isTV ? .system(size: 26) : .footnote)
                    .foregroundStyle(.secondary)

                ForEach(Array(AudioPlayerManager.muezzins.enumerated()), id: \.offset) { index, muezzin in
                    HStack(spacing: 14) {
                        Button {
                            adhanIndex = index
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: adhanIndex == index ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(adhanIndex == index ? Theme.accent : .secondary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(muezzin.nameAr)
                                        .font(Theme.bodyFont)
                                        .fontWeight(adhanIndex == index ? .bold : .regular)
                                    Text("المصدر: \(muezzin.sourceAr)")
                                        .font(Theme.isTV ? .system(size: 24) : .caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Button {
                            if audio.isPreviewing(index: index) {
                                audio.stop()
                            } else {
                                audio.previewMuezzin(index: index)
                            }
                        } label: {
                            Label(audio.isPreviewing(index: index) ? "إيقاف" : "سماع",
                                  systemImage: audio.isPreviewing(index: index) ? "stop.fill" : "play.fill")
                                .font(Theme.bodyFont)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                        }
                        .buttonStyle(.bordered)
                        .tint(Theme.accent)
                    }
                    .padding(Theme.isTV ? 18 : 10)
                    .background(adhanIndex == index ? Theme.accent.opacity(0.12) : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }

            Toggle("تشغيل الأذان عند دخول الوقت (أثناء فتح التطبيق)", isOn: $adhanEnabled)
                .font(Theme.bodyFont)
                .tint(Theme.accent)

            Toggle("إشعار عند دخول وقت الصلاة", isOn: $notificationsEnabled)
                .font(Theme.bodyFont)
                .tint(Theme.accent)

            Text("تنبيه: على Apple TV لا يستطيع أي تطبيق أن يفتح نفسه فوق فيلم أو تطبيق آخر. يصلك إشعار، وعند فتحه يظهر الأذان كاملًا. لسماع الأذان على التلفاز اترك هذا التطبيق مفتوحًا.")
                .font(Theme.isTV ? .system(size: 28) : .footnote)
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                Button("تحديث المواقيت") {
                    Task { await service.loadDefault(city: city, country: country, methodId: methodId) }
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)

                Button("استخدام موقعي") {
                    service.loadByCurrentLocation(methodId: methodId)
                }
                .buttonStyle(.bordered)
            }
            .font(Theme.bodyFont)
        }
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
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
