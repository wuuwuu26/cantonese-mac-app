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

    /// Public interface required by the app.
    public convenience init(voiceIdentifier: String = "zh-HK") {
        self.init(voiceIdentifier: voiceIdentifier, synthesizer: AVSpeechSynthesizer())
    }

    /// Internal seam used by tests to capture the spoken utterance.
    init(voiceIdentifier: String = "zh-HK", synthesizer: AVSpeechSynthesizer) {
        self.synthesizer = synthesizer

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
        let utterance = AVSpeechUtterance(string: hanzi)
        utterance.voice = availableVoice
        synthesizer.speak(utterance)
    }
}
