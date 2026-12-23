import Foundation
import Testing
@testable import CantoneseCore

@Suite("AIProviderTests")
struct AIProviderTests {
    @Test("two public presets exist")
    func twoPresets() {
        #expect(AIProvider.allCases.count == 2)
        #expect(Set(AIProvider.allCases.map(\.id)).count == 2)
        #expect(AIProvider.anthropic.baseURL.contains("anthropic.com"))
        #expect(AIProvider.anthropic.model.contains("claude"))
    }

    @Test("custom preset starts empty and is localized in all languages")
    func customPreset() {
        #expect(AIProvider.openAICompatible.baseURL.isEmpty)
        #expect(AIProvider.openAICompatible.model.isEmpty)
        for language in AppLanguage.allCases {
            let s = Strings(language: language)
            #expect(!s.settingsProviderName(.openAICompatible).isEmpty)
            #expect(s.settingsProviderHint(.openAICompatible).contains("Chat Completions")
                    || s.settingsProviderHint(.openAICompatible).contains("兼容")
                    || s.settingsProviderHint(.openAICompatible).contains("相容"))
        }
    }

    @Test("match resolves Anthropic and everything else to custom")
    func matchResolves() {
        #expect(AIProvider.match(baseURL: "https://api.anthropic.com/v1") == .anthropic)
        #expect(AIProvider.match(baseURL: "https://api.openai.com/v1") == .openAICompatible)
        #expect(AIProvider.match(baseURL: "https://api.deepseek.com/v1") == .openAICompatible)
        #expect(AIProvider.match(baseURL: "") == .openAICompatible)
    }
}
