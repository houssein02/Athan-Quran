import Foundation

// MARK: - Prayer times (Aladhan API)

struct PrayerTime: Identifiable, Hashable {
    let id: String          // Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha
    let nameAr: String
    let timeString: String  // "05:12" adhan
    let date: Date
    var iqamaString: String? = nil  // "05:30" iqama at the mosque, when known
}

struct CalculationMethod: Identifiable, Hashable {
    let id: Int
    let nameAr: String

    static let all: [CalculationMethod] = [
        CalculationMethod(id: 12, nameAr: "فرنسا (اتحاد المنظمات الإسلامية)"),
        CalculationMethod(id: 3, nameAr: "رابطة العالم الإسلامي"),
        CalculationMethod(id: 4, nameAr: "أم القرى - مكة المكرمة"),
        CalculationMethod(id: 5, nameAr: "الهيئة المصرية العامة للمساحة"),
        CalculationMethod(id: 2, nameAr: "أمريكا الشمالية ISNA"),
        CalculationMethod(id: 1, nameAr: "كراتشي"),
        CalculationMethod(id: 13, nameAr: "تركيا (ديانت)"),
        CalculationMethod(id: 14, nameAr: "روسيا"),
        CalculationMethod(id: 15, nameAr: "لجنة رؤية الهلال"),
        CalculationMethod(id: 16, nameAr: "دبي"),
        CalculationMethod(id: 17, nameAr: "ماليزيا"),
        CalculationMethod(id: 18, nameAr: "تونس"),
        CalculationMethod(id: 19, nameAr: "الجزائر"),
        CalculationMethod(id: 20, nameAr: "إندونيسيا"),
        CalculationMethod(id: 21, nameAr: "المغرب"),
        CalculationMethod(id: 22, nameAr: "البرتغال"),
        CalculationMethod(id: 23, nameAr: "الأردن")
    ]
}

// MARK: - Quran (AlQuran Cloud API)

struct SurahInfo: Identifiable, Codable, Hashable {
    let number: Int
    let name: String
    let englishName: String
    let numberOfAyahs: Int
    let revelationType: String
    /// Pages du mushaf Madani (604 pages) où la sourate commence/finit.
    /// Renseignées par QuranService via api.quran.com (chapters.pages,
    /// vérifié le 2026-12-30) ; nil si la source de repli est utilisée.
    var startPage: Int? = nil
    var endPage: Int? = nil
    var id: Int { number }
}

struct Ayah: Identifiable, Codable, Hashable {
    let number: Int          // global ayah number 1...6236, used for audio CDN
    let text: String
    let numberInSurah: Int
    var id: Int { number }
}

/// Un verset tel qu'il apparaît sur une page du mushaf, avec sa
/// traduction française (api.quran.com, resource 31 : Muhammad
/// Hamidullah, vérifié le 2026-12-30).
struct PageAyah: Identifiable, Hashable {
    let globalNumber: Int    // 1...6236, pour l'audio CDN verset par verset
    let surahNumber: Int
    let numberInSurah: Int
    let text: String         // texte uthmani
    let juz: Int
    let page: Int
    let translationFr: String?
    var id: Int { globalNumber }
    var reference: String { "\(surahNumber):\(numberInSurah)" }
}

/// Métadonnées d'une page du mushaf (versets, juz, sourates présentes).
struct MushafPageInfo: Identifiable, Hashable {
    let number: Int
    let ayahs: [PageAyah]
    var id: Int { number }
    var juz: Int { ayahs.first?.juz ?? 1 }
    var surahNumbers: [Int] {
        var seen: [Int] = []
        for ayah in ayahs where !seen.contains(ayah.surahNumber) {
            seen.append(ayah.surahNumber)
        }
        return seen
    }
}

/// Signet de lecture sauvegardé localement (JSON dans UserDefaults).
struct QuranBookmark: Identifiable, Codable, Hashable {
    let page: Int
    let surahName: String
    let juz: Int
    let date: Date
    var id: Int { page }
}

/// Le mushaf Madani en 604 pages, images tajwid KFGQPC V4.
/// Source testée le 2026-12-30 (pages 1, 4, 604 en clair et sombre,
/// HTTP 200, PNG 1080x2160) :
/// https://cdn.jsdelivr.net/gh/SakinaDevGroup/mushaf-tajweed-cdn@main/{light|dark}/p{page}.png
/// Miroir de repli testé le même jour (page 4, HTTP 200) :
/// https://raw.githubusercontent.com/SakinaDevGroup/mushaf-tajweed-cdn/main/{light|dark}/p{page}.png
enum Mushaf {
    static let totalPages = 604

    /// Page de début de chaque juz (1...30) dans le mushaf Madani.
    /// Vérifié le 2026-12-30 via api.quran.com verses/by_page :
    /// chaque page listée contient le premier verset du juz
    /// (pour les juz 4, 7, 11 et 26, le juz commence en cours de page).
    static let juzStartPages: [Int] = [
        1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
        201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
        402, 422, 442, 462, 482, 502, 522, 542, 562, 582
    ]

    static func clampPage(_ page: Int) -> Int {
        min(max(page, 1), totalPages)
    }

