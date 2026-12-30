import Foundation
#if os(iOS)
import WebKit
#endif

/// Horaires exacts de la mosquée de Guyancourt UMG, comme sur Mawaqit.
///
/// Voies testées le 30 décembre 2026 : l'API Mawaqit répond 401 sans clé,
/// aucun conf.json public, la page statique ne contient pas les heures.
/// La seule voie sans clé est de charger la page publique de la mosquée
/// dans une WKWebView (iOS) et de lire les horaires qu'elle affiche,
/// via window.prayer.confData, avec repli sur le DOM rendu.
/// Aucune clé inventée, aucun décodage du payload obfusqué.
/// tvOS n'a pas WKWebView : repli calcul selon les réglages UMG
/// observés sur Mawaqit (voir PrayerService.applyGuyancourtUMGAdjustments).
struct MosqueTimes: Codable {
    var fajr: String
    var sunrise: String
    var dhuhr: String
    var asr: String
    var maghrib: String
    var isha: String
    var iqama: [String]      // 5 valeurs, "HH:MM" ou "+N"
    var jumua: String?
    var jumua2: String?
    var fetchedAt: Date
}

enum MawaqitService {
    static let mosquePageURL = URL(string: "https://mawaqit.net/fr/mosquee-de-guyancourt-guyancourt-782800-france")!
    private static let cacheKey = "mawaqitGuyancourtCache"
    private static let cacheDayKey = "mawaqitGuyancourtCacheDay"

    static func cachedToday() -> MosqueTimes? {
        let today = dayStamp(Date())
        guard UserDefaults.standard.string(forKey: cacheDayKey) == today,
              let data = UserDefaults.standard.data(forKey: cacheKey),
              let times = try? JSONDecoder().decode(MosqueTimes.self, from: data)
        else { return nil }
        return times
    }

    static func store(_ times: MosqueTimes) {
        if let data = try? JSONEncoder().encode(times) {
            UserDefaults.standard.set(data, forKey: cacheKey)
            UserDefaults.standard.set(dayStamp(Date()), forKey: cacheDayKey)
        }
    }

    private static func dayStamp(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    #if os(iOS)
    @MainActor
    static func fetch() async -> MosqueTimes? {
        if let cached = cachedToday() { return cached }
        let fetcher = MawaqitWebFetcher()
        guard let times = await fetcher.load() else { return nil }
        store(times)
        return times
    }
    #else
    static func fetch() async -> MosqueTimes? { nil }
    #endif
}

#if os(iOS)
/// WKWebView cachée qui charge la page publique de la mosquée et lit
/// les horaires affichés. Validation stricte des formats avant acceptation.
@MainActor
private final class MawaqitWebFetcher: NSObject, WKNavigationDelegate {
    private var webView: WKWebView?
    private var continuation: CheckedContinuation<MosqueTimes?, Never>?
    private var attempts = 0
    private var finished = false

    func load() async -> MosqueTimes? {
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            let config = WKWebViewConfiguration()
            config.websiteDataStore = .nonPersistent()
            let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                                    configuration: config)
            webView.navigationDelegate = self
            webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15"
            self.webView = webView
            webView.load(URLRequest(url: MawaqitService.mosquePageURL,
                                    cachePolicy: .reloadIgnoringLocalCacheData,
                                    timeoutInterval: 20))
            // Timeout global : 20 secondes, puis repli honnête.
            DispatchQueue.main.asyncAfter(deadline: .now() + 20) { [weak self] in
                self?.finish(nil)
            }
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Task { @MainActor in self.poll() }
    }

