import SwiftUI

struct QuranView: View {
    @StateObject private var service = QuranService()
    @AppStorage("reciterId") private var reciterId = Reciter.all[0].id
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @State private var searchText = ""

    private var reciter: Reciter {
        Reciter.all.first { $0.id == reciterId } ?? Reciter.all[0]
    }

    private var filteredSurahs: [SurahInfo] {
        guard !searchText.isEmpty else { return service.surahs }
        return service.surahs.filter {
            $0.name.contains(searchText)
                || $0.englishName.localizedCaseInsensitiveContains(searchText)
                || String($0.number) == searchText
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                reciterPicker
                if service.isLoading {
                    Spacer()
                    ProgressView(L.t("جارٍ جلب السور…", "Chargement des sourates…")).font(Theme.bodyFont)
                    Spacer()
                } else if let error = service.errorMessage, service.surahs.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Text(error).font(Theme.bodyFont).foregroundStyle(.red)
                        Button(L.t("إعادة المحاولة", "Réessayer")) { Task { await service.loadSurahList() } }
                            .buttonStyle(.borderedProminent)
                            .tint(Theme.accent)
                    }
                    Spacer()
                } else {
                    List(filteredSurahs) { surah in
                        NavigationLink {
                            SurahDetailView(surah: surah, reciter: reciter, service: service)
                        } label: {
                            HStack(spacing: 16) {
                                Text("\(surah.number)")
                                    .font(Theme.bodyFont.bold())
                                    .foregroundStyle(.white)
                                    .frame(width: Theme.isTV ? 64 : 40, height: Theme.isTV ? 64 : 40)
                                    .background(Theme.accent)
                                    .clipShape(Circle())
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(surah.name)
                                        .font(Theme.isTV ? .system(size: 38, weight: .semibold) : .title3.bold())
                                    Text(L.t("\(surah.numberOfAyahs) آية - \(surah.revelationType == "Meccan" ? "مكية" : "مدنية")", "\(surah.numberOfAyahs) versets - \(surah.revelationType == "Meccan" ? "mecquoise" : "médinoise")"))
                                        .font(Theme.isTV ? .system(size: 28) : .subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.vertical, Theme.isTV ? 14 : 6)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .islamicScreen()
            .navigationTitle(L.t("القرآن الكريم", "Le Saint Coran"))
            .searchable(text: $searchText, prompt: L.t("ابحث عن سورة", "Rechercher une sourate"))
        }
        .task { await service.loadSurahList() }
    }

    private var reciterPicker: some View {
        HStack {
            Label(L.t("المقرئ", "Récitateur"), systemImage: "person.wave.2.fill")
                .font(Theme.bodyFont.bold())
                .foregroundStyle(Theme.accent)
            Picker(L.t("المقرئ", "Récitateur"), selection: $reciterId) {
                ForEach(Reciter.all) { item in
                    Text(item.name).tag(item.id)
                }
            }
            .font(Theme.bodyFont)
            Spacer()
        }
        .padding(Theme.isTV ? 32 : 16)
        .background(Theme.card)
            .foregroundStyle(Theme.inkOnCream)
    }
}

struct SurahDetailView: View {
    let surah: SurahInfo
    let reciter: Reciter
    @ObservedObject var service: QuranService
    @EnvironmentObject private var audio: AudioPlayerManager
    @State private var ayahs: [Ayah] = []
    @State private var isLoading = true
    @AppStorage("appLanguage") private var appLanguage = "ar"

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.isTV ? 32 : 18) {
                Text(surah.name)
                    .font(Theme.titleFont)
                    .foregroundStyle(Theme.accent)

                HStack(spacing: 16) {
                    Button {
                        audio.playSurah(ayahs, surahName: surah.name, reciter: reciter)
                    } label: {
                        Label(L.t("تلاوة السورة كاملة", "Écouter toute la sourate"), systemImage: "play.fill")
                            .font(Theme.bodyFont)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                    .disabled(ayahs.isEmpty)

                    if audio.isPlaying {
                        Button {
                            audio.stop()
                        } label: {
                            Label(L.t("إيقاف", "Arrêter"), systemImage: "stop.fill")
                                .font(Theme.bodyFont)
                        }
                        .buttonStyle(.bordered)
                    }
                }

                if !audio.nowPlayingTitle.isEmpty {
                    Text(audio.nowPlayingTitle)
                        .font(Theme.bodyFont)
                        .foregroundStyle(Theme.gold)
                }

                if isLoading {
                    ProgressView(L.t("جارٍ جلب الآيات…", "Chargement des versets…")).font(Theme.bodyFont)
                }

                ForEach(ayahs) { ayah in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(ayah.text)
                            .font(Theme.quranFont)
                            .lineSpacing(Theme.isTV ? 18 : 10)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        HStack {
                            Text(L.t("الآية \(ayah.numberInSurah)", "Verset \(ayah.numberInSurah)"))
                                .font(Theme.isTV ? .system(size: 28) : .subheadline)
                                .foregroundStyle(Theme.gold)
                            Spacer()
                            Button {
                                audio.playAyah(ayah, surahName: surah.name, reciter: reciter)
                            } label: {
                                Label(L.t("استمع", "Écouter"), systemImage: "speaker.wave.2.fill")
                                    .font(Theme.bodyFont)
                            }
                            .buttonStyle(.bordered)
                            .tint(Theme.accent)
                        }
                    }
                    .padding(Theme.isTV ? 36 : 18)
                    .creamCard(cornerRadius: 20)
                }
            }
            .padding(Theme.isTV ? 60 : 20)
        }
        .islamicScreen()
        .navigationTitle(surah.name)
        .task {
            ayahs = await service.loadAyahs(surahNumber: surah.number)
            isLoading = false
        }
    }
}
