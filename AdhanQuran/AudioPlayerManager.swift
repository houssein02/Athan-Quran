import Foundation
import AVFoundation
import MediaPlayer
#if canImport(UIKit)
import UIKit
#endif

/// Lecture adhan et récitation. iPhone : fichiers locaux d'abord
/// (adhans complets embarqués, Al-Fatiha + Juz Amma العفاسي
/// embarqués, sourates téléchargées une fois), en ligne seulement
/// pour ce qui n'est pas encore sur l'appareil. Apple TV inchangée :
/// liens CDN publics comme avant.
@MainActor
final class AudioPlayerManager: NSObject, ObservableObject {
    /// true seulement quand le son sort réellement (false en pause).
    @Published var isPlaying = false
    /// true quand une lecture est en pause et peut reprendre.
    @Published var isPaused = false
    @Published var nowPlayingTitle: String = ""
    /// Sourate en cours de lecture complète (onglet التلاوة), sinon nil.
    @Published var currentSurahNumber: Int? = nil
    /// Récitateur de la lecture Coran en cours, sinon nil.
    @Published var currentReciterId: String? = nil

    /// true si une lecture existe, en cours ou en pause.
    var hasActivePlayback: Bool { isPlaying || isPaused }

    /// Appelé uniquement quand une lecture se termine naturellement
    /// (jamais sur stop()), avec le numéro de sourate si c'était une
    /// sourate complète. L'onglet التلاوة s'en sert pour enchaîner
    /// la sourate suivante ; l'adhan et la lecture de page passent nil.
    var onPlaybackEnded: ((Int?) -> Void)?

    /// Commandes suivant/précédent de l'écran verrouillé.
    /// Sourate complète : posées par l'onglet التلاوة.
    /// Page du mushaf : posées par le lecteur Coran.
    var onNextSurah: (() -> Void)?
    var onPreviousSurah: (() -> Void)?
    var onNextPage: (() -> Void)?
    var onPreviousPage: (() -> Void)?

    /// Page du mushaf en cours de lecture, sinon nil.
    private(set) var currentPageNumber: Int? = nil
    private var lockTitle = ""
    private var lockArtist = "Athan Pro"
    private var timeObserver: Any?
    private var remoteCommandsReady = false

