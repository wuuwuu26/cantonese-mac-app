import Foundation

/// High-level pronunciation player: prefers bundled neural audio, falls back
/// to the on-device system voice when audio is unavailable.
///
/// The source is read fresh on each `speak` call so a change to the saved
/// pronunciation-source setting takes effect immediately.
public final class PronunciationPlayer {
    public enum Source: String, CaseIterable, Identifiable {
        case neural = "neural"
        case system = "system"

        public var id: String { rawValue }
        public static let storageKey = "pronunciation.source"
        public static var current: Source {
            let raw = UserDefaults.standard.string(forKey: storageKey) ?? neural.rawValue
            return Source(rawValue: raw) ?? .neural
        }
        public static func setCurrent(_ source: Source) {
            UserDefaults.standard.set(source.rawValue, forKey: storageKey)
        }
    }

    private let neural = OnlineAudioPlayer()
    private let system = SpeechSynthesizer()

    public init() {}

    /// Speaks the given id/text. When neural audio exists for `id` and the
    /// source allows it, plays the bundled MP3; otherwise falls back to the
    /// system voice speaking the Hanzi `text`.
    public func speak(id: String, hanzi: String) {
        if Source.current == .neural && neural.play(id: id) {
            return
        }
        system.speak(hanzi, rate: SpeechRate.current.rate)
    }

    public func stop() {
        neural.stop()
    }
}
