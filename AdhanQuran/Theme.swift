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
    //
    // IMPORTANT (photo choisie par Hosit, v1.3.2) : le thème par défaut
    // emeraldGold donne le rendu de la photo DÈS L'OUVERTURE, même si le
    // téléphone est en mode clair et appearanceMode vaut encore "auto"
    // (valeur déjà sauvegardée chez Hosit : changer le défaut AppStorage
    // ne la réécrirait pas). Donc pour emeraldGold, fond, encre principale
    // et cartes sont quasi indépendants du clair/sombre : fond toujours
    // vert émeraude très foncé (variante claire à peine moins foncée),
    // cartes toujours crème, texte crème sur le fond et vert foncé sur
    // les cartes. Le choix clair/sombre reste fonctionnel pour les
    // autres thèmes, et ne fait que nuancer emeraldGold.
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

    /// Vert émeraude profond de la photo (fond, boîtes compte à rebours).
    static let emeraldDeep = Color(red: 0.00, green: 0.16, blue: 0.12)
    static let emeraldRow = Color(red: 0.01, green: 0.22, blue: 0.17)
    static let goldBright = Color(red: 0.90, green: 0.72, blue: 0.34)
    static let goldPale = Color(red: 0.97, green: 0.87, blue: 0.58)
    static let creamCardTop = Color(red: 1.00, green: 0.98, blue: 0.91)
    static let creamCardBottom = Color(red: 0.96, green: 0.90, blue: 0.76)
    static let inkDeep = Color(red: 0.01, green: 0.19, blue: 0.14)

    static var emerald: Color { palette(
        (c(0.02, 0.38, 0.28), c(0.35, 0.85, 0.65)),
        (c(0.05, 0.22, 0.45), c(0.45, 0.68, 0.95)),
        (c(0.45, 0.32, 0.12), c(0.85, 0.70, 0.45)),
        (c(0.25, 0.20, 0.08), c(0.90, 0.74, 0.38))) }
    static var accent: Color { emerald }
    static var gold: Color { palette(
        (c(0.62, 0.45, 0.12), c(0.85, 0.66, 0.30)),
        (c(0.58, 0.42, 0.10), c(0.85, 0.68, 0.32)),
        (c(0.62, 0.45, 0.18), c(0.88, 0.72, 0.42)),
        (c(0.55, 0.40, 0.08), c(0.90, 0.72, 0.30))) }
    static var goldLight: Color { palette(
        (c(0.88, 0.70, 0.34), c(0.96, 0.85, 0.56)),
        (c(0.82, 0.65, 0.30), c(0.96, 0.86, 0.58)),
        (c(0.85, 0.70, 0.42), c(0.95, 0.86, 0.62)),
        (c(0.80, 0.62, 0.25), c(0.97, 0.88, 0.58))) }
    /// Cartes : crème dans les deux modes pour emeraldGold (photo),
    /// clair/sombre classique pour les autres thèmes.
    static var card: Color { palette(
        (creamCardTop, c(0.98, 0.94, 0.84)),
        (c(0.97, 0.98, 1.00), c(0.05, 0.12, 0.28)),
        (c(1.00, 0.98, 0.92), c(0.20, 0.16, 0.10)),
        (c(0.98, 0.96, 0.90), c(0.10, 0.09, 0.07))) }
    static var cardAlt: Color { palette(
        (creamCardBottom, c(0.93, 0.86, 0.70)),
        (c(0.90, 0.93, 0.99), c(0.03, 0.08, 0.20)),
        (c(0.96, 0.91, 0.80), c(0.14, 0.11, 0.07)),
        (c(0.93, 0.90, 0.82), c(0.06, 0.05, 0.04))) }
    /// Fond : vert émeraude très foncé dans les deux modes pour
    /// emeraldGold (clair = à peine moins foncé), jamais crème.
    static var background: Color { palette(
        (c(0.01, 0.20, 0.15), c(0.00, 0.11, 0.09)),
        (c(0.92, 0.94, 0.98), c(0.02, 0.05, 0.16)),
        (c(0.98, 0.95, 0.87), c(0.14, 0.11, 0.07)),
        (c(0.94, 0.92, 0.86), c(0.03, 0.03, 0.03))) }
    static var backgroundAlt: Color { palette(
        (c(0.02, 0.30, 0.23), c(0.01, 0.22, 0.17)),
        (c(0.85, 0.89, 0.96), c(0.04, 0.10, 0.24)),
        (c(0.93, 0.88, 0.75), c(0.22, 0.18, 0.11)),
        (c(0.88, 0.85, 0.78), c(0.09, 0.08, 0.06))) }
    /// Texte sur carte crème : vert très foncé dans les deux modes
    /// pour emeraldGold (la carte reste crème).
    static var inkOnCream: Color { palette(
        (inkDeep, inkDeep),
        (c(0.04, 0.10, 0.24), c(0.95, 0.96, 1.00)),
        (c(0.25, 0.18, 0.08), c(0.97, 0.94, 0.86)),
        (c(0.10, 0.09, 0.06), c(0.97, 0.94, 0.86))) }
    /// Texte sur le fond : crème dans les deux modes pour emeraldGold
    /// (le fond reste vert foncé), adapté clair/sombre sinon.
    static var inkOnGreen: Color { palette(
        (cream, cream),
        (c(0.04, 0.10, 0.24), c(0.95, 0.96, 1.00)),
        (c(0.25, 0.18, 0.08), c(0.97, 0.94, 0.86)),
        (c(0.10, 0.09, 0.06), c(0.97, 0.94, 0.86))) }
    /// Lignes de prière : fond foncé bord doré fin dans les deux modes
    /// (vert émeraude pour le thème par défaut, comme la photo).
    static var rowBackground: Color { palette(
        (emeraldRow, c(0.01, 0.19, 0.15)),
        (c(0.04, 0.12, 0.30), c(0.04, 0.12, 0.30)),
        (c(0.36, 0.27, 0.15), c(0.24, 0.18, 0.10)),
        (c(0.08, 0.07, 0.05), c(0.08, 0.07, 0.05))) }
    static var rowBackgroundAlt: Color { palette(
        (c(0.02, 0.30, 0.23), c(0.02, 0.26, 0.20)),
        (c(0.07, 0.18, 0.40), c(0.07, 0.18, 0.40)),
        (c(0.46, 0.35, 0.20), c(0.32, 0.24, 0.14)),
        (c(0.14, 0.12, 0.09), c(0.14, 0.12, 0.09))) }
    /// Texte sur ligne foncée / boîte compte à rebours : toujours crème.
    static var inkOnRow: Color { cream }
    /// Texte secondaire des listes. Sur iPhone, .secondary système est
    /// gris foncé en mode clair et illisible sur le fond vert (retour
    /// de Hosit, captures التلاوة / الأذكار) : crème atténué à la place.
    /// Apple TV inchangée.
    static var listSecondary: Color {
        isTV ? Color.secondary : inkOnGreen.opacity(0.78)
    }

    /// Couleurs d'aperçu d'un thème dans les réglages :
    /// fond, carte, accent, doré (version sombre, la plus parlante).
    static func previewColors(_ theme: ThemeChoice) -> [Color] {
        switch theme {
        case .emeraldGold:
            return [emeraldDeep, creamCardTop, emeraldRow, goldBright]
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
            LinearGradient(colors: [Theme.backgroundAlt,
                                    Theme.background,
                                    Theme.background],
                           startPoint: .top, endPoint: .bottom)
            // Grands arcs dorés fins dans les coins, comme la photo.
            GeometryReader { geo in
                Circle()
                    .stroke(Theme.gold.opacity(0.20), lineWidth: 1.2)
                    .frame(width: geo.size.width * 0.85,
                           height: geo.size.width * 0.85)
                    .position(x: geo.size.width * 1.02, y: -geo.size.width * 0.18)
                Circle()
                    .stroke(Theme.gold.opacity(0.14), lineWidth: 1)
                    .frame(width: geo.size.width * 0.95,
                           height: geo.size.width * 0.95)
                    .position(x: -geo.size.width * 0.25, y: geo.size.height * 0.42)
                Circle()
                    .stroke(Theme.gold.opacity(0.10), lineWidth: 1)
                    .frame(width: geo.size.width * 1.05,
                           height: geo.size.width * 1.05)
                    .position(x: geo.size.width * 0.55, y: geo.size.height * 1.08)
            }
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
            .background(
                LinearGradient(colors: [Theme.card, Theme.cardAlt],
                               startPoint: .top, endPoint: .bottom))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(Theme.gold.opacity(0.75), lineWidth: 1.5))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius - 5)
                .stroke(Theme.gold.opacity(0.30), lineWidth: 0.8)
                .padding(5))
            .shadow(color: .black.opacity(0.35), radius: 14, y: 6)
    }
}

