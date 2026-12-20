import Foundation
import Testing
@testable import CantoneseCore

/// Task 2: AI tutor prompts must be generated in the user's chosen language
/// while always preserving the Jyutping learning goal.
@Suite("AITutorLocalizationTests", .serialized)
struct AITutorLocalizationTests {

    @Test("English prompt instructs English explanations and keeps Jyutping")
    func englishPrompt() {
        let prompt = AITutor.systemPrompt(for: .english)
        #expect(prompt.contains("English"))
        #expect(prompt.contains("Jyutping"))
    }

    @Test("Simplified Chinese prompt instructs 简体中文 and keeps 粤拼")
    func simplifiedPrompt() {
        let prompt = AITutor.systemPrompt(for: .simplified)
        #expect(prompt.contains("简体中文") || prompt.contains("普通话") || prompt.contains("中文"))
        #expect(prompt.contains("粤拼"))
    }

    @Test("Traditional Chinese prompt instructs 繁體中文 and keeps 粵拼")
    func traditionalPrompt() {
        let prompt = AITutor.systemPrompt(for: .traditional)
        #expect(prompt.contains("繁體中文") || prompt.contains("中文"))
        #expect(prompt.contains("粵拼"))
    }

    @Test("Every language prompt preserves a Jyutping-related learning term")
    func everyPromptKeepsJyutping() {
        let jyutpingTerms = ["粤拼", "粵拼", "Jyutping"]
        for language in AppLanguage.allCases {
            let prompt = AITutor.systemPrompt(for: language)
            #expect(jyutpingTerms.contains { prompt.contains($0) })
        }
    }

    @Test("Prompts differ across languages")
    func promptsDifferAcrossLanguages() {
        let simplified = AITutor.systemPrompt(for: .simplified)
        let traditional = AITutor.systemPrompt(for: .traditional)
        let english = AITutor.systemPrompt(for: .english)
        #expect(Set([simplified, traditional, english]).count == 3)
    }
}
