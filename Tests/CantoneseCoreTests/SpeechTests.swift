import Foundation
import Testing
import AVFoundation
@testable import CantoneseCore

/// Captures the utterance instead of producing audio, so tests can verify
/// exactly what text was handed to AVSpeechUtterance.
private final class UtteranceSpy: AVSpeechSynthesizer {
    private(set) var lastUtterance: AVSpeechUtterance?
    override func speak(_ utterance: AVSpeechUtterance) {
        lastUtterance = utterance
    }
}

@Suite struct SpeechTests {
    @Test func defaultSynthesizerResolvesCantoneseSinjiVoice() {
        let voice = SpeechSynthesizer().availableVoice
        #expect(voice != nil)
        #expect(voice?.name == "Sinji")
        #expect(voice?.identifier.contains("zh-HK") == true)
        // macOS reports Sinji's BCP-47 language as "yue-HK" (Cantonese);
        // other builds use "zh-HK". Accept either HK Cantonese tag.
        #expect(voice?.language == "zh-HK" || voice?.language == "yue-HK")
    }

    @Test func speakFeedsHanziDirectlyToUtterance() {
        let spy = UtteranceSpy()
        let synthesizer = SpeechSynthesizer(synthesizer: spy)
        synthesizer.speak("你好")
        // Guard against the garbled-audio bug: the raw Hanzi must reach the
        // utterance, never a Jyutping romanization such as "nei5 hou2".
        #expect(spy.lastUtterance?.speechString == "你好")
        #expect(spy.lastUtterance?.voice?.identifier == synthesizer.availableVoice?.identifier)
    }

    @Test func speakUsesLearnerFriendlyRate() {
        let spy = UtteranceSpy()
        let synthesizer = SpeechSynthesizer(synthesizer: spy)
        synthesizer.speak("你好")
        // A slower-than-default rate makes the single available Cantonese
        // voice (Sinji, quality=default) clearer for language learners.
        let rate = spy.lastUtterance?.rate ?? Float(AVSpeechUtteranceDefaultSpeechRate)
        #expect(rate < AVSpeechUtteranceDefaultSpeechRate)
        #expect(rate > 0)
    }

    @Test func customRateIsRespected() {
        let spy = UtteranceSpy()
        let synthesizer = SpeechSynthesizer(synthesizer: spy, rate: 0.9)
        synthesizer.speak("早晨")
        #expect(spy.lastUtterance?.rate == 0.9)
    }
}
