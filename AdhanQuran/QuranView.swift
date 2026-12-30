import SwiftUI

/// Lecteur du mushaf, plein écran, comme la capture de Hosit :
/// barre haute vert émeraude (index, pilule Juz | Sourate, cercle
/// numéro de page), ornement + numéro, page tajwid en couleurs
/// (images KFGQPC V4, 604 pages, clair/sombre selon le mode),
/// boutons bas Lire / Signets / Défilement automatique / Partager /
/// Traduction / Hifz / Plus. Chaque bouton fonctionne.
/// La lecture audio des sourates complètes est dans l'onglet
/// séparé التلاوة (RecitationView).
struct QuranView: View {
    @StateObject private var service = QuranService()
    @EnvironmentObject private var audio: AudioPlayerManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.layoutDirection) private var layoutDirection
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @AppStorage("reciterId") private var reciterId = Reciter.all[0].id
    /// Dernière page lue, reprise à l'ouverture.
    @AppStorage("quranLastPage") private var page = 1
    @AppStorage("quranBookmarks") private var bookmarksJSON = "[]"
    @AppStorage("quranAutoScrollSeconds") private var autoScrollSeconds = 30.0

    @State private var pageInfo: MushafPageInfo?
    @State private var sheet: QuranSheet?
    @State private var indexTab = 0
    @State private var mirrorPage: Int?
    @State private var imageFailedPage: Int?
    @State private var imageReloadToken = 0
    @State private var playingPage: Int?
    @State private var isLoadingAudio = false
    @State private var message: String?
    @State private var autoScrollOn = false
    @State private var hifzOn = false
    /// Part de la page révélée en mode Hifz (0 = tout masqué, 1 = tout visible).
    @State private var hifzReveal = 0.0
    /// Focus télécommande Apple TV : bouton page suivante au départ.
    @FocusState private var quranFocus: String?

    private enum QuranSheet: Int, Identifiable {
        case index, pagePicker, bookmarks, translation, autoScroll, plus, share
        var id: Int { rawValue }
    }

    private var reciter: Reciter {
        Reciter.all.first { $0.id == reciterId } ?? Reciter.all[0]
    }

    private var isDark: Bool { colorScheme == .dark }

    private var currentSurah: SurahInfo? {
        guard let number = pageInfo?.surahNumbers.first else { return nil }
        return service.surah(number: number)
    }

    private var bookmarks: [QuranBookmark] {
        (try? JSONDecoder().decode([QuranBookmark].self, from: Data(bookmarksJSON.utf8))) ?? []
    }

    private var isBookmarked: Bool { bookmarks.contains { $0.page == page } }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ornamentBar
            pageArea
            if hifzOn { hifzControls }
            if audio.hasActivePlayback { nowPlayingBar }
            if let message {
                Text(message)
                    .font(Theme.isTV ? .system(size: 26) : .footnote)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
            }
            bottomBar
        }
        .background(pageBackground)
        .onAppear {
            #if os(tvOS)
            quranFocus = "nextPage"
            #endif
        }
        .task {
            page = Mushaf.clampPage(page)
            await service.loadSurahList()
        }
        .task(id: page) {
            pageInfo = await service.loadPage(page)
            service.prefetchPageImages(around: page, dark: isDark)
        }
        .task(id: "\(autoScrollOn)-\(autoScrollSeconds)-\(page)") {
            guard autoScrollOn else { return }
            try? await Task.sleep(nanoseconds: UInt64(autoScrollSeconds * 1_000_000_000))
            guard !Task.isCancelled, autoScrollOn else { return }
            if page < Mushaf.totalPages {
                goTo(page: page + 1)
            } else {
                autoScrollOn = false
            }
        }
        .sheet(item: $sheet) { activeSheet in
            sheetContent(activeSheet)
        }
    }

    private var pageBackground: Color {
        isDark ? Color(red: 0.05, green: 0.07, blue: 0.06)
               : Color(red: 0.97, green: 0.96, blue: 0.92)
    }

    // MARK: - Barre haute (vert émeraude, comme la capture)

    private var topBar: some View {
        HStack(spacing: Theme.isTV ? 32 : 14) {
            Button {
                indexTab = 0
                sheet = .index
            } label: {
                Image(systemName: "list.bullet")
                    .font(.system(size: Theme.isTV ? 34 : 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: Theme.isTV ? 76 : 46, height: Theme.isTV ? 76 : 46)
                    .background(Color.white.opacity(0.14))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
            }
            .accessibilityLabel(L.t("فهرس السور والأجزاء", "Index des sourates et des juz"))

            Button {
                indexTab = 0
                sheet = .index
            } label: {
                HStack(spacing: 0) {
                    Text(L.t("الجزء \(pageInfo?.juz ?? 1)", "Juz \(pageInfo?.juz ?? 1)"))
                        .frame(maxWidth: .infinity)
                    Rectangle()
                        .fill(Color(red: 0.25, green: 0.85, blue: 0.55))
                        .frame(width: 1.5, height: Theme.isTV ? 36 : 22)
                    Text(surahPillName)
                        .frame(maxWidth: .infinity)
                        .lineLimit(1)
                }
                .font(.system(size: Theme.isTV ? 32 : 17, weight: .medium))
                .foregroundStyle(.white)
                .padding(.vertical, Theme.isTV ? 20 : 11)
                .background(
                    Capsule().fill(LinearGradient(
                        colors: [Color(red: 0.02, green: 0.42, blue: 0.32),
                                 Color(red: 0.01, green: 0.30, blue: 0.24)],
                        startPoint: .top, endPoint: .bottom))
                )
                .overlay(Capsule().stroke(Color(red: 0.25, green: 0.85, blue: 0.55), lineWidth: 1.2))
            }
            .accessibilityLabel(L.t("اختيار سورة أو جزء", "Choisir une sourate ou un juz"))

            Button {
                sheet = .pagePicker
            } label: {
                Text("\(page)")
                    .font(.system(size: Theme.isTV ? 34 : 19, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: Theme.isTV ? 76 : 46, height: Theme.isTV ? 76 : 46)
                    .background(Color.white.opacity(0.14))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
            }
            .accessibilityLabel(L.t("الذهاب إلى صفحة", "Aller à une page"))
        }
        .padding(.horizontal, Theme.isTV ? 48 : 16)
        .padding(.vertical, Theme.isTV ? 24 : 12)
        .background(
            LinearGradient(
                colors: [Color(red: 0.03, green: 0.38, blue: 0.30),
                         Color(red: 0.01, green: 0.24, blue: 0.19)],
                startPoint: .top, endPoint: .bottom)
        )
        .tvFocusSection()
    }

    private var surahPillName: String {
        guard let surah = currentSurah else {
            return L.t("القرآن الكريم", "Le Saint Coran")
        }
        return L.isFrench ? surah.englishName : surah.name
    }

    /// Ornement + numéro de page, comme en haut de la page imprimée.
    private var ornamentBar: some View {
        HStack(spacing: 10) {
            ornamentLine
            Image(systemName: "diamond")
                .font(.system(size: Theme.isTV ? 22 : 13))
                .foregroundStyle(Theme.gold)
            Text("\(page)")
                .font(.system(size: Theme.isTV ? 40 : 24, weight: .medium, design: .serif))
                .foregroundStyle(isDark ? Color.white : Color.black.opacity(0.85))
            Image(systemName: "diamond")
                .font(.system(size: Theme.isTV ? 22 : 13))
                .foregroundStyle(Theme.gold)
            ornamentLine
        }
        .padding(.horizontal, Theme.isTV ? 60 : 20)
        .padding(.vertical, Theme.isTV ? 14 : 7)
    }

    private var ornamentLine: some View {
        VStack(spacing: 2.5) {
            Rectangle().frame(height: 1)
            Rectangle().frame(height: 1)
        }
        .foregroundStyle(Theme.gold.opacity(0.65))
    }

    // MARK: - Page tajwid

    private var pageArea: some View {
        ZStack {
            pageImage
            if hifzOn && hifzReveal < 1 { hifzVeil }
            HStack {
                pageTurnButton(systemImage: "chevron.left",
                               label: L.t("الصفحة السابقة", "Page précédente")) {
                    goTo(page: page - 1)
                }
                .disabled(page <= 1)
                Spacer()
                pageTurnButton(systemImage: "chevron.right",
                               label: L.t("الصفحة التالية", "Page suivante"),
                               isDefaultFocus: true) {
                    goTo(page: page + 1)
                }
                .disabled(page >= Mushaf.totalPages)
            }
            .padding(.horizontal, Theme.isTV ? 28 : 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func pageTurnButton(systemImage: String, label: String, isDefaultFocus: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: Theme.isTV ? 36 : 20, weight: .bold))
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.isTV ? 84 : 44, height: Theme.isTV ? 84 : 44)
                .background(pageBackground.opacity(0.75))
                .clipShape(Circle())
                .overlay(Circle().stroke(Theme.gold.opacity(0.6), lineWidth: 1))
        }
        .accessibilityLabel(label)
        .focused($quranFocus, equals: isDefaultFocus ? "nextPage" : nil)
    }

    @ViewBuilder
    private var pageImage: some View {
        let useMirror = mirrorPage == page
        if imageFailedPage == page {
            VStack(spacing: 16) {
                Image(systemName: "wifi.slash")
                    .font(.system(size: Theme.isTV ? 60 : 40))
                    .foregroundStyle(Theme.gold)
                Text(L.t("تعذر تحميل الصفحة \(page). تحقق من اتصال الإنترنت.",
                         "Impossible de charger la page \(page). Vérifie ta connexion internet."))
                    .font(Theme.bodyFont)
                    .multilineTextAlignment(.center)
                Button(L.t("إعادة المحاولة", "Réessayer")) {
                    mirrorPage = nil
                    imageFailedPage = nil
                    imageReloadToken += 1
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
            }
            .padding(24)
        } else {
            AsyncImage(url: Mushaf.pageImageURL(page: page, dark: isDark, mirror: useMirror)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                case .failure:
                    ProgressView()
                        .onAppear {
                            // Premier échec : bascule sur le miroir GitHub.
                            // Deuxième échec : message + bouton Réessayer.
                            if mirrorPage != page {
                                mirrorPage = page
                            } else {
                                imageFailedPage = page
                            }
                        }
                default:
                    VStack(spacing: 12) {
                        ProgressView()
                        Text(L.t("جارٍ تحميل الصفحة \(page)…", "Chargement de la page \(page)…"))
                            .font(Theme.bodyFont)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .id("\(page)-\(isDark)-\(useMirror)-\(imageReloadToken)")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            #if os(iOS)
            .gesture(
                DragGesture(minimumDistance: 60)
                    .onEnded { value in
                        // Livre arabe : glisser vers la droite = page
                        // suivante en RTL, page précédente en LTR.
                        let swipedRight = value.translation.width > 60
                        let swipedLeft = value.translation.width < -60
                        guard swipedRight || swipedLeft else { return }
                        let forward = layoutDirection == .rightToLeft ? swipedRight : swipedLeft
                        goTo(page: page + (forward ? 1 : -1))
                    }
            )
            #endif
        }
    }

    /// Voile Hifz : masque le bas de la page, révélé ligne par ligne.
    private var hifzVeil: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                Rectangle()
                    .fill(pageBackground.opacity(0.98))
                    .overlay(alignment: .top) {
                        Rectangle().fill(Theme.gold).frame(height: 2)
                    }
                    .frame(height: geo.size.height * (1 - hifzReveal))
            }
        }
        .allowsHitTesting(false)
    }

    private var hifzControls: some View {
        HStack(spacing: Theme.isTV ? 24 : 10) {
            Text(L.t("الحفظ", "Hifz"))
                .font(Theme.bodyFont.bold())
                .foregroundStyle(Theme.accent)
            Button(L.t("إخفاء الكل", "Tout masquer")) { hifzReveal = 0 }
            Button(L.t("كشف سطر", "Révéler une ligne")) {
                hifzReveal = min(1, hifzReveal + 1.0 / 15.0)
            }
            Button(L.t("كشف الكل", "Tout révéler")) { hifzReveal = 1 }
            Button(L.t("إنهاء", "Quitter")) {
                hifzOn = false
                hifzReveal = 0
            }
        }
        .font(Theme.isTV ? .system(size: 28) : .subheadline)
        .buttonStyle(.bordered)
        .tint(Theme.accent)
        .padding(.horizontal, Theme.isTV ? 40 : 12)
        .padding(.vertical, Theme.isTV ? 16 : 8)
    }

    // MARK: - Lecture en cours + boutons bas (comme la capture)

    private var nowPlayingBar: some View {
        HStack(spacing: Theme.isTV ? 28 : 14) {
            Image(systemName: "speaker.wave.2.fill")
                .foregroundStyle(Theme.accent)
            Text(audio.nowPlayingTitle)
                .font(Theme.isTV ? .system(size: 30) : .subheadline)
                .lineLimit(1)
            Spacer()
            Button {
                audio.togglePause()
            } label: {
                Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: Theme.isTV ? 36 : 22))
            }
            .accessibilityLabel(audio.isPlaying
                ? L.t("إيقاف مؤقت", "Pause")
                : L.t("استئناف", "Reprendre"))
            Button {
                audio.stop()
                playingPage = nil
            } label: {
                Image(systemName: "stop.fill")
                    .font(.system(size: Theme.isTV ? 36 : 22))
            }
            .accessibilityLabel(L.t("إيقاف", "Arrêter"))
        }
        .foregroundStyle(Theme.accent)
        .padding(.horizontal, Theme.isTV ? 48 : 18)
        .padding(.vertical, Theme.isTV ? 18 : 9)
        .background(Theme.card)
    }

    private var bottomBar: some View {
        HStack(alignment: .top, spacing: 0) {
            bottomButton(
                systemImage: isLoadingAudio ? "hourglass" : (playingPage == page && audio.isPlaying ? "pause.circle.fill" : "play.circle.fill"),
                label: L.t("استماع", "Lire"),
                highlighted: playingPage == page && audio.hasActivePlayback
            ) { togglePageAudio() }

            bottomButton(
                systemImage: isBookmarked ? "star.fill" : "star",
                label: L.t("العلامات", "Signets"),
                highlighted: isBookmarked
            ) { sheet = .bookmarks }

            bottomButton(
                systemImage: "chevron.down.2",
                label: L.t("التمرير التلقائي", "Défilement auto"),
                highlighted: autoScrollOn
            ) { sheet = .autoScroll }

            shareButton

            bottomButton(
                systemImage: "text.book.closed",
                label: L.t("الترجمة", "Traduction")
            ) { sheet = .translation }

            bottomButton(
                systemImage: "checkmark.seal.fill",
                label: L.t("الحفظ", "Hifz"),
                highlighted: hifzOn
            ) {
                hifzOn.toggle()
                hifzReveal = 0
            }

            bottomButton(
                systemImage: "ellipsis",
                label: L.t("المزيد", "Plus")
            ) { sheet = .plus }
        }
        .padding(.horizontal, Theme.isTV ? 40 : 4)
        .padding(.top, Theme.isTV ? 20 : 8)
        .padding(.bottom, Theme.isTV ? 28 : 10)
        .background(pageBackground)
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.gold.opacity(0.45)).frame(height: 1)
        }
        .tvFocusSection()
    }

    private func bottomButton(systemImage: String, label: String,
                              highlighted: Bool = false,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            bottomButtonLabel(systemImage: systemImage, label: label, highlighted: highlighted)
        }
        .accessibilityLabel(label)
    }

    private func bottomButtonLabel(systemImage: String, label: String, highlighted: Bool) -> some View {
        VStack(spacing: Theme.isTV ? 10 : 4) {
            Image(systemName: systemImage)
                .font(.system(size: Theme.isTV ? 44 : 26))
                .foregroundStyle(highlighted ? Theme.gold : Theme.accent)
                .frame(width: Theme.isTV ? 88 : 48, height: Theme.isTV ? 88 : 48)
                .background(Color.white.opacity(isDark ? 0.08 : 0.55))
                .clipShape(Circle())
                .overlay(Circle().stroke(Theme.gold.opacity(highlighted ? 0.9 : 0.35),
                                         lineWidth: highlighted ? 2 : 1))
            Text(label)
                .font(.system(size: Theme.isTV ? 26 : 11))
                .foregroundStyle(isDark ? Color.white : Color.black.opacity(0.8))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    /// Partager : feuille de partage système sur iPhone. Sur Apple TV
    /// pas de feuille de partage utile : on affiche le texte et le
    /// lien de la page à recopier.
    @ViewBuilder
    private var shareButton: some View {
        #if os(iOS)
        ShareLink(item: shareText) {
            bottomButtonLabel(systemImage: "square.and.arrow.up",
                              label: L.t("مشاركة", "Partager"),
                              highlighted: false)
        }
        .accessibilityLabel(L.t("مشاركة", "Partager"))
        #else
        bottomButton(systemImage: "square.and.arrow.up",
                     label: L.t("مشاركة", "Partager")) { sheet = .share }
        #endif
    }

    private var shareText: String {
        let surahName = currentSurah.map { L.isFrench ? $0.englishName : $0.name } ?? ""
        let juz = pageInfo?.juz ?? 1
        let imageURL = Mushaf.pageImageURL(page: page, dark: false)?.absoluteString ?? ""
        return L.t("القرآن الكريم - الصفحة \(page) - \(surahName) - الجزء \(juz)\n\(imageURL)",
                   "Le Saint Coran - page \(page) - \(surahName) - Juz \(juz)\n\(imageURL)")
    }

    // MARK: - Actions

    private func goTo(page newPage: Int) {
        let target = Mushaf.clampPage(newPage)
        guard target != page else { return }
        page = target
        message = nil
        if hifzOn { hifzReveal = 0 }
    }

    /// Bouton Lire : lit les versets de la page affichée avec le
    /// récitateur choisi ; re-toucher met en pause / reprend.
    private func togglePageAudio() {
        if playingPage == page, audio.hasActivePlayback {
            audio.togglePause()
            return
        }
        isLoadingAudio = true
        message = nil
        Task {
            let info = await service.loadPage(page)
            isLoadingAudio = false
            guard let info else {
                message = L.t("تعذر تحميل صوت الصفحة. تحقق من اتصال الإنترنت.",
                              "Impossible de charger l'audio de la page. Vérifie ta connexion internet.")
                return
            }
            playingPage = page
            audio.playPageAyahs(info.ayahs, page: page, reciter: reciter)
        }
    }

    private func toggleBookmark() {
        var list = bookmarks
        if let index = list.firstIndex(where: { $0.page == page }) {
            list.remove(at: index)
        } else {
            list.append(QuranBookmark(
                page: page,
                surahName: currentSurah?.name ?? L.t("الصفحة \(page)", "Page \(page)"),
                juz: pageInfo?.juz ?? 1,
                date: Date()))
            list.sort { $0.page < $1.page }
        }
        if let data = try? JSONEncoder().encode(list),
           let json = String(data: data, encoding: .utf8) {
            bookmarksJSON = json
        }
    }

    private func deleteBookmarks(at offsets: IndexSet) {
        var list = bookmarks
        list.remove(atOffsets: offsets)
        if let data = try? JSONEncoder().encode(list),
           let json = String(data: data, encoding: .utf8) {
            bookmarksJSON = json
        }
    }

    // MARK: - Feuilles

    @ViewBuilder
    private func sheetContent(_ activeSheet: QuranSheet) -> some View {
        switch activeSheet {
        case .index:
            QuranIndexSheet(service: service, tab: $indexTab) { target in
                goTo(page: target)
                sheet = nil
            }
        case .pagePicker:
            QuranPagePickerSheet(currentPage: page) { target in
                goTo(page: target)
                sheet = nil
            }
        case .bookmarks:
            QuranBookmarksSheet(
                bookmarks: bookmarks,
                currentPage: page,
                isCurrentBookmarked: isBookmarked,
                onToggleCurrent: { toggleBookmark() },
                onSelect: { target in
                    goTo(page: target)
                    sheet = nil
                },
                onDelete: { deleteBookmarks(at: $0) }
            )
        case .translation:
            QuranTranslationSheet(service: service, page: page)
        case .autoScroll:
            QuranAutoScrollSheet(isOn: $autoScrollOn, seconds: $autoScrollSeconds)
        case .plus:
            QuranPlusSheet(reciterId: $reciterId) { target in
                switch target {
                case .index:
                    indexTab = 0
                    sheet = .index
                case .juz:
                    indexTab = 1
                    sheet = .index
                case .pagePicker:
                    sheet = .pagePicker
                case .bookmarks:
                    sheet = .bookmarks
                }
            }
        case .share:
            QuranShareSheet(text: shareText)
        }
    }
}

// MARK: - Index : sourates (114, avec page de début) et juz (30)

private struct QuranIndexSheet: View {
    @ObservedObject var service: QuranService
    @Binding var tab: Int
    let onSelect: (Int) -> Void
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @State private var searchText = ""

    private var filteredSurahs: [SurahInfo] {
        guard !searchText.isEmpty else { return service.surahs }
        return service.surahs.filter {
            $0.name.contains(searchText)
                || $0.englishName.localizedCaseInsensitiveContains(searchText)
                || String($0.number) == searchText
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker(L.t("الفهرس", "Index"), selection: $tab) {
                    Text(L.t("السور", "Sourates")).tag(0)
                    Text(L.t("الأجزاء", "Juz")).tag(1)
                }
                .adaptiveSegmentedPickerStyle()
                .padding(Theme.isTV ? 32 : 16)

                if tab == 0 {
                    surahList
                } else {
                    juzList
                }
            }
            .islamicScreen()
            .navigationTitle(L.t("الفهرس", "Index"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("إغلاق", "Fermer")) { dismiss() }
                }
            }
        }
        .task { await service.loadSurahList() }
    }

    @ViewBuilder
    private var surahList: some View {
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
                Button {
                    if let startPage = surah.startPage {
                        onSelect(startPage)
                    }
                } label: {
                    HStack(spacing: 16) {
                        Text("\(surah.number)")
                            .font(Theme.bodyFont.bold())
                            .foregroundStyle(.white)
                            .frame(width: Theme.isTV ? 64 : 40, height: Theme.isTV ? 64 : 40)
                            .background(Theme.accent)
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text(L.isFrench ? "\(surah.englishName) - \(surah.name)" : surah.name)
                                .font(Theme.isTV ? .system(size: 36, weight: .semibold) : .title3.bold())
                            Text(surahSubtitle(surah))
                                .font(Theme.isTV ? .system(size: 27) : .subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if let startPage = surah.startPage {
                            Text(L.t("صفحة \(startPage)", "Page \(startPage)"))
                                .font(Theme.isTV ? .system(size: 28) : .subheadline)
                                .foregroundStyle(Theme.gold)
                        }
                    }
                    .padding(.vertical, Theme.isTV ? 12 : 5)
                }
                .disabled(surah.startPage == nil)
            }
            .listStyle(.plain)
            .hiddenScrollContentBackground()
            .searchable(text: $searchText, prompt: L.t("ابحث عن سورة", "Rechercher une sourate"))
        }
    }

    private func surahSubtitle(_ surah: SurahInfo) -> String {
        let place = surah.revelationType == "Meccan"
            ? L.t("مكية", "mecquoise") : L.t("مدنية", "médinoise")
        return L.t("\(surah.numberOfAyahs) آية - \(place)",
                   "\(surah.numberOfAyahs) versets - \(place)")
    }

    private var juzList: some View {
        List(Array(Mushaf.juzStartPages.enumerated()), id: \.offset) { index, startPage in
            Button {
                onSelect(startPage)
            } label: {
                HStack(spacing: 16) {
                    Text("\(index + 1)")
                        .font(Theme.bodyFont.bold())
                        .foregroundStyle(.white)
                        .frame(width: Theme.isTV ? 64 : 40, height: Theme.isTV ? 64 : 40)
                        .background(Theme.accent)
                        .clipShape(Circle())
                    Text(L.t("الجزء \(index + 1)", "Juz \(index + 1)"))
                        .font(Theme.isTV ? .system(size: 36, weight: .semibold) : .title3.bold())
                    Spacer()
                    Text(L.t("صفحة \(startPage)", "Page \(startPage)"))
                        .font(Theme.isTV ? .system(size: 28) : .subheadline)
                        .foregroundStyle(Theme.gold)
                }
                .padding(.vertical, Theme.isTV ? 12 : 5)
            }
        }
        .listStyle(.plain)
        .hiddenScrollContentBackground()
    }
}

