import SwiftUI

/// الواجهة 1 التي اختارها Hosit : vert émeraude foncé et doré,
/// coupole et croissant, cartes crème, ornements islamiques légers.
/// Contrast: cream text on deep green, dark green text on cream cards.
enum Theme {
    static let deepGreen = Color(red: 0.00, green: 0.20, blue: 0.16)   // fond principal
    static let emerald = Color(red: 0.02, green: 0.35, blue: 0.27)     // boutons, accents
    static let accent = emerald
    static let gold = Color(red: 0.83, green: 0.64, blue: 0.28)        // doré
    static let goldLight = Color(red: 0.95, green: 0.84, blue: 0.55)
    static let cream = Color(red: 0.98, green: 0.96, blue: 0.90)       // cartes
    static let card = cream
    static let background = deepGreen
    static let inkOnCream = Color(red: 0.05, green: 0.18, blue: 0.14)  // texte sur crème
    static let inkOnGreen = cream                                      // texte sur vert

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

/// Fond vert émeraude avec ornement géométrique islamique léger
/// (étoiles à huit branches dessinées en SwiftUI, doré très discret).
struct IslamicBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Theme.deepGreen,
                                    Color(red: 0.01, green: 0.28, blue: 0.22),
                                    Theme.deepGreen],
                           startPoint: .top, endPoint: .bottom)
            GeometryReader { geo in
                let step: CGFloat = Theme.isTV ? 180 : 110
                let cols = Int(geo.size.width / step) + 2
                let rows = Int(geo.size.height / step) + 2
                ForEach(0..<rows, id: \.self) { row in
                    ForEach(0..<cols, id: \.self) { col in
                        EightPointStar()
                            .stroke(Theme.gold.opacity(0.10), lineWidth: 1.2)
                            .frame(width: step * 0.55, height: step * 0.55)
                            .position(x: CGFloat(col) * step + (row % 2 == 0 ? 0 : step / 2),
                                      y: CGFloat(row) * step)
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}

/// Étoile islamique à huit branches (deux carrés tournés de 45°).
struct EightPointStar: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        for i in 0..<16 {
            let angle = Double(i) * .pi / 8 - .pi / 2
            let r = i % 2 == 0 ? radius : radius * 0.62
            let point = CGPoint(x: center.x + r * cos(angle),
                                y: center.y + r * sin(angle))
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

/// Carte crème avec bordure dorée fine, utilisée dans toute l'application.
struct CreamCard: ViewModifier {
    var cornerRadius: CGFloat = 24
    func body(content: Content) -> some View {
        content
            .foregroundStyle(Theme.inkOnCream)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(Theme.gold.opacity(0.55), lineWidth: 1.5))
            .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
    }
}

extension View {
    func creamCard(cornerRadius: CGFloat = 24) -> some View {
        modifier(CreamCard(cornerRadius: cornerRadius))
    }

    /// Fond islamique vert et doré derrière le contenu, texte crème.
    func islamicScreen() -> some View {
        self
            .foregroundStyle(Theme.inkOnGreen)
            .background(IslamicBackground())
    }
}

/// En-tête coupole et croissant, doré, comme la الواجهة 1.
struct DomeHeader: View {
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Image(systemName: "moon.fill")
                    .font(.system(size: Theme.isTV ? 54 : 34))
                    .foregroundStyle(Theme.gold)
                    .offset(y: Theme.isTV ? -46 : -28)
                DomeShape()
                    .fill(Theme.gold.opacity(0.92))
                    .frame(width: Theme.isTV ? 260 : 150, height: Theme.isTV ? 110 : 64)
            }
            Rectangle()
                .fill(Theme.gold)
                .frame(width: Theme.isTV ? 340 : 200, height: 3)
        }
        .accessibilityHidden(true)
    }
}

/// Coupole de mosquée simple.
struct DomeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.minY),
                      control1: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.55),
                      control2: CGPoint(x: rect.midX - rect.width * 0.18, y: rect.minY + rect.height * 0.30))
        path.addCurve(to: CGPoint(x: rect.maxX, y: rect.maxY),
                      control1: CGPoint(x: rect.midX + rect.width * 0.18, y: rect.minY + rect.height * 0.30),
                      control2: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.55))
        path.closeSubpath()
        return path
    }
}
