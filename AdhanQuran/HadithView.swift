import SwiftUI

struct HadithView: View {
    @StateObject private var service = HadithService()
    @State private var dailyIndex = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0

    private var dailyHadith: Hadith {
        LocalData.hadiths[dailyIndex % LocalData.hadiths.count]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.isTV ? 32 : 18) {
                    dailyCard
                    Text("كتب الحديث - البخاري ومسلم كاملان أولًا")
                        .font(Theme.isTV ? .system(size: 38, weight: .bold) : .headline)
                        .foregroundStyle(Theme.goldLight)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    ForEach(HadithCollection.all) { collection in
                        NavigationLink {
                            HadithCollectionView(collection: collection, service: service)
                        } label: {
                            HStack(spacing: 16) {
                                Image(systemName: collection.isSahih ? "checkmark.seal.fill" : "text.book.closed.fill")
                                    .font(Theme.isTV ? .system(size: 40) : .title2)
                                    .foregroundStyle(collection.isSahih ? Theme.gold : Theme.emerald)
                                    .frame(width: Theme.isTV ? 70 : 44)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(collection.titleAr)
                                        .font(Theme.isTV ? .system(size: 40, weight: .semibold) : .title3.bold())
                                    Text("\(collection.authorAr) - \(collection.expectedCount) حديث")
                                        .font(Theme.isTV ? .system(size: 28) : .subheadline)
                                        .foregroundStyle(Theme.inkOnCream.opacity(0.7))
                                }
                                Spacer()
                                Image(systemName: "chevron.left")
                                    .foregroundStyle(Theme.gold)
                            }
                            .padding(Theme.isTV ? 32 : 18)
                            .creamCard(cornerRadius: 20)
                        }
                        .buttonStyle(.plain)
                    }
                    Text("الأحاديث تُجلب عند أول فتح لكل كتاب ثم تُحفظ في الجهاز. مسند أحمد غير كامل في هذا المصدر.")
                        .font(Theme.isTV ? .system(size: 26) : .footnote)
                        .foregroundStyle(Theme.inkOnGreen.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .padding(Theme.isTV ? 60 : 20)
            }
            .islamicScreen()
            .navigationTitle("الأحاديث النبوية")
        }
    }

    private var dailyCard: some View {
        VStack(spacing: 14) {
            Label("حديث اليوم", systemImage: "sun.max.fill")
                .font(Theme.bodyFont.bold())
                .foregroundStyle(Theme.gold)
            Text("قال رسول الله صلى الله عليه وسلم:")
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.inkOnCream.opacity(0.7))
            Text("«\(dailyHadith.text)»")
                .font(Theme.isTV ? .system(size: 42, weight: .medium) : .title3.weight(.medium))
                .lineSpacing(Theme.isTV ? 16 : 8)
                .multilineTextAlignment(.center)
            Text("عن \(dailyHadith.narrator) - \(dailyHadith.source)")
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.emerald)
            Button("حديث آخر") { dailyIndex += 1 }
                .buttonStyle(.bordered)
                .tint(Theme.emerald)
                .font(Theme.bodyFont)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.isTV ? 44 : 22)
        .creamCard(cornerRadius: 24)
    }
}

struct HadithCollectionView: View {
    let collection: HadithCollection
    @ObservedObject var service: HadithService
    @State private var loaded: LoadedCollection?
    @State private var searchText = ""

    private var searchResults: [CollectionHadith] {
        guard let loaded, searchText.count >= 3 else { return [] }
        let needle = HadithService.normalize(searchText)
        return loaded.hadiths.filter {
            !$0.arabic.isEmpty && HadithService.normalize($0.arabic).contains(needle)
        }
    }

