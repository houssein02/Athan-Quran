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

    /// Schedule local notifications for the next five prayers.
    /// Call this every time prayer times are refreshed; previous
    /// notifications from this app are replaced.
    ///
    /// `prayers` holds today's times. Prayers still ahead today are
    /// scheduled today; the remaining ones are scheduled tomorrow at the
    /// same clock time (tomorrow's real times differ by a minute or two,
    /// and the schedule is refreshed whenever the app is opened).
    func scheduleNextPrayers(_ prayers: [PrayerTime], enabled: Bool) {
        center.getPendingNotificationRequests { [weak self] requests in
            guard let self else { return }
            let ours = requests.map(\.identifier).filter { $0.hasPrefix(self.identifierPrefix) }
            self.center.removePendingNotificationRequests(withIdentifiers: ours)
            guard enabled else { return }

            let now = Date()
            let fivePrayers = prayers.filter { $0.id != "Sunrise" }
            var upcoming: [(prayer: PrayerTime, date: Date)] =
                fivePrayers.filter { $0.date > now }.map { ($0, $0.date) }
            if upcoming.count < 5 {
                for prayer in fivePrayers where upcoming.count < 5 {
                    if let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: prayer.date),
                       tomorrow > now {
                        upcoming.append((prayer, tomorrow))
                    }
                }
            }

            for (prayer, date) in upcoming.prefix(5) {
                let content = UNMutableNotificationContent()
                content.title = "حان وقت صلاة \(prayer.nameAr)"
                content.body = "أذان \(prayer.nameAr) الساعة \(prayer.timeString) — مسجد Guyancourt UMG"
                // Default system sound only: a custom adhan sound in a
                // notification must be a file bundled in the app, under
                // 30 seconds. The full adhan plays when the app opens.
                content.sound = .default
                content.userInfo = [
                    "prayerId": prayer.id,
                    "prayerNameAr": prayer.nameAr,
                    "prayerTimeString": prayer.timeString
                ]

                let components = Calendar.current.dateComponents(
                    [.year, .month, .day, .hour, .minute], from: date)
                let trigger = UNCalendarNotificationTrigger(
                    dateMatching: components, repeats: false)
                let dayStamp = Int(date.timeIntervalSince1970)
                let request = UNNotificationRequest(
                    identifier: "\(self.identifierPrefix)\(prayer.id)-\(dayStamp)",
                    content: content,
                    trigger: trigger)
                self.center.add(request)
            }
        }
    }

    private func prayerTime(from userInfo: [AnyHashable: Any]) -> PrayerTime? {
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
