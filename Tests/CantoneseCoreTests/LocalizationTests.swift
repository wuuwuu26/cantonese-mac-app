import Foundation
import Testing
@testable import CantoneseCore

@Suite("LocalizationTests", .serialized)
struct LocalizationTests {
    /// The language key is shared app-wide state. Every test that touches it
    /// clears it before and after so nothing leaks into other suites. Tests
    /// that mutate it are `.serialized` so Swift Testing's parallel execution
    /// cannot interleave them and produce false failures.
    private func resetLanguage() {
        UserDefaults.standard.removeObject(forKey: "app.language")
    }

    @Test("AppLanguage raw values map to stable language keys")
    func rawValues() {
        #expect(AppLanguage(rawValue: "zh-Hans") == .simplified)
        #expect(AppLanguage(rawValue: "zh-Hant") == .traditional)
        #expect(AppLanguage(rawValue: "en") == .english)
        #expect(AppLanguage.allCases.map(\.rawValue) == ["zh-Hans", "zh-Hant", "en"])
    }

    @Test("displayName is the language's own name")
    func displayNames() {
        #expect(AppLanguage.simplified.displayName == "简体中文")
        #expect(AppLanguage.traditional.displayName == "繁體中文")
        #expect(AppLanguage.english.displayName == "English")
    }

    @Test("current defaults to simplified when the key is absent")
    func defaultCurrent() {
        resetLanguage()
        defer { resetLanguage() }
        #expect(AppLanguage.current == .simplified)
    }

    @Test("setCurrent persists the language and current reads it back")
    func setCurrentPersists() {
        resetLanguage()
        defer { resetLanguage() }
        AppLanguage.setCurrent(.english)
        #expect(UserDefaults.standard.string(forKey: "app.language") == "en")
        #expect(AppLanguage.current == .english)
        AppLanguage.setCurrent(.traditional)
        #expect(AppLanguage.current == .traditional)
    }

    @Test("an unknown stored value falls back to simplified")
    func unknownStoredValueFallsBack() {
        resetLanguage()
        defer { resetLanguage() }
        UserDefaults.standard.set("fr", forKey: "app.language")
        #expect(AppLanguage.current == .simplified)
    }

    @Test("L10n.current follows the saved language")
    func l10nFollowsSavedLanguage() {
        resetLanguage()
        defer { resetLanguage() }
        AppLanguage.setCurrent(.english)
        #expect(L10n.current.tabWordCard == Strings(language: .english).tabWordCard)
        AppLanguage.setCurrent(.simplified)
        #expect(L10n.current.tabWordCard == Strings(language: .simplified).tabWordCard)
    }

    @Test("tabWordCard is translated across all three languages")
    func tabWordCardIsTranslated() {
        let simplified = Strings(language: .simplified).tabWordCard
        let traditional = Strings(language: .traditional).tabWordCard
        let english = Strings(language: .english).tabWordCard

        #expect(simplified == "词卡")
        #expect(english == "Word Cards")
        #expect(Set([simplified, traditional, english]).count == 3)
    }

    @Test("key copy is populated in all languages")
    func keyCopyIsPopulated() {
        let s = Strings(language: .simplified)
        let t = Strings(language: .traditional)
        let e = Strings(language: .english)

        // AI welcome is real copy in each language, not a placeholder.
        #expect(s.aiWelcome.contains("粤语"))
        #expect(t.aiWelcome.contains("粵語"))
        #expect(e.aiWelcome.lowercased().contains("cantonese"))

        // Quiz prompt is a full sentence in every language.
        for strings in [s, t, e] {
            #expect(strings.quizPrompt.count > 4)
            #expect(strings.settingsTitle.count > 1)
            #expect(!strings.bankSearchPlaceholder.isEmpty)
        }
        #expect(e.quizPrompt == "What does this word mean?")
    }

    @Test("format helpers and topic list work")
    func formatHelpers() {
        let e = Strings(language: .english)
        #expect(e.bankSummary(total: 10, learned: 4).contains("10"))
        #expect(e.bankSummary(total: 10, learned: 4).contains("4"))
        #expect(e.quizIncorrect(correctAnswer: "hello").contains("hello"))
        #expect(e.aiQuestionRequest(category: "Shopping").contains("Shopping"))
        #expect(e.aiCategories.count == 5)
        #expect(Set(e.aiCategories).count == 5)
    }
}
