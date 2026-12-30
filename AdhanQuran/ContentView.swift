import SwiftUI

struct ContentView: View {
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label(L.t("الرئيسية", "Accueil"), systemImage: "house.fill") }
                .tag(0)
            PrayerView()
                .tabItem { Label(L.t("المواقيت", "Horaires"), systemImage: "moon.stars.fill") }
                .tag(1)
            QuranView()
                .tabItem { Label(L.t("القرآن", "Coran"), systemImage: "book.fill") }
                .tag(2)
            RecitationView()
                .tabItem { Label(L.t("التلاوة", "Écoute"), systemImage: "waveform") }
                .tag(3)
            HadithView()
                .tabItem { Label(L.t("الأحاديث", "Hadiths"), systemImage: "text.book.closed.fill") }
                .tag(4)
            AdhkarView()
                .tabItem { Label(L.t("الأذكار", "Adhkar"), systemImage: "hands.sparkles.fill") }
                .tag(5)
            SettingsView()
                .tabItem { Label(L.t("الإعدادات", "Réglages"), systemImage: "gearshape.fill") }
                .tag(6)
        }
        .tint(Theme.gold)
        .buttonStyle(TVFocusButtonStyle())
    }
}
