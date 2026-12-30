import Foundation

/// Calcul des horaires de prière dans l'application, sans internet
/// (même méthode que Android 1.2, validée contre Aladhan le
/// 30 décembre 2026 à 1-2 minutes près). Angles Fajr/Isha des
/// 17 méthodes proposées, Asr selon l'école majoritaire (ombre
/// égale à la taille), portion de nuit aux hautes latitudes
/// comme Aladhan par défaut, minutes de sécurité du Maroc.
enum PrayerCalculator {

    /// Méthode Aladhan -> (angle Fajr, angle Isha ou minutes après Maghrib).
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

    /// Déclinaison du soleil (degrés) et équation du temps (heures).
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

    /// Horaires du jour civil de `date` dans le fuseau `timeZone`,
    /// en "HH:mm" heure locale de la ville. Clés : Fajr, Sunrise,
    /// Dhuhr, Asr, Maghrib, Isha.
    static func times(date: Date, latitude: Double, longitude: Double,
                      timeZone: TimeZone, methodId: Int) -> [String: String] {
        let params = parameters[methodId] ?? parameters[12]!
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        let year = components.year ?? 2026
        let month = components.month ?? 1
        let day = components.day ?? 1
        // Décalage du fuseau à midi ce jour-là (heure d'été comprise).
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
        times = compute(times)  // deuxième passe aux heures réelles

        // Hautes latitudes : portion de nuit selon l'angle.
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
            // Maroc : minutes de sécurité sur Dhuhr et Maghrib.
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

    /// Date hijri du jour, calculée dans l'appareil (Umm al-Qura),
    /// sans internet. Français : menus seulement, mois translittérés.
    static func hijriDateString(date: Date = Date()) -> String {
        let hijri = Calendar(identifier: .islamicUmmAlQura)
        let components = hijri.dateComponents([.day, .month, .year], from: date)
        let day = components.day ?? 1
        let month = components.month ?? 1
        let year = components.year ?? 1448
        if L.isFrench {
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
}
