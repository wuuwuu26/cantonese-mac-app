import Foundation
import Testing
@testable import CantoneseCore

@Suite("AIProviderTests")
struct AIProviderTests {
    @Test("presets use HTTPS for public providers and a real model name")
    func presetsAreUsable() {
        #expect(AIProvider.deepSeek.baseURL.hasPrefix("https://"))
        #expect(AIProvider.deepSeek.baseURL.contains("deepseek.com"))
        #expect(AIProvider.deepSeek.model == "deepseek-chat")

        #expect(AIProvider.openRouter.baseURL.hasPrefix("https://"))
        #expect(AIProvider.openRouter.baseURL.contains("openrouter"))
        #expect(AIProvider.openRouter.model == "deepseek/deepseek-chat")

        #expect(AIProvider.localProxy.baseURL.contains("127.0.0.1"))
        #expect(AIProvider.localProxy.model == "LOCAL_PROXY_MODEL")
    }

    @Test("all presets are distinct and have key hints")
    func presetsAreDistinct() {
        #expect(Set(AIProvider.allCases.map(\.baseURL)).count == AIProvider.allCases.count)
        for provider in AIProvider.allCases {
            #expect(!provider.keyHint.isEmpty)
            #expect(!provider.id.isEmpty)
        }
    }

    @Test("match resolves known hosts and falls back to local proxy")
    func matchResolvesKnownHosts() {
        #expect(AIProvider.match(baseURL: "https://api.deepseek.com/v1") == .deepSeek)
        #expect(AIProvider.match(baseURL: "https://openrouter.ai/api/v1/") == .openRouter)
        #expect(AIProvider.match(baseURL: "http://LOCAL_PROXY_URL/v1") == .localProxy)
        #expect(AIProvider.match(baseURL: "http://localhost:8786/v1") == .localProxy)
        #expect(AIProvider.match(baseURL: "https://custom.example.com/v1") == .localProxy)
    }
}
