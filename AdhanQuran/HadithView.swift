import SwiftUI

struct HadithView: View {
    @State private var dailyIndex = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0

    private var dailyHadith: Hadith {
        LocalData.hadiths[dailyIndex % LocalData.hadiths.count]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.isTV ? 32 : 18) {
                    VStack(spacing: 14) {
                        Label("حديث اليوم", systemImage: "sun.max.fill")
                            .font(Theme.bodyFont.bold())
                            .foregroundStyle(Theme.gold)
                        Text("قال رسول الله صلى الله عليه وسلم:")
                            .font(Theme.bodyFont)
                            .foregroundStyle(.secondary)
                        Text("«\(dailyHadith.text)»")
                            .font(Theme.isTV ? .system(size: 42, weight: .medium) : .title3.weight(.medium))
                            .lineSpacing(Theme.isTV ? 16 : 8)
                            .multilineTextAlignment(.center)
                        Text("عن \(dailyHadith.narrator) - \(dailyHadith.source)")
                            .font(Theme.bodyFont)
                            .foregroundStyle(Theme.accent)
                        Button("حديث آخر") { dailyIndex += 1 }
                            .buttonStyle(.bordered)
                            .tint(Theme.accent)
                            .font(Theme.bodyFont)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(Theme.isTV ? 44 : 22)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Theme.gold.opacity(0.5), lineWidth: 2))

                    ForEach(LocalData.hadiths) { hadith in
                        VStack(alignment: .leading, spacing: 10) {
                            Text("«\(hadith.text)»")
                                .font(Theme.isTV ? .system(size: 36) : .body)
                                .lineSpacing(Theme.isTV ? 14 : 6)
                            Text("عن \(hadith.narrator) - \(hadith.source)")
                                .font(Theme.isTV ? .system(size: 28) : .subheadline)
                                .foregroundStyle(Theme.accent)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(Theme.isTV ? 36 : 18)
                        .background(Theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                }
                .padding(Theme.isTV ? 60 : 20)
            }
            .background(Theme.background)
            .navigationTitle("الأحاديث النبوية")
        }
    }
}
