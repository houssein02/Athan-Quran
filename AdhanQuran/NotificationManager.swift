import Foundation
import UserNotifications

/// Local notifications for prayer times.
///
/// Honest limit (iOS and tvOS): no app can launch itself, interrupt a film
/// or another app, or play the adhan in the background at prayer time.
/// The system only allows a local notification banner. Tapping it opens
/// the app, which then shows the full-screen adhan and plays the sound.
/// If the app is already open at prayer time, the adhan screen appears
/// automatically (handled in PrayerView).
@MainActor
final class NotificationManager: NSObject, ObservableObject {
    /// Set when a prayer notification is tapped, or arrives while the app
    /// is in the foreground. PrayerView observes this and shows the
    /// full-screen adhan.
    @Published var pendingAdhan: PrayerTime?

    @Published var authorizationGranted = false

    private let center = UNUserNotificationCenter.current()
    private let identifierPrefix = "adhan-"

    override init() {
        super.init()
        center.delegate = self
    }

    /// Ask for notification permission (alert + sound). Safe to call on
    /// every launch: the system only prompts once.
    func requestAuthorization() {
        center.requestAuthorization(options: [.alert, .sound]) { [weak self] granted, _ in
            Task { @MainActor in
                self?.authorizationGranted = granted
            }
        }
        center.getNotificationSettings { [weak self] settings in
            Task { @MainActor in
                self?.authorizationGranted = settings.authorizationStatus == .authorized
                    || settings.authorizationStatus == .provisional
            }
        }
    }

    /// Réglages notifications lus dans UserDefaults (onglet Réglages) :
    /// notificationsEnabled, notifFajr/Dhuhr/Asr/Maghrib/Isha (défaut oui),
    /// reminderMinutes (0, 5, 10, 15, 30), iqamaNotificationsEnabled.
    private func boolSetting(_ key: String, defaultValue: Bool) -> Bool {
        UserDefaults.standard.object(forKey: key) == nil
            ? defaultValue
            : UserDefaults.standard.bool(forKey: key)
    }

    /// Schedule local notifications for today and tomorrow: adhan of
    /// each enabled prayer, optional reminder before the adhan, and
    /// optional iqama notification when the iqama time is known.
    /// Call this every time prayer times or notification settings change;
    /// previous notifications from this app are replaced.
    ///
    /// `prayers` holds today's times. Tomorrow uses the same clock
    /// times (real times differ by a minute or two, and the schedule is
    /// refreshed whenever the app is opened).
    func scheduleNextPrayers(_ prayers: [PrayerTime], enabled: Bool) {
        let reminderMinutes = UserDefaults.standard.integer(forKey: "reminderMinutes")
        let iqamaEnabled = boolSetting("iqamaNotificationsEnabled", defaultValue: false)
        let perPrayer: [String: Bool] = Dictionary(uniqueKeysWithValues:
            ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"].map {
                ($0, boolSetting("notif\($0)", defaultValue: true))
            })
        center.getPendingNotificationRequests { [weak self] requests in
            guard let self else { return }
            let ours = requests.map(\.identifier).filter {
                $0.hasPrefix(self.identifierPrefix)
                    || $0.hasPrefix("reminder-") || $0.hasPrefix("iqama-")
            }
            self.center.removePendingNotificationRequests(withIdentifiers: ours)
            guard enabled else { return }

            let now = Date()
            let fivePrayers = prayers.filter {
                $0.id != "Sunrise" && (perPrayer[$0.id] ?? true)
            }
            var upcoming: [(prayer: PrayerTime, date: Date)] =
                fivePrayers.filter { $0.date > now }.map { ($0, $0.date) }
            for prayer in fivePrayers {
                if let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: prayer.date),
                   tomorrow > now {
                    upcoming.append((prayer, tomorrow))
                }
            }