    var body: some View {
        Group {
            if service.isLoading && loaded == nil {
                VStack(spacing: 16) {
                    ProgressView().tint(Theme.gold)
                    Text("جارٍ جلب \(collection.titleAr) كاملًا…")
                        .font(Theme.bodyFont)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = service.errorMessage, loaded == nil {
                VStack(spacing: 16) {
                    Text(error).font(Theme.bodyFont).multilineTextAlignment(.center)
                    Button("إعادة المحاولة") {
                        Task { loaded = await service.load(collection) }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.emerald)
                }
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let loaded {
                if searchText.count >= 3 {
                    List(searchResults) { hadith in
                        NavigationLink {
                            HadithDetailView(collection: collection,
                                             chapterTitle: loaded.chapterTitle(hadith.chapterId),
                                             hadith: hadith)
                        } label: {
                            hadithRow(hadith, chapterTitle: loaded.chapterTitle(hadith.chapterId))
                        }
                        .listRowBackground(Color.clear)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                } else {
                    List(loaded.chapters) { chapter in
                        NavigationLink {
                            HadithChapterView(collection: collection, chapter: chapter,
                                              hadiths: loaded.hadiths(inChapter: chapter.id))
                        } label: {
                            HStack(spacing: 14) {
                                Text("\(chapter.id)")
                                    .font(Theme.bodyFont.bold())
                                    .foregroundStyle(Theme.deepGreen)
                                    .frame(width: Theme.isTV ? 64 : 40, height: Theme.isTV ? 64 : 40)
                                    .background(Theme.gold)
                                    .clipShape(Circle())
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(chapter.arabic)
                                        .font(Theme.isTV ? .system(size: 36, weight: .semibold) : .title3.bold())
                                    Text("\(loaded.hadiths(inChapter: chapter.id).count) حديث")
                                        .font(Theme.isTV ? .system(size: 26) : .subheadline)
                                        .foregroundStyle(Theme.inkOnGreen.opacity(0.75))
                                }
                                Spacer()
                            }
                            .padding(.vertical, Theme.isTV ? 12 : 6)
                        }
                        .listRowBackground(Color.clear)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .islamicScreen()
        .navigationTitle(collection.titleAr)
        .searchable(text: $searchText, prompt: "ابحث في \(collection.titleAr)")
        .task {
            if loaded == nil { loaded = await service.load(collection) }
        }
    }

    private func hadithRow(_ hadith: CollectionHadith, chapterTitle: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(hadith.arabic)
                .font(Theme.isTV ? .system(size: 34) : .body)
                .lineSpacing(Theme.isTV ? 14 : 6)
                .lineLimit(4)
            Text("\(collection.titleAr) - \(chapterTitle) - حديث رقم \(hadith.idInBook)")
                .font(Theme.isTV ? .system(size: 26) : .subheadline)
                .foregroundStyle(Theme.goldLight)
        }
        .padding(.vertical, Theme.isTV ? 12 : 6)
    }
}

struct HadithChapterView: View {
    let collection: HadithCollection
    let chapter: HadithChapter
    let hadiths: [CollectionHadith]

    var body: some View {
        List(hadiths) { hadith in
            NavigationLink {
                HadithDetailView(collection: collection, chapterTitle: chapter.arabic, hadith: hadith)
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    Text(hadith.arabic)
                        .font(Theme.isTV ? .system(size: 34) : .body)
                        .lineSpacing(Theme.isTV ? 14 : 6)
                        .lineLimit(4)
                    Text("حديث رقم \(hadith.idInBook)")
                        .font(Theme.isTV ? .system(size: 26) : .subheadline)
                        .foregroundStyle(Theme.goldLight)
                }
                .padding(.vertical, Theme.isTV ? 12 : 6)
            }
            .listRowBackground(Color.clear)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .islamicScreen()
        .navigationTitle(chapter.arabic)
    }
}

struct HadithDetailView: View {
    let collection: HadithCollection
    let chapterTitle: String
    let hadith: CollectionHadith

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.isTV ? 32 : 18) {
                DomeHeader()
                VStack(alignment: .leading, spacing: 16) {
                    Text(hadith.arabic)
                        .font(Theme.isTV ? .system(size: 40) : .title3)
                        .lineSpacing(Theme.isTV ? 18 : 10)
                    Divider().background(Theme.gold)
                    Text("المصدر: \(collection.titleAr) - \(chapterTitle) - حديث رقم \(hadith.idInBook)")
                        .font(Theme.bodyFont.bold())
                        .foregroundStyle(Theme.emerald)
                    if collection.isSahih {
                        Label("حديث صحيح", systemImage: "checkmark.seal.fill")
                            .font(Theme.bodyFont.bold())
                            .foregroundStyle(Theme.gold)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Theme.isTV ? 44 : 22)
                .creamCard(cornerRadius: 24)
            }
            .padding(Theme.isTV ? 60 : 20)
        }
        .islamicScreen()
        .navigationTitle("حديث رقم \(hadith.idInBook)")
    }
}