    private var queuePlayer: AVQueuePlayer?
    private var endObserver: NSObjectProtocol?
    private var statusObserver: NSKeyValueObservation?
    private var interruptionObserver: NSObjectProtocol?
    /// true si la lecture a été coupée par une interruption
    /// (appel, Siri) et doit reprendre toute seule après.
    private var resumeAfterInterruption = false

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
        #if os(iOS)
        // Adhan complet embarqué : aucun internet nécessaire.
        let safeIndex = min(max(index, 0), Self.muezzins.count - 1)
        if let local = OfflineData.url("adhan/adhan\(safeIndex).m4a") {
            play(urls: [local], title: L.t("أذان \(muezzin.name)", "Adhan - \(muezzin.name)"), artist: muezzin.nameAr)
            return
        }
        #endif
        guard let url = URL(string: muezzin.url) else { return }
        play(urls: [url], title: L.t("أذان \(muezzin.name)", "Adhan - \(muezzin.name)"), artist: muezzin.nameAr)
    }

    /// Preview one muezzin's adhan from the settings list.
    func previewMuezzin(index: Int) {
        playAdhan(index: index)
    }

    func isPreviewing(index: Int) -> Bool {
        isPlaying && nowPlayingTitle == "أذان \(Self.muezzin(at: index).nameAr)"
    }

    func playAyah(_ ayah: Ayah, surahName: String, reciter: Reciter) {
        guard let url = OfflineAudio.playbackURL(reciter: reciter, globalAyah: ayah.number) else { return }
        play(urls: [url],
             title: L.t("\(surahName) - الآية \(ayah.numberInSurah) - \(reciter.name)", "\(surahName) - verset \(ayah.numberInSurah) - \(reciter.name)"),
             artist: reciter.name, reciterId: reciter.id)
    }

    /// Sourate complète lue verset par verset (file d'attente).
    /// Utilisée pour les récitateurs sans fichier sourate unique.
    func playSurah(_ ayahs: [Ayah], surahName: String, reciter: Reciter, surahNumber: Int? = nil) {
        let urls = ayahs.compactMap { OfflineAudio.playbackURL(reciter: reciter, globalAyah: $0.number) }
        guard !urls.isEmpty else { return }
        play(urls: urls, title: "\(surahName) - \(reciter.name)",
             artist: reciter.name, lockTitle: surahName,
             surahNumber: surahNumber, reciterId: reciter.id)
    }

    /// Sourate complète en un seul fichier MP3 (CDN audio-surah,
    /// disponible pour 3 récitateurs, voir Reciter.surahAudioBitrate).
    func playSurahFile(surah: SurahInfo, reciter: Reciter) {
        #if os(iOS)
        // Sourate complète hors ligne (embarquée ou téléchargée) :
        // lecture verset par verset depuis les fichiers locaux.
        if let localURLs = OfflineAudio.localSurahURLs(reciter: reciter, surah: surah.number) {
            play(urls: localURLs, title: "\(surah.name) - \(reciter.name)",
                 artist: reciter.name, lockTitle: surah.name,
                 surahNumber: surah.number, reciterId: reciter.id)
            return
        }
        #endif
        guard let url = reciter.surahAudioURL(surahNumber: surah.number) else { return }
        play(urls: [url], title: "\(surah.name) - \(reciter.name)",
             artist: reciter.name, lockTitle: surah.name,
             surahNumber: surah.number, reciterId: reciter.id)
    }

    /// Lit les versets d'une page du mushaf, dans l'ordre.
    func playPageAyahs(_ ayahs: [PageAyah], page: Int, reciter: Reciter) {
        let urls = ayahs.compactMap { OfflineAudio.playbackURL(reciter: reciter, globalAyah: $0.globalNumber) }
        guard !urls.isEmpty else { return }
        play(urls: urls,
             title: L.t("الصفحة \(page) - \(reciter.name)", "Page \(page) - \(reciter.name)"),
             artist: reciter.name,
             lockTitle: L.t("الصفحة \(page)", "Page \(page)"),
             pageNumber: page, reciterId: reciter.id)
    }

    func pause() {
        guard isPlaying else { return }
        queuePlayer?.pause()
        isPlaying = false
        isPaused = true
        updateNowPlaying()
    }

    func resume() {
        guard isPaused, queuePlayer != nil else { return }
        configureAudioSession()
        queuePlayer?.play()
        isPaused = false
        isPlaying = true
        updateNowPlaying()
    }

    func togglePause() {
        if isPlaying { pause() } else if isPaused { resume() }
    }

    func stop() {
        if let timeObserver, let queuePlayer {
            queuePlayer.removeTimeObserver(timeObserver)
        }
        timeObserver = nil
        statusObserver?.invalidate()
        statusObserver = nil
        resumeAfterInterruption = false
        queuePlayer?.pause()
        queuePlayer = nil
        currentPageNumber = nil
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        MPNowPlayingInfoCenter.default().playbackState = .stopped
        isPlaying = false
        isPaused = false
        nowPlayingTitle = ""
        currentSurahNumber = nil
        currentReciterId = nil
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
        // Catégorie lecture longue durée : indispensable pour que la
        // lecture continue application en arrière-plan et écran
        // verrouillé, avec le lecteur sur l'écran verrouillé
        // (retour de Hosit : la lecture s'arrêtait en sortant de
        // l'application). Le mode audio en arrière-plan est aussi
        // déclaré en clair dans Info.plist (UIBackgroundModes).
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default,
                                 policy: .longFormAudio, options: [])
        try? session.setActive(true)
        UIApplication.shared.beginReceivingRemoteControlEvents()
        observeInterruptions()
        #endif
    }

    /// Appel entrant, Siri, alarme : pause pendant l'interruption,
    /// reprise automatique après si le système l'autorise.
    private func observeInterruptions() {
        #if os(iOS)
        guard interruptionObserver == nil else { return }
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            Task { @MainActor in
                guard let self,
                      let raw = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                      let type = AVAudioSession.InterruptionType(rawValue: raw)
                else { return }
                switch type {
                case .began:
                    if self.isPlaying {
                        self.resumeAfterInterruption = true
                        self.pause()
                    }
                case .ended:
                    let optionsRaw = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
                    let options = AVAudioSession.InterruptionOptions(rawValue: optionsRaw)
                    if self.resumeAfterInterruption, options.contains(.shouldResume) {
                        self.resumeAfterInterruption = false
                        self.resume()
                    }
                @unknown default:
                    break
                }
            }
        }
        #endif
    }

    private func play(urls: [URL], title: String, artist: String = "Athan Pro", lockTitle: String? = nil, surahNumber: Int? = nil, pageNumber: Int? = nil, reciterId: String? = nil) {
        stop()
        configureAudioSession()
        let items = urls.map { AVPlayerItem(url: $0) }
        let player = AVQueuePlayer(items: items)
        // Ne pas attendre un long tampon avant de jouer : en
        // arrière-plan, un lecteur qui attend peut être suspendu
        // par iOS et la lecture ne démarre jamais.
        player.automaticallyWaitsToMinimizeStalling = false
        queuePlayer = player
        // État réel du lecteur suivi en continu : l'écran verrouillé
        // et les boutons restent justes même après un blocage réseau.
        statusObserver = player.observe(\.timeControlStatus, options: [.new]) {
            [weak self] player, _ in
            Task { @MainActor in
                guard let self, self.queuePlayer === player else { return }
                switch player.timeControlStatus {
                case .playing:
                    self.isPlaying = true
                    self.isPaused = false
                case .paused:
                    if self.hasActivePlayback {
                        self.isPlaying = false
                        self.isPaused = true
                    }
                case .waitingToPlayAtSpecifiedRate:
                    break
                @unknown default:
                    break
                }
                self.updateNowPlaying()
            }
        }
        nowPlayingTitle = title
        self.lockTitle = lockTitle ?? title
        lockArtist = artist
        currentSurahNumber = surahNumber
        currentPageNumber = pageNumber
        currentReciterId = reciterId
        isPaused = false
        isPlaying = true
        if let last = items.last {
            endObserver = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: last,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    guard let self else { return }
                    let endedSurah = self.currentSurahNumber
                    self.stop()
                    self.onPlaybackEnded?(endedSurah)
                }
            }
        }
        setupRemoteCommands()
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 1, preferredTimescale: 1),
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.updateNowPlaying() }
        }
        player.play()
        updateNowPlaying()
    }

    // MARK: - Écran verrouillé (iPhone) et télécommande (Apple TV)

    /// Lecteur de l'écran verrouillé : poster Athan Pro, titre
    /// (sourate ou page), récitateur, position et durée du fichier
    /// en cours. En lecture verset par verset, position et durée
    /// sont celles du verset en cours, pas de la sourate entière.
    private func updateNowPlaying() {
        guard hasActivePlayback, let player = queuePlayer else { return }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: lockTitle,
            MPMediaItemPropertyArtist: lockArtist,
            MPMediaItemPropertyAlbumTitle: "Athan Pro",
            MPMediaItemPropertyMediaType: MPMediaType.music.rawValue,
            MPNowPlayingInfoPropertyIsLiveStream: false,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
        if let artwork = Self.posterArtwork {
            info[MPMediaItemPropertyArtwork] = artwork
        }
        if let item = player.currentItem {
            let elapsed = CMTimeGetSeconds(player.currentTime())
            if elapsed.isFinite, elapsed >= 0 {
                info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = elapsed
            }
            let duration = CMTimeGetSeconds(item.duration)
            if duration.isFinite, duration > 0 {
                info[MPMediaItemPropertyPlaybackDuration] = duration
            }
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
        MPNowPlayingInfoCenter.default().playbackState = isPlaying ? .playing : .paused
    }

    private static var posterArtwork: MPMediaItemArtwork? = {
        #if canImport(UIKit)
        guard let url = Bundle.main.url(forResource: "NowPlayingPoster", withExtension: "png"),
              let image = UIImage(contentsOfFile: url.path) else { return nil }
        return MPMediaItemArtwork(boundsSize: image.size) { _ in image }
        #else
        return nil
        #endif
    }()

    /// Commandes lecture, pause, suivant, précédent et position,
    /// pour l'écran verrouillé, le centre de contrôle, les écouteurs
    /// et la télécommande Apple TV.
    private func setupRemoteCommands() {
        guard !remoteCommandsReady else { return }
        remoteCommandsReady = true
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.isEnabled = true
        center.pauseCommand.isEnabled = true
        center.togglePlayPauseCommand.isEnabled = true
        center.nextTrackCommand.isEnabled = true
        center.previousTrackCommand.isEnabled = true
        center.changePlaybackPositionCommand.isEnabled = true
        center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.resume() }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.pause() }
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.togglePause() }
            return .success
        }
        center.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.currentSurahNumber != nil { self.onNextSurah?() }
                else if self.currentPageNumber != nil { self.onNextPage?() }
            }
            return .success
        }
        center.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.currentSurahNumber != nil { self.onPreviousSurah?() }
                else if self.currentPageNumber != nil { self.onPreviousPage?() }
            }
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            let seconds = event.positionTime
            Task { @MainActor in
                guard let self, let player = self.queuePlayer else { return }
                await player.seek(to: CMTime(seconds: seconds, preferredTimescale: 600))
                self.updateNowPlaying()
            }
            return .success
        }
    }
}
