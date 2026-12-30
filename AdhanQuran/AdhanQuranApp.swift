import SwiftUI

@main
struct AdhanQuranApp: App {
    @StateObject private var audio = AudioPlayerManager()
    @StateObject private var notifications = NotificationManager()
    // Défaut sombre pour les nouvelles installations (rendu photo dès
    // l'ouverture). Chez Hosit, "auto" déjà sauvegardé ne sera pas
    // réécrit par ce défaut : c'est la palette emeraldGold de Theme.swift,
    // indépendante du clair/sombre pour fond/encre/cartes, qui garantit
    // le fond vert foncé même en mode auto sur téléphone clair.
    @AppStorage("appearanceMode") private var appearanceMode = AppearanceMode.dark.rawValue
    @AppStorage("textSize") private var textSize = TextSizeChoice.normal.rawValue
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @AppStorage("themeChoice") private var themeChoice = ThemeChoice.emeraldGold.rawValue

    var body: some Scene {
        WindowGroup {
            ContentView()
                .id("\(appLanguage)-\(themeChoice)-\(appearanceMode)")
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
