import Foundation

/// Données embarquées dans l'application (dossier Offline, copié
/// tel quel dans le bundle) pour que l'iPhone fonctionne sans
/// internet, comme Android 1.2 : 604 pages du mushaf tajwid,
/// texte du Coran + traduction française des 6 236 versets,
/// 17 collections de hadiths, 19 661 villes du monde, audio
/// Al-Fatiha + Juz Amma (العفاسي) et les 13 adhans complets.
/// Apple TV ne change pas : elle continue d'utiliser les sources
/// en ligne comme avant (le dossier est dans le bundle partagé,
/// mais aucun écran tvOS ne le lit).
enum OfflineData {

    /// URL d'un fichier du dossier Offline dans le bundle.
    static func url(_ relativePath: String) -> URL? {
        guard let resourceURL = Bundle.main.resourceURL else { return nil }
        let url = resourceURL.appendingPathComponent("Offline")
            .appendingPathComponent(relativePath)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    static func data(_ relativePath: String) -> Data? {
        guard let url = url(relativePath) else { return nil }
        return try? Data(contentsOf: url)
    }

    // MARK: - Villes du monde (horaires calculés hors ligne)

    struct City: Identifiable, Hashable {
        let name: String
        let country: String
        let latitude: Double
        let longitude: Double
        let timeZoneId: String
        var id: String { "\(name)|\(country)" }
    }

    private static var citiesCache: [City]?

    /// 19 661 villes embarquées, Guyancourt en premier.
    /// Format du fichier : [[nom, pays, latitude, longitude, fuseau], ...]
    static func cities() -> [City] {
        if let citiesCache { return citiesCache }
        guard let data = data("cities.json"),
              let rows = try? JSONSerialization.jsonObject(with: data) as? [[Any]]
        else { return [] }
        let result: [City] = rows.compactMap { row in
            guard row.count >= 5,
                  let name = row[0] as? String,
                  let country = row[1] as? String,
                  let latitude = (row[2] as? NSNumber)?.doubleValue,
                  let longitude = (row[3] as? NSNumber)?.doubleValue,
                  let timeZoneId = row[4] as? String
            else { return nil }
            return City(name: name, country: country,
                        latitude: latitude, longitude: longitude,
                        timeZoneId: timeZoneId)
        }
        citiesCache = result
        return result
    }

    /// Recherche de ville hors ligne (nom ou pays, sans accents).
    static func searchCities(_ query: String, limit: Int = 30) -> [City] {
        let needle = query.trimmingCharacters(in: .whitespaces)
        guard needle.count >= 2 else { return [] }
        var exact: [City] = []
        var partial: [City] = []
        for city in cities() {
            if city.name.localizedCaseInsensitiveCompare(needle) == .orderedSame {
                exact.append(city)
            } else if city.name.localizedStandardContains(needle)
                        || city.country.localizedStandardContains(needle) {
                partial.append(city)
            }
            if exact.count + partial.count >= limit * 3 { break }
        }
        return Array((exact + partial).prefix(limit))
    }

    /// Ville exacte par nom + pays (insensible à la casse).
    static func city(name: String, country: String) -> City? {
        let wantedName = name.trimmingCharacters(in: .whitespaces)
        let wantedCountry = country.trimmingCharacters(in: .whitespaces)
        return cities().first {
            $0.name.localizedCaseInsensitiveCompare(wantedName) == .orderedSame
                && (wantedCountry.isEmpty
                    || $0.country.localizedCaseInsensitiveCompare(wantedCountry) == .orderedSame)
        } ?? cities().first {
            $0.name.localizedCaseInsensitiveCompare(wantedName) == .orderedSame
        }
    }

    // MARK: - Coran : sourates, versets par page, traduction

    private struct OfflineSurah: Decodable {
        let number: Int
        let name: String
        let english: String
        let ayahs: Int
        let startPage: Int
        let endPage: Int
        let revelation: String
    }

    /// Les 114 sourates embarquées, avec pages de début/fin.
    static func surahs() -> [SurahInfo] {
        guard let data = data("surahs.json"),
              let rows = try? JSONDecoder().decode([OfflineSurah].self, from: data),
              rows.count == 114
        else { return [] }
        return rows.map {
            SurahInfo(number: $0.number,
                      name: "سورة \($0.name)",
                      englishName: $0.english,
                      numberOfAyahs: $0.ayahs,
                      revelationType: $0.revelation,
                      startPage: $0.startPage,
                      endPage: $0.endPage)
        }
    }

    /// Nombre de versets de chaque sourate (1...114), total 6 236.
    static let ayahCounts: [Int] = [
        7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111,
        43, 52, 99, 128, 111, 110, 98, 135, 112, 78, 118, 64,
        77, 227, 93, 88, 69, 60, 34, 30, 73, 54, 45, 83,
        182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29,
        18, 45, 60, 49, 62, 55, 78, 96, 29, 22, 24, 13,
        14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28, 28,
        20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25,
        22, 17, 19, 26, 30, 20, 15, 21, 11, 8, 8, 19,
        5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3,
        6, 3, 5, 4, 5, 6
    ]

    /// Premier verset (numéro global 1...6236) de chaque sourate.
    static func firstGlobalAyah(surah: Int) -> Int {
        guard surah >= 1, surah <= 114 else { return 1 }
        return ayahCounts.prefix(surah - 1).reduce(1, +)
    }

    /// Sourate et numéro dans la sourate d'un verset global.
    static func locate(globalAyah: Int) -> (surah: Int, numberInSurah: Int) {
        var remaining = max(1, globalAyah)
        for (index, count) in ayahCounts.enumerated() {
            if remaining <= count {
                return (index + 1, remaining)
            }
            remaining -= count
        }
        return (114, ayahCounts[113])
    }

    /// Premier verset de chaque juz (référence sourate:verset),
    /// mushaf Madani standard.
    private static let juzStartReferences: [(Int, Int)] = [
        (1, 1), (2, 142), (2, 253), (3, 93), (4, 24), (4, 148),
        (5, 82), (6, 111), (7, 88), (8, 41), (9, 93), (11, 6),
        (12, 53), (15, 1), (17, 1), (18, 75), (21, 1), (23, 1),
        (25, 21), (27, 56), (29, 46), (33, 31), (36, 28), (39, 32),
        (41, 47), (46, 1), (51, 31), (58, 1), (67, 1), (78, 1)
    ]

    static func juz(surah: Int, numberInSurah: Int) -> Int {
        var result = 1
        for (index, start) in juzStartReferences.enumerated() {
            if surah > start.0 || (surah == start.0 && numberInSurah >= start.1) {
                result = index + 1
            } else {
                break
            }
        }
        return result
    }

    private static var pagesCache: [[PageAyah]]?

    /// Les 604 pages : versets uthmani + traduction française
    /// (Muhammad Hamidullah), embarqués. Format du fichier :
    /// pages[page][verset] = [global, "sourate:verset", arabe, français]
    static func quranPages() -> [[PageAyah]] {
        if let pagesCache { return pagesCache }
        guard let data = data("quran-pages.json"),
              let rawPages = try? JSONSerialization.jsonObject(with: data) as? [[[Any]]],
              rawPages.count == Mushaf.totalPages
        else { return [] }
        var result: [[PageAyah]] = []
        result.reserveCapacity(rawPages.count)
        for (pageIndex, rawPage) in rawPages.enumerated() {
            var ayahs: [PageAyah] = []
            for row in rawPage {
                guard row.count >= 4,
                      let global = (row[0] as? NSNumber)?.intValue,
                      let reference = row[1] as? String,
                      let text = row[2] as? String,
                      let translation = row[3] as? String
                else { continue }
                let parts = reference.split(separator: ":")
                guard parts.count == 2,
                      let surah = Int(parts[0]),
                      let numberInSurah = Int(parts[1])
                else { continue }
                ayahs.append(PageAyah(
                    globalNumber: global,
                    surahNumber: surah,
                    numberInSurah: numberInSurah,
                    text: text.trimmingCharacters(in: .whitespacesAndNewlines),
                    juz: juz(surah: surah, numberInSurah: numberInSurah),
                    page: pageIndex + 1,
                    translationFr: translation))
            }
            result.append(ayahs)
        }
        pagesCache = result
        return result
    }

    static func pageInfo(_ page: Int) -> MushafPageInfo? {
        let pages = quranPages()
        let clamped = Mushaf.clampPage(page)
        guard clamped >= 1, clamped <= pages.count,
              !pages[clamped - 1].isEmpty
        else { return nil }
        return MushafPageInfo(number: clamped, ayahs: pages[clamped - 1])
    }

    /// Versets d'une sourate, hors ligne (texte uthmani).
    static func ayahs(surah: Int) -> [Ayah] {
        quranPages().flatMap { $0 }
            .filter { $0.surahNumber == surah }
            .map { Ayah(number: $0.globalNumber, text: $0.text,
                        numberInSurah: $0.numberInSurah) }
    }

    /// Recherche hors ligne dans le texte arabe (sans diacritiques)
    /// et dans la traduction française. 50 résultats maximum.
    static func searchVerses(_ query: String, limit: Int = 50) -> [PageAyah] {
        let needle = query.trimmingCharacters(in: .whitespaces)
        guard needle.count >= 3 else { return [] }
        let normalizedNeedle = HadithService.normalize(needle)
        var results: [PageAyah] = []
        for page in quranPages() {
            for ayah in page {
                if HadithService.normalize(ayah.text).contains(normalizedNeedle)
                    || (ayah.translationFr?.localizedStandardContains(needle) ?? false) {
                    results.append(ayah)
                    if results.count >= limit { return results }
                }
            }
        }
        return results
    }

    // MARK: - Hadiths embarqués

    /// Une collection embarquée. Format du fichier :
    /// {"chapters": [[id, titre], ...],
    ///  "hadiths": [[idDansLeLivre, idChapitre, texte], ...]}
    static func hadithCollection(id: String) -> LoadedCollection? {
        guard let data = data("hadith/\(id).json"),
              let raw = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let rawChapters = raw["chapters"] as? [[Any]],
              let rawHadiths = raw["hadiths"] as? [[Any]]
        else { return nil }
        let chapters: [HadithChapter] = rawChapters.compactMap { row in
            guard row.count >= 2,
                  let chapterId = (row[0] as? NSNumber)?.intValue,
                  let title = row[1] as? String
            else { return nil }
            return HadithChapter(id: chapterId, arabic: title)
        }
        let hadiths: [CollectionHadith] = rawHadiths.compactMap { row in
            guard row.count >= 3,
                  let idInBook = (row[0] as? NSNumber)?.intValue,
                  let chapterId = (row[1] as? NSNumber)?.intValue,
                  let text = row[2] as? String
            else { return nil }
            return CollectionHadith(idInBook: idInBook,
                                    chapterId: chapterId, arabic: text)
        }
        guard !hadiths.isEmpty else { return nil }
        return LoadedCollection(chapters: chapters, hadiths: hadiths)
    }
}
