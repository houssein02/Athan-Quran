import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// الواجهة 1 التي اختارها Hosit : vert émeraude foncé et doré,
/// coupole et croissant, cartes crème, ornements islamiques légers.
/// Contrast: cream text on deep green, dark green text on cream cards.
/// Thèmes visuels au choix dans les réglages (section Choix du thème).
/// Choix sauvegardé dans UserDefaults ("themeChoice"), appliqué tout de
/// suite à toute l'application, compatible mode clair et mode sombre.
enum ThemeChoice: String, CaseIterable, Identifiable {
    case emeraldGold    // vert émeraude et doré (thème actuel, الواجهة 1)
    case nightBlueGold  // bleu nuit et doré
    case creamLight     // crème clair et doré doux
    case blackGold      // noir et doré
    var id: String { rawValue }
    var nameAr: String {
        switch self {
        case .emeraldGold: return "أخضر زمردي وذهبي"
        case .nightBlueGold: return "أزرق ليلي وذهبي"
        case .creamLight: return "كريمي فاتح"
        case .blackGold: return "أسود وذهبي"
        }
    }
    var nameFr: String {
        switch self {
        case .emeraldGold: return "Vert émeraude et doré"
        case .nightBlueGold: return "Bleu nuit et doré"
        case .creamLight: return "Crème clair"
        case .blackGold: return "Noir et doré"
        }
    }
    var name: String { L.t(nameAr, nameFr) }
}

