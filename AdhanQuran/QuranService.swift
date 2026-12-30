import Foundation

/// Quran text from the public AlQuran Cloud API (https://api.alquran.cloud). No API key needed.
@MainActor
final class QuranService: ObservableObject {
    @Published var surahs: [SurahInfo] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var ayahCache: [Int: [Ayah]] = [:]

    func loadSurahList() async {
        guard surahs.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let url = URL(string: "https://api.alquran.cloud/v1/surah")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(SurahListResponse.self, from: data)
            surahs = decoded.data
        } catch {
            errorMessage = "تعذر جلب قائمة السور. تحقق من اتصال الإنترنت."
        }
    }

    func loadAyahs(surahNumber: Int) async -> [Ayah] {
        if let cached = ayahCache[surahNumber] { return cached }
        do {
            let url = URL(string: "https://api.alquran.cloud/v1/surah/\(surahNumber)")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(SurahDetailResponse.self, from: data)
            let ayahs = decoded.data.ayahs
            ayahCache[surahNumber] = ayahs
            return ayahs
        } catch {
            errorMessage = "تعذر جلب آيات السورة. تحقق من اتصال الإنترنت."
            return []
        }
    }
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
