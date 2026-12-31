import Foundation

/// Moteur du widget Athan Pro (iPhone uniquement, version 1.8.0).
/// Calcul des horaires sans internet, autonome dans l'extension :
/// même méthode que PrayerCalculator de l'application (17 méthodes,
/// validée à 1-2 minutes près), réglages mosquée Guyancourt UMG
/// observés sur Mawaqit le 30 décembre 2026 (Fajr -4, Dhuhr +5,
/// Maghrib +3, Isha fixe 19:30 de novembre à février, iqama
/// Fajr +7 et autres +5, vendredi 12:20 et 13:15).
///
/// Réglages : l'application écrit un instantané (ville choisie,
/// coordonnées, fuseau, méthode, langue) dans le groupe
/// d'applications partagé, et le widget le relit à chaque
/// fabrication de timeline. Sans instantané (application jamais
/// ouverte après la mise à jour, ou groupe non signé), le widget
/// affiche Guyancourt UMG, la priorité de Hosit. Aucun droit
/// (entitlement) n'est déclaré dans le projet : la signature
/// Signulous reste exactement comme avant, sans risque nouveau.
/// Si un jour l'application est signée avec un compte développeur
/// et le groupe group.com.hosit.adhanquran activé des deux côtés,
/// la ville choisie arrivera au widget sans changer ce code.

struct WidgetSettings: Codable {
    var city: String
    var country: String
    var latitude: Double
    var longitude: Double
    var timeZoneId: String
    var methodId: Int
    var language: String          // "ar" ou "fr", menus seulement
    var isGuyancourt: Bool
    var placeLabel: String

    static let appGroupSuite = "group.com.hosit.adhanquran"
    static let snapshotKey = "widgetSettingsV1"

    static var guyancourtDefault: WidgetSettings {
        WidgetSettings(city: "Guyancourt", country: "France",
                       latitude: 48.7719, longitude: 2.0737,
                       timeZoneId: "Europe/Paris", methodId: 12,
                       language: "ar", isGuyancourt: true,
                       placeLabel: "مسجد Guyancourt UMG")
    }

    static func load() -> WidgetSettings {
        if let defaults = UserDefaults(suiteName: appGroupSuite),
           let data = defaults.data(forKey: snapshotKey),
           let decoded = try? JSONDecoder().decode(WidgetSettings.self, from: data) {
            return decoded
        }
        return guyancourtDefault
    }

    var isFrench: Bool { language == "fr" }
    var timeZone: TimeZone { TimeZone(identifier: timeZoneId) ?? .current }
}

struct WidgetPrayer: Identifiable {
    let id: String                // Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha
    let nameAr: String
    let date: Date
    let timeString: String        // "HH:mm" heure de la ville
    let iqamaString: String?

    func name(french: Bool) -> String {
        guard french else { return nameAr }
        switch id {
        case "Fajr": return "Fajr"
        case "Sunrise": return "Chourouk"
        case "Dhuhr": return "Dhuhr"
        case "Asr": return "Asr"
        case "Maghrib": return "Maghrib"
        case "Isha": return "Isha"
        default: return nameAr
        }
    }
}

enum WidgetPrayerEngine {

    /// Horaires d'un jour civil (décalage en jours depuis aujourd'hui,
    /// dans le fuseau de la ville), triés, avec dates absolues.
    static func prayers(settings: WidgetSettings, dayOffset: Int,
                        from now: Date = Date()) -> [WidgetPrayer] {
        let timeZone = settings.timeZone
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let day = calendar.date(byAdding: .day, value: dayOffset, to: now) ?? now
        let rawTimes = times(date: day, latitude: settings.latitude,
                             longitude: settings.longitude,
                             timeZone: timeZone,
                             methodId: settings.isGuyancourt ? 12 : settings.methodId)
        let names: [(String, String)] = [
            ("Fajr", "الفجر"), ("Sunrise", "الشروق"), ("Dhuhr", "الظهر"),
            ("Asr", "العصر"), ("Maghrib", "المغرب"), ("Isha", "العشاء")
        ]
        var result: [WidgetPrayer] = names.compactMap { id, nameAr in
            guard let raw = rawTimes[id],
                  let date = date(on: day, timeString: raw, timeZone: timeZone)
            else { return nil }
            return WidgetPrayer(id: id, nameAr: nameAr, date: date,
                                timeString: raw, iqamaString: nil)
        }
        if settings.isGuyancourt {
            result = applyGuyancourtUMG(result, day: day, timeZone: timeZone)
        }
        return result.sorted { $0.date < $1.date }
    }

    /// Prochaine prière après `now` (Chourouk exclu, comme
    /// l'application), en regardant aujourd'hui puis demain.
    static func nextPrayer(settings: WidgetSettings, from now: Date = Date())
        -> (prayer: WidgetPrayer, today: [WidgetPrayer]) {
        let today = prayers(settings: settings, dayOffset: 0, from: now)
        if let next = today.first(where: { $0.date > now && $0.id != "Sunrise" }) {
            return (next, today)
        }
        let tomorrow = prayers(settings: settings, dayOffset: 1, from: now)
        let next = tomorrow.first(where: { $0.id == "Fajr" }) ?? tomorrow.first ?? today[0]
        return (next, today)
    }