extension View {
    func creamCard(cornerRadius: CGFloat = 24) -> some View {
        modifier(CreamCard(cornerRadius: cornerRadius))
    }

    /// focusSection n'existe pas sur iOS (erreur GitHub Actions
    /// run #29, job iOS, QuranView) : section de focus télécommande
    /// sur Apple TV seulement, rien sur iPhone.
    @ViewBuilder
    func tvFocusSection() -> some View {
        #if os(tvOS)
        self.focusSection()
        #else
        self
        #endif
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
    /// iPhone : barre de navigation foncée forcée, sinon en mode clair
    /// le grand titre et la flèche retour système sont noirs sur le
    /// fond vert émeraude (captures de Hosit). Apple TV inchangée.
    @ViewBuilder
    func islamicScreen() -> some View {
        #if os(iOS)
        self
            .foregroundStyle(Theme.inkOnGreen)
            .background(IslamicBackground())
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        #else
        self
            .foregroundStyle(Theme.inkOnGreen)
            .background(IslamicBackground())
        #endif
    }

    /// Ligne de liste iPhone lisible en mode clair comme en sombre.
    /// Cause du bug signalé par Hosit : sans listRowBackground, iOS
    /// peint les lignes en blanc en mode clair alors que le texte
    /// hérité d'islamicScreen est crème, donc invisible. Ligne
    /// transparente sur le fond vert, texte crème, comme les hadiths.
    /// Apple TV inchangée.
    /// Liste plain sur iPhone seulement (le style groupé par défaut
    /// peint des cartes blanches illisibles en mode clair, capture
    /// المزيد de Hosit). Apple TV inchangée.
    @ViewBuilder
    func iosPlainList() -> some View {
        #if os(iOS)
        self.listStyle(.plain)
        #else
        self
        #endif
    }

    @ViewBuilder
    func iosReadableListRow() -> some View {
        #if os(iOS)
        self
            .listRowBackground(Color.clear)
            .foregroundStyle(Theme.inkOnGreen)
        #else
        self
        #endif
    }

    /// Recherche système sur iPhone seulement. Sur Apple TV,
    /// .searchable n'a pas de bouton pour valider (retour de Hosit) :
    /// on utilise TVSearchBar avec un vrai bouton Rechercher.
    @ViewBuilder
    func adaptiveSearchable(text: Binding<String>, prompt: String) -> some View {
        #if os(iOS)
        self.searchable(text: text, prompt: prompt)
        #else
        self
        #endif
    }

    /// Validation par Entrée du clavier Apple TV seulement ;
    /// aucun changement de comportement sur iPhone.
    @ViewBuilder
    func tvOnSubmit(_ action: @escaping () -> Void) -> some View {
        #if os(tvOS)
        self.onSubmit(action)
        #else
        self
        #endif
    }

    /// Titre de navigation petit et centré sur iPhone (l'en-tête dessiné
    /// porte le grand titre) ; navigationBarTitleDisplayMode n'existe
    /// pas sur tvOS, donc conditionné.
    @ViewBuilder
    func inlineNavTitle() -> some View {
        #if os(iOS)
        self.navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }
}


/// Barre de recherche Apple TV avec vrai bouton de validation.
/// Le texte tapé reste un brouillon : les résultats ne changent
/// qu'en appuyant sur Rechercher (ou Entrée au clavier), comme
/// demandé par Hosit. Bouton Effacer pour revenir à toute la liste.
/// Utilisée sur Apple TV seulement ; l'iPhone garde .searchable.
struct TVSearchBar: View {
    let prompt: String
    let onValidate: (String) -> Void
    @State private var draft = ""

