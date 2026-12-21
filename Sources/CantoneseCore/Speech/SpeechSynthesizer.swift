import Foundation
import AVFoundation

/// Speaks Cantonese text using the best available on-device zh-HK voice.
///
/// The `hanzi` passed to `speak(_:)` is fed directly to `AVSpeechUtterance`.
/// Never convert it to Jyutping romanization — speaking romanization letters
/// produces garbled audio.
///
/// Among installed Cantonese voices (Sinji compact / enhanced, Aasing, Fung,
/// …), the highest-quality one is chosen automatically, so downloading a
/// "高音质" / "优化音质" Cantonese voice in System Settings immediately improves
/// playback without any app change.
public final class SpeechSynthesizer {
    /// A selectable voice together with its quality, injectable for tests.
    public struct VoiceCandidate {
        public let voice: AVSpeechSynthesisVoice
        public let quality: Int
        public init(voice: AVSpeechSynthesisVoice, quality: Int) {
            self.voice = voice
            self.quality = quality
        }
    }

    public let availableVoice: AVSpeechSynthesisVoice?

    private let synthesizer: AVSpeechSynthesizer
    private let rate: Float

    /// A learner-friendly rate: a slower delivery makes each syllable clearer.
    /// ~0.75× the default rate.
    public static let learnerRate: Float = AVSpeechUtteranceDefaultSpeechRate * 0.75

    /// Public interface required by the app. Defaults to the learner-friendly
    /// rate; pass a custom `rate` for normal-speed playback.
    public convenience init(voiceIdentifier: String = "zh-HK", rate: Float = learnerRate) {
        self.init(voiceIdentifier: voiceIdentifier, synthesizer: AVSpeechSynthesizer(), rate: rate)
    }

    /// Internal seam used by tests to capture the spoken utterance.
    init(voiceIdentifier: String = "zh-HK", synthesizer: AVSpeechSynthesizer, rate: Float = learnerRate) {
        self.synthesizer = synthesizer
        self.rate = rate
        self.availableVoice = Self.resolveBestCantoneseVoice(voiceIdentifier: voiceIdentifier)
    }

    /// Picks the highest-quality voice from the given candidates.
    ///
    /// Ties keep the first candidate (stable), and nil candidates are ignored.
    public static func selectBest(candidates: [VoiceCandidate]) -> AVSpeechSynthesisVoice? {
        candidates.max { $0.quality < $1.quality }?.voice
    }

    /// Builds candidates from all installed Cantonese voices, then selects the
    /// best. `voiceIdentifier` is used only as a fallback when no Cantonese
    /// voice is found by language.
    private static func resolveBestCantoneseVoice(voiceIdentifier: String) -> AVSpeechSynthesisVoice? {
        let all = AVSpeechSynthesisVoice.speechVoices()
        let cantonese = all.filter { voice in
            let lang = voice.language.lowercased()
            return lang.hasSuffix("-hk") || lang.hasPrefix("yue") || lang == "zh-hk"
        }
        if !cantonese.isEmpty {
            let candidates = cantonese.map { VoiceCandidate(voice: $0, quality: $0.quality.rawValue) }
            return selectBest(candidates: candidates)
        }
        // Fallback: exact identifier, then language-based lookup.
        return AVSpeechSynthesisVoice(identifier: voiceIdentifier)
            ?? AVSpeechSynthesisVoice(language: voiceIdentifier)
    }

    /// Speaks the given Hanzi text directly. No Jyutping conversion.
    public func speak(_ hanzi: String) {
        speak(hanzi, rate: rate)
    }

    /// Speaks with an explicit rate, read fresh at call time so changes to the
    /// saved speech-rate setting take effect without recreating the synthesizer.
    public func speak(_ hanzi: String, rate: Float) {
        let utterance = AVSpeechUtterance(string: hanzi)
        utterance.voice = availableVoice
        utterance.rate = rate
        synthesizer.speak(utterance)
    }
}
