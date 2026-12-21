import Foundation

/// Plays pre-generated neural Cantonese audio bundled as resources.
///
/// Every word and scenario line has a neural MP3 named by its id
/// (`w001.mp3`, `s001-l1.mp3`, …), so pronunciation is always the natural
/// neural voice — no system voice, no rate setting. If a file is ever missing,
/// playback is silently skipped (never crashes).
public final class PronunciationPlayer {
    private let neural = OnlineAudioPlayer()

    public init() {}

    /// Plays the bundled neural audio for `id`. Missing audio is a no-op.
    public func speak(id: String) {
        _ = neural.play(id: id)
    }

    public func stop() {
        neural.stop()
    }
}