    var body: some View {
        HStack(spacing: 20) {
            TextField(prompt, text: $draft)
                .font(.system(size: 32))
                .foregroundStyle(Theme.inkOnCream)
                .padding(.horizontal, 24)
                .padding(.vertical, 18)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16)
                    .stroke(Theme.gold.opacity(0.7), lineWidth: 1.5))
                .onSubmit { onValidate(draft) }
            Button {
                onValidate(draft)
            } label: {
                Label(L.t("بحث", "Rechercher"), systemImage: "magnifyingglass")
                    .font(.system(size: 32, weight: .semibold))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)
            if !draft.isEmpty {
                Button {
                    draft = ""
                    onValidate("")
                } label: {
                    Label(L.t("مسح", "Effacer"), systemImage: "xmark.circle.fill")
                        .font(.system(size: 32))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
                .tint(Theme.gold)
            }
        }
        .padding(.horizontal, 48)
        .padding(.vertical, 18)
    }
}

/// Style de bouton pilotable à la télécommande Apple TV : focus
/// visible et clair (agrandissement, anneau doré, ombre), sans effet
/// visuel sur iPhone où isFocused reste faux.
struct TVFocusButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        TVFocusButtonBody(configuration: configuration)
    }
    private struct TVFocusButtonBody: View {
        let configuration: ButtonStyle.Configuration
        @Environment(\.isFocused) private var isFocused
        var body: some View {
            configuration.label
                .scaleEffect(isFocused ? 1.06 : 1.0)
                .opacity(configuration.isPressed ? 0.75 : 1.0)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Theme.gold, lineWidth: isFocused ? 4 : 0)
                )
                .shadow(color: isFocused ? Theme.gold.opacity(0.55) : .clear,
                        radius: isFocused ? 18 : 0)
                .animation(.easeInOut(duration: 0.15), value: isFocused)
        }
    }
}

