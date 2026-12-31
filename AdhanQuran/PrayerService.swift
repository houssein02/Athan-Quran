import Foundation
import CoreLocation

/// Horaires de prière. iPhone : calculés dans l'application sans
/// internet (PrayerCalculator + villes embarquées), Guyancourt UMG
/// selon les réglages de la mosquée, Mawaqit en bonus seulement si
/// internet, jamais obligatoire ni bloquant. Apple TV inchangée :
/// Aladhan en ligne comme avant, repli réglages Guyancourt.
@MainActor
final class PrayerService: NSObject, ObservableObject {
    @Published var prayers: [PrayerTime] = []
    @Published var hijriDate: String = ""
    @Published var placeName: String = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    /// Source des horaires affichés, affichée telle quelle dans l'app.
    @Published var sourceLabel: String = ""
    @Published var jumuaTimes: [String] = []
    @Published var isMosqueTimes = false

    private let locationManager = CLLocationManager()
    private var methodId: Int = 12
    /// Dernière position GPS reçue (iPhone), pour calculer aussi les
    /// horaires d'une autre date du petit calendrier.
    private var lastGPSCoordinates: (latitude: Double, longitude: Double)?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    // MARK: Public

    /// Chargement par défaut : horaires exacts de la mosquée de
    /// Guyancourt comme sur Mawaqit (iOS), sinon calcul étiqueté.
    func loadDefault(city: String, country: String, methodId: Int) async {
        #if os(iOS)
        loadOffline(city: city, country: country, methodId: methodId)
        return
        #else
        let isGuyancourt = city.trimmingCharacters(in: .whitespaces)
            .localizedCaseInsensitiveCompare("Guyancourt") == .orderedSame
        if isGuyancourt {
            isLoading = true
            if let mosque = await MawaqitService.fetch() {
                applyMosqueTimes(mosque)
                isLoading = false
                await fetchHijriOnly(city: city, country: country, methodId: methodId)
                return
            }
            isLoading = false
            // Repli Guyancourt UMG (tvOS toujours, iOS si lecture Mawaqit
            // impossible) : calcul UOIF + réglages observés de la mosquée
            // sur Mawaqit le 30 décembre 2026. Jamais présenté comme une
            // lecture directe Mawaqit.
            await loadByCity(city: city, country: country, methodId: 12)
            if !prayers.isEmpty {
                applyGuyancourtUMGAdjustments()
            }
            return
        }
        await loadByCity(city: city, country: country, methodId: methodId)
        #endif
    }

    #if os(iOS)
    /// iPhone hors ligne : calcul immédiat dans l'application.
    /// Guyancourt : réglages de la mosquée comme Mawaqit, puis
    /// vérification Mawaqit en bonus si internet (jamais bloquant,
    /// les horaires calculés sont déjà affichés et programmés).
    private func loadOffline(city: String, country: String, methodId: Int) {
        self.methodId = methodId
        hijriDate = PrayerCalculator.hijriDateString()
        errorMessage = nil
        isLoading = false
        let isGuyancourt = city.trimmingCharacters(in: .whitespaces)
            .localizedCaseInsensitiveCompare("Guyancourt") == .orderedSame
        if isGuyancourt {
            let times = PrayerCalculator.times(
                date: Date(), latitude: 48.7719, longitude: 2.0737,
                timeZone: TimeZone(identifier: "Europe/Paris") ?? .current,
                methodId: 12)
            setPrayers(from: times,
                       timeZone: TimeZone(identifier: "Europe/Paris") ?? .current)
            applyGuyancourtUMGAdjustments()
            WidgetSettingsSync.sync(city: city, country: country, methodId: methodId)
            sourceLabel = L.t("مواقيت حسب إعدادات مسجد Guyancourt في Mawaqit، محسوبة في التطبيق بدون إنترنت",
                              "Horaires selon les réglages de la mosquée Guyancourt (Mawaqit), calculés dans l'application sans internet")
            // Bonus Mawaqit si internet : remplace par les horaires
            // exacts de la mosquée quand la lecture réussit.
            Task { @MainActor in
                if let mosque = await MawaqitService.fetch() {
                    // Seulement si Guyancourt est toujours la ville.
                    let currentCity = UserDefaults.standard.string(forKey: "city") ?? "Guyancourt"
                    if currentCity.localizedCaseInsensitiveCompare("Guyancourt") == .orderedSame {
                        applyMosqueTimes(mosque)
                    }
                }
            }
            return
        }
        // Ville choisie dans la liste embarquée (coordonnées gardées),
        // sinon recherche exacte dans les 19 661 villes.
        guard let found = offlineCoordinates(city: city, country: country) else {
            prayers = []
            placeName = "\(city), \(country)"
            isMosqueTimes = false
            jumuaTimes = []
            sourceLabel = ""
            errorMessage = L.t("لم يتم العثور على هذه المدينة في القائمة. اختر مدينة من البحث في الإعدادات أو استعمل موقعك.",
                               "Ville introuvable dans la liste embarquée. Choisis une ville dans la recherche des Réglages ou utilise ta position.")
            return
        }
        let latitude = found.latitude
        let longitude = found.longitude
        let timeZone = TimeZone(identifier: found.timeZoneId) ?? .current
        let times = PrayerCalculator.times(
            date: Date(), latitude: latitude, longitude: longitude,
            timeZone: timeZone, methodId: methodId)
        // Les heures sont celles de la ville ; les dates servent au
        // compte à rebours et aux notifications sur cet iPhone.
        setPrayers(from: times, timeZone: timeZone)
        WidgetSettingsSync.sync(city: city, country: country, methodId: methodId)
        placeName = "\(city), \(country)"
        isMosqueTimes = false
        jumuaTimes = []
        sourceLabel = L.t("مواقيت محسوبة في التطبيق بدون إنترنت، ليست مواقيت مسجد.",
                          "Horaires calculés dans l'application sans internet, pas ceux d'une mosquée.")
    }

