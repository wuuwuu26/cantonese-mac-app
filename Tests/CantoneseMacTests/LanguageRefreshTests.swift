import Testing
import SwiftUI
@testable import CantoneseMac
@testable import CantoneseCore

/// Regression tests for "切换语言后部分文字不变".
///
/// The AI tutor welcome bubble used to be seeded once into `@State` from
/// `L10n.current.aiWelcome` at view init, so it stayed in whatever language
/// was active at first render after a runtime language switch. The fix renders
/// the welcome message dynamically via `AITutorView.displayText(for:language:)`
/// so it always follows the selected language.
@Suite("LanguageRefreshTests")
struct LanguageRefreshTests {
    @Test("welcome message renders in the current language, ignoring stale stored text")
    func welcomeFollowsLanguageAtRender() {
        // A welcome message created while the app was in simplified Chinese,
        // carrying the now-stale simplified text.
        let staleWelcome = AITutorView.Message(role: .welcome, text: "你好！我是你的粤语学习伙伴（旧）")

        #expect(
            AITutorView.displayText(for: staleWelcome, language: .english)
                == Strings(language: .english).aiWelcome
        )
        #expect(
            AITutorView.displayText(for: staleWelcome, language: .traditional)
                == Strings(language: .traditional).aiWelcome
        )
        #expect(
            AITutorView.displayText(for: staleWelcome, language: .simplified)
                == Strings(language: .simplified).aiWelcome
        )
    }

    @Test("ordinary messages keep their own text regardless of language")
    func ordinaryMessagesKeepText() {
        let userMessage = AITutorView.Message(role: .user, text: "我想学粤语")
        #expect(AITutorView.displayText(for: userMessage, language: .english) == "我想学粤语")
        let tutorMessage = AITutorView.Message(role: .tutor, text: "好呀！")
        #expect(AITutorView.displayText(for: tutorMessage, language: .traditional) == "好呀！")
    }

    @Test("word card AI status resolves per language at render time")
    func wordCardStatusFollowsLanguage() {
        #expect(
            WordCardView.statusText(.explaining, language: .english)
                == Strings(language: .english).cardAIExplaining
        )
        #expect(
            WordCardView.statusText(.error, language: .traditional)
                == Strings(language: .traditional).cardAIError
        )
    }
}
