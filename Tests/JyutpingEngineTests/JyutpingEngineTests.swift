import Testing
@testable import JyutpingEngine

@Suite struct JyutpingEngineTests {
    /// Single-char readings plus word-level readings. The word-level 你好
    /// provides the joined reading and the two-character annotation.
    private func basicEngine() -> JyutpingEngine {
        JyutpingEngine(entries: [
            JyutpingEntry(word: "你", jyutpings: ["nei5"]),
            JyutpingEntry(word: "好", jyutpings: ["hou2"]),
            JyutpingEntry(word: "你好", jyutpings: ["nei5", "hou2"]),
        ])
    }

    /// Polyphonic override case: 乐 defaults to lok6 on its own, but reads
    /// ngok6 inside 音乐. The word-level longest match must win.
    private func polyphonicEngine() -> JyutpingEngine {
        JyutpingEngine(entries: [
            JyutpingEntry(word: "乐", jyutpings: ["lok6"]),
            JyutpingEntry(word: "音乐", jyutpings: ["jan1", "ngok6"]),
        ])
    }

    @Test func jyutpingForWordLevelEntryIsSpaceSeparated() {
        #expect(basicEngine().jyutping(for: "你好") == "nei5 hou2")
    }

    @Test func jyutpingForSingleCharEntry() {
        #expect(basicEngine().jyutping(for: "你") == "nei5")
    }

    @Test func jyutpingForUnknownWordIsNil() {
        #expect(basicEngine().jyutping(for: "再見") == nil)
    }

    @Test func annotateProducesOneTokenPerCharacter() {
        let tokens = basicEngine().annotate("你好")
        #expect(tokens.count == 2)
        #expect(tokens[0].character == "你")
        #expect(tokens[0].jyutping == "nei5")
        #expect(tokens[1].character == "好")
        #expect(tokens[1].jyutping == "hou2")
    }

    @Test func annotateWordLevelReadingOverridesSingleCharDefault() {
        let engine = polyphonicEngine()

        // Sanity: on its own, 乐 uses the single-char default.
        #expect(engine.jyutping(for: "乐") == "lok6")
        #expect(engine.annotate("乐").first?.jyutping == "lok6")

        // Inside 音乐, the word-level reading must override that default.
        let tokens = engine.annotate("音乐")
        #expect(tokens.count == 2)
        #expect(tokens[0].character == "音")
        #expect(tokens[0].jyutping == "jan1")
        #expect(tokens[1].character == "乐")
        #expect(tokens[1].jyutping == "ngok6")
        #expect(tokens[1].jyutping != "lok6")
    }

    @Test func annotateLeavesUnmatchedCharacterNil() {
        let tokens = basicEngine().annotate("你好吗")
        #expect(tokens.count == 3)
        #expect(tokens[2].character == "吗")
        #expect(tokens[2].jyutping == nil)
    }
}
