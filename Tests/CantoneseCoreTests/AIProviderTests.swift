import Foundation
import Testing
@testable import CantoneseCore

@Suite("AIProviderTests")
struct AIProviderTests {
    @Test("three unified presets exist")
    func threePresets() {
        #expect(AIProvider.allCases.count == 3)
        #expect(Set(AIProvider.allCases.map(\.id)).count == 3)
        #expect(AIProvider.localProxy.baseURL.contains("127.0.0.1"))
        #expect(AIProvider.localProxy.model == "LOCAL_PROXY_MODEL")
        #expect(AIProvider.anthropic.baseURL.contains("anthropic.com"))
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

    @Test("match maps local addresses to localProxy and everything else to custom")
    func matchResolves() {
        #expect(AIProvider.match(baseURL: "http://LOCAL_PROXY_URL/v1") == .localProxy)
        #expect(AIProvider.match(baseURL: "http://localhost:8786/v1") == .localProxy)
        #expect(AIProvider.match(baseURL: "https://api.openai.com/v1") == .openAICompatible)
        #expect(AIProvider.match(baseURL: "https://api.deepseek.com/v1") == .openAICompatible)
        #expect(AIProvider.match(baseURL: "https://api.anthropic.com/v1") == .anthropic)
        #expect(AIProvider.match(baseURL: "http://localhost:11434/v1") == .openAICompatible)
    }
}
