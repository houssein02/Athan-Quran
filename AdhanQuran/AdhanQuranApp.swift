import SwiftUI

@main
struct AdhanQuranApp: App {
    @StateObject private var audio = AudioPlayerManager()
    @StateObject private var notifications = NotificationManager()
    @AppStorage("appearanceMode") private var appearanceMode = AppearanceMode.auto.rawValue
    @AppStorage("textSize") private var textSize = TextSizeChoice.normal.rawValue
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @AppStorage("themeChoice") private var themeChoice = ThemeChoice.emeraldGold.rawValue

    var body: some Scene {
        WindowGroup {
            ContentView()
                .id("\(appLanguage)-\(themeChoice)")
                .environmentObject(audio)
                .environmentObject(notifications)
                .task { notifications.requestAuthorization() }
                .environment(\.layoutDirection, (AppLanguage(rawValue: appLanguage) ?? .arabic).layoutDirection)
                .environment(\.locale, (AppLanguage(rawValue: appLanguage) ?? .arabic).locale)
                .preferredColorScheme(
                    (AppearanceMode(rawValue: appearanceMode) ?? .auto).colorScheme)
                .dynamicTypeSize(
                    (TextSizeChoice(rawValue: textSize) ?? .normal).dynamicTypeSize)
        }
    }
}
