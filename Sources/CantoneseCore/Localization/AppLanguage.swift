import Foundation

/// A user-selectable UI language.
///
/// The `rawValue` is the stable key persisted to `UserDefaults` under
/// `app.language`. Learning material (Cantonese words, dialogues and
/// Jyutping) is never translated — this only drives UI copy.
public enum AppLanguage: String, CaseIterable, Identifiable {
    case simplified = "zh-Hans"
    case traditional = "zh-Hant"
    case english = "en"

    /// The UserDefaults key used to persist the selected language.
    public static let storageKey = "app.language"

    /// The language's name written in its own script.
    public var displayName: String {
        switch self {
        case .simplified: return "简体中文"
        case .traditional: return "繁體中文"
        case .english: return "English"
        }
    }

    public var id: String { rawValue }

    /// The saved language, defaulting to Simplified Chinese. Unknown stored
    /// values fall back to the default rather than crashing.
    public static var current: AppLanguage {
        guard let stored = UserDefaults.standard.string(forKey: storageKey) else {
            return .simplified
        }
        return AppLanguage(rawValue: stored) ?? .simplified
    }

    /// Persists the selected language so it takes effect across launches.
    public static func setCurrent(_ language: AppLanguage) {
        UserDefaults.standard.set(language.rawValue, forKey: storageKey)
    }
}
