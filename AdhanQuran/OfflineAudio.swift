import Foundation

/// Audio hors ligne sur iPhone, comme Android 1.2, dit honnêtement
/// dans l'application :
/// - Embarqué dès l'installation : Al-Fatiha + Juz Amma
///   (sourates 1 et 78 à 114), voix de العفاسي, 571 versets,
///   dans Offline/audio/ar.alafasy/<verset global>.m4a.
/// - Le reste des 19 lecteurs se télécharge une fois avec
///   internet, sourate par sourate ou lecteur entier, dans
///   Documents/OfflineAudio/<lecteur>/<sourate>/<verset>.mp3.
///   Une fois téléchargé, lecture sans internet, arrière-plan
///   et écran verrouillé comme avant. Suppression par sourate,
///   par lecteur ou de tout l'audio téléchargé.
/// Un lecteur complet embarqué ferait plus d'1 Go : impossible
/// dans une application raisonnable, c'est écrit dans l'onglet
/// التلاوة et les Réglages.
/// Apple TV inchangée : lecture en ligne comme avant, ce
/// gestionnaire ne sert que sur iPhone.
@MainActor
final class OfflineAudio: ObservableObject {
    static let shared = OfflineAudio()

    /// Téléchargement en cours : "lecteur|sourate" ou "lecteur|tout".
    @Published var downloadingKey: String?
    /// Progression 0...1 du téléchargement en cours.
    @Published var progress: Double = 0
    /// Change à chaque téléchargement/suppression pour rafraîchir
    /// les coches et compteurs des écrans.
    @Published var revision = 0
    @Published var errorMessage: String?

    private var downloadTask: Task<Void, Never>?

    private init() {}

    // MARK: - Chemins

    private static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private static var rootDirectory: URL {
        documentsDirectory.appendingPathComponent("OfflineAudio", isDirectory: true)
    }

    private static func downloadedURL(reciterId: String, surah: Int, globalAyah: Int) -> URL {
        rootDirectory
            .appendingPathComponent(reciterId, isDirectory: true)
            .appendingPathComponent(String(surah), isDirectory: true)
            .appendingPathComponent("\(globalAyah).mp3")
    }

    /// Fichier embarqué (Al-Fatiha + Juz Amma, العفاسي seulement).
    private static func embeddedURL(reciterId: String, globalAyah: Int) -> URL? {
        guard reciterId == "ar.alafasy" else { return nil }
        return OfflineData.url("audio/ar.alafasy/\(globalAyah).m4a")
    }

    /// URL locale d'un verset si elle existe (embarquée ou
    /// téléchargée), sinon nil : l'appelant lit alors en ligne.
    static func localURL(reciter: Reciter, globalAyah: Int) -> URL? {
        #if os(iOS)
        let surah = OfflineData.locate(globalAyah: globalAyah).surah
        let downloaded = downloadedURL(reciterId: reciter.id, surah: surah,
                                       globalAyah: globalAyah)
        if FileManager.default.fileExists(atPath: downloaded.path) {
            return downloaded
        }
        return embeddedURL(reciterId: reciter.id, globalAyah: globalAyah)
        #else
        return nil
        #endif
    }

    /// URL de lecture d'un verset : locale si possible (iPhone),
    /// sinon en ligne comme avant.
    static func playbackURL(reciter: Reciter, globalAyah: Int) -> URL? {
        localURL(reciter: reciter, globalAyah: globalAyah)
            ?? reciter.ayahAudioURL(globalAyahNumber: globalAyah)
    }

    /// URLs locales de toute une sourate si elle est complète
    /// hors ligne (embarquée ou téléchargée), sinon nil.
    static func localSurahURLs(reciter: Reciter, surah: Int) -> [URL]? {
        #if os(iOS)
        guard surah >= 1, surah <= 114 else { return nil }
        let first = OfflineData.firstGlobalAyah(surah: surah)
        let count = OfflineData.ayahCounts[surah - 1]
        var urls: [URL] = []
        for global in first..<(first + count) {
            guard let url = localURL(reciter: reciter, globalAyah: global)
            else { return nil }
            urls.append(url)
        }
        return urls
        #else
        return nil
        #endif
    }

    // MARK: - État visible

    /// Sourate complète hors ligne (embarquée ou téléchargée).
    func isSurahOffline(reciter: Reciter, surah: Int) -> Bool {
        Self.localSurahURLs(reciter: reciter, surah: surah) != nil
    }

    /// Sourate embarquée dès l'installation (sans téléchargement).
    func isSurahEmbedded(reciter: Reciter, surah: Int) -> Bool {
        reciter.id == "ar.alafasy" && (surah == 1 || surah >= 78)
    }

    /// Nombre de sourates hors ligne pour ce lecteur, sur 114.
    func offlineSurahCount(reciter: Reciter) -> Int {
        (1...114).filter { isSurahOffline(reciter: reciter, surah: $0) }.count
    }

