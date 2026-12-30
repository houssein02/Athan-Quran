import Foundation

/// Données du Coran. iPhone : tout est embarqué sans internet
/// (OfflineData : 114 sourates, 604 pages de versets uthmani +
/// traduction française Muhammad Hamidullah, recherche hors ligne).
/// Apple TV inchangée : sources en ligne testées le 2026-12-30 :
/// - Liste des sourates + pages de début/fin du mushaf :
///   https://api.quran.com/api/v4/chapters?language=fr
///   (114 sourates, champ pages [début, fin], nom arabe et translittéré)
/// - Versets d'une page + juz + traduction française (resource 31,
///   Muhammad Hamidullah) :
///   https://api.quran.com/api/v4/verses/by_page/{page}?translations=31&fields=text_uthmani&per_page=50
/// - Repli si quran.com ne répond pas : https://api.alquran.cloud/v1/surah
///   et /v1/surah/{n} (sans les pages de début).
/// Tout est mis en cache en mémoire pour la session.
@MainActor
final class QuranService: ObservableObject {
    @Published var surahs: [SurahInfo] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var ayahCache: [Int: [Ayah]] = [:]
    private var pageCache: [Int: MushafPageInfo] = [:]

    func surah(number: Int) -> SurahInfo? {
        surahs.first { $0.number == number }
    }

    // MARK: - Liste des sourates

    func loadSurahList() async {
        #if os(iOS)
        if surahs.isEmpty {
            surahs = OfflineData.surahs()
            if surahs.isEmpty {
                errorMessage = L.t("تعذر قراءة قائمة السور من التطبيق.",
                                   "Impossible de lire la liste des sourates dans l'application.")
            }
        }
        return
        #else
        // Déjà chargé avec les pages : rien à faire. Chargé via le
        // repli sans pages : on retente quran.com.
        if !surahs.isEmpty, surahs.first?.startPage != nil { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        if let chapters = await fetchChapters() {
            surahs = chapters
            return
        }
        // Repli : AlQuran Cloud (pas de pages de début/fin).
        do {
            let url = URL(string: "https://api.alquran.cloud/v1/surah")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(SurahListResponse.self, from: data)
            surahs = decoded.data
        } catch {
            errorMessage = L.t("تعذر جلب قائمة السور. تحقق من اتصال الإنترنت.", "Impossible de charger la liste des sourates. Vérifie ta connexion internet.")
        }
        #endif
    }

    /// Recherche hors ligne dans le texte arabe et la traduction
    /// française (iPhone, données embarquées).
    func searchVerses(_ query: String) -> [PageAyah] {
        #if os(iOS)
        return OfflineData.searchVerses(query)
        #else
        return []
        #endif
    }

    private func fetchChapters() async -> [SurahInfo]? {
        guard let url = URL(string: "https://api.quran.com/api/v4/chapters?language=fr") else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(ChaptersResponse.self, from: data)
            guard decoded.chapters.count == 114 else { return nil }
            return decoded.chapters.map { chapter in
                SurahInfo(
                    number: chapter.id,
                    name: "سورة \(chapter.nameArabic)",
                    englishName: chapter.nameSimple,
                    numberOfAyahs: chapter.versesCount,
                    revelationType: chapter.revelationPlace == "makkah" ? "Meccan" : "Medinan",
                    startPage: chapter.pages.first,
                    endPage: chapter.pages.last
                )
            }
        } catch {
            return nil
        }
    }

    // MARK: - Versets d'une sourate (audio verset par verset)

    func loadAyahs(surahNumber: Int) async -> [Ayah] {
        if let cached = ayahCache[surahNumber] { return cached }
        #if os(iOS)
        let ayahs = OfflineData.ayahs(surah: surahNumber)
        ayahCache[surahNumber] = ayahs
        return ayahs
        #else
        do {
            let url = URL(string: "https://api.alquran.cloud/v1/surah/\(surahNumber)")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(SurahDetailResponse.self, from: data)
            let ayahs = decoded.data.ayahs
            ayahCache[surahNumber] = ayahs
            return ayahs
        } catch {
            errorMessage = L.t("تعذر جلب آيات السورة. تحقق من اتصال الإنترنت.", "Impossible de charger les versets de la sourate. Vérifie ta connexion internet.")
            return []
        }
        #endif
    }

