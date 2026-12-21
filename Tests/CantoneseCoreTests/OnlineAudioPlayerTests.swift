import Foundation
import Testing
@testable import CantoneseCore

@Suite("OnlineAudioPlayerTests")
struct OnlineAudioPlayerTests {
    @Test("bundled audio exists for words and scenario lines")
    func bundledAudioExists() {
        let player = OnlineAudioPlayer()
        // First word and a scenario line both have generated audio bundled.
        #expect(player.hasAudio(id: "w001"))
        #expect(player.hasAudio(id: "s001-l1"))
    }

    @Test("missing id returns false without crashing")
    func missingAudio() {
        let player = OnlineAudioPlayer()
        #expect(!player.hasAudio(id: "does-not-exist"))
        #expect(!player.play(id: "does-not-exist"))
    }

    @Test("all 400 words and 42 lines have bundled audio")
    func allContentHasAudio() {
        let player = OnlineAudioPlayer()
        let words = ContentLoader.loadWords()
        let scenarios = ContentLoader.loadScenarios()
        let ids = words.map(\.id) + scenarios.flatMap { $0.lines.map(\.id) }
        #expect(ids.count == 442)
        let missing = ids.filter { !player.hasAudio(id: $0) }
        #expect(missing.isEmpty, "missing audio for: \(missing.prefix(10))")
    }
}
