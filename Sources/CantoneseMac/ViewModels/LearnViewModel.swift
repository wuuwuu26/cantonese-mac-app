import Foundation
import SwiftData
import SwiftUI
import CantoneseCore
import JyutpingEngine

/// Drives the word-card and quiz screens.
///
/// Owns the ordered word list, the current position, the Jyutping/meaning
/// display toggle, and an engine built from the words. Mastery changes are
/// persisted to SwiftData through ``WordProgress``.
@MainActor
public final class LearnViewModel: ObservableObject {
    @Published public var words: [WordEntry]
    @Published public var currentIndex: Int = 0
    @Published public var showJyutping: Bool = false

    /// Romanization engine built from the current word list. Word-level
    /// readings take priority over single-character defaults.
    public let engine: JyutpingEngine

    /// Context used to read and write ``WordProgress`` records.
    public let modelContext: ModelContext

    /// Kept alive for the lifetime of the view model so `modelContext` stays valid.
    private let container: ModelContainer

    public init(
        words: [WordEntry] = ContentLoader.loadWords(),
        modelContext: ModelContext? = nil
    ) {
        self.words = words
        self.engine = LearnViewModel.makeEngine(from: words)

        if let modelContext {
            self.modelContext = modelContext
            self.container = modelContext.container
        } else {
            // Real app container is persistent; tests/previews inject an
            // in-memory context through the initializer above. If the
            // persistent store cannot be created, fall back to memory so the
            // core learning flows never crash on launch.
            let container = Self.makeDefaultContainer()
            self.container = container
            self.modelContext = ModelContext(container)
        }
    }

    /// The word currently being studied, if any.
    public var currentWord: WordEntry? {
        guard words.indices.contains(currentIndex) else { return nil }
        return words[currentIndex]
    }

    /// Advances to the next word, wrapping back to the start at the end.
    public func next() {
        guard !words.isEmpty else { return }
        currentIndex = (currentIndex + 1) % words.count
    }

    /// Shows or hides the Jyutping annotation on the word card.
    public func toggleJyutping() {
        showJyutping.toggle()
    }

    /// Records a mastery level (`0` = 不认识, `1` = 模糊, `2` = 认识) for the
    /// current word, creating or updating its ``WordProgress`` record.
    public func markCurrent(mastery: Int) {
        guard let word = currentWord else { return }
        let wordID = word.id
        let now = Date()

        do {
            let predicate = #Predicate<WordProgress> { $0.wordID == wordID }
            let descriptor = FetchDescriptor<WordProgress>(predicate: predicate)
            let existing = try modelContext.fetch(descriptor)

            if let progress = existing.first {
                progress.mastery = mastery
                progress.reviewCount += 1
                progress.lastReviewed = now
            } else {
                let progress = WordProgress(
                    wordID: wordID,
                    mastery: mastery,
                    reviewCount: 1,
                    lastReviewed: now
                )
                modelContext.insert(progress)
            }
            try modelContext.save()
        } catch {
            // Persistence failures must never interrupt learning. The in-memory
            // state is already consistent; only the durable write is skipped.
        }
    }

    // MARK: - Internals

    private static func makeDefaultContainer() -> ModelContainer {
        do {
            let config = ModelConfiguration(for: WordProgress.self, isStoredInMemoryOnly: false)
            return try ModelContainer(for: WordProgress.self, configurations: config)
        } catch {
            return ProgressStore.container(inMemory: true)
        }
    }

    private static func makeEngine(from words: [WordEntry]) -> JyutpingEngine {
        let entries = words.map { word in
            JyutpingEntry(
                word: word.word,
                jyutpings: word.jyutping.split(separator: " ").map(String.init)
            )
        }
        return JyutpingEngine(entries: entries)
    }
}
