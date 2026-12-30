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
        }
        .tint(Theme.accent)
    }
}

enum Theme {
    static let accent = Color(red: 0.05, green: 0.45, blue: 0.35)
    static let gold = Color(red: 0.76, green: 0.60, blue: 0.25)
    static let background = Color(red: 0.97, green: 0.96, blue: 0.92)
    static let card = Color.white

    static var isTV: Bool {
        #if os(tvOS)
        return true
        #else
        return false
        #endif
    }

    static var titleFont: Font { isTV ? .system(size: 54, weight: .bold) : .largeTitle.bold() }
    static var bodyFont: Font { isTV ? .system(size: 34) : .body }
    static var quranFont: Font { isTV ? .system(size: 42) : .title3 }
}
