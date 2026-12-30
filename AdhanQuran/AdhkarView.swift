import SwiftUI

struct AdhkarView: View {
    var body: some View {
        NavigationStack {
            List(LocalData.adhkarCategories) { category in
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
                            Text("\(category.items.count) أذكار")
                                .font(Theme.isTV ? .system(size: 28) : .subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, Theme.isTV ? 16 : 8)
                }
            }
            .listStyle(.plain)
            .background(Theme.background)
            .navigationTitle("الأذكار")
        }
    }
}

struct AdhkarCategoryView: View {
    let category: AdhkarCategory
    @State private var counts: [UUID: Int] = [:]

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
                                Label("تم", systemImage: "checkmark.circle.fill")
                                    .font(Theme.bodyFont.bold())
                                    .foregroundStyle(Theme.accent)
                                Button("إعادة") { counts[dhikr.id] = 0 }
                                    .buttonStyle(.bordered)
                                    .font(Theme.bodyFont)
                            } else {
                                Button {
                                    counts[dhikr.id] = done + 1
                                } label: {
                                    Label("سبّح", systemImage: "hand.tap.fill")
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
                    .background(completed ? Theme.accent.opacity(0.10) : Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                }
            }
            .padding(Theme.isTV ? 60 : 20)
        }
        .background(Theme.background)
        .navigationTitle(category.title)
    }
}