extension View {
    /// Rend un bloc focusable sur Apple TV, anneau doré visible.
    /// Indispensable au défilement télécommande : sur tvOS un
    /// ScrollView ne défile qu'en déplaçant le focus d'un élément
    /// focusable au suivant. Sans élément focusable en haut de
    /// l'écran (grande carte, lignes de prière), le focus restait
    /// bloqué sur la barre d'onglets et rien ne défilait (retour
    /// réel de Hosit, 30 décembre 2026, Accueil et Horaires).
    /// Aucun effet iPhone.
    /// Focus de départ télécommande, Apple TV seulement
    /// (prefersDefaultFocus/focusScope du moteur de focus tvOS).
    @ViewBuilder
    func tvDefaultFocus(in namespace: Namespace.ID) -> some View {
        #if os(tvOS)
        self.prefersDefaultFocus(true, in: namespace)
        #else
        self
        #endif
    }

    @ViewBuilder
    func tvFocusScope(_ namespace: Namespace.ID) -> some View {
        #if os(tvOS)
        self.focusScope(namespace)
        #else
        self
        #endif
    }

    @ViewBuilder
    func tvFocusable(cornerRadius: CGFloat = 20) -> some View {
        #if os(tvOS)
        self.modifier(TVFocusableCard(cornerRadius: cornerRadius))
        #else
        self
        #endif
    }
}

/// Carte focusable télécommande : focusable + anneau doré épais
/// et léger agrandissement quand elle a le focus.
/// tvOS uniquement : .focusable n'existe qu'à partir d'iOS 17
/// (cible iOS 16), et ce modificateur n'est utilisé que sur Apple TV.
#if os(tvOS)
struct TVFocusableCard: ViewModifier {
    var cornerRadius: CGFloat = 20
    @Environment(\.isFocused) private var isFocused
    func body(content: Content) -> some View {
        content
            .focusable(true)
            .scaleEffect(isFocused ? 1.02 : 1.0)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Theme.goldBright, lineWidth: isFocused ? 5 : 0)
            )
            .shadow(color: isFocused ? Theme.goldBright.opacity(0.55) : .clear,
                    radius: isFocused ? 20 : 0)
            .animation(.easeInOut(duration: 0.15), value: isFocused)
    }
}
#endif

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

/// Croissant doré dessiné (deux cercles, aucun asset externe).
struct CrescentShape: View {
    var size: CGFloat = 44
    var body: some View {
        ZStack {
            Circle().fill(Theme.goldBright)
            Circle().fill(Theme.background)
                .offset(x: size * 0.34, y: -size * 0.16)
                .blendMode(.destinationOut)
        }
        .compositingGroup()
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Minaret fin : fût, balcon, petit dôme pointu.
struct MinaretShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width, h = rect.height
        // Fût
        path.addRect(CGRect(x: rect.midX - w * 0.16, y: rect.minY + h * 0.30,
                            width: w * 0.32, height: h * 0.70))
        // Balcon
        path.addRect(CGRect(x: rect.minX, y: rect.minY + h * 0.30,
                            width: w, height: h * 0.07))
        // Dôme pointu
        path.move(to: CGPoint(x: rect.midX - w * 0.34, y: rect.minY + h * 0.30))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.minY),
                      control1: CGPoint(x: rect.midX - w * 0.30, y: rect.minY + h * 0.14),
                      control2: CGPoint(x: rect.midX - w * 0.08, y: rect.minY + h * 0.06))
        path.addCurve(to: CGPoint(x: rect.midX + w * 0.34, y: rect.minY + h * 0.30),
                      control1: CGPoint(x: rect.midX + w * 0.08, y: rect.minY + h * 0.06),
                      control2: CGPoint(x: rect.midX + w * 0.30, y: rect.minY + h * 0.14))
        path.closeSubpath()
        return path
    }
}