enum Theme {
    /// Couleur qui suit le mode clair / sombre choisi dans les réglages
    /// (preferredColorScheme) ou le système en mode automatique.
    static func dynamic(light: Color, dark: Color) -> Color {
        #if canImport(UIKit)
        return Color(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
        #else
        return dark
        #endif
    }

    static var choice: ThemeChoice {
        ThemeChoice(rawValue: UserDefaults.standard.string(forKey: "themeChoice") ?? "")
            ?? .emeraldGold
    }

    static let deepGreen = Color(red: 0.00, green: 0.20, blue: 0.16)   // vert de marque
    static let cream = Color(red: 0.98, green: 0.96, blue: 0.90)

    // Palettes par thème, chacune en clair et en sombre, contraste soigné :
    // texte foncé sur cartes claires, texte crème sur fond sombre.
    private static func palette(
        _ emerald: (Color, Color), _ blue: (Color, Color),
        _ creamTheme: (Color, Color), _ black: (Color, Color)) -> Color {
        switch choice {
        case .emeraldGold: return dynamic(light: emerald.0, dark: emerald.1)
        case .nightBlueGold: return dynamic(light: blue.0, dark: blue.1)
        case .creamLight: return dynamic(light: creamTheme.0, dark: creamTheme.1)
        case .blackGold: return dynamic(light: black.0, dark: black.1)
        }
    }
    private static func c(_ r: Double, _ g: Double, _ b: Double) -> Color {
        Color(red: r, green: g, blue: b)
    }

    static var emerald: Color { palette(
        (c(0.02, 0.35, 0.27), c(0.30, 0.78, 0.62)),
        (c(0.05, 0.22, 0.45), c(0.45, 0.68, 0.95)),
        (c(0.45, 0.32, 0.12), c(0.85, 0.70, 0.45)),
        (c(0.25, 0.20, 0.08), c(0.90, 0.74, 0.38))) }
    static var accent: Color { emerald }
    static var gold: Color { palette(
        (c(0.58, 0.42, 0.10), c(0.83, 0.64, 0.28)),
        (c(0.58, 0.42, 0.10), c(0.85, 0.68, 0.32)),
        (c(0.62, 0.45, 0.18), c(0.88, 0.72, 0.42)),
        (c(0.55, 0.40, 0.08), c(0.90, 0.72, 0.30))) }
    static var goldLight: Color { palette(
        (c(0.82, 0.65, 0.30), c(0.95, 0.84, 0.55)),
        (c(0.82, 0.65, 0.30), c(0.96, 0.86, 0.58)),
        (c(0.85, 0.70, 0.42), c(0.95, 0.86, 0.62)),
        (c(0.80, 0.62, 0.25), c(0.97, 0.88, 0.58))) }
    static var card: Color { palette(
        (c(1.00, 0.99, 0.95), c(0.04, 0.26, 0.21)),
        (c(0.97, 0.98, 1.00), c(0.05, 0.12, 0.28)),
        (c(1.00, 0.98, 0.92), c(0.20, 0.16, 0.10)),
        (c(0.98, 0.96, 0.90), c(0.10, 0.09, 0.07))) }
    static var background: Color { palette(
        (c(0.97, 0.95, 0.88), deepGreen),
        (c(0.92, 0.94, 0.98), c(0.02, 0.05, 0.16)),
        (c(0.98, 0.95, 0.87), c(0.14, 0.11, 0.07)),
        (c(0.94, 0.92, 0.86), c(0.03, 0.03, 0.03))) }
    static var backgroundAlt: Color { palette(
        (c(0.91, 0.89, 0.79), c(0.01, 0.28, 0.22)),
        (c(0.85, 0.89, 0.96), c(0.04, 0.10, 0.24)),
        (c(0.93, 0.88, 0.75), c(0.22, 0.18, 0.11)),
        (c(0.88, 0.85, 0.78), c(0.09, 0.08, 0.06))) }
    static var inkOnCream: Color { palette(
        (c(0.05, 0.18, 0.14), cream),
        (c(0.04, 0.10, 0.24), c(0.95, 0.96, 1.00)),
        (c(0.25, 0.18, 0.08), c(0.97, 0.94, 0.86)),
        (c(0.10, 0.09, 0.06), c(0.97, 0.94, 0.86))) }
    static var inkOnGreen: Color { inkOnCream }

    /// Couleurs d'aperçu d'un thème dans les réglages :
    /// fond, carte, accent, doré (version sombre, la plus parlante).
    static func previewColors(_ theme: ThemeChoice) -> [Color] {
        switch theme {
        case .emeraldGold:
            return [deepGreen, c(0.04, 0.26, 0.21), c(0.30, 0.78, 0.62), c(0.83, 0.64, 0.28)]
        case .nightBlueGold:
            return [c(0.02, 0.05, 0.16), c(0.05, 0.12, 0.28), c(0.45, 0.68, 0.95), c(0.85, 0.68, 0.32)]
        case .creamLight:
            return [c(0.98, 0.95, 0.87), c(1.00, 0.98, 0.92), c(0.62, 0.45, 0.18), c(0.85, 0.70, 0.42)]
        case .blackGold:
            return [c(0.03, 0.03, 0.03), c(0.10, 0.09, 0.07), c(0.90, 0.74, 0.38), c(0.97, 0.88, 0.58)]
        }
    }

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
            LinearGradient(colors: [Theme.background,
                                    Theme.backgroundAlt,
                                    Theme.background],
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

    /// scrollContentBackground n'existe pas sur tvOS (erreur GitHub
    /// Actions run #22, job tvOS) : fond de liste masqué sur iPhone
    /// seulement, liste plain telle quelle sur Apple TV.
    @ViewBuilder
    func hiddenScrollContentBackground() -> some View {
        #if os(iOS)
        self.scrollContentBackground(.hidden)
        #else
        self
        #endif
    }

    /// Le style de champ roundedBorder n'existe pas sur tvOS
    /// (run #22, SettingsView) : champ bordé arrondi sur iPhone,
    /// style plain du système sur Apple TV.
    @ViewBuilder
    func adaptiveTextFieldStyle() -> some View {
        #if os(iOS)
        self.textFieldStyle(.roundedBorder)
        #else
        self.textFieldStyle(.plain)
        #endif
    }

    /// Style segmented seulement sur iPhone ; sur Apple TV le Picker
    /// garde son style système par défaut, navigable à la télécommande.
    @ViewBuilder
    func adaptiveSegmentedPickerStyle() -> some View {
        #if os(iOS)
        self.pickerStyle(.segmented)
        #else
        self
        #endif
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

/// Mode d'affichage choisi dans les réglages : clair, sombre, automatique.
enum AppearanceMode: String, CaseIterable, Identifiable {
    case auto, light, dark
    var id: String { rawValue }
    var nameAr: String {
        switch self {
        case .auto: return "تلقائي (حسب الجهاز)"
        case .light: return "الوضع الفاتح"
        case .dark: return "الوضع الداكن"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .auto: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

/// Taille du texte choisie dans les réglages (Dynamic Type).
/// Sur Apple TV les tailles restent grandes et fixes pour la télécommande.
enum TextSizeChoice: String, CaseIterable, Identifiable {
    case small, normal, large, extraLarge
    var id: String { rawValue }
    var nameAr: String {
        switch self {
        case .small: return "صغير"
        case .normal: return "عادي"
        case .large: return "كبير"
        case .extraLarge: return "كبير جدًا"
        }
    }
    var dynamicTypeSize: DynamicTypeSize {
        switch self {
        case .small: return .small
        case .normal: return .large
        case .large: return .xLarge
        case .extraLarge: return .xxxLarge
        }
    }
}