            for (prayer, date) in upcoming {
                self.addNotification(
                    identifier: "\(self.identifierPrefix)\(prayer.id)-\(Int(date.timeIntervalSince1970))",
                    title: L.t("حان وقت صلاة \(prayer.name)", "C'est l'heure de la prière \(prayer.name)"),
                    body: L.t("أذان \(prayer.name) الساعة \(prayer.timeString) — مسجد Guyancourt UMG", "Adhan \(prayer.name) à \(prayer.timeString) — mosquée Guyancourt UMG"),
                    date: date,
                    userInfo: [
                        "kind": "adhan",
                        "prayerId": prayer.id,
                        "prayerNameAr": prayer.nameAr,
                        "prayerTimeString": prayer.timeString
                    ])

                if reminderMinutes > 0,
                   let reminderDate = Calendar.current.date(
                       byAdding: .minute, value: -reminderMinutes, to: date),
                   reminderDate > now {
                    self.addNotification(
                        identifier: "reminder-\(prayer.id)-\(Int(date.timeIntervalSince1970))",
                        title: L.t("تذكير بصلاة \(prayer.name)", "Rappel de la prière \(prayer.name)"),
                        body: L.t("بقي \(reminderMinutes) دقيقة على أذان \(prayer.name) الساعة \(prayer.timeString)", "Plus que \(reminderMinutes) minutes avant l'adhan \(prayer.name) à \(prayer.timeString)"),
                        date: reminderDate,
                        userInfo: ["kind": "reminder", "prayerId": prayer.id])
                }

                if iqamaEnabled, let iqama = prayer.iqamaString,
                   let iqamaDate = Self.date(on: date, timeString: iqama),
                   iqamaDate > now, iqamaDate > date {
                    self.addNotification(
                        identifier: "iqama-\(prayer.id)-\(Int(date.timeIntervalSince1970))",
                        title: L.t("إقامة صلاة \(prayer.name)", "Iqama de la prière \(prayer.name)"),
                        body: L.t("إقامة \(prayer.name) الآن الساعة \(iqama) — مسجد Guyancourt UMG", "Iqama \(prayer.name) maintenant à \(iqama) — mosquée Guyancourt UMG"),
                        date: iqamaDate,
                        userInfo: ["kind": "iqama", "prayerId": prayer.id])
                }
            }
        }
    }

    private func addNotification(identifier: String, title: String, body: String,
                                 date: Date, userInfo: [String: String]) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        // Default system sound only: a custom adhan sound in a
        // notification must be a file bundled in the app, under
        // 30 seconds. The full adhan plays when the app opens.
        content.sound = .default
        content.userInfo = userInfo
        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components, repeats: false)
        center.add(UNNotificationRequest(
            identifier: identifier, content: content, trigger: trigger))
    }

    /// Date du jour de `day` à l'heure "HH:MM".
    private static func date(on day: Date, timeString: String) -> Date? {
        let parts = timeString.split(separator: ":")
        guard parts.count == 2, let hour = Int(parts[0]), let minute = Int(parts[1])
        else { return nil }
        return Calendar.current.date(
            bySettingHour: hour, minute: minute, second: 0, of: day)
    }

    private func prayerTime(from userInfo: [AnyHashable: Any]) -> PrayerTime? {
        // Rappel et iqama ouvrent l'app sans lancer l'écran d'adhan.
        if let kind = userInfo["kind"] as? String, kind != "adhan" { return nil }
        guard let id = userInfo["prayerId"] as? String,
              let nameAr = userInfo["prayerNameAr"] as? String,
              let timeString = userInfo["prayerTimeString"] as? String
        else { return nil }
        return PrayerTime(id: id, nameAr: nameAr, timeString: timeString, date: Date())
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    /// Notification arrived while the app is open: show the banner and
    /// let PrayerView present the full-screen adhan.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        let userInfo = notification.request.content.userInfo
        await MainActor.run {
            if let prayer = prayerTime(from: userInfo) {
                pendingAdhan = prayer
            }
        }
        return [.banner, .sound]
    }

    /// User tapped the notification: the app opens (the system does this),
    /// and we show the full-screen adhan with sound.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let userInfo = response.notification.request.content.userInfo
        await MainActor.run {
            if let prayer = prayerTime(from: userInfo) {
                pendingAdhan = prayer
            }
        }
    }
}
