import Foundation
import Testing
@testable import CantoneseCore

@Suite struct ContentLoaderTests {
    @Test func loadWordsReturnsNonEmpty() {
        let words = ContentLoader.loadWords()
        #expect(!words.isEmpty)
        #expect(words.contains { $0.word == "你好" })
    }

    @Test func loadScenariosReturnsNonEmpty() {
        let scenarios = ContentLoader.loadScenarios()
        #expect(!scenarios.isEmpty)
    }

    @Test func parseWordsCorruptedJSONReturnsEmpty() {
        let bad = Data("{ this is not valid json".utf8)
        #expect(ContentLoader.parseWords(bad).isEmpty)
    }

    @Test func parseScenariosCorruptedJSONReturnsEmpty() {
        let bad = Data("{ this is not valid json".utf8)
        #expect(ContentLoader.parseScenarios(bad).isEmpty)
    }
}
