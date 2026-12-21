import Foundation
import AVFoundation

/// Plays pre-generated neural TTS audio bundled as resources.
///
/// Each word/line has an MP3 named by its id (e.g. `w001.mp3`, `s001-l1.mp3`)
/// inside `Sources/CantoneseCore/Resources/Audio`, bundled via
/// `.process("Resources")`. This yields far more natural Cantonese than the
/// on-device system voice. If a file is missing, `play(id:)` returns false so
/// callers can fall back to ``SpeechSynthesizer``.
public final class OnlineAudioPlayer {
    private var player: AVPlayer?

    public init() {}

    /// Returns true when a bundled audio file exists for the given id.
    public func hasAudio(id: String) -> Bool {
        audioURL(id: id) != nil
    }

    /// Plays the audio for `id`. Returns false when no file exists (caller
    /// should fall back). The player is retained while playback runs.
    @discardableResult
    public func play(id: String) -> Bool {
        guard let url = audioURL(id: id) else { return false }
        let item = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: item)
        player?.play()
        return true
    }

    /// Stops any ongoing playback.
    public func stop() {
        player?.pause()
        player = nil
    }

    private func audioURL(id: String) -> URL? {
        Bundle.module.url(forResource: id, withExtension: "mp3", subdirectory: "Audio")
            ?? Bundle.module.url(forResource: id, withExtension: "mp3")
    }
}
