import SwiftUI
import SwiftData
import CantoneseCore

/// A searchable, filterable word bank. Words come from the bundled content;
/// mastery dots reflect `WordProgress` records read from the injected model
/// context. All user-facing copy is read from `L10n.current` at render time.
struct WordBankView: View {
    @Query private var progress: [WordProgress]

    @State private var searchText = ""
    /// Stable sentinel for "all categories". Using the localized label here
    /// would go stale if the app language changes at runtime, leaving the
    /// Picker with no matching tag. `filter` treats an empty category as all.
    @State private var selectedCategory = ""
    @State private var expandedWordID: String?
    @State private var speech = SpeechSynthesizer()

    private let words = ContentLoader.loadWords()

    /// Filters words by category and free-text search.
    ///
    /// The two conditions compose (AND): the category is applied first, then
    /// the search. The localized "all" label (`全部` / `All`) means "no
    /// category filter". Search matches word, Jyutping and meaning, case
    /// insensitively.
    nonisolated static func filter(
        _ words: [WordEntry],
        search: String,
        category: String
    ) -> [WordEntry] {
        let isAll = category.isEmpty
            || category == "全部"
            || category == L10n.current.bankAll
        let query = search.lowercased()

        return words.filter { word in
            if !isAll, word.category != category {
                return false
            }
            guard !query.isEmpty else { return true }
            return word.word.lowercased().contains(query)
                || word.jyutping.lowercased().contains(query)
                || word.meaning.lowercased().contains(query)
        }
    }

    private var categories: [String] {
        Array(Set(words.map(\.category))).sorted()
    }

    /// Mastery by word ID. Folds defensively so an accidental duplicate record
    /// can never trap the view.
    private var masteryByID: [String: Int] {
        var lookup: [String: Int] = [:]
        for record in progress {
            lookup[record.wordID] = record.mastery
        }
        return lookup
    }

    private var learnedCount: Int {
        progress.filter { $0.mastery > 0 }.count
    }

    private var filteredWords: [WordEntry] {
        Self.filter(words, search: searchText, category: selectedCategory)
    }

    var body: some View {
        // On macOS `.searchable` / `.navigationTitle` are only surfaced inside
        // a navigation container. WordBankView is a direct child of TabView,
        // so wrapping its content here is safe and makes the search field
        // reachable whenever the 词库 tab is selected.
        NavigationStack {
            VStack(spacing: 0) {
                // Top summary: total words and how many have been learned.
                Text(L10n.current.bankSummary(total: words.count, learned: learnedCount))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                Picker("", selection: $selectedCategory) {
                    // Stable empty-string tag for "all" — never goes stale if
                    // the app language changes at runtime.
                    Text(L10n.current.bankAll).tag("")
                    ForEach(categories, id: \.self) { category in
                        Text(L10n.current.categoryName(category)).tag(category)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 8)

                if filteredWords.isEmpty {
                    ContentUnavailableView {
                        Label(L10n.current.bankNoMatch, systemImage: "magnifyingglass")
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(filteredWords) { word in
                        wordRow(word)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                expandedWordID = (expandedWordID == word.id) ? nil : word.id
                            }
                    }
                    .listStyle(.inset)
                }
            }
            .navigationTitle(L10n.current.tabWordBank)
            .searchable(text: $searchText, prompt: L10n.current.bankSearchPlaceholder)
        }
    }

    @ViewBuilder
    private func wordRow(_ word: WordEntry) -> some View {
        let mastery = masteryByID[word.id]
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(word.word)
                    .font(.title3.weight(.semibold))

                Text(word.jyutping)
                    .font(.subheadline)
                    .foregroundStyle(.primary)

                Text(word.meaning)
                    .font(.body)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 8)

                masteryDot(mastery)

                Button {
                    // Feed Hanzi directly — never romanization.
                    speech.speak(word.word, rate: SpeechRate.current.rate)
                } label: {
                    Label(L10n.current.cardSpeak, systemImage: "speaker.wave.2")
                }
                .buttonStyle(.borderless)
            }

            if expandedWordID == word.id {
                Text(word.example)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func masteryDot(_ mastery: Int?) -> some View {
        let color: Color = {
            guard let mastery else { return .gray }
            switch mastery {
            case 2: return .green
            case 1: return .orange
            default: return .red
            }
        }()
        Circle()
            .fill(color)
            .frame(width: 10, height: 10)
            .help(mastery.map(String.init) ?? L10n.current.bankUnlearned)
    }
}