    static func hijriDateString(date: Date = Date(), french: Bool) -> String {
        let hijri = Calendar(identifier: .islamicUmmAlQura)
        let components = hijri.dateComponents([.day, .month, .year], from: date)
        let day = components.day ?? 1
        let month = components.month ?? 1
        let year = components.year ?? 1448
        if french {
            let names = ["Mouharram", "Safar", "Rabi al-Awwal", "Rabi ath-Thani",
                         "Joumada al-Oula", "Joumada ath-Thaniya", "Rajab",
                         "Chaabane", "Ramadan", "Chawwal",
                         "Dhou al-Qiida", "Dhou al-Hijja"]
            return "\(day) \(names[min(max(month - 1, 0), 11)]) \(year) H"
        }
        let names = ["محرم", "صفر", "ربيع الأول", "ربيع الآخر", "جمادى الأولى",
                     "جمادى الآخرة", "رجب", "شعبان", "رمضان", "شوال",
                     "ذو القعدة", "ذو الحجة"]
        return "\(day) \(names[min(max(month - 1, 0), 11)]) \(year) هـ"
    }

    // MARK: Guyancourt UMG

    private static func applyGuyancourtUMG(_ prayers: [WidgetPrayer],
                                           day: Date, timeZone: TimeZone) -> [WidgetPrayer] {
        let offsets = ["Fajr": -4, "Sunrise": 0, "Dhuhr": 5, "Asr": 0, "Maghrib": 3]
        let iqamaOffsets = ["Fajr": 7, "Dhuhr": 5, "Asr": 5, "Maghrib": 5, "Isha": 5]
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let month = calendar.component(.month, from: day)
        let isWinter = month >= 11 || month <= 2
        return prayers.map { prayer in
            var date = prayer.date
            if prayer.id == "Isha", isWinter,
               let fixed = self.date(on: day, timeString: "19:30", timeZone: timeZone),
               date < fixed {
                date = fixed
            } else if let offset = offsets[prayer.id], offset != 0,
                      let shifted = calendar.date(byAdding: .minute, value: offset, to: date) {
                date = shifted
            }
            var iqama: String? = nil
            if let extra = iqamaOffsets[prayer.id],
               let iqamaDate = calendar.date(byAdding: .minute, value: extra, to: date) {
                iqama = timeString(of: iqamaDate, timeZone: timeZone)
            }
            return WidgetPrayer(id: prayer.id, nameAr: prayer.nameAr, date: date,
                                timeString: timeString(of: date, timeZone: timeZone),
                                iqamaString: iqama)
        }
    }

    private static func date(on day: Date, timeString: String, timeZone: TimeZone) -> Date? {
        let parts = timeString.split(separator: ":")
        guard parts.count == 2, let hour = Int(parts[0]), let minute = Int(parts[1])
        else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        var components = calendar.dateComponents([.year, .month, .day], from: day)
        components.hour = hour
        components.minute = minute
        components.second = 0
        components.timeZone = timeZone
        return calendar.date(from: components)
    }

