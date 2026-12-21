import Foundation
import Testing
@testable import CantoneseCore

@Suite("PronunciationPlayerTests")
struct PronunciationPlayerTests {
    @Test("playing a bundled id and a missing id are both safe")
    func playBundledAndMissing() {
        let player = PronunciationPlayer()
        // Neural audio exists for w001; a missing id is a safe no-op.
        player.speak(id: "w001")
        player.speak(id: "missing-id")
        player.stop()
    }
}
