import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            PrayerView()
                .tabItem { Label("الصلاة", systemImage: "moon.stars.fill") }
            QuranView()
                .tabItem { Label("القرآن", systemImage: "book.fill") }
            HadithView()
                .tabItem { Label("الأحاديث", systemImage: "text.book.closed.fill") }
            AdhkarView()
                .tabItem { Label("الأذكار", systemImage: "hands.sparkles.fill") }
            SettingsView()
                .tabItem { Label("الإعدادات", systemImage: "gearshape.fill") }
        }
        .tint(Theme.gold)
    }
}
