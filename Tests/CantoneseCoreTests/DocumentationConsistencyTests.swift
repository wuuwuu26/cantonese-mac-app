import Foundation
import Testing
@testable import CantoneseCore

/// Guards against stale id examples in the docs drifting from the real word
/// data after the word bank is regenerated.
@Suite("DocumentationConsistencyTests")
struct DocumentationConsistencyTests {
    private let repoRoot: URL = {
        // Tests run from the repo root under SwiftPM.
        URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    }()

    private func readDoc(_ name: String) -> String? {
        try? String(contentsOf: repoRoot.appendingPathComponent("docs/\(name)"), encoding: .utf8)
    }

    @Test("wordlist contains every word id with its correct word")
    func wordlistIdsMatchData() throws {
        let words = ContentLoader.loadWords()
        let doc = try #require(readDoc("WORDLIST.md"))
        for w in words {
            let expected = "| \(w.id) | \(w.word) |"
            #expect(doc.contains(expected), "WORDLIST.md missing '\(expected)'")
        }
    }

    @Test("image guide example ids match the real words")
    func imageGuideExamplesMatchData() throws {
        let words = Dictionary(uniqueKeysWithValues: ContentLoader.loadWords().map { ($0.id, $0) })
        let doc = try #require(readDoc("IMAGE_GENERATION_GUIDE.md"))
        // The guide's table/example rows: (id, expected word).
        let examples: [(String, String)] = [
            ("w001", "你好"), ("w134", "水"), ("w135", "茶"), ("w136", "飯"),
        ]
        for (id, word) in examples {
            #expect(words[id]?.word == word, "guide example \(id) should be \(word), got \(words[id]?.word ?? "nil")")
            #expect(doc.contains("\(id)"), "guide missing id \(id)")
        }
    }

    @Test("image guide does not reference stale pre-expansion ids")
    func noStaleIds() throws {
        let doc = try #require(readDoc("IMAGE_GENERATION_GUIDE.md"))
        // These were the old (pre-400-word) example ids for 水/茶/飯.
        for stale in ["w021", "w022", "w023"] {
            #expect(!doc.contains("\(stale)"), "guide still references stale id \(stale)")
        }
    }
}