// MARK: - Aller à une page (1...604)

private struct QuranPagePickerSheet: View {
    let currentPage: Int
    let onSelect: (Int) -> Void
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @State private var pageText: String
    @State private var sliderValue: Double

    init(currentPage: Int, onSelect: @escaping (Int) -> Void) {
        self.currentPage = currentPage
        self.onSelect = onSelect
        _pageText = State(initialValue: "\(currentPage)")
        _sliderValue = State(initialValue: Double(currentPage))
    }

    private var chosenPage: Int {
        Mushaf.clampPage(Int(pageText) ?? currentPage)
    }

    /// Bouton -/+ pour Apple TV (pas de Stepper/Slider sur tvOS).
    private func pageStepButton(_ label: String, delta: Int) -> some View {
        Button(label) {
            let newPage = Mushaf.clampPage(chosenPage + delta)
            pageText = "\(newPage)"
            sliderValue = Double(newPage)
        }
        .font(Theme.bodyFont)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.isTV ? 40 : 24) {
                Text(L.t("الصفحة \(chosenPage) من \(Mushaf.totalPages)",
                         "Page \(chosenPage) sur \(Mushaf.totalPages)"))
                    .font(Theme.titleFont)
                    .foregroundStyle(Theme.accent)

                HStack(spacing: 16) {
                    TextField(L.t("رقم الصفحة", "Numéro de page"), text: $pageText)
                        .font(Theme.bodyFont)
                        .adaptiveTextFieldStyle()
                        #if os(iOS)
                        .keyboardType(.numberPad)
                        #endif
                        .onChange(of: pageText) { newValue in
                            if let value = Int(newValue) {
                                sliderValue = Double(Mushaf.clampPage(value))
                            }
                        }
                    // Stepper et Slider n'existent pas sur tvOS
                    // (erreur GitHub Actions run #29, job tvOS) :
                    // boutons -/+ pilotables à la télécommande sur
                    // Apple TV, Stepper/Slider sur iPhone seulement.
                    #if os(iOS)
                    Stepper("", value: Binding(
                        get: { chosenPage },
                        set: { newValue in
                            pageText = "\(Mushaf.clampPage(newValue))"
                            sliderValue = Double(Mushaf.clampPage(newValue))
                        }
                    ), in: 1...Mushaf.totalPages)
                    .labelsHidden()
                    #endif
                }

                #if os(iOS)
                Slider(value: $sliderValue, in: 1...Double(Mushaf.totalPages), step: 1)
                    .tint(Theme.accent)
                    .onChange(of: sliderValue) { newValue in
                        pageText = "\(Int(newValue))"
                    }
                #else
                HStack(spacing: 24) {
                    pageStepButton("-10", delta: -10)
                    pageStepButton("-1", delta: -1)
                    pageStepButton("+1", delta: 1)
                    pageStepButton("+10", delta: 10)
                }
                #endif

                Button {
                    onSelect(chosenPage)
                } label: {
                    Label(L.t("اذهب إلى الصفحة", "Aller à la page"), systemImage: "book.fill")
                        .font(Theme.bodyFont)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)

                Spacer()
            }
            .padding(Theme.isTV ? 60 : 24)
            .islamicScreen()
            .navigationTitle(L.t("الذهاب إلى صفحة", "Aller à une page"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("إغلاق", "Fermer")) { dismiss() }
                }
            }
        }
    }
}