    private func setPrayers(from times: [String: String], timeZone: TimeZone = .current) {
        prayers = makePrayers(from: times, timeZone: timeZone, on: Date())
    }

    private func makePrayers(from times: [String: String], timeZone: TimeZone,
                             on day: Date) -> [PrayerTime] {
        let names: [(String, String)] = [
            ("Fajr", "الفجر"), ("Sunrise", "الشروق"), ("Dhuhr", "الظهر"),
            ("Asr", "العصر"), ("Maghrib", "المغرب"), ("Isha", "العشاء")
        ]
        return names.compactMap { id, nameAr in
            guard let raw = times[id],
                  let date = Self.dateToday(from: raw, timeZone: timeZone, on: day)
            else { return nil }
            return PrayerTime(id: id, nameAr: nameAr, timeString: raw, date: date)
        }
    }

    /// Coordonnées de la ville choisie : gardées dans les réglages,
    /// sinon recherche exacte dans les 19 661 villes embarquées.
    private func offlineCoordinates(city: String, country: String)
        -> (latitude: Double, longitude: Double, timeZoneId: String)? {
        let defaults = UserDefaults.standard
        let latitude = defaults.double(forKey: "offlineLatitude")
        let longitude = defaults.double(forKey: "offlineLongitude")
        let timeZoneId = defaults.string(forKey: "offlineTimeZone") ?? ""
        let storedCity = defaults.string(forKey: "offlineCityName") ?? ""
        if storedCity.localizedCaseInsensitiveCompare(city) == .orderedSame,
           !(latitude == 0 && longitude == 0) {
            return (latitude, longitude, timeZoneId)
        }
        guard let found = OfflineData.city(name: city, country: country) else {
            return nil
        }
        return (found.latitude, found.longitude, found.timeZoneId)
    }

    /// Horaires d'une date choisie dans le petit calendrier de
    /// l'onglet Horaires (iPhone, comme Android), calculés hors
    /// ligne sans toucher aux horaires du jour, aux notifications
    /// ni au compte à rebours. Guyancourt : réglages UMG gardés,
    /// vendredi 12:20 et 13:15 les vendredis seulement.
    func dayPrayers(for day: Date, city: String, country: String,
                    methodId: Int) -> (prayers: [PrayerTime], jumuaTimes: [String]) {
        let isGuyancourt = city.trimmingCharacters(in: .whitespaces)
            .localizedCaseInsensitiveCompare("Guyancourt") == .orderedSame
        if isGuyancourt {
            let paris = TimeZone(identifier: "Europe/Paris") ?? .current
            let times = PrayerCalculator.times(
                date: day, latitude: 48.7719, longitude: 2.0737,
                timeZone: paris, methodId: 12)
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = paris
            let isFriday = calendar.component(.weekday, from: day) == 6
            return (guyancourtAdjusted(
                        makePrayers(from: times, timeZone: paris, on: day),
                        on: day),
                    isFriday ? ["12:20", "13:15"] : [])
        }
        if let gps = lastGPSCoordinates,
           placeName == L.t("موقعي الحالي", "Ma position actuelle") {
            let times = PrayerCalculator.times(
                date: day, latitude: gps.latitude, longitude: gps.longitude,
                timeZone: .current, methodId: methodId)
            return (makePrayers(from: times, timeZone: .current, on: day), [])
        }
        guard let found = offlineCoordinates(city: city, country: country) else {
            return ([], [])
        }
        let timeZone = TimeZone(identifier: found.timeZoneId) ?? .current
        let times = PrayerCalculator.times(
            date: day, latitude: found.latitude, longitude: found.longitude,
            timeZone: timeZone, methodId: methodId)
        return (makePrayers(from: times, timeZone: timeZone, on: day), [])
    }
    #endif

