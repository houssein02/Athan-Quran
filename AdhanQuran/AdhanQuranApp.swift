import SwiftUI

@main
struct AdhanQuranApp: App {
    @StateObject private var audio = AudioPlayerManager()
    @StateObject private var notifications = NotificationManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audio)
                .environmentObject(notifications)
                .task { notifications.requestAuthorization() }
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar"))
        }
    }
}
