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
        UserDefaults.standard.removeObject(forKey: AppLanguage.storageKey)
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
        #expect(UserDefaults.standard.string(forKey: AppLanguage.storageKey) == "en")
        #expect(AppLanguage.current == .english)
        AppLanguage.setCurrent(.traditional)
        #expect(AppLanguage.current == .traditional)
    }

    @Test("an unknown stored value falls back to simplified")
    func unknownStoredValueFallsBack() {
        resetLanguage()
        defer { resetLanguage() }
        UserDefaults.standard.set("fr", forKey: AppLanguage.storageKey)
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

    @Test("UI guidance uses standard Chinese, not Cantonese, for the selected language")
    func uiGuidanceIsStandardChinese() {
        let s = Strings(language: .simplified)
        let t = Strings(language: .traditional)

        // Quiz prompt
        #expect(s.quizPrompt == "这个词是什么意思？")
        #expect(t.quizPrompt == "這個詞是什麼意思？")

        // AI welcome copy
        #expect(s.aiWelcome == "你好！我是你的粤语学习伙伴，有什么想问的都可以问我～")
        #expect(t.aiWelcome == "你好！我是你的粵語學習夥伴，有什麼想問的都可以問我～")

        // AI error copy
        #expect(s.aiError == "AI 暂不可用，请稍后再试。你可以去「设置」检查 AI 地址及密钥；其他学习功能不受影响。")
        #expect(t.aiError == "AI 暫不可用，請稍後再試。你可以去「設定」檢查 AI 地址及密鑰；其他學習功能不受影響。")

        // Scenario speak help
        #expect(s.scenariosSpeakHelp == "朗读这句")
        #expect(t.scenariosSpeakHelp == "朗讀這句")
    }

    @Test("categoryName maps known word-bank categories and passes through unknown keys")
    func categoryName() {
        #expect(Strings(language: .english).categoryName("Greetings") == "Greetings")
        #expect(Strings(language: .simplified).categoryName("Greetings") == "问候语")
        #expect(Strings(language: .traditional).categoryName("Verbs") == "動詞")
        #expect(Strings(language: .english).categoryName("FutureCategory") == "FutureCategory")
        #expect(Strings(language: .simplified).categoryName("FutureCategory") == "FutureCategory")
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
