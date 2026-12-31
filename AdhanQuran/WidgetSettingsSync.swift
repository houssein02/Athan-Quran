import Foundation
#if os(iOS)
import WidgetKit
#endif

/// Instantané des réglages pour les widgets iPhone (version 1.8.0).
/// L'application écrit ville choisie, coordonnées, fuseau, méthode
/// et langue dans le groupe d'applications partagé, puis demande à
/// iOS de recharger les widgets. Le widget relit cet instantané ;
/// sans instantané, il affiche Guyancourt UMG (priorité de Hosit).
///
/// Aucun droit (entitlement) n'est déclaré dans le projet, exprès :
/// avec la signature Signulous, un groupe d'applications non prévu
/// dans le certificat peut faire échouer l'installation. L'écriture
/// ci-dessous est donc sans risque : si le groupe n'est pas signé,
/// elle reste dans le bac à sable de l'application et le widget
/// garde Guyancourt UMG. Si l'application est un jour signée avec
/// un compte développeur et le groupe group.com.hosit.adhanquran
/// activé des deux côtés, la ville choisie arrivera au widget sans
/// changer ce code. Apple TV : aucun effet, aucun widget.
enum WidgetSettingsSync {

    #if os(iOS)
    private struct Snapshot: Codable {
        var city: String
        var country: String
        var latitude: Double
        var longitude: Double
        var timeZoneId: String
        var methodId: Int
        var language: String
        var isGuyancourt: Bool
        var placeLabel: String
    }

    /// À appeler après chaque chargement d'horaires iPhone.
    /// Guyancourt : coordonnées et fuseau de la mosquée, méthode
    /// UOIF forcée comme dans PrayerService. Autre ville :
    /// coordonnées gardées par la recherche hors ligne des Réglages.
    /// Position GPS : coordonnées données, fuseau de l'iPhone.
    static func sync(city: String, country: String, methodId: Int,
                     gpsLatitude: Double? = nil, gpsLongitude: Double? = nil) {
        let defaults = UserDefaults.standard
        let isGuyancourt = city.trimmingCharacters(in: .whitespaces)
            .localizedCaseInsensitiveCompare("Guyancourt") == .orderedSame
        let language = defaults.string(forKey: "appLanguage") ?? "ar"
        let snapshot: Snapshot
        if gpsLatitude != nil, gpsLongitude != nil {
            // Position GPS demandée : elle passe avant la ville
            // gardée, même si c'est Guyancourt.
            snapshot = Snapshot(
                city: city, country: country,
                latitude: gpsLatitude!, longitude: gpsLongitude!,
                timeZoneId: TimeZone.current.identifier, methodId: methodId,
                language: language, isGuyancourt: false,
                placeLabel: language == "fr" ? "Ma position actuelle"
                                             : "موقعي الحالي")
        } else if isGuyancourt {
            snapshot = Snapshot(
                city: "Guyancourt", country: "France",
                latitude: 48.7719, longitude: 2.0737,
                timeZoneId: "Europe/Paris", methodId: 12,
                language: language, isGuyancourt: true,
                placeLabel: language == "fr" ? "Mosquée Guyancourt UMG"
                                             : "مسجد Guyancourt UMG")
        } else {
            let latitude = defaults.double(forKey: "offlineLatitude")
            let longitude = defaults.double(forKey: "offlineLongitude")
            let timeZoneId = defaults.string(forKey: "offlineTimeZone") ?? ""
            // Ville sans coordonnées connues : ne pas écraser un
            // instantané valable par des zéros, le widget garde
            // l'ancien réglage ou Guyancourt.
            guard !(latitude == 0 && longitude == 0), !timeZoneId.isEmpty else { return }
            snapshot = Snapshot(
                city: city, country: country,
                latitude: latitude, longitude: longitude,
                timeZoneId: timeZoneId, methodId: methodId,
                language: language, isGuyancourt: false,
                placeLabel: "\(city), \(country)")
        }
        if let suite = UserDefaults(suiteName: "group.com.hosit.adhanquran"),
           let data = try? JSONEncoder().encode(snapshot) {
            suite.set(data, forKey: "widgetSettingsV1")
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
    #else
    static func sync(city: String, country: String, methodId: Int,
                     gpsLatitude: Double? = nil, gpsLongitude: Double? = nil) {
        // Apple TV inchangée : pas de widget.
    }
    #endif
}
