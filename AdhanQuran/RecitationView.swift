import SwiftUI

/// Onglet التلاوة / Écoute : lecture audio des sourates complètes,
/// séparé du lecteur mushaf (QuranView, lecture seulement).
/// 19 récitateurs, 114 sourates avec recherche.
/// iPhone hors ligne : Al-Fatiha + Juz Amma العفاسي embarqués,
/// reste des 19 lecteurs téléchargeable une fois (OfflineAudio),
/// état ✓ visible, suppression par sourate/lecteur. Apple TV
/// inchangée : audio cdn.islamic.network. Testé le 2026-12-30 : fichier
/// sourate unique (audio-surah/128) pour Alafasy, Abdul Basit
/// (murattal) et Abdullah Basfar ; pour les 7 autres récitateurs,
/// la sourate est lue verset par verset en file d'attente.
/// En fin de sourate, la suivante démarre automatiquement.
struct RecitationView: View {
    @StateObject private var service = QuranService()
    @ObservedObject private var offlineAudio = OfflineAudio.shared
    @EnvironmentObject private var audio: AudioPlayerManager
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @AppStorage("reciterId") private var reciterId = Reciter.all[0].id
    @State private var searchText = ""
    @State private var loadingSurahNumber: Int?
    @State private var message: String?
    /// Liste déroulante des lecteurs ouverte (Apple TV).
    @State private var reciterListOpen = false

    private var reciter: Reciter {
        Reciter.all.first { $0.id == reciterId } ?? Reciter.all[0]
    }

    private var filteredSurahs: [SurahInfo] {
        guard !searchText.isEmpty else { return service.surahs }
        return service.surahs.filter {
            $0.name.contains(searchText)
                || $0.englishName.localizedCaseInsensitiveContains(searchText)
                || String($0.number) == searchText
        }
    }

