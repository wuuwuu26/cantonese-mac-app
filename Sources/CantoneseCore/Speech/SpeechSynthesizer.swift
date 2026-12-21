import Foundation
import AVFoundation

/// Speaks Cantonese text using the on-device zh-HK voice (Sinji).
///
/// The `hanzi` passed to `speak(_:)` is fed directly to `AVSpeechUtterance`.
/// Never convert it to Jyutping romanization — speaking romanization letters
/// produces garbled audio.
public final class SpeechSynthesizer {
    public let availableVoice: AVSpeechSynthesisVoice?

    private let synthesizer: AVSpeechSynthesizer
    private let rate: Float

    /// A learner-friendly rate: the only on-device Cantonese voice (Sinji)
    /// is a default-quality voice, so speaking a little slower than the system
    /// default makes each syllable clearer. ~0.75× the default rate.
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

        // 1. Exact identifier match (e.g. a full com.apple.voice... identifier).
        var resolved = AVSpeechSynthesisVoice(identifier: voiceIdentifier)

        // 2. Filter installed voices by language tag. macOS may report the
        //    Cantonese voice as "yue-HK" rather than "zh-HK", so match either
        //    the exact tag or the HK region suffix.
        if resolved == nil {
            resolved = AVSpeechSynthesisVoice.speechVoices().first { voice in
                voice.language == voiceIdentifier
                    || voice.language.hasSuffix("-HK")
            }
        }

        // 3. Language-based lookup resolves "zh-HK" to Sinji on this machine
        //    even when identifier-based lookup returns nil.
        if resolved == nil {
            resolved = AVSpeechSynthesisVoice(language: voiceIdentifier)
        }

        self.availableVoice = resolved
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
