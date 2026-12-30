import Foundation

/// الأحاديث النبوية : priorité صحيح البخاري وصحيح مسلم complets,
/// puis les autres grandes collections.
/// Source : AhmedBaset/hadith-json @v1.2.0 via jsDelivr, sans clé.
/// Couverture mesurée le 30 décembre 2026 : Bukhari 7 277 hadiths /
/// 97 chapitres, Muslim 7 459 / 57, 17 collections, 50 759 hadiths
/// embarqués sur iPhone (même source que Android 1.2).
/// iPhone : les 17 collections sont embarquées, lecture et
/// recherche sans internet dès l'installation. Apple TV inchangée :
/// téléchargement par collection au premier accès, cache ensuite.
/// Limites : مسند أحمد incomplet dans cette source (1 374 hadiths),
/// navigation au niveau كتاب (pas les أبواب fins), recherche côté
/// application dans la collection ouverte, aucun grade séparé
/// (les deux Sahih sont authentiques par définition).
struct HadithCollection: Identifiable, Hashable {
    let id: String          // bukhari, muslim, ...
    let titleAr: String
    let authorAr: String
    let path: String        // chemin dans le dépôt de données
    let expectedCount: Int
    let isSahih: Bool

    var url: URL {
        URL(string: "https://cdn.jsdelivr.net/gh/AhmedBaset/hadith-json@v1.2.0/db/by_book/\(path).json")!
    }

    static let all: [HadithCollection] = [
        HadithCollection(id: "bukhari", titleAr: "صحيح البخاري",
                         authorAr: "الإمام محمد بن إسماعيل البخاري",
                         path: "the_9_books/bukhari", expectedCount: 7277, isSahih: true),
        HadithCollection(id: "muslim", titleAr: "صحيح مسلم",
                         authorAr: "الإمام مسلم بن الحجاج النيسابوري",
                         path: "the_9_books/muslim", expectedCount: 7459, isSahih: true),
        HadithCollection(id: "abudawud", titleAr: "سنن أبي داود",
                         authorAr: "الإمام أبو داود السجستاني",
                         path: "the_9_books/abudawud", expectedCount: 5276, isSahih: false),
        HadithCollection(id: "tirmidhi", titleAr: "جامع الترمذي",
                         authorAr: "الإمام محمد بن عيسى الترمذي",
                         path: "the_9_books/tirmidhi", expectedCount: 4053, isSahih: false),
        HadithCollection(id: "nasai", titleAr: "سنن النسائي",
                         authorAr: "الإمام أحمد بن شعيب النسائي",
                         path: "the_9_books/nasai", expectedCount: 5768, isSahih: false),
        HadithCollection(id: "ibnmajah", titleAr: "سنن ابن ماجه",
                         authorAr: "الإمام محمد بن يزيد ابن ماجه",
                         path: "the_9_books/ibnmajah", expectedCount: 4345, isSahih: false),
        HadithCollection(id: "malik", titleAr: "موطأ مالك",
                         authorAr: "الإمام مالك بن أنس",
                         path: "the_9_books/malik", expectedCount: 1860, isSahih: false),
        HadithCollection(id: "ahmed", titleAr: "مسند أحمد",
                         authorAr: "الإمام أحمد بن حنبل",
                         path: "the_9_books/ahmed", expectedCount: 1374, isSahih: false),
        HadithCollection(id: "darimi", titleAr: "سنن الدارمي",
                         authorAr: "الإمام عبد الله بن عبد الرحمن الدارمي",
                         path: "the_9_books/darimi", expectedCount: 3406, isSahih: false),
        HadithCollection(id: "riyad", titleAr: "رياض الصالحين",
                         authorAr: "الإمام يحيى بن شرف النووي",
                         path: "other_books/riyad_assalihin", expectedCount: 1896, isSahih: false),
        HadithCollection(id: "shamail", titleAr: "الشمائل المحمدية",
                         authorAr: "الإمام محمد بن عيسى الترمذي",
                         path: "other_books/shamail_muhammadiyah", expectedCount: 402, isSahih: false),
        HadithCollection(id: "bulugh", titleAr: "بلوغ المرام",
                         authorAr: "الحافظ ابن حجر العسقلاني",
                         path: "other_books/bulugh_almaram", expectedCount: 1767, isSahih: false),
        HadithCollection(id: "adab", titleAr: "الأدب المفرد",
                         authorAr: "الإمام محمد بن إسماعيل البخاري",
                         path: "other_books/aladab_almufrad", expectedCount: 1326, isSahih: false),
        HadithCollection(id: "mishkat", titleAr: "مشكاة المصابيح",
                         authorAr: "الإمام محمد بن عبد الله التبريزي",
                         path: "other_books/mishkat_almasabih", expectedCount: 4428, isSahih: false),
        HadithCollection(id: "nawawi40", titleAr: "الأربعون النووية",
                         authorAr: "الإمام يحيى بن شرف النووي",
                         path: "forties/nawawi40", expectedCount: 42, isSahih: false),
        HadithCollection(id: "qudsi40", titleAr: "الأربعون القدسية",
                         authorAr: "أحاديث قدسية مختارة",
                         path: "forties/qudsi40", expectedCount: 40, isSahih: false),
        HadithCollection(id: "dehlawi40", titleAr: "أربعون ولي الله الدهلوي",
                         authorAr: "الشاه ولي الله الدهلوي",
                         path: "forties/shahwaliullah40", expectedCount: 40, isSahih: false)
    ]
}