/// Mosquée dorée soignée en en-tête : grande coupole centrale, coupoles
/// latérales, deux minarets, croissant et étoiles (Shapes + SF Symbols,
/// pas d'image externe), comme la photo choisie par Hosit.
struct MosqueSkyline: View {
    var height: CGFloat = 92
    var body: some View {
        ZStack(alignment: .bottom) {
            // Étoiles dorées
            Image(systemName: "sparkle")
                .font(.system(size: height * 0.13))
                .foregroundStyle(Theme.goldPale)
                .offset(x: -height * 1.55, y: -height * 0.78)
            Image(systemName: "sparkle")
                .font(.system(size: height * 0.10))
                .foregroundStyle(Theme.goldBright.opacity(0.8))
                .offset(x: height * 1.05, y: -height * 0.92)
            Image(systemName: "sparkle")
                .font(.system(size: height * 0.08))
                .foregroundStyle(Theme.goldPale.opacity(0.7))
                .offset(x: -height * 0.85, y: -height * 0.95)
            CrescentShape(size: height * 0.52)
                .offset(x: height * 1.62, y: -height * 0.62)
            HStack(alignment: .bottom, spacing: height * 0.10) {
                MinaretShape().fill(Theme.goldBright.opacity(0.95))
                    .frame(width: height * 0.30, height: height * 0.92)
                VStack(spacing: 0) {
                    DomeShape().fill(Theme.goldBright.opacity(0.85))
                        .frame(width: height * 0.72, height: height * 0.44)
                    Rectangle().fill(Theme.goldBright.opacity(0.85))
                        .frame(width: height * 0.72, height: height * 0.20)
                }
                VStack(spacing: 0) {
                    // Flèche + croissant de la grande coupole
                    Rectangle().fill(Theme.goldPale)
                        .frame(width: 2.5, height: height * 0.16)
                    DomeShape()
                        .fill(LinearGradient(
                            colors: [Theme.goldPale, Theme.goldBright],
                            startPoint: .top, endPoint: .bottom))
                        .frame(width: height * 1.25, height: height * 0.62)
                    Rectangle().fill(Theme.goldBright)
                        .frame(width: height * 1.25, height: height * 0.22)
                }
                VStack(spacing: 0) {
                    DomeShape().fill(Theme.goldBright.opacity(0.85))
                        .frame(width: height * 0.72, height: height * 0.44)
                    Rectangle().fill(Theme.goldBright.opacity(0.85))
                        .frame(width: height * 0.72, height: height * 0.20)
                }
                MinaretShape().fill(Theme.goldBright.opacity(0.95))
                    .frame(width: height * 0.30, height: height * 0.92)
            }
            // Fenêtres éclairées crème
            HStack(spacing: height * 0.34) {
                ForEach(0..<5, id: \.self) { _ in
                    Capsule().fill(Theme.cream)
                        .frame(width: height * 0.07, height: height * 0.13)
                }
            }
            .offset(y: -height * 0.045)
            // Socle doré fin
            Rectangle().fill(Theme.goldBright.opacity(0.9))
                .frame(width: height * 3.85, height: 2.5)
        }
        .frame(height: height * 1.18)
        .accessibilityHidden(true)
    }
}

/// Séparateur ornemental doré : ligne, losange, ligne.
struct GoldOrnamentDivider: View {
    var body: some View {
        HStack(spacing: 10) {
            Rectangle().fill(Theme.gold.opacity(0.65)).frame(height: 1)
            EightPointStar()
                .stroke(Theme.gold, lineWidth: 1.2)
                .frame(width: Theme.isTV ? 26 : 18, height: Theme.isTV ? 26 : 18)
            Rectangle().fill(Theme.gold.opacity(0.65)).frame(height: 1)
        }
        .accessibilityHidden(true)
    }
}

/// En-tête de la photo : titre arabe crème/doré, mosquée dorée dessous.
/// Français seulement si la langue d'interface est le français (L.t).
struct IslamicHeader: View {
    let titleAr: String
    let titleFr: String
    var body: some View {
        VStack(spacing: Theme.isTV ? 14 : 8) {
            Text(L.t(titleAr, titleFr))
                .font(Theme.isTV ? .system(size: 64, weight: .bold)
                                 : .system(size: 34, weight: .bold))
                .foregroundStyle(Theme.inkOnGreen)
                .multilineTextAlignment(.center)
                .shadow(color: Theme.goldBright.opacity(0.35), radius: 8)
            MosqueSkyline(height: Theme.isTV ? 150 : 86)
        }
        .frame(maxWidth: .infinity)
        .tvFocusable(cornerRadius: 24)
    }
}