    nonisolated func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        Task { @MainActor in self.finish(nil) }
    }

    nonisolated func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        Task { @MainActor in self.finish(nil) }
    }

    private func poll() {
        guard !finished, let webView else { return }
        attempts += 1
        webView.evaluateJavaScript(Self.extractionScript) { [weak self] result, _ in
            Task { @MainActor in
                guard let self, !self.finished else { return }
                if let json = result as? String, let times = Self.parse(json) {
                    self.finish(times)
                } else if self.attempts < 30 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                        self?.poll()
                    }
                } else {
                    self.finish(nil)
                }
            }
        }
    }

    private func finish(_ times: MosqueTimes?) {
        guard !finished else { return }
        finished = true
        webView?.stopLoading()
        webView = nil
        continuation?.resume(returning: times)
        continuation = nil
    }

    /// Lit window.prayer.confData pour la date explicite du jour
    /// (évite le piège du soir où la page affiche demain),
    /// avec repli sur le DOM rendu (.prayers .time / .wait).
    private static let extractionScript = """
    (() => {
      try {
        const cd = (window.prayer && window.prayer.confData)
                || (typeof confData !== 'undefined' ? confData : null);
        const now = new Date();
        if (cd && cd.calendar && cd.calendar[now.getMonth()]) {
          const today = cd.calendar[now.getMonth()][now.getDate()];
          const iqama = (cd.iqamaCalendar && cd.iqamaCalendar[now.getMonth()])
            ? cd.iqamaCalendar[now.getMonth()][now.getDate()] : [];
          if (today && today.length >= 6) {
            return JSON.stringify({today: today, iqama: iqama || [],
              jumua: cd.jumua || null, jumua2: cd.jumua2 || null});
          }
        }
        const names = Array.from(document.querySelectorAll('.prayers .name'))
          .map(e => e.textContent.trim());
        const times = Array.from(document.querySelectorAll('.prayers .time'))
          .map(e => (e.textContent.match(/\\d{1,2}:\\d{2}/) || [''])[0]);
        const waits = Array.from(document.querySelectorAll('.prayers .wait'))
          .map(e => e.textContent.trim());
        const sun = (document.querySelector('.chourouk-id') || {}).textContent || '';
        const jumua = ((document.querySelector('.joumouaa-id') || {}).textContent || '')
          .match(/\\d{1,2}:\\d{2}/);
        const jumua2 = ((document.querySelector('.joumouaa2-id') || {}).textContent || '')
          .match(/\\d{1,2}:\\d{2}/);
        if (times.length >= 5 && times.every(t => t)) {
          return JSON.stringify({
            today: [times[0], (sun.match(/\\d{1,2}:\\d{2}/) || [''])[0],
                    times[1], times[2], times[3], times[4]],
            iqama: waits, jumua: jumua ? jumua[0] : null,
            jumua2: jumua2 ? jumua2[0] : null, names: names});
        }
      } catch (e) {}
      return null;
    })()
    """

    private struct Payload: Decodable {
        let today: [String]
        let iqama: [String]
        let jumua: String?
        let jumua2: String?
    }

    private static func parse(_ json: String) -> MosqueTimes? {
        guard let data = json.data(using: .utf8),
              let payload = try? JSONDecoder().decode(Payload.self, from: data),
              payload.today.count >= 6
        else { return nil }
        let cleaned = payload.today.prefix(6).map { cleanTime($0) }
        guard cleaned.allSatisfy({ $0 != nil }) else { return nil }
        let times = cleaned.compactMap { $0 }
        // Contrôle de cohérence : ordre croissant dans la journée.
        let minutes = times.map { minutesOf($0) }
        guard zip(minutes, minutes.dropFirst()).allSatisfy({ $0 < $1 }) else { return nil }
        return MosqueTimes(fajr: times[0], sunrise: times[1], dhuhr: times[2],
                           asr: times[3], maghrib: times[4], isha: times[5],
                           iqama: payload.iqama,
                           jumua: payload.jumua.flatMap(cleanTime),
                           jumua2: payload.jumua2.flatMap(cleanTime),
                           fetchedAt: Date())
    }

    static func cleanTime(_ raw: String) -> String? {
        let parts = raw.trimmingCharacters(in: .whitespaces).split(separator: ":")
        guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]),
              (0...23).contains(h), (0...59).contains(m) else { return nil }
        return String(format: "%02d:%02d", h, m)
    }

    private static func minutesOf(_ time: String) -> Int {
        let parts = time.split(separator: ":")
        return (Int(parts[0]) ?? 0) * 60 + (Int(parts[1]) ?? 0)
    }
}
#endif
