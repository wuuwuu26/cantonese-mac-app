import Foundation
import Testing
@testable import CantoneseCore

@Suite("PronunciationPlayerTests", .serialized)
struct PronunciationPlayerTests {
    private func reset() { UserDefaults.standard.removeObject(forKey: PronunciationPlayer.Source.storageKey) }

    @Test("neural is the default source and persists")
    func sourceDefaultAndPersist() {
        defer { reset() }
        #expect(PronunciationPlayer.Source.current == .neural)
        PronunciationPlayer.Source.setCurrent(.system)
        #expect(PronunciationPlayer.Source.current == .system)
        PronunciationPlayer.Source.setCurrent(.neural)
        #expect(PronunciationPlayer.Source.current == .neural)
    }

    @Test("playing a bundled id succeeds and missing id does not crash")
    func playBundledAndMissing() {
        let player = PronunciationPlayer()
        PronunciationPlayer.Source.setCurrent(.neural)
        // Both calls must be safe; missing id falls back to system voice.
        player.speak(id: "w001", hanzi: "你好")
        player.speak(id: "missing-id", hanzi: "你好")
        player.stop()
        reset()
    }
}
