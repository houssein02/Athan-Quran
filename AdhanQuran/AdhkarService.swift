import Foundation

/// حصن المسلم complet embarqué dans l'application : 133 catégories,
/// 302 adhkar, avec nombre de répétitions et référence pour chacun.
/// Source : asellam/HisnElMuslim (licence MIT), transcription du livre
/// de Sa'id ibn Ali ibn Wahf al-Qahtani. Fichier hisn.json dans le bundle,
/// donc disponible hors ligne. Aucun champ « vertu » séparé n'existe dans
/// les sources publiques testées ; la référence est affichée à la place.
enum AdhkarService {
    private struct RawCategory: Decodable {
        struct RawItem: Decodable {
            let text: String
            let count: Int
            let reference: String
        }
        let title: String
        let items: [RawItem]
    }

    static let categories: [AdhkarCategory] = load()

    private static func load() -> [AdhkarCategory] {
        guard let url = Bundle.main.url(forResource: "hisn", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let raw = try? JSONDecoder().decode([RawCategory].self, from: data),
              !raw.isEmpty
        else {
            // Repli : les catégories locales d'origine, jamais d'écran vide.
            return LocalData.adhkarCategories
        }
        return raw.enumerated().map { index, category in
            AdhkarCategory(
                title: category.title,
                icon: icon(for: category.title),
                items: category.items.map {
                    Dhikr(text: $0.text,
                          repeatCount: max(1, $0.count),
                          virtue: $0.reference.isEmpty ? nil : $0.reference)
                })
        }
    }

    private static func icon(for title: String) -> String {
        let t = title
        if t.contains("الصَّبَاح") || t.contains("الصباح") { return "sunrise.fill" }
        if t.contains("الْمَسَاء") || t.contains("المساء") { return "sunset.fill" }
        if t.contains("النَّوْم") || t.contains("النوم") { return "bed.double.fill" }
        if t.contains("الِاسْتِيقَاظ") || t.contains("الاستيقاظ") { return "alarm.fill" }
        if t.contains("الْمَسْجِد") || t.contains("المسجد") { return "building.columns.fill" }
        if t.contains("السَّفَر") || t.contains("السفر") { return "airplane" }
        if t.contains("الْمَنْزِل") || t.contains("المنزل") || t.contains("البيت") { return "house.fill" }
        if t.contains("الصَّلَاة") || t.contains("الصلاة") { return "checkmark.seal.fill" }
        if t.contains("الطَّعَام") || t.contains("الطعام") || t.contains("الأكل") { return "fork.knife" }
        if t.contains("الْوُضُوء") || t.contains("الوضوء") { return "drop.fill" }
        if t.contains("الْأَذَان") || t.contains("الأذان") { return "speaker.wave.2.fill" }
        if t.contains("الْمَرِيض") || t.contains("المريض") || t.contains("المرض") { return "cross.case.fill" }
        if t.contains("الْمَيِّت") || t.contains("الميت") || t.contains("الجنازة") { return "leaf.fill" }
        if t.contains("الْمَطَر") || t.contains("المطر") { return "cloud.rain.fill" }
        if t.contains("الرِّيح") || t.contains("الريح") { return "wind" }
        return "hands.sparkles.fill"
    }
}