    private var currentSurah: SurahInfo? {
        guard let number = audio.currentSurahNumber else { return nil }
        return service.surah(number: number)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                reciterPicker
                #if os(iOS)
                offlineCard
                #endif
                #if os(tvOS)
                TVSearchBar(prompt: L.t("ابحث عن سورة", "Rechercher une sourate")) {
                    searchText = $0
                }
                #endif
                if let message {
                    Text(message)
                        .font(Theme.isTV ? .system(size: 27) : .footnote)
                        .foregroundStyle(.red)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                }
                content
                if audio.hasActivePlayback {
                    nowPlayingBar
                }
            }
            .islamicScreen()
            .navigationTitle(L.t("التلاوة", "Écoute"))
            .adaptiveSearchable(text: $searchText, prompt: L.t("ابحث عن سورة", "Rechercher une sourate"))
        }
        .task {
            await service.loadSurahList()
            // Enchaînement automatique de la sourate suivante.
            // Ne réagit qu'à la fin naturelle d'une sourate complète
            // (l'adhan et la lecture de page passent nil).
            // Écran verrouillé / télécommande : suivant et précédent.
            audio.onNextSurah = { stepSurah(by: 1) }
            audio.onPreviousSurah = { stepSurah(by: -1) }
            audio.onPlaybackEnded = { endedSurah in
                guard let endedSurah, endedSurah < 114 else { return }
                Task { @MainActor in
                    if service.surahs.isEmpty { await service.loadSurahList() }
                    if let next = service.surah(number: endedSurah + 1) {
                        play(next)
                    }
                }
            }
        }
    }

    #if os(iOS)
    /// Carte hors ligne iPhone, dite honnêtement : embarqué dès
    /// l'installation, reste à télécharger une fois.
    private var offlineCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "wifi.slash")
                    .foregroundStyle(Theme.gold)
                Text(L.t("بدون إنترنت: \(offlineAudio.offlineSurahCount(reciter: reciter))/114 سورة لهذا المقرئ",
                         "Sans internet : \(offlineAudio.offlineSurahCount(reciter: reciter))/114 sourates pour ce lecteur"))
                    .font(.subheadline.bold())
                    .foregroundStyle(Theme.inkOnCream)
                Spacer()
            }
            Text(L.t("الفاتحة وجزء عم بصوت العفاسي داخل التطبيق من أول تثبيت. بقية المقرئين تُنزّل مرة واحدة بالإنترنت، سورة سورة بزر التنزيل أو المقرئ كاملًا، ثم تعمل بدون إنترنت. علامة ✓ تعني أن السورة جاهزة بدون إنترنت.",
                     "Al-Fatiha et Juz Amma, voix العفاسي, sont dans l'application dès l'installation. Le reste des lecteurs se télécharge une fois avec internet, sourate par sourate avec le bouton de téléchargement ou lecteur entier, puis marche sans internet. La coche ✓ veut dire sourate prête sans internet."))
                .font(.footnote)
                .foregroundStyle(Theme.inkOnCream.opacity(0.75))
            if let downloadingKey = offlineAudio.downloadingKey {
                VStack(alignment: .leading, spacing: 6) {
                    ProgressView(value: offlineAudio.progress)
                        .tint(Theme.accent)
                    HStack {
                        Text(L.t("جارٍ التنزيل… \(Int(offlineAudio.progress * 100))٪",
                                 "Téléchargement… \(Int(offlineAudio.progress * 100)) %"))
                            .font(.footnote)
                            .foregroundStyle(Theme.inkOnCream.opacity(0.8))
                        Spacer()
                        Button(L.t("إلغاء", "Annuler")) {
                            offlineAudio.cancelDownload()
                        }
                        .font(.footnote.bold())
                        .foregroundStyle(.red)
                    }
                    .id(downloadingKey)
                }
            } else {
                HStack(spacing: 12) {
                    Button {
                        offlineAudio.downloadWholeReciter(reciter: reciter)
                    } label: {
                        Label(L.t("تنزيل المقرئ كاملًا", "Télécharger le lecteur entier"),
                              systemImage: "arrow.down.circle.fill")
                            .font(.subheadline.bold())
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                    .disabled(offlineAudio.offlineSurahCount(reciter: reciter) >= 114)
                    Button(role: .destructive) {
                        offlineAudio.deleteReciter(reciter: reciter)
                    } label: {
                        Label(L.t("حذف المنزّل", "Supprimer téléchargé"),
                              systemImage: "trash")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)
                }
            }
            if let error = offlineAudio.errorMessage {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Theme.card)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.gold.opacity(0.45)).frame(height: 1)
        }
    }
    #endif

    // MARK: - Choix du récitateur

    @ViewBuilder
    private var reciterPicker: some View {
        #if os(tvOS)
        // Apple TV : liste déroulante propre, noms des 19 lecteurs
        // en entier et lisibles (le Picker système les affichait
        // mal, retour de Hosit). Bouton focusable avec le lecteur
        // actuel en entier, flèche bas ; la liste s'ouvre dessous,
        // chaque nom est un bouton focusable pleine largeur,
        // coche sur le lecteur choisi, choix sauvegardé (reciterId).
        VStack(alignment: .leading, spacing: 16) {
            Button {
                reciterListOpen.toggle()
            } label: {
                HStack(spacing: 18) {
                    Label(L.t("المقرئ", "Récitateur"), systemImage: "person.wave.2.fill")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(Theme.accent)
                    Text(reciter.name)
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(Theme.inkOnCream)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: reciterListOpen ? "chevron.up" : "chevron.down")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(Theme.gold)
                }
                .padding(.horizontal, 28)
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18)
                    .stroke(Theme.gold.opacity(0.75), lineWidth: 1.5))
            }
            .buttonStyle(TVFocusButtonStyle())
            .accessibilityLabel(L.t("اختيار المقرئ - \(reciter.name)",
                                    "Choisir le récitateur - \(reciter.name)"))

            if reciterListOpen {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(Reciter.all) { item in
                            Button {
                                reciterId = item.id
                                reciterListOpen = false
                            } label: {
                                HStack(spacing: 18) {
                                    Image(systemName: item.id == reciterId
                                          ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 36))
                                        .foregroundStyle(item.id == reciterId
                                                         ? Theme.accent : .secondary)
                                    Text(item.name)
                                        .font(.system(size: 38,
                                                      weight: item.id == reciterId ? .bold : .regular))
                                        .foregroundStyle(Theme.inkOnCream)
                                        .lineLimit(1)
                                    Spacer()
                                }
                                .padding(.horizontal, 28)
                                .padding(.vertical, 18)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(item.id == reciterId
                                            ? Theme.accent.opacity(0.14) : Theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .overlay(RoundedRectangle(cornerRadius: 16)
                                    .stroke(Theme.gold.opacity(0.45), lineWidth: 1))
                            }
                            .buttonStyle(TVFocusButtonStyle())
                        }
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 6)
                }
                .frame(maxHeight: 460)
            }
        }
        .padding(.horizontal, 48)
        .padding(.top, 28)
        .padding(.bottom, 8)
        #else
        HStack(spacing: 14) {
            Label(L.t("المقرئ", "Récitateur"), systemImage: "person.wave.2.fill")
                .font(Theme.bodyFont.bold())
                .foregroundStyle(Theme.accent)
            Picker(L.t("المقرئ", "Récitateur"), selection: $reciterId) {
                ForEach(Reciter.all) { item in
                    Text(item.name).tag(item.id)
                }
            }
            .font(Theme.bodyFont)
            Spacer()
        }
        .padding(16)
        .background(Theme.card)
        .foregroundStyle(Theme.inkOnCream)
        #endif
    }

    // MARK: - Liste des sourates

    @ViewBuilder
    private var content: some View {
        if service.isLoading && service.surahs.isEmpty {
            Spacer()
            ProgressView(L.t("جارٍ جلب السور…", "Chargement des sourates…")).font(Theme.bodyFont)
            Spacer()
        } else if let error = service.errorMessage, service.surahs.isEmpty {
            Spacer()
            VStack(spacing: 16) {
                Text(error).font(Theme.bodyFont).foregroundStyle(.red)
                Button(L.t("إعادة المحاولة", "Réessayer")) {
                    Task { await service.loadSurahList() }
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
            }
            Spacer()
        } else {
            List(filteredSurahs) { surah in
                surahRow(surah)
                    .iosReadableListRow()
            }
            .listStyle(.plain)
            .hiddenScrollContentBackground()
        }
    }

    private func surahRow(_ surah: SurahInfo) -> some View {
        let isCurrent = audio.currentSurahNumber == surah.number
            && audio.currentReciterId == reciter.id
            && audio.hasActivePlayback
        return HStack(spacing: 4) {
        Button {
            play(surah)
        } label: {
            HStack(spacing: 16) {
                Text("\(surah.number)")
                    .font(Theme.bodyFont.bold())
                    .foregroundStyle(.white)
                    .frame(width: Theme.isTV ? 64 : 40, height: Theme.isTV ? 64 : 40)
                    .background(isCurrent ? Theme.gold : Theme.accent)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(L.isFrench ? "\(surah.englishName) - \(surah.name)" : surah.name)
                        .font(Theme.isTV ? .system(size: 38, weight: .semibold) : .title3.bold())
                    Text(surahSubtitle(surah))
                        .font(Theme.isTV ? .system(size: 28) : .subheadline)
                        .foregroundStyle(Theme.listSecondary)
                }
                Spacer()
                if loadingSurahNumber == surah.number {
                    ProgressView()
                } else {
                    Image(systemName: isCurrent && audio.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: Theme.isTV ? 56 : 34))
                        .foregroundStyle(Theme.accent)
                }
            }
            .padding(.vertical, Theme.isTV ? 14 : 6)
        }
        .accessibilityLabel(L.t("استماع \(surah.name)", "Écouter \(surah.englishName)"))
        #if os(iOS)
        downloadControl(surah)
        #endif
        }
    }

    #if os(iOS)
    /// Bouton téléchargement / coche hors ligne / suppression,
    /// à côté de chaque sourate sur iPhone.
    @ViewBuilder
    private func downloadControl(_ surah: SurahInfo) -> some View {
        let key = "\(reciter.id)|\(surah.number)"
        if offlineAudio.downloadingKey == key {
            VStack(spacing: 2) {
                ProgressView()
                Text("\(Int(offlineAudio.progress * 100))٪")
                    .font(.caption2)
                    .foregroundStyle(Theme.listSecondary)
            }
            .frame(width: 44)
        } else if offlineAudio.isSurahOffline(reciter: reciter, surah: surah.number) {
            Menu {
                if offlineAudio.isSurahEmbedded(reciter: reciter, surah: surah.number) {
                    Text(L.t("داخل التطبيق من أول تثبيت", "Dans l'application dès l'installation"))
                } else {
                    Button(role: .destructive) {
                        offlineAudio.deleteSurah(reciter: reciter, surah: surah.number)
                    } label: {
                        Label(L.t("حذف التنزيل", "Supprimer le téléchargement"),
                              systemImage: "trash")
                    }
                }
            } label: {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(L.t("جاهزة بدون إنترنت", "Prête sans internet"))
        } else {
            Button {
                offlineAudio.downloadSurah(reciter: reciter, surah: surah.number)
            } label: {
                Image(systemName: "arrow.down.circle")
                    .font(.system(size: 24))
                    .foregroundStyle(Theme.gold)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.borderless)
            .disabled(offlineAudio.downloadingKey != nil)
            .accessibilityLabel(L.t("تنزيل \(surah.name) للاستماع بدون إنترنت",
                                    "Télécharger \(surah.englishName) pour écouter sans internet"))
        }
    }
    #endif

    private func surahSubtitle(_ surah: SurahInfo) -> String {
        let place = surah.revelationType == "Meccan"
            ? L.t("مكية", "mecquoise") : L.t("مدنية", "médinoise")
        var text = L.t("\(surah.numberOfAyahs) آية - \(place)",
                       "\(surah.numberOfAyahs) versets - \(place)")
        if let startPage = surah.startPage {
            text += L.t(" - صفحة \(startPage)", " - page \(startPage)")
        }
        return text
    }

    // MARK: - Barre de lecture en cours

    private var nowPlayingBar: some View {
        HStack(spacing: Theme.isTV ? 36 : 20) {
            VStack(alignment: .leading, spacing: 2) {
                Text(audio.nowPlayingTitle)
                    .font(Theme.isTV ? .system(size: 34, weight: .semibold) : .headline)
                    .lineLimit(1)
                if let currentSurah {
                    Text(L.t("سورة \(currentSurah.number) من 114",
                             "Sourate \(currentSurah.number) sur 114"))
                        .font(Theme.isTV ? .system(size: 26) : .footnote)
                        .foregroundStyle(Theme.isTV ? Color.secondary : Theme.inkOnCream.opacity(0.72))
                }
            }
            Spacer()
            controlButton(systemImage: "backward.fill",
                          label: L.t("السورة السابقة", "Sourate précédente")) {
                stepSurah(by: -1)
            }
            .disabled((audio.currentSurahNumber ?? 1) <= 1)

            controlButton(systemImage: audio.isPlaying ? "pause.circle.fill" : "play.circle.fill",
                          label: audio.isPlaying ? L.t("إيقاف مؤقت", "Pause") : L.t("استئناف", "Reprendre"),
                          big: true) {
                audio.togglePause()
            }

            controlButton(systemImage: "forward.fill",
                          label: L.t("السورة التالية", "Sourate suivante")) {
                stepSurah(by: 1)
            }
            .disabled((audio.currentSurahNumber ?? 114) >= 114)

            controlButton(systemImage: "stop.fill",
                          label: L.t("إيقاف", "Arrêter")) {
                audio.stop()
            }
        }
        .foregroundStyle(Theme.isTV ? Theme.accent : Theme.inkOnCream)
        .padding(.horizontal, Theme.isTV ? 48 : 18)
        .padding(.vertical, Theme.isTV ? 26 : 14)
        .liquidGlassPlayer()
        .padding(.horizontal, Theme.isTV ? 0 : 12)
        .padding(.vertical, Theme.isTV ? 0 : 6)
    }

    private func controlButton(systemImage: String, label: String,
                               big: Bool = false,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: Theme.isTV ? (big ? 76 : 48) : (big ? 46 : 28)))
        }
        .accessibilityLabel(label)
    }

    // MARK: - Lecture

    /// Toucher la sourate en cours = pause/reprise. Sinon, démarrage :
    /// fichier sourate unique si le CDN le propose pour ce récitateur,
    /// sinon file d'attente verset par verset.
    private func play(_ surah: SurahInfo) {
        message = nil
        if audio.currentSurahNumber == surah.number,
           audio.currentReciterId == reciter.id,
           audio.hasActivePlayback {
            audio.togglePause()
            return
        }
        if reciter.surahAudioURL(surahNumber: surah.number) != nil {
            audio.playSurahFile(surah: surah, reciter: reciter)
            return
        }
        loadingSurahNumber = surah.number
        Task {
            let ayahs = await service.loadAyahs(surahNumber: surah.number)
            loadingSurahNumber = nil
            guard !ayahs.isEmpty else {
                #if os(iOS)
                message = L.t("تعذر قراءة آيات السورة من التطبيق.",
                              "Impossible de lire les versets de la sourate dans l'application.")
                #else
                message = L.t("تعذر تحميل صوت السورة. تحقق من اتصال الإنترنت.",
                              "Impossible de charger l'audio de la sourate. Vérifie ta connexion internet.")
                #endif
                return
            }
            audio.playSurah(ayahs, surahName: surah.name, reciter: reciter, surahNumber: surah.number)
        }
    }

    private func stepSurah(by delta: Int) {
        guard let current = audio.currentSurahNumber else { return }
        let target = current + delta
        guard (1...114).contains(target),
              let surah = service.surah(number: target) else { return }
        // Forcer un nouveau démarrage même si la cible semble "en cours".
        audio.stop()
        play(surah)
    }
}