    private func applyMosqueTimes(_ mosque: MosqueTimes) {
        placeName = L.t("مسجد Guyancourt UMG", "Mosquée Guyancourt UMG")
        isMosqueTimes = true
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar")
        formatter.dateFormat = "HH:mm"
        sourceLabel = L.t("مواقيت مسجد Guyancourt كما في Mawaqit، آخر تحديث \(formatter.string(from: mosque.fetchedAt))", "Horaires de la mosquée Guyancourt (Mawaqit), mis à jour à \(formatter.string(from: mosque.fetchedAt))")
        jumuaTimes = [mosque.jumua, mosque.jumua2].compactMap { $0 }
        let rows: [(String, String, String, Int?)] = [
            ("Fajr", "الفجر", mosque.fajr, 0),
            ("Sunrise", "الشروق", mosque.sunrise, nil),
            ("Dhuhr", "الظهر", mosque.dhuhr, 1),
            ("Asr", "العصر", mosque.asr, 2),
            ("Maghrib", "المغرب", mosque.maghrib, 3),
            ("Isha", "العشاء", mosque.isha, 4)
        ]
        prayers = rows.compactMap { id, nameAr, raw, iqamaIndex in
            guard let date = Self.dateToday(from: raw) else { return nil }
            var iqama: String? = nil
            if let iqamaIndex, iqamaIndex < mosque.iqama.count {
                iqama = Self.iqamaString(rawIqama: mosque.iqama[iqamaIndex], adhan: raw)
            }
            return PrayerTime(id: id, nameAr: nameAr, timeString: raw,
                              date: date, iqamaString: iqama)
        }
        errorMessage = prayers.isEmpty ? L.t("تعذر قراءة مواقيت المسجد.", "Impossible de lire les horaires de la mosquée.") : nil
    }

    /// Réglages de la mosquée Guyancourt UMG observés sur Mawaqit le
    /// 30 décembre 2026, par rapport au calcul UOIF du même jour :
    /// Fajr -4 min, Chourouk 0, Dhuhr +5, Asr 0, Maghrib +3,
    /// Isha fixe 19:30 en hiver (calcul 18:21 ce jour-là).
    /// Iqama observées : Fajr +7 min, Dhuhr/Asr/Maghrib/Isha +5 min.
    /// Jumu'a Mawaqit : 12:20 et 13:15.
    /// Période exacte de l'Isha fixe inconnue hors hiver : appliquée
    /// prudemment de novembre à février seulement, quand le calcul
    /// donne plus tôt que 19:30 ; le reste de l'année, Isha calculée.
    private func applyGuyancourtUMGAdjustments() {
        prayers = guyancourtAdjusted(prayers, on: Date())
        placeName = L.t("مسجد Guyancourt UMG", "Mosquée Guyancourt UMG")
        isMosqueTimes = true
        jumuaTimes = ["12:20", "13:15"]
        sourceLabel = L.t("مواقيت حسب إعدادات مسجد Guyancourt في Mawaqit", "Horaires selon les réglages de la mosquée Guyancourt (Mawaqit)")
    }

