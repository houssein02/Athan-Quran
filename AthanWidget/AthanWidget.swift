import WidgetKit
import SwiftUI

/// Widgets Athan Pro (iPhone uniquement, version 1.8.1) :
/// écran d'accueil petit / moyen / grand (prochaine prière, heure,
/// compte à rebours, horaires du jour) et écran verrouillé
/// (prochaine prière et heure). Design vert émeraude et doré comme
/// l'application, heures en 24 h de gauche vers la droite.
/// Timeline : une entrée maintenant, puis à chaque prière et à
/// minuit, sur 3 jours ; le compte à rebours défile tout seul
/// entre les entrées. Calcul sans internet dans l'extension,
/// Guyancourt UMG prioritaire, sinon ville choisie (instantané
/// écrit par l'application, voir WidgetPrayerEngine).

struct AthanEntry: TimelineEntry {
    let date: Date
    let settings: WidgetSettings
    let today: [WidgetPrayer]
    let next: WidgetPrayer
    let hijriDate: String
}

struct AthanProvider: TimelineProvider {
    func placeholder(in context: Context) -> AthanEntry {
        entry(at: Date(), settings: .guyancourtDefault)
    }

    func getSnapshot(in context: Context, completion: @escaping (AthanEntry) -> Void) {
        completion(entry(at: Date(), settings: WidgetSettings.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AthanEntry>) -> Void) {
        let settings = WidgetSettings.load()
        let now = Date()
        var moments: [Date] = [now]
        // Entrées à chaque prière (la prochaine change) et à minuit
        // (les horaires du jour changent), sur 3 jours.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = settings.timeZone
        for dayOffset in 0...2 {
            for prayer in WidgetPrayerEngine.prayers(settings: settings,
                                                     dayOffset: dayOffset, from: now)
            where prayer.date > now {
                moments.append(prayer.date.addingTimeInterval(1))
            }
            if let day = calendar.date(byAdding: .day, value: dayOffset + 1, to: now) {
                moments.append(calendar.startOfDay(for: day).addingTimeInterval(1))
            }
        }
        let entries = Array(Set(moments)).sorted().prefix(24).map {
            entry(at: $0, settings: settings)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func entry(at date: Date, settings: WidgetSettings) -> AthanEntry {
        let result = WidgetPrayerEngine.nextPrayer(settings: settings, from: date)
        return AthanEntry(
            date: date, settings: settings, today: result.today, next: result.prayer,
            hijriDate: WidgetPrayerEngine.hijriDateString(date: date,
                                                          french: settings.isFrench))
    }
}

// MARK: - Couleurs de l'application (vert émeraude et doré)

private enum WidgetTheme {
    static let emeraldDeep = Color(red: 0.00, green: 0.16, blue: 0.12)
    static let emeraldRow = Color(red: 0.01, green: 0.22, blue: 0.17)
    static let goldBright = Color(red: 0.90, green: 0.72, blue: 0.34)
    static let goldPale = Color(red: 0.97, green: 0.87, blue: 0.58)
    static let cream = Color(red: 0.98, green: 0.96, blue: 0.90)
    static let creamDim = Color(red: 0.98, green: 0.96, blue: 0.90).opacity(0.72)
}

private struct WidgetBackground: View {
    var body: some View {
        LinearGradient(colors: [WidgetTheme.emeraldRow, WidgetTheme.emeraldDeep],
                       startPoint: .top, endPoint: .bottom)
    }
}

extension View {
    /// Fond du widget : containerBackground sur iOS 17 et plus,
    /// fond classique sur iOS 16.
    @ViewBuilder
    func athanWidgetBackground() -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(for: .widget) { WidgetBackground() }
        } else {
            background(WidgetBackground())
        }
    }
}

// MARK: - Vues

struct AthanWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: AthanEntry

    private var french: Bool { entry.settings.isFrench }
    private var nextName: String { entry.next.name(french: french) }
    private var nextLabel: String { french ? "Prochaine prière" : "الصلاة القادمة" }

    var body: some View {
        Group {
            switch family {
            case .systemSmall: smallView
            case .systemMedium: mediumView
            case .systemLarge: largeView
            case .accessoryRectangular: accessoryRectangularView
            case .accessoryCircular: accessoryCircularView
            case .accessoryInline: accessoryInlineView
            default: smallView
            }
        }
        .widgetURL(URL(string: "athanpro://prayers"))
    }

    private var countdown: some View {
        // Compte à rebours vivant, mis à jour par iOS sans recharger
        // la timeline, heure horizontale de gauche vers la droite.
        Text(timerInterval: entry.date...max(entry.next.date, entry.date),
             countsDown: true)
            .monospacedDigit()
            .environment(\.layoutDirection, .leftToRight)
    }

