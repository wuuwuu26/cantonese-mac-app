import Foundation
import Testing
@testable import CantoneseCore

/// Dedicated URLProtocol for this suite so its static handler cannot collide
/// with `MockURLProtocol` used by AITutorTests when suites run in parallel.
private final class AnthropicMockProtocol: URLProtocol {
    nonisolated(unsafe) static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        guard let handler = Self.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }
    override func stopLoading() {}
}

@Suite("AnthropicMessagesTests", .serialized)
struct AnthropicMessagesTests {
    private func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [AnthropicMockProtocol.self]
        return URLSession(configuration: configuration)
    }

    private func anthropicConfig() -> AIConfig {
        AIConfig(
            baseURL: "https://api.anthropic.com/v1",
            apiKey: "sk-ant-test",
            model: "claude-3-5-haiku-latest"
        )
    }

    @Test("anthropic preset uses official Messages API URL and model")
    func anthropicPreset() {
        #expect(AIProvider.anthropic.baseURL == "https://api.anthropic.com/v1")
        #expect(AIProvider.anthropic.model.contains("claude"))
        #expect(AIProvider.match(baseURL: "https://api.anthropic.com/v1") == .anthropic)
    }

    @Test("sends Messages API request with required headers and parses content blocks")
    func messagesAPIRequestAndResponse() async throws {
        defer { AnthropicMockProtocol.handler = nil }
        var captured: URLRequest?
        AnthropicMockProtocol.handler = { request in
            captured = request
            let body = """
            {"content":[{"type":"text","text":"你好 nei5 hou2"},{"type":"thinking","thinking":"..."}],"stop_reason":"end_turn"}
            """
            return (HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!,
                    Data(body.utf8))
        }

        let tutor = AITutor(config: anthropicConfig(), session: makeSession())
        let result = await tutor.explain(word: "你好", language: .simplified)
        #expect(result == .success("你好 nei5 hou2"))

        let req = try #require(captured)
        #expect(req.url?.absoluteString == "https://api.anthropic.com/v1/messages")
        #expect(req.value(forHTTPHeaderField: "x-api-key") == "sk-ant-test")
        #expect(req.value(forHTTPHeaderField: "anthropic-version") == "2023-06-01")
        #expect(req.value(forHTTPHeaderField: "Authorization") == nil)

        let bodyData: Data
        if let b = req.httpBody { bodyData = b }
        else if let s = req.httpBodyStream {
            s.open(); var d = Data()
            while s.hasBytesAvailable {
                var buf = [UInt8](repeating: 0, count: 4096)
                let n = s.read(&buf, maxLength: buf.count)
                if n <= 0 { break }
                d.append(buf, count: n)
            }
            s.close(); bodyData = d
        } else { bodyData = Data() }
        #expect(!bodyData.isEmpty, "request body was empty")
        let json = try #require(try JSONSerialization.jsonObject(with: bodyData) as? [String: Any])
        #expect(json["model"] as? String == "claude-3-5-haiku-latest")
        #expect((json["max_tokens"] as? Int) ?? 0 > 0)
        #expect(json["system"] as? String != nil)
        let messages = try #require(json["messages"] as? [[String: Any]])
        #expect(messages.count == 1)
        #expect(messages[0]["role"] as? String == "user")
    }

    @Test("HTTP error maps to endpointUnavailable")
    func errorDegrades() async {
        defer { AnthropicMockProtocol.handler = nil }
        AnthropicMockProtocol.handler = { request in
            (HTTPURLResponse(url: request.url!, statusCode: 401, httpVersion: nil, headerFields: nil)!, Data())
        }
        let tutor = AITutor(config: anthropicConfig(), session: makeSession())
        let result = await tutor.chat("你好", language: .english)
        #expect(result == .failure(.endpointUnavailable))
    }
}
