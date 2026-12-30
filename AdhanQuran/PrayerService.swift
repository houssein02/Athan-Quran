import Foundation
import CoreLocation

/// Prayer times from the public Aladhan API (https://api.aladhan.com). No API key needed.
@MainActor
final class PrayerService: NSObject, ObservableObject {
    @Published var prayers: [PrayerTime] = []
    @Published var hijriDate: String = ""
    @Published var placeName: String = ""
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let locationManager = CLLocationManager()
    private var methodId: Int = 12

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    // MARK: Public

    func loadByCity(city: String, country: String, methodId: Int) async {
        self.methodId = methodId
        var components = URLComponents(string: "https://api.aladhan.com/v1/timingsByCity")!
        components.queryItems = [
            URLQueryItem(name: "city", value: city),
            URLQueryItem(name: "country", value: country),
            URLQueryItem(name: "method", value: String(methodId))
        ]
        placeName = "\(city)، \(country)"
        await fetch(url: components.url)
    }

    func loadByCurrentLocation(methodId: Int) {
        self.methodId = methodId
        errorMessage = nil
        switch locationManager.authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            isLoading = true
            locationManager.requestLocation()
        default:
            errorMessage = "إذن الموقع غير مفعّل. فعّله من الإعدادات أو اختر مدينة يدويًا."
        }
    }

    func nextPrayer(from now: Date = Date()) -> PrayerTime? {
        prayers.first { $0.date > now && $0.id != "Sunrise" }
            ?? prayers.first { $0.id == "Fajr" }
    }

    // MARK: Private

    private func loadByCoordinates(latitude: Double, longitude: Double) async {
        let timestamp = Int(Date().timeIntervalSince1970)
        var components = URLComponents(string: "https://api.aladhan.com/v1/timings/\(timestamp)")!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "method", value: String(methodId))
        ]
        placeName = "موقعي الحالي"
        await fetch(url: components.url)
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
                hijriDate = "\(hijri.day) \(hijri.month.ar) \(hijri.year) هـ"
            }
            if prayers.isEmpty {
                errorMessage = "لم يتم العثور على مواقيت لهذه المدينة. تحقق من الاسم."
            }
        } catch {
            errorMessage = "تعذر جلب المواقيت. تحقق من اتصال الإنترنت وحاول مرة أخرى."
        }
    }

    private static func dateToday(from raw: String) -> Date? {
        // Aladhan returns "05:12" or "05:12 (CET)".
        let timePart = String(raw.prefix(5))
        let parts = timePart.split(separator: ":")
        guard parts.count == 2, let hour = Int(parts[0]), let minute = Int(parts[1]) else { return nil }
        var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        components.hour = hour
        components.minute = minute
        components.second = 0
        return Calendar.current.date(from: components)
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
            errorMessage = "تعذر تحديد الموقع. اختر مدينة يدويًا."
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            if manager.authorizationStatus == .authorizedWhenInUse
                || manager.authorizationStatus == .authorizedAlways {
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
                struct Month: Decodable { let ar: String }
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
