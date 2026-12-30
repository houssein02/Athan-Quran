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
    var id: Int { number }
}

struct Ayah: Identifiable, Codable, Hashable {
    let number: Int          // global ayah number 1...6236, used for audio CDN
    let text: String
    let numberInSurah: Int
    var id: Int { number }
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
        Reciter(id: "ar.muhammadjibreel", nameAr: "محمد جبريل", bitrate: 128)
    ]

    func ayahAudioURL(globalAyahNumber: Int) -> URL? {
        URL(string: "https://cdn.islamic.network/quran/audio/\(bitrate)/\(id)/\(globalAyahNumber).mp3")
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
