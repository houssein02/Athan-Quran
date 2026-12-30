import Foundation
import AVFoundation

/// Plays adhan and Quran recitation from public CDN links.
@MainActor
final class AudioPlayerManager: NSObject, ObservableObject {
    @Published var isPlaying = false
    @Published var nowPlayingTitle: String = ""

    private var queuePlayer: AVQueuePlayer?
    private var endObserver: NSObjectProtocol?

    /// A well-known muezzin (or famous mosque) whose adhan recording
    /// is streamed from a public source. Every URL below was checked
    /// (HTTP 200, audio/mpeg) on 2026-12-30.
    struct Muezzin: Identifiable {
        let nameAr: String
        let sourceAr: String
        let url: String
        var id: String { url }
    }

    /// Choosable muezzins for the adhan sound. The chosen index is
    /// saved in UserDefaults ("adhanIndex") and used for the manual
    /// adhan, the automatic adhan and the full-screen adhan.
    /// Sources: AlAdhan / Islamic Network CDN (cdn.aladhan.com, the
    /// recordings listed on aladhan.com/download-adhans) and the
    /// public Internet Archive collection "adhan_201709"
    /// (archive.org/details/adhan_201709).
    static let muezzins: [Muezzin] = [
        Muezzin(nameAr: "مشاري راشد العفاسي",
                sourceAr: "AlAdhan",
                url: "https://cdn.aladhan.com/audio/adhans/a9.mp3"),
        Muezzin(nameAr: "أحمد النفيس",
                sourceAr: "AlAdhan",
                url: "https://cdn.aladhan.com/audio/adhans/a1.mp3"),
        Muezzin(nameAr: "حافظ مصطفى أوزجان — تركيا",
                sourceAr: "AlAdhan",
                url: "https://cdn.aladhan.com/audio/adhans/a2.mp3"),
        Muezzin(nameAr: "مشاري راشد العفاسي — قناة دبي",
                sourceAr: "AlAdhan",
                url: "https://cdn.aladhan.com/audio/adhans/a4.mp3"),
        Muezzin(nameAr: "مشاري راشد العفاسي — تسجيل آخر",
                sourceAr: "AlAdhan",
                url: "https://cdn.aladhan.com/audio/adhans/a7.mp3"),
        Muezzin(nameAr: "منصور الزهراني",
                sourceAr: "AlAdhan",
                url: "https://cdn.aladhan.com/audio/adhans/a11-mansour-al-zahrani.mp3"),
        Muezzin(nameAr: "أذان الحرم المكي 1",
                sourceAr: "Internet Archive",
                url: "https://archive.org/download/adhan_201709/adhanalhrammecca1.mp3"),
        Muezzin(nameAr: "أذان الحرم المكي 2",
                sourceAr: "Internet Archive",
                url: "https://archive.org/download/adhan_201709/adhanalhrammecca2.mp3"),
        Muezzin(nameAr: "أذان المدينة المنورة",
                sourceAr: "Internet Archive",
                url: "https://archive.org/download/adhan_201709/adhanmedinamonwra.mp3"),
        Muezzin(nameAr: "ناصر القطامي",
                sourceAr: "Internet Archive",
                url: "https://archive.org/download/adhan_201709/adhanaasseralqatami.mp3"),
        Muezzin(nameAr: "محمد رفعت",
                sourceAr: "Internet Archive",
                url: "https://archive.org/download/adhan_201709/adhanmohamedrefat.mp3"),
        Muezzin(nameAr: "أذان المسجد الأقصى",
                sourceAr: "Internet Archive",
                url: "https://archive.org/download/adhan_201709/adhanalaqsamosque.mp3"),
        Muezzin(nameAr: "عبد المجيد السريحي",
                sourceAr: "Internet Archive",
                url: "https://archive.org/download/adhan_201709/adhanabdulamjidsurayhi.mp3")
    ]

    /// Kept for compatibility with older code.
    static var adhanURLs: [(name: String, url: String)] {
        muezzins.map { ($0.nameAr, $0.url) }
    }

    static func muezzin(at index: Int) -> Muezzin {
        muezzins[min(max(index, 0), muezzins.count - 1)]
    }

    func playAdhan(index: Int = 0) {
        let muezzin = Self.muezzin(at: index)
        guard let url = URL(string: muezzin.url) else { return }
        play(urls: [url], title: L.t("أذان \(muezzin.name)", "Adhan - \(muezzin.name)"))
    }

    /// Preview one muezzin's adhan from the settings list.
    func previewMuezzin(index: Int) {
        playAdhan(index: index)
    }

    func isPreviewing(index: Int) -> Bool {
        isPlaying && nowPlayingTitle == "أذان \(Self.muezzin(at: index).nameAr)"
    }

    func playAyah(_ ayah: Ayah, surahName: String, reciter: Reciter) {
        guard let url = reciter.ayahAudioURL(globalAyahNumber: ayah.number) else { return }
        play(urls: [url], title: L.t("\(surahName) - الآية \(ayah.numberInSurah) - \(reciter.name)", "\(surahName) - verset \(ayah.numberInSurah) - \(reciter.name)"))
    }

    func playSurah(_ ayahs: [Ayah], surahName: String, reciter: Reciter) {
        let urls = ayahs.compactMap { reciter.ayahAudioURL(globalAyahNumber: $0.number) }
        guard !urls.isEmpty else { return }
        play(urls: urls, title: "\(surahName) - \(reciter.name)")
    }

    func stop() {
        queuePlayer?.pause()
        queuePlayer = nil
        isPlaying = false
        nowPlayingTitle = ""
        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
            self.endObserver = nil
        }
    }

    /// Configure la session audio sur iPhone uniquement.
    /// AVAudioSession et ses réglages fins (setCategory, setActive,
    /// options de catégorie, route courante, override du port de sortie)
    /// sont indisponibles sur tvOS : GitHub Actions run #13, job tvOS,
    /// 10 erreurs dans ce fichier. Sur Apple TV, AVPlayer/AVQueuePlayer
    /// seuls suffisent, le système gère la sortie audio de la TV.
    private func configureAudioSession() {
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif
    }

    private func play(urls: [URL], title: String) {
        stop()
        configureAudioSession()
        let items = urls.map { AVPlayerItem(url: $0) }
        let player = AVQueuePlayer(items: items)
        queuePlayer = player
        nowPlayingTitle = title
        isPlaying = true
        if let last = items.last {
            endObserver = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: last,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in self?.stop() }
            }
        }
        player.play()
    }
}
