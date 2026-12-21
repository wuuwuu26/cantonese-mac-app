import Foundation
import Testing
import AVFoundation
@testable import CantoneseCore

@Suite("SpeechRateTests", .serialized)
struct SpeechRateTests {
    private func reset() { UserDefaults.standard.removeObject(forKey: SpeechRate.storageKey) }

    @Test("slow is the default and is slower than normal")
    func defaultIsSlow() {
        defer { reset() }
        #expect(SpeechRate.current == .slow)
        #expect(SpeechRate.slow.rate < SpeechRate.normal.rate)
        #expect(SpeechRate.normal.rate == AVSpeechUtteranceDefaultSpeechRate)
    }

    @Test("rate persists and reads back")
    func persists() {
        defer { reset() }
        SpeechRate.setCurrent(.normal)
        #expect(SpeechRate.current == .normal)
        SpeechRate.setCurrent(.slow)
        #expect(SpeechRate.current == .slow)
    }

    @Test("explicit rate reaches the utterance")
    func explicitRateReachesUtterance() {
        final class Spy: AVSpeechSynthesizer {
            var last: AVSpeechUtterance?
            override func speak(_ u: AVSpeechUtterance) { last = u }
        }
        let spy = Spy()
        let s = SpeechSynthesizer(synthesizer: spy)
        s.speak("你好", rate: SpeechRate.normal.rate)
        #expect(spy.last?.rate == SpeechRate.normal.rate)
    }
}
