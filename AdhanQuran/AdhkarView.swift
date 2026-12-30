import SwiftUI

struct AdhkarView: View {
    /// iPhone, onglet المزيد : déjà dans une NavigationStack.
    var embedded = false
    @State private var searchText = ""
    @AppStorage("appLanguage") private var appLanguage = "ar"

    private var filtered: [AdhkarCategory] {
        guard !searchText.isEmpty else { return AdhkarService.categories }
        return AdhkarService.categories.filter { $0.title.contains(searchText) }
    }

    var body: some View {
        if embedded {
            content
        } else {
            NavigationStack { content }
        }
    }

    private var content: some View {
            VStack(spacing: 0) {
            #if os(tvOS)
            TVSearchBar(prompt: L.t("ابحث في الأذكار", "Rechercher dans les adhkar")) {
                searchText = $0
            }
            #endif
            List(filtered) { category in
                NavigationLink {
                    AdhkarCategoryView(category: category)
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: category.icon)
                            .font(Theme.isTV ? .system(size: 40) : .title2)
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.isTV ? 70 : 44)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(category.title)
                                .font(Theme.isTV ? .system(size: 40, weight: .semibold) : .title3.bold())
                            Text(L.t("\(category.items.count) أذكار", "\(category.items.count) invocations"))
                                .font(Theme.isTV ? .system(size: 28) : .subheadline)
                                .foregroundStyle(Theme.listSecondary)
                        }
                    }
                    .padding(.vertical, Theme.isTV ? 16 : 8)
                }
                .iosReadableListRow()
            }
            .listStyle(.plain)
            .hiddenScrollContentBackground()
            }
            .islamicScreen()
            .navigationTitle(L.t("الأذكار - حصن المسلم", "Adhkar - Hisn Al-Muslim"))
            .adaptiveSearchable(text: $searchText, prompt: L.t("ابحث في الأذكار", "Rechercher dans les adhkar"))
    }
}

struct AdhkarCategoryView: View {
    let category: AdhkarCategory
    @State private var counts: [UUID: Int] = [:]
    @AppStorage("appLanguage") private var appLanguage = "ar"

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.isTV ? 32 : 18) {
                ForEach(category.items) { dhikr in
                    let done = counts[dhikr.id] ?? 0
                    let completed = done >= dhikr.repeatCount
                    VStack(alignment: .leading, spacing: 14) {
                        Text(dhikr.text)
                            .font(Theme.isTV ? .system(size: 38) : .title3)
                            .lineSpacing(Theme.isTV ? 16 : 8)
                        if let virtue = dhikr.virtue {
                            Text(virtue)
                                .font(Theme.isTV ? .system(size: 28) : .subheadline)
                                .foregroundStyle(Theme.gold)
                        }
                        HStack {
                            Text("\(done) / \(dhikr.repeatCount)")
                                .font(Theme.isTV ? .system(size: 36, weight: .bold, design: .rounded) : .title3.bold())
                                .monospacedDigit()
                                .foregroundStyle(completed ? Theme.accent : .primary)
                            Spacer()
                            if completed {
                                Label(L.t("تم", "Terminé"), systemImage: "checkmark.circle.fill")
                                    .font(Theme.bodyFont.bold())
                                    .foregroundStyle(Theme.accent)
                                Button(L.t("إعادة", "Recommencer")) { counts[dhikr.id] = 0 }
                                    .buttonStyle(.bordered)
                                    .font(Theme.bodyFont)
                            } else {
                                Button {
                                    counts[dhikr.id] = done + 1
                                } label: {
                                    Label(L.t("سبّح", "Compter"), systemImage: "hand.tap.fill")
                                        .font(Theme.bodyFont.bold())
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 6)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(Theme.accent)
                            }
                        }
                        ProgressView(value: Double(min(done, dhikr.repeatCount)),
                                     total: Double(dhikr.repeatCount))
                            .tint(Theme.accent)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Theme.isTV ? 40 : 20)
                    .foregroundStyle(Theme.inkOnCream)
                    .background(completed ? Theme.goldLight.opacity(0.45) : Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                }
            }
            .padding(Theme.isTV ? 60 : 20)
        }
        .islamicScreen()
        .navigationTitle(category.title)
    }
}