// MARK: - Signets

private struct QuranBookmarksSheet: View {
    let bookmarks: [QuranBookmark]
    let currentPage: Int
    let isCurrentBookmarked: Bool
    let onToggleCurrent: () -> Void
    let onSelect: (Int) -> Void
    let onDelete: (IndexSet) -> Void
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appLanguage") private var appLanguage = "ar"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Button {
                    onToggleCurrent()
                } label: {
                    Label(
                        isCurrentBookmarked
                            ? L.t("حذف علامة الصفحة \(currentPage)", "Retirer le signet de la page \(currentPage)")
                            : L.t("إضافة علامة للصفحة \(currentPage)", "Ajouter un signet à la page \(currentPage)"),
                        systemImage: isCurrentBookmarked ? "star.slash" : "star.fill")
                    .font(Theme.bodyFont)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .padding(Theme.isTV ? 32 : 16)

                if bookmarks.isEmpty {
                    Spacer()
                    Text(L.t("لا توجد علامات بعد. أضف علامة للصفحة الحالية لتعود إليها بسرعة.",
                             "Aucun signet pour le moment. Ajoute un signet à la page actuelle pour y revenir vite."))
                        .font(Theme.bodyFont)
                        .multilineTextAlignment(.center)
                        .padding(24)
                    Spacer()
                } else {
                    List {
                        ForEach(bookmarks) { bookmark in
                            Button {
                                onSelect(bookmark.page)
                            } label: {
                                HStack(spacing: 16) {
                                    Image(systemName: "star.fill")
                                        .foregroundStyle(Theme.gold)
                                        .font(.system(size: Theme.isTV ? 36 : 22))
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(L.t("الصفحة \(bookmark.page) - \(bookmark.surahName)",
                                                 "Page \(bookmark.page) - \(bookmark.surahName)"))
                                            .font(Theme.isTV ? .system(size: 34, weight: .semibold) : .headline)
                                        Text(L.t("الجزء \(bookmark.juz)", "Juz \(bookmark.juz)"))
                                            .font(Theme.isTV ? .system(size: 27) : .subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                }
                                .padding(.vertical, Theme.isTV ? 10 : 4)
                            }
                        }
                        .onDelete(perform: onDelete)
                    }
                    .listStyle(.plain)
                    .hiddenScrollContentBackground()
                }
            }
            .islamicScreen()
            .navigationTitle(L.t("العلامات", "Signets"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("إغلاق", "Fermer")) { dismiss() }
                }
            }
        }
    }
}

