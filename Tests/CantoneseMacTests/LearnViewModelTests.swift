import Foundation
import Testing
import SwiftData
import CantoneseCore
import CantoneseMac

@Suite @MainActor struct LearnViewModelTests {
    private func sampleWords() -> [WordEntry] {
        [
            WordEntry(
                id: "w001",
                word: "你好",
                jyutping: "nei5 hou2",
                meaning: "hello",
                example: "你好嗎？",
                category: "Greetings"
            ),
            WordEntry(
                id: "w002",
                word: "再見",
                jyutping: "zoi3 gin3",
                meaning: "goodbye",
                example: "再見，明天見。",
                category: "Greetings"
            ),
            WordEntry(
                id: "w003",
                word: "早晨",
                jyutping: "zou2 san4",
                meaning: "good morning",
                example: "早晨！",
                category: "Greetings"
            ),
        ]
    }

    private func inMemoryContext() -> ModelContext {
        ModelContext(ProgressStore.container(inMemory: true))
    }

    @Test func nextAdvancesIndex() {
        let viewModel = LearnViewModel(words: sampleWords(), modelContext: inMemoryContext())
        #expect(viewModel.currentIndex == 0)

        viewModel.next()
        #expect(viewModel.currentIndex == 1)

        viewModel.next()
        #expect(viewModel.currentIndex == 2)
    }

    @Test func nextWrapsAroundAtEnd() {
        let viewModel = LearnViewModel(words: sampleWords(), modelContext: inMemoryContext())
        viewModel.currentIndex = 2

        viewModel.next()
        #expect(viewModel.currentIndex == 0)
    }

    @Test func markCurrentUpdatesCorrespondingWordProgress() throws {
        let context = inMemoryContext()
        let words = sampleWords()
        let viewModel = LearnViewModel(words: words, modelContext: context)

        viewModel.markCurrent(mastery: 2)

        let fetched = try context.fetch(FetchDescriptor<WordProgress>())
        #expect(fetched.count == 1)
        #expect(fetched.first?.wordID == words[0].id)
        #expect(fetched.first?.mastery == 2)
    }

    @Test func markCurrentUpdatesProgressForCurrentWordOnly() throws {
        let context = inMemoryContext()
        let words = sampleWords()
        let viewModel = LearnViewModel(words: words, modelContext: context)

        viewModel.next()
        viewModel.markCurrent(mastery: 1)

        let fetched = try context.fetch(FetchDescriptor<WordProgress>())
        #expect(fetched.count == 1)
        #expect(fetched.first?.wordID == words[1].id)
        #expect(fetched.first?.mastery == 1)
    }

    @Test func markCurrentUpsertsOnRepeatedCalls() throws {
        let context = inMemoryContext()
        let words = sampleWords()
        let viewModel = LearnViewModel(words: words, modelContext: context)

        viewModel.markCurrent(mastery: 0)
        viewModel.markCurrent(mastery: 2)

        let fetched = try context.fetch(FetchDescriptor<WordProgress>())
        #expect(fetched.count == 1)
        #expect(fetched.first?.wordID == words[0].id)
        #expect(fetched.first?.reviewCount == 2)
        #expect(fetched.first?.mastery == 2)
    }

    @Test func engineIsBuiltFromWords() {
        let viewModel = LearnViewModel(words: sampleWords(), modelContext: inMemoryContext())
        #expect(viewModel.engine.jyutping(for: "你好") == "nei5 hou2")
    }
}
