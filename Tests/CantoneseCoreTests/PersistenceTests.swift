import Foundation
import SwiftData
import Testing
import CantoneseCore

@Suite struct PersistenceTests {
    @Test func insertAndReadWordProgressPreservesMastery() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WordProgress.self, configurations: config)
        let context = ModelContext(container)

        let progress = WordProgress(wordID: "你好", mastery: 2)
        context.insert(progress)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<WordProgress>())
        #expect(fetched.count == 1)
        #expect(fetched.first?.wordID == "你好")
        #expect(fetched.first?.mastery == 2)
    }

    @Test func defaultValuesAreCorrect() {
        let progress = WordProgress(wordID: "再见")
        #expect(progress.mastery == 0)
        #expect(progress.reviewCount == 0)
        #expect(progress.lastReviewed == nil)
    }

    @Test func progressStoreInMemoryContainerWorks() throws {
        let container = ProgressStore.container(inMemory: true)
        let context = ModelContext(container)

        let progress = WordProgress(mastery: 2)
        context.insert(progress)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<WordProgress>())
        #expect(fetched.count == 1)
        #expect(fetched.first?.mastery == 2)
    }
}