// MARK: - Traduction française des versets de la page

private struct QuranTranslationSheet: View {
    @ObservedObject var service: QuranService
    let page: Int
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @State private var info: MushafPageInfo?
    @State private var isLoading = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.isTV ? 28 : 16) {
                    if isLoading {
                        ProgressView(L.t("جارٍ جلب الترجمة…", "Chargement de la traduction…"))
                            .font(Theme.bodyFont)
                            .padding(.top, 40)
                    } else if let info {
                        ForEach(info.ayahs) { ayah in
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(ayah.reference)
                                        .font(Theme.isTV ? .system(size: 28, weight: .bold) : .subheadline.bold())
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 4)
                                        .background(Theme.accent)
                                        .clipShape(Capsule())
                                    if let surah = service.surah(number: ayah.surahNumber) {
                                        Text(L.isFrench ? surah.englishName : surah.name)
                                            .font(Theme.isTV ? .system(size: 28) : .subheadline)
                                            .foregroundStyle(Theme.gold)
                                    }
                                    Spacer()
                                }
                                Text(ayah.text)
                                    .font(Theme.quranFont)
                                    .lineSpacing(Theme.isTV ? 16 : 8)
                                    .multilineTextAlignment(.trailing)
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                                if let translation = ayah.translationFr {
                                    Text(translation)
                                        .font(Theme.isTV ? .system(size: 32) : .body)
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .padding(Theme.isTV ? 32 : 16)
                            .creamCard(cornerRadius: 18)
                            .tvFocusable()
                        }
                        Text(L.t("الترجمة الفرنسية: محمد حميد الله (quran.com)",
                                 "Traduction française : Muhammad Hamidullah (quran.com)"))
                            .font(Theme.isTV ? .system(size: 26) : .footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        Text(L.t("تعذر جلب الترجمة. تحقق من اتصال الإنترنت.",
                                 "Impossible de charger la traduction. Vérifie ta connexion internet."))
                            .font(Theme.bodyFont)
                            .foregroundStyle(.red)
                            .padding(.top, 40)
                    }
                }
                .padding(Theme.isTV ? 56 : 20)
            }
            .islamicScreen()
            .navigationTitle(L.t("ترجمة الصفحة \(page)", "Traduction - page \(page)"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("إغلاق", "Fermer")) { dismiss() }
                }
            }
        }
        .task {
            await service.loadSurahList()
            info = await service.loadPage(page)
            isLoading = false
        }
    }
}