    /// Taille totale de l'audio téléchargé, en octets.
    func downloadedBytes() -> Int64 {
        guard let enumerator = FileManager.default.enumerator(
            at: Self.rootDirectory,
            includingPropertiesForKeys: [.fileSizeKey]) else { return 0 }
        var total: Int64 = 0
        for case let url as URL in enumerator {
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            total += Int64(size)
        }
        return total
    }

    func downloadedSizeLabel() -> String {
        let bytes = downloadedBytes()
        if bytes == 0 { return L.t("لا شيء", "rien") }
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }

    // MARK: - Téléchargement (une fois, avec internet)

    func downloadSurah(reciter: Reciter, surah: Int) {
        guard downloadingKey == nil else { return }
        downloadingKey = "\(reciter.id)|\(surah)"
        progress = 0
        errorMessage = nil
        downloadTask = Task {
            let ok = await downloadSurahFiles(reciter: reciter, surah: surah) { done, total in
                self.progress = total > 0 ? Double(done) / Double(total) : 0
            }
            if !ok, !Task.isCancelled {
                errorMessage = L.t("تعذر التنزيل. تحقق من اتصال الإنترنت وحاول مرة أخرى.",
                                   "Téléchargement impossible. Vérifie ta connexion internet et réessaie.")
            }
            downloadingKey = nil
            progress = 0
            revision += 1
        }
    }

    func downloadWholeReciter(reciter: Reciter) {
        guard downloadingKey == nil else { return }
        downloadingKey = "\(reciter.id)|tout"
        progress = 0
        errorMessage = nil
        downloadTask = Task {
            var allOk = true
            for surah in 1...114 {
                if Task.isCancelled { break }
                if isSurahOffline(reciter: reciter, surah: surah) {
                    progress = Double(surah) / 114
                    continue
                }
                let ok = await downloadSurahFiles(reciter: reciter, surah: surah) { done, total in
                    let surahProgress = total > 0 ? Double(done) / Double(total) : 0
                    self.progress = (Double(surah - 1) + surahProgress) / 114
                }
                if !ok { allOk = false; break }
                revision += 1
            }
            if !allOk, !Task.isCancelled {
                errorMessage = L.t("تعذر التنزيل. تحقق من اتصال الإنترنت وحاول مرة أخرى.",
                                   "Téléchargement impossible. Vérifie ta connexion internet et réessaie.")
            }
            downloadingKey = nil
            progress = 0
            revision += 1
        }
    }

    func cancelDownload() {
        downloadTask?.cancel()
        downloadTask = nil
        downloadingKey = nil
        progress = 0
        revision += 1
    }

    /// Télécharge les versets manquants d'une sourate, un par un.
    /// Les fichiers déjà là (embarqués ou téléchargés) sont gardés.
    private func downloadSurahFiles(reciter: Reciter, surah: Int,
                                    onProgress: (Int, Int) -> Void) async -> Bool {
        let first = OfflineData.firstGlobalAyah(surah: surah)
        let count = OfflineData.ayahCounts[surah - 1]
        let directory = Self.rootDirectory
            .appendingPathComponent(reciter.id, isDirectory: true)
            .appendingPathComponent(String(surah), isDirectory: true)
        do {
            try FileManager.default.createDirectory(
                at: directory, withIntermediateDirectories: true)
            // Audio retéléchargeable : pas de sauvegarde iCloud.
            var root = Self.rootDirectory
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? root.setResourceValues(values)
        } catch {
            return false
        }
        var done = 0
        for global in first..<(first + count) {
            if Task.isCancelled { return false }
            if Self.localURL(reciter: reciter, globalAyah: global) != nil {
                done += 1
                onProgress(done, count)
                continue
            }
            guard let remote = reciter.ayahAudioURL(globalAyahNumber: global)
            else { return false }
            do {
                let (data, response) = try await URLSession.shared.data(from: remote)
                guard let http = response as? HTTPURLResponse,
                      http.statusCode == 200, data.count > 1000
                else { return false }
                let destination = Self.downloadedURL(
                    reciterId: reciter.id, surah: surah, globalAyah: global)
                try data.write(to: destination, options: .atomic)
            } catch {
                return false
            }
            done += 1
            onProgress(done, count)
        }
        return true
    }

    // MARK: - Suppression

    func deleteSurah(reciter: Reciter, surah: Int) {
        let directory = Self.rootDirectory
            .appendingPathComponent(reciter.id, isDirectory: true)
            .appendingPathComponent(String(surah), isDirectory: true)
        try? FileManager.default.removeItem(at: directory)
        revision += 1
    }

    func deleteReciter(reciter: Reciter) {
        let directory = Self.rootDirectory
            .appendingPathComponent(reciter.id, isDirectory: true)
        try? FileManager.default.removeItem(at: directory)
        revision += 1
    }

    func deleteAllDownloaded() {
        try? FileManager.default.removeItem(at: Self.rootDirectory)
        revision += 1
    }
}