    /// Même réglage, pour le jour `day` (aujourd'hui ou date du
    /// petit calendrier) : Isha fixe d'hiver selon le mois de `day`.
    private func guyancourtAdjusted(_ base: [PrayerTime], on day: Date) -> [PrayerTime] {
        let offsets = ["Fajr": -4, "Sunrise": 0, "Dhuhr": 5, "Asr": 0, "Maghrib": 3]
        let iqamaOffsets = ["Fajr": 7, "Dhuhr": 5, "Asr": 5, "Maghrib": 5, "Isha": 5]
        // Heures de la mosquée : fuseau de Guyancourt.
        var paris = Calendar(identifier: .gregorian)
        paris.timeZone = TimeZone(identifier: "Europe/Paris") ?? .current
        let month = paris.component(.month, from: day)
        let isWinter = month >= 11 || month <= 2
        return base.map { prayer in
            var date = prayer.date
            if prayer.id == "Isha", isWinter,
               let fixed = Self.dateToday(from: "19:30", timeZone: paris.timeZone, on: day), date < fixed {
                date = fixed
            } else if let offset = offsets[prayer.id], offset != 0,
                      let shifted = Calendar.current.date(byAdding: .minute, value: offset, to: date) {
                date = shifted
            }
            var iqama: String? = nil
            if let extra = iqamaOffsets[prayer.id],
               let iqamaDate = Calendar.current.date(byAdding: .minute, value: extra, to: date) {
                let c = paris.dateComponents([.hour, .minute], from: iqamaDate)
                iqama = String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0)
            }
            let c = paris.dateComponents([.hour, .minute], from: date)
            return PrayerTime(id: prayer.id, nameAr: prayer.nameAr,
                              timeString: String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0),
                              date: date, iqamaString: iqama)
        }
    }

    /// Iqama Mawaqit : soit "HH:MM", soit "+N" minutes après l'adhan.
    private static func iqamaString(rawIqama: String, adhan: String) -> String? {
        let value = rawIqama.trimmingCharacters(in: .whitespaces)
        if value.hasPrefix("+"), let extra = Int(value.dropFirst()) {
            guard let adhanDate = dateToday(from: adhan),
                  let iqamaDate = Calendar.current.date(byAdding: .minute, value: extra, to: adhanDate)
            else { return nil }
            let c = Calendar.current.dateComponents([.hour, .minute], from: iqamaDate)
            return String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0)
        }
        let match = value.range(of: "[0-9]{1,2}:[0-9]{2}", options: .regularExpression)
        guard let match else { return nil }
        let parts = String(value[match]).split(separator: ":")
        guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { return nil }
        return String(format: "%02d:%02d", h, m)
    }

    private func fetchHijriOnly(city: String, country: String, methodId: Int) async {
        var components = URLComponents(string: "https://api.aladhan.com/v1/timingsByCity")!
        components.queryItems = [
            URLQueryItem(name: "city", value: city),
            URLQueryItem(name: "country", value: country),
            URLQueryItem(name: "method", value: String(methodId))
        ]
        guard let url = components.url,
              let (data, _) = try? await URLSession.shared.data(from: url),
              let decoded = try? JSONDecoder().decode(AladhanResponse.self, from: data),
              let hijri = decoded.data.date?.hijri
        else { return }
        hijriDate = L.t("\(hijri.day) \(hijri.month.ar) \(hijri.year) هـ", "\(hijri.day) \(hijri.month.en) \(hijri.year) H")
    }

    func loadByCity(city: String, country: String, methodId: Int) async {
        #if os(iOS)
        loadOffline(city: city, country: country, methodId: methodId)
        return
        #else
        self.methodId = methodId
        var components = URLComponents(string: "https://api.aladhan.com/v1/timingsByCity")!
        components.queryItems = [
            URLQueryItem(name: "city", value: city),
            URLQueryItem(name: "country", value: country),
            URLQueryItem(name: "method", value: String(methodId))
        ]
        placeName = "\(city), \(country)"
        await fetch(url: components.url)
        #endif
    }

    /// tvOS ne connaît que l'autorisation « pendant l'utilisation » :
    /// .authorizedAlways n'existe pas sur Apple TV. Sur iPhone, les
    /// deux autorisations comptent, comme avant.
    private static func isAuthorized(_ status: CLAuthorizationStatus) -> Bool {
        #if os(iOS)
        return status == .authorizedWhenInUse || status == .authorizedAlways
        #else
        return status == .authorizedWhenInUse
        #endif
    }

    func loadByCurrentLocation(methodId: Int) {
        self.methodId = methodId
        errorMessage = nil
        if locationManager.authorizationStatus == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        } else if Self.isAuthorized(locationManager.authorizationStatus) {
            isLoading = true
            locationManager.requestLocation()
        } else {
            errorMessage = L.t("إذن الموقع غير مفعّل. فعّله من الإعدادات أو اختر مدينة يدويًا.", "La localisation n'est pas activée. Active-la dans les réglages ou choisis une ville à la main.")
        }
    }

    func nextPrayer(from now: Date = Date()) -> PrayerTime? {
        prayers.first { $0.date > now && $0.id != "Sunrise" }
            ?? prayers.first { $0.id == "Fajr" }
    }

    // MARK: Private

    private func loadByCoordinates(latitude: Double, longitude: Double) async {
        #if os(iOS)
        lastGPSCoordinates = (latitude, longitude)
        hijriDate = PrayerCalculator.hijriDateString()
        errorMessage = nil
        isLoading = false
        let times = PrayerCalculator.times(
            date: Date(), latitude: latitude, longitude: longitude,
            timeZone: .current, methodId: methodId)
        setPrayers(from: times)
        WidgetSettingsSync.sync(city: UserDefaults.standard.string(forKey: "city") ?? "Guyancourt",
                                country: UserDefaults.standard.string(forKey: "country") ?? "France",
                                methodId: methodId,
                                gpsLatitude: latitude, gpsLongitude: longitude)
        placeName = L.t("موقعي الحالي", "Ma position actuelle")
        isMosqueTimes = false
        jumuaTimes = []
        sourceLabel = L.t("مواقيت محسوبة في التطبيق بدون إنترنت، ليست مواقيت مسجد.",
                          "Horaires calculés dans l'application sans internet, pas ceux d'une mosquée.")
        return
        #else
        let timestamp = Int(Date().timeIntervalSince1970)
        var components = URLComponents(string: "https://api.aladhan.com/v1/timings/\(timestamp)")!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "method", value: String(methodId))
        ]
        placeName = L.t("موقعي الحالي", "Ma position actuelle")
        await fetch(url: components.url)
        #endif
    }

    private func fetch(url: URL?) async {
        guard let url else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(AladhanResponse.self, from: data)
            let timings = decoded.data.timings
            let names: [(String, String, String?)] = [
                ("Fajr", "الفجر", timings.Fajr),
                ("Sunrise", "الشروق", timings.Sunrise),
                ("Dhuhr", "الظهر", timings.Dhuhr),
                ("Asr", "العصر", timings.Asr),
                ("Maghrib", "المغرب", timings.Maghrib),
                ("Isha", "العشاء", timings.Isha)
            ]
            prayers = names.compactMap { id, nameAr, raw in
                guard let raw, let date = Self.dateToday(from: raw) else { return nil }
                return PrayerTime(id: id, nameAr: nameAr, timeString: String(raw.prefix(5)), date: date)
            }
            if let hijri = decoded.data.date?.hijri {
                hijriDate = L.t("\(hijri.day) \(hijri.month.ar) \(hijri.year) هـ", "\(hijri.day) \(hijri.month.en) \(hijri.year) H")
            }
            if prayers.isEmpty {
                errorMessage = L.t("لم يتم العثور على مواقيت لهذه المدينة. تحقق من الاسم.", "Aucun horaire trouvé pour cette ville. Vérifie le nom.")
            } else if sourceLabel.isEmpty || !isMosqueTimes {
                isMosqueTimes = false
                jumuaTimes = []
                sourceLabel = L.t("مواقيت محسوبة، ليست مواقيت مسجد.", "Horaires calculés, pas ceux d'une mosquée.")
            }
        } catch {
            errorMessage = L.t("تعذر جلب المواقيت. تحقق من اتصال الإنترنت وحاول مرة أخرى.", "Impossible de charger les horaires. Vérifie ta connexion internet et réessaie.")
        }
    }

    private static func dateToday(from raw: String, timeZone: TimeZone = .current,
                                  on day: Date = Date()) -> Date? {
        // "05:12" ou "05:12 (CET)". L'heure est celle de la ville
        // (fuseau donné), convertie en date absolue pour le compte
        // à rebours et les notifications. `day` : aujourd'hui, ou
        // date choisie dans le petit calendrier.
        let timePart = String(raw.prefix(5))
        let parts = timePart.split(separator: ":")
        guard parts.count == 2, let hour = Int(parts[0]), let minute = Int(parts[1]) else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        var components = calendar.dateComponents([.year, .month, .day], from: day)
        components.hour = hour
        components.minute = minute
        components.second = 0
        components.timeZone = timeZone
        return calendar.date(from: components)
    }
}

extension PrayerService: CLLocationManagerDelegate {
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            await loadByCoordinates(latitude: location.coordinate.latitude,
                                    longitude: location.coordinate.longitude)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            isLoading = false
            errorMessage = L.t("تعذر تحديد الموقع. اختر مدينة يدويًا.", "Impossible de trouver ta position. Choisis une ville à la main.")
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            if Self.isAuthorized(manager.authorizationStatus) {
                isLoading = true
                manager.requestLocation()
            }
        }
    }
}

// MARK: - Aladhan JSON

private struct AladhanResponse: Decodable {
    struct Payload: Decodable {
        struct Timings: Decodable {
            let Fajr: String?
            let Sunrise: String?
            let Dhuhr: String?
            let Asr: String?
            let Maghrib: String?
            let Isha: String?
        }
        struct DateInfo: Decodable {
            struct Hijri: Decodable {
                struct Month: Decodable { let ar: String; let en: String }
                let day: String
                let month: Month
                let year: String
            }
            let hijri: Hijri?
        }
        let timings: Timings
        let date: DateInfo?
    }
    let data: Payload
}