    // MARK: - Page du mushaf (métadonnées + traduction française)

    /// Versets de la page, avec juz, sourate de chaque verset et
    /// traduction française. nil si le réseau échoue (l'image de la
    /// page reste affichable sans ces métadonnées).
    func loadPage(_ page: Int) async -> MushafPageInfo? {
        let page = Mushaf.clampPage(page)
        if let cached = pageCache[page] { return cached }
        #if os(iOS)
        let info = OfflineData.pageInfo(page)
        if let info { pageCache[page] = info }
        return info
        #else
        guard let url = URL(string: "https://api.quran.com/api/v4/verses/by_page/\(page)?translations=31&fields=text_uthmani&per_page=50") else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(PageVersesResponse.self, from: data)
            let ayahs: [PageAyah] = decoded.verses.compactMap { verse in
                let parts = verse.verseKey.split(separator: ":")
                guard parts.count == 2,
                      let surahNumber = Int(parts[0]),
                      let numberInSurah = Int(parts[1]) else { return nil }
                return PageAyah(
                    globalNumber: verse.id,
                    surahNumber: surahNumber,
                    numberInSurah: numberInSurah,
                    text: verse.textUthmani.trimmingCharacters(in: .whitespaces),
                    juz: verse.juzNumber,
                    page: verse.pageNumber,
                    translationFr: verse.translations?.first.map { Self.stripHTML($0.text) }
                )
            }
            guard !ayahs.isEmpty else { return nil }
            let info = MushafPageInfo(number: page, ayahs: ayahs)
            pageCache[page] = info
            return info
        } catch {
            return nil
        }
        #endif
    }

    /// Précharge les images des pages voisines dans le cache URL pour
    /// que le swipe soit fluide. Silencieux en cas d'échec.
    func prefetchPageImages(around page: Int, dark: Bool) {
        #if os(iOS)
        // Pages embarquées : rien à précharger.
        return
        #else
        for neighbor in [page - 1, page + 1] where (1...Mushaf.totalPages).contains(neighbor) {
            guard let url = Mushaf.pageImageURL(page: neighbor, dark: dark) else { continue }
            Task.detached(priority: .utility) {
                _ = try? await URLSession.shared.data(from: url)
            }
        }
        #endif
    }

    /// La traduction quran.com contient parfois des notes en HTML
    /// (<sup foot_note=...>), on ne garde que le texte.
    private static func stripHTML(_ text: String) -> String {
        var result = ""
        var insideTag = false
        for character in text {
            if character == "<" { insideTag = true; continue }
            if character == ">" { insideTag = false; continue }
            if !insideTag { result.append(character) }
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Réponses API (privées)

private struct ChaptersResponse: Decodable {
    struct Chapter: Decodable {
        let id: Int
        let revelationPlace: String
        let nameSimple: String
        let nameArabic: String
        let versesCount: Int
        let pages: [Int]

        enum CodingKeys: String, CodingKey {
            case id
            case revelationPlace = "revelation_place"
            case nameSimple = "name_simple"
            case nameArabic = "name_arabic"
            case versesCount = "verses_count"
            case pages
        }
    }
    let chapters: [Chapter]
}

private struct PageVersesResponse: Decodable {
    struct Verse: Decodable {
        struct Translation: Decodable {
            let text: String
        }
        let id: Int
        let verseKey: String
        let textUthmani: String
        let pageNumber: Int
        let juzNumber: Int
        let translations: [Translation]?

        enum CodingKeys: String, CodingKey {
            case id
            case verseKey = "verse_key"
            case textUthmani = "text_uthmani"
            case pageNumber = "page_number"
            case juzNumber = "juz_number"
            case translations
        }
    }
    let verses: [Verse]
}

private struct SurahListResponse: Decodable {
    let data: [SurahInfo]
}

private struct SurahDetailResponse: Decodable {
    struct Payload: Decodable {
        let ayahs: [Ayah]
    }
    let data: Payload
}