    private static func timeString(of date: Date, timeZone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let c = calendar.dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0)
    }

    // MARK: Calcul solaire (copie autonome de PrayerCalculator)

    private static let parameters: [Int: (fajr: Double, ishaAngle: Double?, ishaMinutes: Double?)] = [
        12: (12, 12, nil),        // France UOIF
        3: (18, 17, nil),         // Ligue islamique mondiale
        4: (18.5, nil, 90),       // Umm Al-Qura : Isha = Maghrib + 90 min
        5: (19.5, 17.5, nil),     // Égypte
        2: (15, 15, nil),         // ISNA
        1: (18, 18, nil),         // Karachi
        13: (18, 17, nil),        // Turquie Diyanet
        14: (16, 15, nil),        // Russie
        15: (18, 18, nil),        // Comité du croissant
        16: (18.2, 18.2, nil),    // Dubaï
        17: (20, 18, nil),        // Malaisie
        18: (18, 18, nil),        // Tunisie
        19: (18, 17, nil),        // Algérie
        20: (20, 18, nil),        // Indonésie
        21: (19, 17, nil),        // Maroc
        22: (18, nil, 77),        // Portugal : Isha = Maghrib + 77 min
        23: (18, 18, nil)         // Jordanie
    ]

    private static let d2r = Double.pi / 180
    private static let r2d = 180 / Double.pi

    private static func julian(year: Int, month: Int, day: Int) -> Double {
        var y = year
        var m = month
        if m <= 2 { y -= 1; m += 12 }
        let a = floor(Double(y) / 100)
        let b = 2 - a + floor(a / 4)
        return floor(365.25 * Double(y + 4716))
            + floor(30.6001 * Double(m + 1)) + Double(day) + b - 1524.5
    }

    private static func sunPosition(julianDay: Double) -> (declination: Double, equation: Double) {
        let d = julianDay - 2451545.0
        let g = positiveModulo(357.529 + 0.98560028 * d, 360)
        let q = positiveModulo(280.459 + 0.98564736 * d, 360)
        let l = positiveModulo(q + 1.915 * sin(g * d2r) + 0.020 * sin(2 * g * d2r), 360)
        let e = 23.439 - 0.00000036 * d
        let ra = positiveModulo(
            atan2(cos(e * d2r) * sin(l * d2r), cos(l * d2r)) * r2d, 360)
        let declination = asin(sin(e * d2r) * sin(l * d2r)) * r2d
        var equation = q / 15 - ra / 15
        if equation > 12 { equation -= 24 }
        if equation < -12 { equation += 24 }
        return (declination, equation)
    }

    private static func positiveModulo(_ value: Double, _ modulus: Double) -> Double {
        let result = value.truncatingRemainder(dividingBy: modulus)
        return result < 0 ? result + modulus : result
    }

    static func times(date: Date, latitude: Double, longitude: Double,
                      timeZone: TimeZone, methodId: Int) -> [String: String] {
        let params = parameters[methodId] ?? parameters[12]!
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        let year = components.year ?? 2026
        let month = components.month ?? 1
        let day = components.day ?? 1
        var noonComponents = DateComponents()
        noonComponents.year = year
        noonComponents.month = month
        noonComponents.day = day
        noonComponents.hour = 12
        let noon = calendar.date(from: noonComponents) ?? date
        let offsetHours = Double(timeZone.secondsFromGMT(for: noon)) / 3600

        let jd = julian(year: year, month: month, day: day) - longitude / (15 * 24)

        func midDay(_ t: Double) -> Double {
            12 - sunPosition(julianDay: jd + t / 24).equation
        }
        func angleTime(_ angle: Double, _ t: Double, counterClockwise: Bool) -> Double {
            let declination = sunPosition(julianDay: jd + t / 24).declination
            let cosH = (-sin(angle * d2r)
                        - sin(declination * d2r) * sin(latitude * d2r))
                / (cos(declination * d2r) * cos(latitude * d2r))
            if cosH < -1 || cosH > 1 { return .nan }
            let h = acos(cosH) * r2d / 15
            return midDay(t) + (counterClockwise ? -h : h)
        }
        func asrTime(_ t: Double) -> Double {
            let declination = sunPosition(julianDay: jd + t / 24).declination
            let angle = -atan(1 / (1 + tan(abs(latitude - declination) * d2r))) * r2d
            return angleTime(angle, t, counterClockwise: false)
        }
        func compute(_ t: [String: Double]) -> [String: Double] {
            [
                "Fajr": angleTime(params.fajr, t["Fajr"] ?? 5, counterClockwise: true),
                "Sunrise": angleTime(0.833, t["Sunrise"] ?? 6, counterClockwise: true),
                "Dhuhr": midDay(t["Dhuhr"] ?? 12),
                "Asr": asrTime(t["Asr"] ?? 13),
                "Maghrib": angleTime(0.833, t["Maghrib"] ?? 18, counterClockwise: false),
                "Isha": params.ishaAngle.map {
                    angleTime($0, t["Isha"] ?? 18, counterClockwise: false)
                } ?? .nan
            ]
        }

        var times = compute(["Fajr": 5, "Sunrise": 6, "Dhuhr": 12,
                             "Asr": 13, "Maghrib": 18, "Isha": 18])
        times = compute(times)

        let sunrise = times["Sunrise"] ?? 6
        let maghrib = times["Maghrib"] ?? 18
        let night = 24 - (maghrib - sunrise)
        let fajrPortion = (params.fajr / 60) * night
        if (times["Fajr"] ?? .nan).isNaN
            || sunrise - (times["Fajr"] ?? 0) > fajrPortion {
            times["Fajr"] = sunrise - fajrPortion
        }
        if let ishaAngle = params.ishaAngle {
            let ishaPortion = (ishaAngle / 60) * night
            if (times["Isha"] ?? .nan).isNaN
                || (times["Isha"] ?? 0) - maghrib > ishaPortion {
                times["Isha"] = maghrib + ishaPortion
            }
        }
        if methodId == 21 {
            times["Dhuhr"] = (times["Dhuhr"] ?? 12) + 5.0 / 60
            times["Maghrib"] = maghrib + 5.0 / 60
        }
        if let ishaMinutes = params.ishaMinutes {
            times["Isha"] = (times["Maghrib"] ?? maghrib) + ishaMinutes / 60
        }

        var result: [String: String] = [:]
        for (key, solarHours) in times {
            let clockHours = positiveModulo(solarHours + offsetHours - longitude / 15, 24)
            let minutes = Int((clockHours * 60).rounded()) % 1440
            result[key] = String(format: "%02d:%02d", minutes / 60, minutes % 60)
        }
        return result
    }
}
