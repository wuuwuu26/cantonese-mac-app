import Foundation
import AVFoundation

/// User-selectable speech rate for Cantonese pronunciation.
///
/// Stored by stable raw value in `UserDefaults` under `speech.rate`. Values
/// map to `AVSpeechUtterance.rate`; the slow setting is the learner-friendly
/// default because the only on-device Cantonese voice (Sinji) is default
/// quality and benefits from a slower delivery.
public enum SpeechRate: String, CaseIterable, Identifiable {
    case slow = "slow"
    case normal = "normal"

    public var id: String { rawValue }

    public static let storageKey = "speech.rate"

    public var rate: Float {
        switch self {
        case .slow:   return AVSpeechUtteranceDefaultSpeechRate * 0.75
        case .normal: return AVSpeechUtteranceDefaultSpeechRate
        }
    }

    public static var current: SpeechRate {
        let raw = UserDefaults.standard.string(forKey: storageKey) ?? slow.rawValue
        return SpeechRate(rawValue: raw) ?? .slow
    }

    public static func setCurrent(_ rate: SpeechRate) {
        UserDefaults.standard.set(rate.rawValue, forKey: storageKey)
    }
}
