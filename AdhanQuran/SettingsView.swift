import SwiftUI

extension Notification.Name {
    /// Envoyée par l'onglet Réglages quand la ville, le pays, la méthode
    /// ou un réglage de notification change : PrayerView recharge les
    /// horaires et reprogramme les notifications.
    static let prayerSettingsChanged = Notification.Name("prayerSettingsChanged")
}

/// Onglet الإعدادات / Réglages : notifications, affichage clair/sombre,
/// muezzin, ville et méthode, horaires de la mosquée, taille du texte.
/// Tous les choix sont sauvegardés (AppStorage) et appliqués tout de suite.
struct SettingsView: View {
    @EnvironmentObject private var audio: AudioPlayerManager
    @EnvironmentObject private var notifications: NotificationManager

    // Notifications
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("notifFajr") private var notifFajr = true
    @AppStorage("notifDhuhr") private var notifDhuhr = true
    @AppStorage("notifAsr") private var notifAsr = true
    @AppStorage("notifMaghrib") private var notifMaghrib = true
    @AppStorage("notifIsha") private var notifIsha = true
    @AppStorage("reminderMinutes") private var reminderMinutes = 0
    @AppStorage("iqamaNotificationsEnabled") private var iqamaNotificationsEnabled = false
    @AppStorage("adhanEnabled") private var adhanEnabled = true

    // Affichage
    @AppStorage("appearanceMode") private var appearanceMode = AppearanceMode.auto.rawValue
    @AppStorage("textSize") private var textSize = TextSizeChoice.normal.rawValue

    // Muezzin, ville, méthode (mêmes clés que la version 1.1)
    @AppStorage("adhanIndex") private var adhanIndex = 0
    @AppStorage("city") private var city = "Guyancourt"
    @AppStorage("country") private var country = "France"
    @AppStorage("methodId") private var methodId = 12

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.isTV ? 36 : 20) {
                    DomeHeader()
                    notificationsCard
                    displayCard
                    muezzinCard
                    cityCard
                    mosqueCard
                }
                .padding(Theme.isTV ? 60 : 20)
            }
            .islamicScreen()
            .navigationTitle("الإعدادات")
        }
    }

    private func settingsChanged() {
        NotificationCenter.default.post(name: .prayerSettingsChanged, object: nil)
    }

    private func cardTitle(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(Theme.isTV ? .system(size: 38, weight: .bold) : .headline)
            .foregroundStyle(Theme.accent)
    }

    private var notificationsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle("الإشعارات", icon: "bell.fill")

            Toggle("إشعار عند دخول وقت الصلاة", isOn: $notificationsEnabled)
                .font(Theme.bodyFont)
                .tint(Theme.accent)
                .onChange(of: notificationsEnabled) { enabled in
                    if enabled { notifications.requestAuthorization() }
                    settingsChanged()
                }

            Group {
                Toggle("الفجر", isOn: $notifFajr)
                Toggle("الظهر", isOn: $notifDhuhr)
                Toggle("العصر", isOn: $notifAsr)
                Toggle("المغرب", isOn: $notifMaghrib)
                Toggle("العشاء", isOn: $notifIsha)
            }
            .font(Theme.bodyFont)
            .tint(Theme.accent)
            .disabled(!notificationsEnabled)
            .onChange(of: notifFajr) { _ in settingsChanged() }
            .onChange(of: notifDhuhr) { _ in settingsChanged() }
            .onChange(of: notifAsr) { _ in settingsChanged() }
            .onChange(of: notifMaghrib) { _ in settingsChanged() }
            .onChange(of: notifIsha) { _ in settingsChanged() }

            Picker("تذكير قبل الأذان", selection: $reminderMinutes) {
                Text("بدون تذكير").tag(0)
                Text("قبل 5 دقائق").tag(5)
                Text("قبل 10 دقائق").tag(10)
                Text("قبل 15 دقيقة").tag(15)
                Text("قبل 30 دقيقة").tag(30)
            }
            .font(Theme.bodyFont)
            .disabled(!notificationsEnabled)
            .onChange(of: reminderMinutes) { _ in settingsChanged() }

            Toggle("إشعار عند الإقامة", isOn: $iqamaNotificationsEnabled)
                .font(Theme.bodyFont)
                .tint(Theme.accent)
                .disabled(!notificationsEnabled)
                .onChange(of: iqamaNotificationsEnabled) { _ in settingsChanged() }

            Toggle("تشغيل الأذان عند دخول الوقت (أثناء فتح التطبيق)", isOn: $adhanEnabled)
                .font(Theme.bodyFont)
                .tint(Theme.accent)

            Text("تنبيه: على Apple TV لا يستطيع أي تطبيق أن يفتح نفسه فوق فيلم أو تطبيق آخر. يصلك إشعار، وعند فتحه يظهر الأذان كاملًا. لسماع الأذان على التلفاز اترك هذا التطبيق مفتوحًا.")
                .font(Theme.isTV ? .system(size: 28) : .footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private var displayCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle("العرض", icon: "sun.max.fill")

            Picker("المظهر", selection: $appearanceMode) {
                ForEach(AppearanceMode.allCases) { mode in
                    Text(mode.nameAr).tag(mode.rawValue)
                }
            }
            .font(Theme.bodyFont)

            Picker("حجم النص", selection: $textSize) {
                ForEach(TextSizeChoice.allCases) { choice in
                    Text(choice.nameAr).tag(choice.rawValue)
                }
            }
            .font(Theme.bodyFont)

            Text("الوضع الفاتح: خلفية كريمية ونص أخضر غامق. الوضع الداكن: خلفية خضراء زمردية ونص كريمي. التلقائي يتبع إعداد الجهاز.")
                .font(Theme.isTV ? .system(size: 28) : .footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private var muezzinCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle("اختيار المؤذن", icon: "speaker.wave.2.fill")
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private var cityCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle("المدينة وطريقة الحساب", icon: "location.fill")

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
            .onChange(of: methodId) { _ in settingsChanged() }

            HStack(spacing: 16) {
                Button("تحديث المواقيت") { settingsChanged() }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                Button("استخدام موقعي") {
                    NotificationCenter.default.post(
                        name: .prayerSettingsChanged, object: "currentLocation")
                }
                .buttonStyle(.bordered)
            }
            .font(Theme.bodyFont)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private var mosqueCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle("مواقيت مسجد Guyancourt", icon: "moon.stars.fill")
            Text("إذا كانت المدينة Guyancourt، يعرض التطبيق مواقيت مسجد Guyancourt UMG كما في Mawaqit مع الإقامة وصلاة الجمعة. على Apple TV، وعلى الآيفون إن تعذرت قراءة Mawaqit، تُحسب المواقيت حسب إعدادات المسجد في Mawaqit ويُكتب ذلك في شاشة المواقيت.")
                .font(Theme.isTV ? .system(size: 28) : .footnote)
                .foregroundStyle(.secondary)
            Link("صفحة المسجد على Mawaqit", destination: MawaqitService.mosquePageURL)
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.accent)
            Button("العودة إلى مواقيت Guyancourt") {
                city = "Guyancourt"
                country = "France"
                methodId = 12
                settingsChanged()
            }
            .buttonStyle(.bordered)
            .tint(Theme.accent)
            .font(Theme.bodyFont)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }
}