// MARK: - Défilement automatique

private struct QuranAutoScrollSheet: View {
    @Binding var isOn: Bool
    @Binding var seconds: Double
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appLanguage") private var appLanguage = "ar"

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.isTV ? 36 : 22) {
                Toggle(isOn: $isOn) {
                    Label(L.t("التمرير التلقائي", "Défilement automatique"),
                          systemImage: "chevron.down.2")
                        .font(Theme.bodyFont)
                }
                .tint(Theme.accent)

                // Stepper n'existe pas sur tvOS (run #29, job tvOS) :
                // boutons -5/+5 à la télécommande sur Apple TV.
                #if os(iOS)
                Stepper(value: $seconds, in: 5...180, step: 5) {
                    Text(L.t("صفحة جديدة كل \(Int(seconds)) ثانية",
                             "Nouvelle page toutes les \(Int(seconds)) secondes"))
                        .font(Theme.bodyFont)
                }
                #else
                HStack(spacing: 32) {
                    Button("-5") { seconds = max(5, seconds - 5) }
                        .font(Theme.bodyFont)
                    Text(L.t("صفحة جديدة كل \(Int(seconds)) ثانية",
                             "Nouvelle page toutes les \(Int(seconds)) secondes"))
                        .font(Theme.bodyFont)
                    Button("+5") { seconds = min(180, seconds + 5) }
                        .font(Theme.bodyFont)
                }
                #endif

                Text(L.t("عند التفعيل، تنتقل الصفحة وحدها بعد الوقت المختار. يتوقف التمرير في الصفحة الأخيرة (604).",
                         "Quand c'est activé, la page avance toute seule après le temps choisi. Le défilement s'arrête à la dernière page (604)."))
                    .font(Theme.isTV ? .system(size: 28) : .subheadline)
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding(Theme.isTV ? 60 : 24)
            .islamicScreen()
            .navigationTitle(L.t("التمرير التلقائي", "Défilement automatique"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("إغلاق", "Fermer")) { dismiss() }
                }
            }
        }
    }
}

