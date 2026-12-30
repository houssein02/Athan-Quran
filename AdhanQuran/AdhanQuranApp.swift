import SwiftUI

@main
struct AdhanQuranApp: App {
    @StateObject private var audio = AudioPlayerManager()
    @StateObject private var notifications = NotificationManager()
    @AppStorage("appearanceMode") private var appearanceMode = AppearanceMode.auto.rawValue
    @AppStorage("textSize") private var textSize = TextSizeChoice.normal.rawValue

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audio)
                .environmentObject(notifications)
                .task { notifications.requestAuthorization() }
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar"))
                .preferredColorScheme(
                    (AppearanceMode(rawValue: appearanceMode) ?? .auto).colorScheme)
                .dynamicTypeSize(
                    (TextSizeChoice(rawValue: textSize) ?? .normal).dynamicTypeSize)
        }
    }
}
