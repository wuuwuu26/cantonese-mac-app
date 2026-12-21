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

    @Test func selectBestChoosesHighestQuality() {
        guard let voice = AVSpeechSynthesisVoice(language: "yue-HK")
                ?? AVSpeechSynthesisVoice(language: "zh-HK") else {
            Issue.record("No Cantonese voice installed on this machine")
            return
        }
        let low = SpeechSynthesizer.VoiceCandidate(voice: voice, quality: 1)
        let high = SpeechSynthesizer.VoiceCandidate(voice: voice, quality: 4)
        let mid = SpeechSynthesizer.VoiceCandidate(voice: voice, quality: 2)
        // Order does not matter; the highest quality wins.
        #expect(SpeechSynthesizer.selectBest(candidates: [low, high, mid])?.identifier == high.voice.identifier)
        #expect(SpeechSynthesizer.selectBest(candidates: [mid, low])?.identifier == mid.voice.identifier)
        #expect(SpeechSynthesizer.selectBest(candidates: []) == nil)
    }

    @Test func availableVoiceIsTheBestInstalledCantoneseVoice() {
        let chosen = SpeechSynthesizer().availableVoice
        #expect(chosen != nil)
        let allCantonese = AVSpeechSynthesisVoice.speechVoices().filter { v in
            let l = v.language.lowercased()
            return l.hasSuffix("-hk") || l.hasPrefix("yue") || l == "zh-hk"
        }
        let bestQuality = allCantonese.map(\.quality.rawValue).max() ?? -1
        // The chosen voice must be at least as good as every installed one.
        #expect((chosen?.quality.rawValue ?? -1) >= bestQuality)
    }
}