// MARK: - Plus : navigation, récitateur, sources

private struct QuranPlusSheet: View {
    enum Target { case index, juz, pagePicker, bookmarks }
    @Binding var reciterId: String
    let onNavigate: (Target) -> Void
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appLanguage") private var appLanguage = "ar"

    var body: some View {
        NavigationStack {
            List {
                Section(L.t("التنقل", "Navigation")) {
                    plusRow(icon: "list.bullet",
                            label: L.t("فهرس السور", "Index des sourates")) { onNavigate(.index) }
                    plusRow(icon: "square.grid.2x2",
                            label: L.t("الأجزاء (1-30)", "Juz (1 à 30)")) { onNavigate(.juz) }
                    plusRow(icon: "book.fill",
                            label: L.t("الذهاب إلى صفحة (1-604)", "Aller à une page (1 à 604)")) { onNavigate(.pagePicker) }
                    plusRow(icon: "star.fill",
                            label: L.t("العلامات", "Signets")) { onNavigate(.bookmarks) }
                }
                Section(L.t("المقرئ لزر الاستماع", "Récitateur du bouton Lire")) {
                    ForEach(Reciter.all) { reciter in
                        Button {
                            reciterId = reciter.id
                        } label: {
                            HStack {
                                Text(reciter.name)
                                    .font(Theme.isTV ? .system(size: 32) : .body)
                                Spacer()
                                if reciter.id == reciterId {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Theme.accent)
                                        .font(.system(size: Theme.isTV ? 32 : 18, weight: .bold))
                                }
                            }
                            .padding(.vertical, Theme.isTV ? 8 : 2)
                        }
                    }
                }
                Section(L.t("المصادر", "Sources")) {
                    Text(L.t("صفحات المصحف المدني (604 صفحة) بالتجويد الملون: صور KFGQPC V4 عبر jsDelivr (SakinaDevGroup/mushaf-tajweed-cdn)، مع مرآة GitHub عند الحاجة. أسماء السور وصفحاتها والترجمة الفرنسية (محمد حميد الله): quran.com. الصوت: cdn.islamic.network. كل ذلك يحتاج اتصال إنترنت.",
                             "Pages du mushaf Madani (604 pages) en tajwid coloré : images KFGQPC V4 via jsDelivr (SakinaDevGroup/mushaf-tajweed-cdn), miroir GitHub en repli. Noms et pages des sourates, traduction française (Muhammad Hamidullah) : quran.com. Audio : cdn.islamic.network. Connexion internet nécessaire."))
                        .font(Theme.isTV ? .system(size: 27) : .footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .hiddenScrollContentBackground()
            .islamicScreen()
            .navigationTitle(L.t("المزيد", "Plus"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("إغلاق", "Fermer")) { dismiss() }
                }
            }
        }
    }

    private func plusRow(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(label, systemImage: icon)
                .font(Theme.isTV ? .system(size: 32) : .body)
                .padding(.vertical, Theme.isTV ? 8 : 2)
        }
    }
}

// MARK: - Partager sur Apple TV (texte + lien à recopier)

private struct QuranShareSheet: View {
    let text: String
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appLanguage") private var appLanguage = "ar"

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.isTV ? 32 : 20) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: Theme.isTV ? 64 : 44))
                    .foregroundStyle(Theme.gold)
                Text(text)
                    .font(Theme.isTV ? .system(size: 34) : .body)
                    .multilineTextAlignment(.center)
                Text(L.t("على الآيفون، زر المشاركة يفتح قائمة المشاركة مباشرة.",
                         "Sur iPhone, le bouton Partager ouvre directement le menu de partage."))
                    .font(Theme.isTV ? .system(size: 27) : .footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Spacer()
            }
            .padding(Theme.isTV ? 60 : 24)
            .islamicScreen()
            .navigationTitle(L.t("مشاركة", "Partager"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("إغلاق", "Fermer")) { dismiss() }
                }
            }
        }
    }
}