    static func pageImageURL(page: Int, dark: Bool, mirror: Bool = false) -> URL? {
        let mode = dark ? "dark" : "light"
        let p = clampPage(page)
        if mirror {
            return URL(string: "https://raw.githubusercontent.com/SakinaDevGroup/mushaf-tajweed-cdn/main/\(mode)/p\(p).png")
        }
        return URL(string: "https://cdn.jsdelivr.net/gh/SakinaDevGroup/mushaf-tajweed-cdn@main/\(mode)/p\(p).png")
    }
}

struct Reciter: Identifiable, Hashable {
    let id: String           // AlQuran Cloud audio edition identifier
    let nameAr: String
    let bitrate: Int

    static let all: [Reciter] = [
        Reciter(id: "ar.alafasy", nameAr: "مشاري راشد العفاسي", bitrate: 128),
        Reciter(id: "ar.abdulbasitmurattal", nameAr: "عبد الباسط عبد الصمد (مرتل)", bitrate: 192),
        Reciter(id: "ar.husary", nameAr: "محمود خليل الحصري", bitrate: 128),
        Reciter(id: "ar.minshawi", nameAr: "محمد صديق المنشاوي", bitrate: 128),
        Reciter(id: "ar.mahermuaiqly", nameAr: "ماهر المعيقلي", bitrate: 128),
        Reciter(id: "ar.shaatree", nameAr: "أبو بكر الشاطري", bitrate: 128),
        Reciter(id: "ar.abdullahbasfar", nameAr: "عبد الله بصفر", bitrate: 192),
        Reciter(id: "ar.hudhaify", nameAr: "علي الحذيفي", bitrate: 128),
        Reciter(id: "ar.ahmedajamy", nameAr: "أحمد بن علي العجمي", bitrate: 128),
        Reciter(id: "ar.muhammadjibreel", nameAr: "محمد جبريل", bitrate: 128),
        // Ajoutés en 1.6.0 à la demande de Hosit (« ajoute tout les
        // lecteur dans la liste »). Chaque audio vérifié réellement
        // le 2026-12-30 sur cdn.islamic.network (HEAD versets 1, 262
        // et 6236, HTTP 200 pour les 19 récitateurs). Aucun lecteur
        // dont l'audio ne répond pas n'est dans la liste.
        Reciter(id: "ar.abdurrahmaansudais", nameAr: "عبد الرحمن السديس", bitrate: 192),
        Reciter(id: "ar.saoodshuraym", nameAr: "سعود بن إبراهيم الشريم", bitrate: 64),
        Reciter(id: "ar.abdulsamad", nameAr: "عبد الباسط عبد الصمد (مجود)", bitrate: 64),
        Reciter(id: "ar.husarymujawwad", nameAr: "محمود خليل الحصري (مجود)", bitrate: 128),
        Reciter(id: "ar.hanirifai", nameAr: "هاني الرفاعي", bitrate: 192),
        Reciter(id: "ar.muhammadayyoub", nameAr: "محمد أيوب", bitrate: 128),
        Reciter(id: "ar.ibrahimakhbar", nameAr: "إبراهيم الأخضر", bitrate: 32),
        Reciter(id: "ar.aymanswoaid", nameAr: "أيمن رشدي سويد", bitrate: 64),
        Reciter(id: "ar.parhizgar", nameAr: "شهريار برهيزكار", bitrate: 48)
    ]

    func ayahAudioURL(globalAyahNumber: Int) -> URL? {
        URL(string: "https://cdn.islamic.network/quran/audio/\(bitrate)/\(id)/\(globalAyahNumber).mp3")
    }

    /// Débit du fichier « sourate complète » sur le CDN Islamic Network,
    /// quand il existe. Testé le 2026-12-30 (HEAD, sourates 1, 2, 36, 114) :
    /// seuls Alafasy, Abdul Basit (murattal) et Abdullah Basfar ont un
    /// fichier audio-surah, en 128 kbps uniquement (192 et 64 refusés).
    /// Les autres récitateurs renvoient 403 en audio-surah : pour eux,
    /// la sourate complète est lue verset par verset (file d'attente),
    /// ce qui a aussi été testé (HTTP 200 pour les 10 récitateurs).
    var surahAudioBitrate: Int? {
        switch id {
        case "ar.alafasy", "ar.abdulbasitmurattal", "ar.abdullahbasfar":
            return 128
        default:
            return nil
        }
    }

    /// URL du fichier audio de la sourate complète, nil si le CDN ne
    /// propose pas ce récitateur en fichier unique.
    func surahAudioURL(surahNumber: Int) -> URL? {
        guard let surahAudioBitrate else { return nil }
        return URL(string: "https://cdn.islamic.network/quran/audio-surah/\(surahAudioBitrate)/\(id)/\(surahNumber).mp3")
    }
}

// MARK: - Local content

struct Hadith: Identifiable {
    let id = UUID()
    let text: String
    let narrator: String
    let source: String
}

struct Dhikr: Identifiable {
    var id = UUID()
    let text: String
    let repeatCount: Int
    let virtue: String?
}

struct AdhkarCategory: Identifiable {
    var id = UUID()
    let title: String
    let icon: String
    let items: [Dhikr]
}