    private func header(short: Bool = false) -> some View {
        HStack(spacing: 5) {
            Image(systemName: "moon.stars.fill")
                .font(.caption2)
                .foregroundStyle(WidgetTheme.goldBright)
            Text(short && entry.settings.isGuyancourt
                 ? "Guyancourt UMG" : entry.settings.placeLabel)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(WidgetTheme.cream)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 0)
        }
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 3) {
            header(short: true)
            Spacer(minLength: 0)
            Text(nextLabel)
                .font(.caption2)
                .foregroundStyle(WidgetTheme.creamDim)
            Text(nextName)
                .font(.title3.weight(.bold))
                .foregroundStyle(WidgetTheme.goldPale)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(entry.next.timeString)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(WidgetTheme.cream)
                .monospacedDigit()
                .environment(\.layoutDirection, .leftToRight)
            countdown
                .font(.caption.weight(.semibold))
                .foregroundStyle(WidgetTheme.goldBright)
            Text(entry.hijriDate)
                .font(.caption2)
                .foregroundStyle(WidgetTheme.creamDim)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .athanWidgetBackground()
    }

    private func prayerRow(_ prayer: WidgetPrayer, showIqama: Bool,
                           compact: Bool = false) -> some View {
        let isNext = prayer.id == entry.next.id && prayer.date == entry.next.date
        return HStack(spacing: 8) {
            Text(prayer.name(french: french))
                .font(.system(size: compact ? 13 : 15,
                              weight: isNext ? .bold : .regular))
                .foregroundStyle(isNext ? WidgetTheme.goldPale : WidgetTheme.cream)
                .lineLimit(1)
            Spacer(minLength: 4)
            if showIqama, let iqama = prayer.iqamaString {
                Text(iqama)
                    .font(.caption)
                    .foregroundStyle(WidgetTheme.creamDim)
                    .monospacedDigit()
                    .environment(\.layoutDirection, .leftToRight)
            }
            Text(prayer.timeString)
                .font(.system(size: compact ? 13 : 15,
                              weight: isNext ? .bold : .semibold))
                .foregroundStyle(isNext ? WidgetTheme.goldBright : WidgetTheme.cream)
                .monospacedDigit()
                .environment(\.layoutDirection, .leftToRight)
        }
        .padding(.horizontal, compact ? 6 : 8)
        .padding(.vertical, compact ? 1 : 3)
        .background(isNext ? WidgetTheme.emeraldRow : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var mediumView: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                header(short: true)
                Spacer(minLength: 0)
                Text(nextLabel)
                    .font(.caption2)
                    .foregroundStyle(WidgetTheme.creamDim)
                Text(nextName)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(WidgetTheme.goldPale)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(entry.next.timeString)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(WidgetTheme.cream)
                    .monospacedDigit()
                    .environment(\.layoutDirection, .leftToRight)
                countdown
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(WidgetTheme.goldBright)
            }
            VStack(spacing: 1) {
                ForEach(entry.today) { prayer in
                    prayerRow(prayer, showIqama: false, compact: true)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .athanWidgetBackground()
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 6) {
            header()
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(nextLabel)
                        .font(.caption)
                        .foregroundStyle(WidgetTheme.creamDim)
                    Text(nextName)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(WidgetTheme.goldPale)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(entry.next.timeString)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(WidgetTheme.cream)
                        .monospacedDigit()
                        .environment(\.layoutDirection, .leftToRight)
                    countdown
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(WidgetTheme.goldBright)
                }
            }
            Text(entry.hijriDate)
                .font(.caption)
                .foregroundStyle(WidgetTheme.creamDim)
            Divider().overlay(WidgetTheme.goldBright.opacity(0.5))
            VStack(spacing: 3) {
                ForEach(entry.today) { prayer in
                    prayerRow(prayer, showIqama: true)
                }
            }
            if entry.settings.isGuyancourt {
                HStack(spacing: 8) {
                    Text(french ? "Vendredi" : "الجمعة")
                        .font(.subheadline)
                        .foregroundStyle(WidgetTheme.cream)
                    Spacer(minLength: 4)
                    Text("12:20 · 13:15")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(WidgetTheme.cream)
                        .monospacedDigit()
                        .environment(\.layoutDirection, .leftToRight)
                }
                .padding(.horizontal, 8)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .athanWidgetBackground()
    }

    // Écran verrouillé : prochaine prière et heure.

    private var accessoryRectangularView: some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: 4) {
                Image(systemName: "moon.stars.fill")
                Text(nextName)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            HStack(spacing: 6) {
                Text(entry.next.timeString)
                    .font(.title3.weight(.bold))
                    .monospacedDigit()
                    .environment(\.layoutDirection, .leftToRight)
                countdown
                    .font(.caption.weight(.semibold))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var accessoryCircularView: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                Image(systemName: "moon.stars.fill")
                    .font(.caption)
                Text(entry.next.timeString)
                    .font(.caption.weight(.bold))
                    .monospacedDigit()
                    .environment(\.layoutDirection, .leftToRight)
                Text(nextName)
                    .font(.caption2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
    }

    private var accessoryInlineView: some View {
        Text("\(nextName) \(entry.next.timeString)")
            .environment(\.layoutDirection, .leftToRight)
    }
}

// MARK: - Widget

struct AthanWidget: Widget {
    let kind = "AthanWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AthanProvider()) { entry in
            AthanWidgetView(entry: entry)
        }
        .configurationDisplayName("Athan Pro")
        .description("الصلاة القادمة ومواقيت اليوم — Prochaine prière et horaires du jour")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge,
                            .accessoryRectangular, .accessoryCircular,
                            .accessoryInline])
    }
}

@main
struct AthanWidgetBundle: WidgetBundle {
    var body: some Widget {
        AthanWidget()
    }
}
