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
    /// iPhone, onglet المزيد : déjà dans une NavigationStack.
    var embedded = false
    @EnvironmentObject private var audio: AudioPlayerManager
    @EnvironmentObject private var notifications: NotificationManager
    @ObservedObject private var offlineAudio = OfflineAudio.shared
    @State private var citySearchText = ""
    @State private var cityResults: [OfflineData.City] = []

    // Notifications
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("notifFajr") private var notifFajr = true
    @AppStorage("notifDhuhr") private var notifDhuhr = true
    @AppStorage("notifAsr") private var notifAsr = true
    @AppStorage("notifMaghrib") private var notifMaghrib = true
    @AppStorage("notifIsha") private var notifIsha = true
    @AppStorage("reminderMinutes") private var reminderMinutes = 0
    @AppStorage("iqamaNotificationsEnabled") private var iqamaNotificationsEnabled = false
    // Son de la notification d'adhan : "adhan" (début de l'adhan du
    // muezzin choisi, extrait bundlé de 28,5 s) ou "system".
    @AppStorage("notificationSoundChoice") private var notificationSoundChoice = "adhan"
    @AppStorage("adhanEnabled") private var adhanEnabled = true

    // Langue et affichage
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @AppStorage("themeChoice") private var themeChoice = ThemeChoice.emeraldGold.rawValue
    @AppStorage("appearanceMode") private var appearanceMode = AppearanceMode.auto.rawValue
    @AppStorage("textSize") private var textSize = TextSizeChoice.normal.rawValue

    // Muezzin, ville, méthode (mêmes clés que la version 1.1)
    @AppStorage("adhanIndex") private var adhanIndex = 0
    @AppStorage("city") private var city = "Guyancourt"
    @AppStorage("country") private var country = "France"
    @AppStorage("methodId") private var methodId = 12

    var body: some View {
        if embedded {
            content
        } else {
            NavigationStack { content }
        }
    }

    private var content: some View {
            ScrollView {
                VStack(spacing: Theme.isTV ? 36 : 20) {
                    DomeHeader()
                        .tvFocusable()
                    languageCard
                    notificationsCard
                    displayCard
                    themeCard
                    muezzinCard
                    cityCard
                    #if os(iOS)
                    offlineCard
                    #endif
                    mosqueCard
                }
                .padding(Theme.isTV ? 60 : 20)
            }
            .islamicScreen()
            .navigationTitle(L.t("الإعدادات", "Réglages"))
    }

    private func settingsChanged() {
        NotificationCenter.default.post(name: .prayerSettingsChanged, object: nil)
    }

    private func cardTitle(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(Theme.isTV ? .system(size: 38, weight: .bold) : .headline)
            .foregroundStyle(Theme.accent)
    }


    private var languageCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle(L.t("لغة الواجهة", "Langue de l'interface"), icon: "globe")
            Picker(L.t("لغة الواجهة", "Langue de l'interface"), selection: $appLanguage) {
                ForEach(AppLanguage.allCases) { language in
                    Text(language.label).tag(language.rawValue)
                }
            }
            .adaptiveSegmentedPickerStyle()
            .font(Theme.bodyFont)
            .onChange(of: appLanguage) { _ in settingsChanged() }
            Text(L.t("الفرنسية للقوائم والنصوص فقط، ويبقى القرآن والأحاديث والأذكار بالعربية.",
                     "Le français concerne uniquement les menus et les textes de l'interface ; le Coran, les hadiths et les adhkar restent en arabe."))
                .font(Theme.isTV ? .system(size: 28) : .footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private var notificationsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle(L.t("الإشعارات", "Notifications"), icon: "bell.fill")

            Toggle(L.t("إشعار عند دخول وقت الصلاة", "Notification à l'heure de la prière"), isOn: $notificationsEnabled)
                .font(Theme.bodyFont)
                .tint(Theme.accent)
                .onChange(of: notificationsEnabled) { enabled in
                    if enabled { notifications.requestAuthorization() }
                    settingsChanged()
                }

            Group {
                Toggle(L.t("الفجر", "Fajr"), isOn: $notifFajr)
                Toggle(L.t("الظهر", "Dhuhr"), isOn: $notifDhuhr)
                Toggle(L.t("العصر", "Asr"), isOn: $notifAsr)
                Toggle(L.t("المغرب", "Maghrib"), isOn: $notifMaghrib)
                Toggle(L.t("العشاء", "Isha"), isOn: $notifIsha)
            }
            .font(Theme.bodyFont)
            .tint(Theme.accent)
            .disabled(!notificationsEnabled)
            .onChange(of: notifFajr) { _ in settingsChanged() }
            .onChange(of: notifDhuhr) { _ in settingsChanged() }
            .onChange(of: notifAsr) { _ in settingsChanged() }
            .onChange(of: notifMaghrib) { _ in settingsChanged() }
            .onChange(of: notifIsha) { _ in settingsChanged() }

            Picker(L.t("تذكير قبل الأذان", "Rappel avant l'adhan"), selection: $reminderMinutes) {
                Text(L.t("بدون تذكير", "Sans rappel")).tag(0)
                Text(L.t("قبل 5 دقائق", "5 minutes avant")).tag(5)
                Text(L.t("قبل 10 دقائق", "10 minutes avant")).tag(10)
                Text(L.t("قبل 15 دقيقة", "15 minutes avant")).tag(15)
                Text(L.t("قبل 30 دقيقة", "30 minutes avant")).tag(30)
            }
            .font(Theme.bodyFont)
            .disabled(!notificationsEnabled)
            .onChange(of: reminderMinutes) { _ in settingsChanged() }

            Toggle(L.t("إشعار عند الإقامة", "Notification à l'iqama"), isOn: $iqamaNotificationsEnabled)
                .font(Theme.bodyFont)
                .tint(Theme.accent)
                .disabled(!notificationsEnabled)
                .onChange(of: iqamaNotificationsEnabled) { _ in settingsChanged() }

            Picker(L.t("صوت إشعار الأذان", "Son de la notification d'adhan"), selection: $notificationSoundChoice) {
                Text(L.t("أذان المؤذن المختار", "Adhan du muezzin choisi")).tag("adhan")
                Text(L.t("صوت النظام", "Son système")).tag("system")
            }
            .font(Theme.bodyFont)
            .disabled(!notificationsEnabled)
            .onChange(of: notificationSoundChoice) { _ in settingsChanged() }

            Text(L.t("على الآيفون فقط: عند دخول وقت الصلاة، حتى والتطبيق مغلق، يُسمع بداية أذان المؤذن المختار (نحو 28 ثانية، لأن نظام iOS يحدد صوت الإشعار بـ30 ثانية كحد أقصى). لسماع الأذان كاملًا افتح التطبيق بالضغط على الإشعار، أو اترك التطبيق مفتوحًا فيظهر الأذان كاملًا عند دخول الوقت. إشعارا التذكير والإقامة يبقيان بصوت النظام.", "Sur iPhone uniquement : à l'heure de la prière, même application fermée, tu entends le début de l'adhan du muezzin choisi (environ 28 secondes, car iOS limite le son d'une notification à 30 secondes maximum). Pour l'adhan complet, ouvre l'application en touchant la notification, ou laisse l'application ouverte : l'adhan complet se lance à l'heure. Les notifications de rappel et d'iqama gardent le son système."))
                .font(Theme.isTV ? .system(size: 28) : .footnote)
                .foregroundStyle(.secondary)

            Toggle(L.t("تشغيل الأذان عند دخول الوقت (أثناء فتح التطبيق)", "Lancer l'adhan à l'heure de la prière (application ouverte)"), isOn: $adhanEnabled)
                .font(Theme.bodyFont)
                .tint(Theme.accent)

            Text(L.t("تنبيه: إشعارات الصلاة للآيفون. على Apple TV لا يسمح النظام بهذه الإشعارات ولا يستطيع أي تطبيق أن يفتح نفسه فوق فيلم أو تطبيق آخر. لسماع الأذان على التلفاز اترك هذا التطبيق مفتوحًا، فتظهر شاشة الأذان كاملة عند دخول الوقت.", "Attention : les notifications de prière sont pour l'iPhone. Sur Apple TV, tvOS ne permet pas ces notifications et aucune application ne peut s'ouvrir par-dessus un film ou une autre application. Pour entendre l'adhan sur la télé, laisse cette application ouverte : l'écran d'adhan complet s'affiche à l'heure."))
                .font(Theme.isTV ? .system(size: 28) : .footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private var displayCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle(L.t("العرض", "Affichage"), icon: "sun.max.fill")

            Picker(L.t("المظهر", "Apparence"), selection: $appearanceMode) {
                ForEach(AppearanceMode.allCases) { mode in
                    Text(mode.name).tag(mode.rawValue)
                }
            }
            .font(Theme.bodyFont)

            Picker(L.t("حجم النص", "Taille du texte"), selection: $textSize) {
                ForEach(TextSizeChoice.allCases) { choice in
                    Text(choice.name).tag(choice.rawValue)
                }
            }
            .font(Theme.bodyFont)

            Text(L.t("الوضع الفاتح: خلفية كريمية ونص أخضر غامق. الوضع الداكن: خلفية خضراء زمردية ونص كريمي. التلقائي يتبع إعداد الجهاز.", "Mode clair : fond crème et texte vert foncé. Mode sombre : fond vert émeraude et texte crème. Automatique suit le réglage de l'appareil."))
                .font(Theme.isTV ? .system(size: 28) : .footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }


    private var themeCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle(L.t("اختيار المظهر", "Choix du thème"), icon: "paintpalette.fill")
            Text(L.t("اختر مظهر التطبيق. يُحفظ اختيارك ويُطبق فورًا على التطبيق كله، مع الوضع الفاتح والداكن.",
                     "Choisis le thème de l'application. Ton choix est sauvegardé et appliqué tout de suite à toute l'application, en mode clair comme en mode sombre."))
                .font(Theme.isTV ? .system(size: 28) : .footnote)
                .foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                      spacing: 14) {
                ForEach(ThemeChoice.allCases) { theme in
                    themePreview(theme)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.isTV ? 40 : 20)
        .creamCard(cornerRadius: 24)
    }

    private func themePreview(_ theme: ThemeChoice) -> some View {
        let colors = Theme.previewColors(theme)
        let selected = themeChoice == theme.rawValue
        return Button {
            themeChoice = theme.rawValue
        } label: {
            VStack(spacing: 10) {
                // Aperçu visuel : fond, carte, accent et doré du thème
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(colors[0])
                    VStack(spacing: 6) {
                        Image(systemName: "moon.fill")
                            .foregroundStyle(colors[3])
                        RoundedRectangle(cornerRadius: 8)
                            .fill(colors[1])
                            .frame(height: Theme.isTV ? 44 : 28)
                            .overlay(
                                HStack(spacing: 6) {
                                    Circle().fill(colors[2])
                                        .frame(width: 12, height: 12)
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(colors[3])
                                        .frame(width: 44, height: 8)
                                })
                    }
                    .padding(10)
                }
                .frame(height: Theme.isTV ? 130 : 84)
                HStack(spacing: 8) {
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selected ? Theme.accent : .secondary)
                    Text(theme.name)
                        .font(Theme.bodyFont)
                        .fontWeight(selected ? .bold : .regular)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(12)
            .background(selected ? Theme.accent.opacity(0.12) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18)
                .stroke(selected ? Theme.gold : Theme.gold.opacity(0.35),
                        lineWidth: selected ? 2.5 : 1.5))
        }
        .buttonStyle(TVFocusButtonStyle())
    }

    private var muezzinCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle(L.t("اختيار المؤذن", "Choix du muezzin"), icon: "speaker.wave.2.fill")
            Text(muezzinCardText)
                .font(Theme.isTV ? .system(size: 26) : .footnote)
                .foregroundStyle(.secondary)

            ForEach(Array(AudioPlayerManager.muezzins.enumerated()), id: \.offset) { index, muezzin in
                HStack(spacing: 14) {
                    Button {
                        if adhanIndex != index {
                            adhanIndex = index
                            // Reprogramme les notifications pour que le
                            // son d'adhan suive le nouveau muezzin.
                            settingsChanged()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: adhanIndex == index ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(adhanIndex == index ? Theme.accent : .secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(muezzin.name)
                                    .font(Theme.bodyFont)
                                    .fontWeight(adhanIndex == index ? .bold : .regular)
                                Text(L.t("المصدر: \(muezzin.source)", "Source : \(muezzin.source)"))
                                    .font(Theme.isTV ? .system(size: 24) : .caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .buttonStyle(TVFocusButtonStyle())

                    Spacer()

                    Button {
                        if audio.isPreviewing(index: index) {
                            audio.stop()
                        } else {
                            audio.previewMuezzin(index: index)
                        }
                    } label: {
                        Label(audio.isPreviewing(index: index) ? L.t("إيقاف", "Arrêter") : L.t("سماع", "Écouter"),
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

    private var muezzinCardText: String {
        #if os(iOS)
        return L.t("اختر صوت الأذان من المؤذنين المعروفين. الأذان الكامل لكل مؤذن داخل التطبيق ويعمل بدون إنترنت. يُحفظ اختيارك ويُستعمل في الأذان اليدوي والتلقائي وشاشة الأذان الكاملة، وكذلك في صوت إشعار الصلاة على الآيفون (بداية الأذان). اضغط زر التشغيل لسماع المؤذن قبل الاختيار.",
                   "Choisis la voix de l'adhan parmi les muezzins connus. L'adhan complet de chaque muezzin est dans l'application et marche sans internet. Ton choix est sauvegardé et utilisé pour l'adhan manuel, automatique et plein écran, ainsi que pour le son de la notification de prière sur iPhone (début de l'adhan). Appuie sur le bouton pour écouter avant de choisir.")
        #else
        return L.t("اختر صوت الأذان من المؤذنين المعروفين. يُحفظ اختيارك ويُستعمل في الأذان اليدوي والتلقائي وشاشة الأذان الكاملة، وكذلك في صوت إشعار الصلاة على الآيفون (بداية الأذان). اضغط زر التشغيل لسماع المؤذن قبل الاختيار.", "Choisis la voix de l'adhan parmi les muezzins connus. Ton choix est sauvegardé et utilisé pour l'adhan manuel, automatique et plein écran, ainsi que pour le son de la notification de prière sur iPhone (début de l'adhan). Appuie sur le bouton pour écouter avant de choisir.")
        #endif
    }

    private var cityCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle(L.t("المدينة وطريقة الحساب", "Ville et méthode de calcul"), icon: "location.fill")

            HStack {
                TextField(L.t("المدينة", "Ville"), text: $city)
                    .adaptiveTextFieldStyle()
                    .font(Theme.bodyFont)
                    .tvOnSubmit { settingsChanged() }
                TextField(L.t("الدولة", "Pays"), text: $country)
                    .adaptiveTextFieldStyle()
                    .font(Theme.bodyFont)
                    .tvOnSubmit { settingsChanged() }
            }

            #if os(iOS)
            // Recherche de ville hors ligne : 19 661 villes embarquées
            // avec coordonnées et fuseau, aucun internet.
            HStack(spacing: 10) {
                TextField(L.t("ابحث عن مدينة في العالم", "Chercher une ville du monde"),
                          text: $citySearchText)
                    .adaptiveTextFieldStyle()
                    .font(Theme.bodyFont)
                    .onSubmit { cityResults = OfflineData.searchCities(citySearchText) }
                Button(L.t("بحث", "Chercher")) {
                    cityResults = OfflineData.searchCities(citySearchText)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
            }
            ForEach(cityResults) { found in
                Button {
                    city = found.name
                    country = found.country
                    let defaults = UserDefaults.standard
                    defaults.set(found.name, forKey: "offlineCityName")
                    defaults.set(found.latitude, forKey: "offlineLatitude")
                    defaults.set(found.longitude, forKey: "offlineLongitude")
                    defaults.set(found.timeZoneId, forKey: "offlineTimeZone")
                    cityResults = []
                    citySearchText = ""
                    settingsChanged()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "mappin.circle.fill")
                            .foregroundStyle(Theme.gold)
                        Text("\(found.name), \(found.country)")
                            .font(Theme.bodyFont)
                            .foregroundStyle(Theme.inkOnCream)
                        Spacer()
                        Text(found.timeZoneId)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(TVFocusButtonStyle())
            }
            Text(L.t("المواقيت تُحسب في التطبيق بدون إنترنت لأي مدينة في العالم، مع توقيت المدينة نفسها.",
                     "Les horaires sont calculés dans l'application sans internet, pour toute ville du monde, à l'heure de la ville elle-même."))
                .font(.footnote)
                .foregroundStyle(.secondary)
            #endif

            Picker(L.t("طريقة الحساب", "Méthode de calcul"), selection: $methodId) {
                ForEach(CalculationMethod.all) { method in
                    Text(method.name).tag(method.id)
                }
            }
            .font(Theme.bodyFont)
            .onChange(of: methodId) { _ in settingsChanged() }

            HStack(spacing: 16) {
                Button(L.t("تحديث المواقيت", "Mettre à jour les horaires")) { settingsChanged() }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                Button(L.t("استخدام موقعي", "Utiliser ma position")) {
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

    #if os(iOS)
    /// Carte hors ligne iPhone : ce qui marche sans internet dès
    /// l'installation, ce qui se télécharge une fois, suppression.
    private var offlineCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            cardTitle(L.t("بدون إنترنت", "Sans internet"), icon: "wifi.slash")
            Text(L.t("من أول تثبيت وبدون إنترنت: مواقيت الصلاة محسوبة في التطبيق لأي مدينة في العالم وGuyancourt كما في Mawaqit، صفحات القرآن الـ604، نص القرآن والترجمة الفرنسية والبحث، جميع الأحاديث والأذكار، التقويم الهجري، الأذان الكامل للمؤذنين، والفاتحة وجزء عم بصوت العفاسي.",
                     "Dès l'installation et sans internet : horaires calculés dans l'application pour toute ville du monde et Guyancourt comme Mawaqit, 604 pages du Coran, texte du Coran, traduction française et recherche, tous les hadiths et adhkar, calendrier hijri, adhan complet des muezzins, Al-Fatiha et Juz Amma voix العفاسي."))
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text(L.t("يُنزّل مرة واحدة بالإنترنت: بقية المقرئين الـ19، سورة سورة أو مقرئ كامل، من تبويب التلاوة. بعد التنزيل تعمل التلاوة بدون إنترنت وفي الخلفية وعلى شاشة القفل. مقرئ كامل داخل التطبيق من الأول غير ممكن: أكثر من 1 غيغابايت.",
                     "À télécharger une fois avec internet : le reste des 19 lecteurs, sourate par sourate ou lecteur entier, dans l'onglet Écoute. Après téléchargement, la lecture marche sans internet, en arrière-plan et sur l'écran verrouillé. Un lecteur complet embarqué dès l'installation est impossible : plus d'1 Go."))
                .font(.footnote)
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Text(L.t("الصوت المنزّل: \(offlineAudio.downloadedSizeLabel())",
                         "Audio téléchargé : \(offlineAudio.downloadedSizeLabel())"))
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.inkOnCream)
                Spacer()
                Button(role: .destructive) {
                    offlineAudio.deleteAllDownloaded()
                } label: {
                    Label(L.t("حذف كل الصوت المنزّل", "Supprimer tout l'audio téléchargé"),
                          systemImage: "trash")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)
                .disabled(offlineAudio.downloadedBytes() == 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .creamCard(cornerRadius: 24)
    }
    #endif

    private var mosqueCardText: String {
        #if os(iOS)
        return L.t("إذا كانت المدينة Guyancourt، تُحسب المواقيت في التطبيق بدون إنترنت حسب إعدادات مسجد Guyancourt UMG في Mawaqit، مع الإقامة وصلاة الجمعة. ومع الإنترنت يتحقق التطبيق من Mawaqit أيضًا ويعرض مواقيت المسجد الدقيقة إن نجحت القراءة.",
                   "Si la ville est Guyancourt, les horaires sont calculés dans l'application sans internet selon les réglages de la mosquée Guyancourt UMG sur Mawaqit, avec l'iqama et la prière du vendredi. Avec internet, l'application vérifie aussi Mawaqit et affiche les horaires exacts de la mosquée si la lecture réussit.")
        #else
        return L.t("إذا كانت المدينة Guyancourt، يعرض التطبيق مواقيت مسجد Guyancourt UMG كما في Mawaqit مع الإقامة وصلاة الجمعة. على Apple TV، وعلى الآيفون إن تعذرت قراءة Mawaqit، تُحسب المواقيت حسب إعدادات المسجد في Mawaqit ويُكتب ذلك في شاشة المواقيت.", "Si la ville est Guyancourt, l'application affiche les horaires de la mosquée Guyancourt UMG comme sur Mawaqit, avec l'iqama et la prière du vendredi. Sur Apple TV, et sur iPhone si la lecture Mawaqit échoue, les horaires sont calculés selon les réglages de la mosquée sur Mawaqit, et c'est écrit sur l'écran des horaires.")
        #endif
    }

    private var mosqueCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardTitle(L.t("مواقيت مسجد Guyancourt", "Horaires de la mosquée Guyancourt"), icon: "moon.stars.fill")
            Text(mosqueCardText)
                .font(Theme.isTV ? .system(size: 28) : .footnote)
                .foregroundStyle(.secondary)
            Link(L.t("صفحة المسجد على Mawaqit", "Page de la mosquée sur Mawaqit"), destination: MawaqitService.mosquePageURL)
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.accent)
            Button(L.t("العودة إلى مواقيت Guyancourt", "Revenir aux horaires de Guyancourt")) {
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