struct HadithChapter: Identifiable, Decodable, Hashable {
    let id: Int
    let arabic: String
}

struct CollectionHadith: Identifiable, Decodable, Hashable {
    let idInBook: Int
    let chapterId: Int
    let arabic: String
    var id: Int { idInBook }
}

struct LoadedCollection {
    let chapters: [HadithChapter]
    let hadiths: [CollectionHadith]
    func hadiths(inChapter chapterId: Int) -> [CollectionHadith] {
        hadiths.filter { $0.chapterId == chapterId && !$0.arabic.isEmpty }
    }
    func chapterTitle(_ chapterId: Int) -> String {
        chapters.first { $0.id == chapterId }?.arabic ?? ""
    }
}

@MainActor
final class HadithService: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var memoryCache: [String: LoadedCollection] = [:]

    private struct RawBook: Decodable {
        let chapters: [HadithChapter]
        let hadiths: [CollectionHadith]
    }

    func load(_ collection: HadithCollection) async -> LoadedCollection? {
        if let cached = memoryCache[collection.id] { return cached }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        #if os(iOS)
        // Embarqué : aucun téléchargement, aucun internet.
        if let loaded = OfflineData.hadithCollection(id: collection.id) {
            memoryCache[collection.id] = loaded
            return loaded
        }
        errorMessage = L.t("تعذر قراءة أحاديث \(collection.title) من التطبيق.",
                           "Impossible de lire les hadiths de \(collection.title) dans l'application.")
        return nil
        #else
        let cacheFile = Self.cacheFile(for: collection.id)
        if let data = try? Data(contentsOf: cacheFile),
           let loaded = Self.decode(data) {
            memoryCache[collection.id] = loaded
            return loaded
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: collection.url)
            guard let loaded = Self.decode(data) else {
                errorMessage = L.t("تعذر قراءة أحاديث \(collection.title).", "Impossible de lire les hadiths de \(collection.title).")
                return nil
            }
            try? data.write(to: cacheFile, options: .atomic)
            memoryCache[collection.id] = loaded
            return loaded
        } catch {
            errorMessage = L.t("تعذر جلب أحاديث \(collection.title). تحقق من اتصال الإنترنت وحاول مرة أخرى.", "Impossible de télécharger les hadiths de \(collection.title). Vérifie ta connexion internet et réessaie.")
            return nil
        }
        #endif
    }

    private static func decode(_ data: Data) -> LoadedCollection? {
        guard let raw = try? JSONDecoder().decode(RawBook.self, from: data) else { return nil }
        return LoadedCollection(chapters: raw.chapters, hadiths: raw.hadiths)
    }

    private static func cacheFile(for id: String) -> URL {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("hadith-\(id)-v1.2.0.json")
    }

    /// Recherche arabe tolérante : sans diacritiques, ة/ه et ي/ى unifiées.
    nonisolated static func normalize(_ text: String) -> String {
        var result = ""
        for scalar in text.unicodeScalars {
            switch scalar.value {
            case 0x064B...0x0652, 0x0670, 0x0640:
                continue  // diacritiques et tatweel
            case 0x0629: result.append("ه")   // ة -> ه
            case 0x0649: result.append("ي")   // ى -> ي
            case 0x0625, 0x0623, 0x0622: result.append("ا")  // إ أ آ -> ا
            default: result.unicodeScalars.append(scalar)
            }
        }
        return result
    }
}