/// Icône dorée d'une prière dans un cercle bord doré (photo).
struct PrayerIconCircle: View {
    let prayerId: String
    var size: CGFloat = 54
    static func symbol(for id: String) -> String {
        switch id {
        case "Fajr": return "moon.stars.fill"
        case "Sunrise": return "sunrise.fill"
        case "Dhuhr": return "sun.max.fill"
        case "Asr": return "sun.min.fill"
        case "Maghrib": return "sunset.fill"
        case "Isha": return "moon.stars.fill"
        default: return "moon.fill"
        }
    }
    static func transliteration(for id: String) -> String {
        switch id {
        case "Sunrise": return "Shurouq"
        default: return id
        }
    }
    var body: some View {
        ZStack {
            Circle().fill(Theme.rowBackgroundAlt)
            Circle().stroke(Theme.goldBright, lineWidth: 1.6)
            Image(systemName: Self.symbol(for: prayerId))
                .font(.system(size: size * 0.46, weight: .semibold))
                .foregroundStyle(Theme.goldPale)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

extension View {
    /// Heures bien horizontales, 24 h, de gauche vers la droite
    /// sur iPhone (arabe et français, demandé par Hosit) :
    /// Heure : Minute : Seconde. Apple TV inchangée (RTL).
    func timeLayoutDirection() -> some View {
        #if os(iOS)
        return environment(\.layoutDirection, .leftToRight)
        #else
        return environment(\.layoutDirection, .rightToLeft)
        #endif
    }

    /// Ligne de prière de droite vers la gauche (demandé par Hosit,
    /// Accueil et Horaires, iPhone aussi) : icône et nom de la
    /// prière à droite, iqama et heure à gauche. L'heure elle-même
    /// reste en 24 h de gauche vers la droite (07:24). Apple TV
    /// était déjà en RTL, donc inchangée.
    func prayerRowLayoutDirection() -> some View {
        environment(\.layoutDirection, .rightToLeft)
    }
}

/// Compte à rebours en 3 boîtes vertes, chiffres crème (photo) :
/// iPhone : Heure : Minute : Seconde de gauche vers la droite.
struct CountdownBoxes: View {
    let seconds: Int
    var body: some View {
        HStack(spacing: Theme.isTV ? 18 : 10) {
            box(value: seconds / 3600, label: L.t("ساعة", "Heure"))
            colon
            box(value: (seconds % 3600) / 60, label: L.t("دقيقة", "Minute"))
            colon
            box(value: seconds % 60, label: L.t("ثانية", "Seconde"))
        }
        .timeLayoutDirection()
    }
    private var colon: some View {
        Text(":")
            .font(.system(size: Theme.isTV ? 56 : 34, weight: .bold))
            .foregroundStyle(Theme.gold)
            .padding(.bottom, Theme.isTV ? 44 : 28)
    }
    private func box(value: Int, label: String) -> some View {
        VStack(spacing: Theme.isTV ? 10 : 6) {
            Text(String(format: "%02d", value))
                .font(.system(size: Theme.isTV ? 72 : 36, weight: .bold,
                              design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Theme.cream)
                .frame(width: Theme.isTV ? 150 : 76,
                       height: Theme.isTV ? 110 : 60)
                .background(LinearGradient(
                    colors: [Theme.rowBackgroundAlt, Theme.emeraldDeep],
                    startPoint: .top, endPoint: .bottom))
                .clipShape(RoundedRectangle(cornerRadius: Theme.isTV ? 22 : 16))
                .overlay(RoundedRectangle(cornerRadius: Theme.isTV ? 22 : 16)
                    .stroke(Theme.gold.opacity(0.55), lineWidth: 1.2))
            Text(label)
                .font(Theme.isTV ? .system(size: 30, weight: .semibold)
                                 : .subheadline.weight(.semibold))
                .foregroundStyle(Theme.inkOnCream)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: true, vertical: false)
        }
    }
}

/// Grande carte crème de la photo : lieu + date grégorienne en haut,
/// date hijri, prochaine prière énorme vert foncé, compte à rebours.
/// Partagée Accueil / Prière pour un rendu identique.
struct NextPrayerHeroCard: View {
    let placeName: String
    let hijriDate: String
    let gregorianDate: String
    let next: PrayerTime?
    let now: Date
    var isLoading: Bool = false
    var errorMessage: String? = nil

    private var remainingSeconds: Int {
        guard let next else { return 0 }
        var target = next.date
        if target <= now {
            target = Calendar.current.date(byAdding: .day, value: 1, to: target) ?? target
        }
        return max(0, Int(target.timeIntervalSince(now)))
    }

    var body: some View {
        VStack(spacing: Theme.isTV ? 22 : 14) {
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(Theme.gold)
                    Text(placeName)
                        .font(Theme.isTV ? .system(size: 36, weight: .bold)
                                         : .headline)
                        .foregroundStyle(Theme.inkOnCream)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .foregroundStyle(Theme.gold)
                    Text(gregorianDate)
                        .font(Theme.isTV ? .system(size: 28) : .footnote.weight(.semibold))
                        .foregroundStyle(Theme.inkOnCream)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.horizontal, Theme.isTV ? 20 : 12)
                .padding(.vertical, Theme.isTV ? 10 : 6)
                .overlay(Capsule().stroke(Theme.gold.opacity(0.65), lineWidth: 1.2))
            }
            if !hijriDate.isEmpty {
                GoldOrnamentDivider()
                Text(hijriDate)
                    .font(Theme.isTV ? .system(size: 58, weight: .bold)
                                     : .system(size: 32, weight: .bold))
                    .foregroundStyle(Theme.inkOnCream)
                    .multilineTextAlignment(.center)
            }
            GoldOrnamentDivider()
            if isLoading && next == nil {
                ProgressView(L.t("جارٍ جلب المواقيت…", "Chargement des horaires…"))
                    .font(Theme.bodyFont)
                    .tint(Theme.gold)
                    .padding(.vertical, Theme.isTV ? 30 : 16)
            } else if let next {
                Text(L.t("الصلاة القادمة", "Prochaine prière"))
                    .font(Theme.isTV ? .system(size: 36, weight: .semibold)
                                     : .title3.weight(.semibold))
                    .foregroundStyle(Theme.gold)
                HStack(spacing: Theme.isTV ? 26 : 16) {
                    PrayerIconCircle(prayerId: next.id,
                                     size: Theme.isTV ? 96 : 54)
                    Text(next.nameAr)
                        .font(Theme.isTV ? .system(size: 84, weight: .bold)
                                         : .system(size: 42, weight: .bold))
                        .foregroundStyle(Theme.inkOnCream)
                    Text(next.timeString)
                        .font(.system(size: Theme.isTV ? 84 : 42, weight: .bold,
                                      design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Theme.inkOnCream)
                        .environment(\.layoutDirection, .leftToRight)
                }
                .prayerRowLayoutDirection()
                .minimumScaleFactor(0.7)
                .lineLimit(1)
                CountdownBoxes(seconds: remainingSeconds)
                if let iqama = next.iqamaString {
                    HStack(spacing: 8) {
                        Image(systemName: "clock.fill")
                        Text(L.t("الإقامة \(iqama)", "Iqama \(iqama)"))
                            .monospacedDigit()
                    }
                    .font(Theme.isTV ? .system(size: 34, weight: .bold)
                                     : .headline)
                    .foregroundStyle(Theme.inkDeep)
                    .padding(.horizontal, Theme.isTV ? 28 : 18)
                    .padding(.vertical, Theme.isTV ? 12 : 8)
                    .background(LinearGradient(
                        colors: [Theme.goldPale, Theme.goldBright],
                        startPoint: .top, endPoint: .bottom))
                    .clipShape(Capsule())
                }
            } else if let errorMessage {
                Text(errorMessage)
                    .font(Theme.bodyFont)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.isTV ? 44 : 22)
        .creamCard(cornerRadius: Theme.isTV ? 36 : 28)
        .tvFocusable(cornerRadius: Theme.isTV ? 36 : 28)
    }
}

/// Ligne de prière : fond vert foncé bord doré fin, de droite vers
/// la gauche (iPhone aussi, demandé par Hosit) : icône dorée en
/// cercle et nom arabe + translittération à droite, iqama en
/// pastille bord doré et heure 24 h à gauche ; prochaine prière
/// surlignée doré lumineux avec pastille الأذان.
struct PrayerRowView: View {
    let prayer: PrayerTime
    let isNext: Bool
    var body: some View {
        HStack(spacing: Theme.isTV ? 24 : 14) {
            PrayerIconCircle(prayerId: prayer.id, size: Theme.isTV ? 88 : 54)
            VStack(alignment: .leading, spacing: 2) {
                Text(prayer.nameAr)
                    .font(Theme.isTV ? .system(size: 44, weight: .bold)
                                     : .title3.bold())
                    .foregroundStyle(Theme.inkOnRow)
                Text(PrayerIconCircle.transliteration(for: prayer.id))
                    .font(Theme.isTV ? .system(size: 28) : .subheadline)
                    .foregroundStyle(Theme.inkOnRow.opacity(0.75))
            }
            Spacer(minLength: 4)
            iqamaPill
            VStack(spacing: Theme.isTV ? 10 : 6) {
                Text(prayer.timeString)
                    .font(.system(size: Theme.isTV ? 56 : 28, weight: .bold,
                                  design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .foregroundStyle(isNext ? Theme.goldPale : Theme.inkOnRow)
                    .environment(\.layoutDirection, .leftToRight)
                if isNext {
                    HStack(spacing: 6) {
                        Image(systemName: "speaker.wave.2.fill")
                        Text(L.t("الأذان", "Adhan"))
                    }
                    .font(Theme.isTV ? .system(size: 28, weight: .bold)
                                     : .footnote.weight(.bold))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .foregroundStyle(Theme.goldPale)
                    .padding(.horizontal, Theme.isTV ? 18 : 10)
                    .padding(.vertical, Theme.isTV ? 10 : 5)
                    .overlay(Capsule().stroke(Theme.goldBright, lineWidth: 1.4))
                }
            }
        }
        .prayerRowLayoutDirection()
        .padding(.horizontal, Theme.isTV ? 30 : 16)
        .padding(.vertical, Theme.isTV ? 22 : 12)
        .background(LinearGradient(
            colors: isNext
                ? [Theme.rowBackgroundAlt, Theme.rowBackground]
                : [Theme.rowBackground, Theme.rowBackground.opacity(0.92)],
            startPoint: .top, endPoint: .bottom))
        .clipShape(RoundedRectangle(cornerRadius: Theme.isTV ? 26 : 18))
        .overlay(RoundedRectangle(cornerRadius: Theme.isTV ? 26 : 18)
            .stroke(isNext ? Theme.goldBright : Theme.gold.opacity(0.55),
                    lineWidth: isNext ? 2.4 : 1.2))
        .shadow(color: isNext ? Theme.goldBright.opacity(0.55) : .black.opacity(0.25),
                radius: isNext ? 14 : 6, y: 3)
        .tvFocusable(cornerRadius: Theme.isTV ? 26 : 18)
    }

    private var iqamaPill: some View {
        VStack(spacing: 1) {
            HStack(spacing: 5) {
                Image(systemName: "clock")
                Text(L.t("الإقامة", "Iqama"))
            }
            .font(Theme.isTV ? .system(size: 26, weight: .semibold)
                             : .caption.weight(.semibold))
            Text(prayer.iqamaString ?? "--:--")
                .font(.system(size: Theme.isTV ? 34 : 17, weight: .bold,
                              design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .environment(\.layoutDirection, .leftToRight)
        }
        .foregroundStyle(isNext && prayer.iqamaString != nil
                         ? Theme.inkDeep : Theme.inkOnRow)
        .padding(.horizontal, Theme.isTV ? 22 : 12)
        .padding(.vertical, Theme.isTV ? 12 : 7)
        .background(
            isNext && prayer.iqamaString != nil
                ? LinearGradient(colors: [Theme.goldPale, Theme.goldBright],
                                 startPoint: .top, endPoint: .bottom)
                : LinearGradient(colors: [Color.clear, Color.clear],
                                 startPoint: .top, endPoint: .bottom))
        .clipShape(RoundedRectangle(cornerRadius: Theme.isTV ? 18 : 12))
        .overlay(RoundedRectangle(cornerRadius: Theme.isTV ? 18 : 12)
            .stroke(Theme.gold.opacity(0.7), lineWidth: 1.2))
    }
}

/// Titre de section doré sur fond vert, comme « مواقيت الصلاة » (photo).
struct GoldSectionTitle: View {
    let titleAr: String
    let titleFr: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(L.t(titleAr, titleFr))
                .font(Theme.isTV ? .system(size: 46, weight: .bold)
                                 : .title2.bold())
                .foregroundStyle(Theme.inkOnGreen)
            Rectangle().fill(Theme.goldBright)
                .frame(width: Theme.isTV ? 120 : 72, height: 2.5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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

/// Lecteur audio Liquid Glass (iPhone uniquement, demandé par Hosit).
/// iOS 26+ : verre natif Apple, teinté émeraude, interactif.
/// iOS plus ancien : matériau translucide système + bord doré fin,
/// lisible en clair comme en sombre. Apple TV : fond carte inchangé.
struct LiquidGlassPlayerModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        #if os(tvOS)
        content.background(Theme.card)
        #else
        if #available(iOS 26.0, *) {
            content
                .background {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Theme.card.opacity(colorScheme == .dark ? 0.22 : 0.30))
                }
                .glassEffect(
                    .regular.tint(Theme.emerald.opacity(0.28)).interactive(),
                    in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Theme.gold.opacity(0.45), lineWidth: 1)
                }
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.35 : 0.16),
                        radius: 14, y: 5)
        } else {
            content
                .background(.ultraThinMaterial,
                            in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Theme.gold.opacity(0.45), lineWidth: 1)
                }
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.35 : 0.16),
                        radius: 14, y: 5)
        }
        #endif
    }
}

extension View {
    /// Applique le fond Liquid Glass du lecteur audio (iPhone).
    func liquidGlassPlayer() -> some View {
        modifier(LiquidGlassPlayerModifier())
    }
}
