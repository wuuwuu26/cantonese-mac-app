import Foundation
import Testing
@testable import CantoneseCore

/// A URLProtocol stub that lets tests inject HTTP responses into the
/// `URLSession` handed to `AITutor`.
final class MockURLProtocol: URLProtocol {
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

@Suite(.serialized) struct AITutorTests {
    private func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    private func response(
        for request: URLRequest,
        statusCode: Int = 200,
        content: String = "你好 nei5 hou2"
    ) throws -> (HTTPURLResponse, Data) {
        let json = """
        {"choices":[{"message":{"role":"assistant","content":"\(content)"}}]}
        """
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
        return (response, Data(json.utf8))
    }

    @Test func explainReturnsSuccessContent() async throws {
        MockURLProtocol.handler = { request in
            try self.response(for: request)
        }
        defer { MockURLProtocol.handler = nil }

        let tutor = AITutor(session: makeSession())
        let result = await tutor.explain(word: "你好")
        #expect(result == .success("你好 nei5 hou2"))
    }

    @Test func chatReturnsSuccessContent() async throws {
        MockURLProtocol.handler = { request in
            try self.response(for: request, content: "我好好 nei5 hou2 hou2")
        }
        defer { MockURLProtocol.handler = nil }

        let tutor = AITutor(session: makeSession())
        let result = await tutor.chat("你系边个？")
        #expect(result == .success("我好好 nei5 hou2 hou2"))
    }

    @Test func makeQuestionReturnsSuccessContent() async throws {
        MockURLProtocol.handler = { request in
            try self.response(for: request, content: "「吃饭」嘅粤拼系？")
        }
        defer { MockURLProtocol.handler = nil }

        let tutor = AITutor(session: makeSession())
        let result = await tutor.makeQuestion(category: "饮食")
        #expect(result == .success("「吃饭」嘅粤拼系？"))
    }

    @Test func requestUsesPostBearerHeaderAndChatCompletionsBody() async throws {
        var captured: URLRequest?
        MockURLProtocol.handler = { request in
            captured = request
            return try self.response(for: request)
        }
        defer { MockURLProtocol.handler = nil }

        let config = AIConfig(baseURL: "https://example.com/v1", apiKey: "test-key", model: "test-model")
        let tutor = AITutor(config: config, session: makeSession())
        _ = await tutor.explain(word: "你好")

        let request = try #require(captured)
        #expect(request.httpMethod == "POST")
        #expect(request.url?.lastPathComponent == "completions")
        #expect(request.url?.absoluteString.hasSuffix("/v1/chat/completions") == true)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer test-key")

        // URLSession may hand the body to URLProtocol as a stream instead of
        // httpBody, so accept either representation.
        let body: Data
        if let httpBody = request.httpBody {
            body = httpBody
        } else if let stream = request.httpBodyStream {
            stream.open()
            defer { stream.close() }
            var data = Data()
            let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: 4096)
            defer { buffer.deallocate() }
            while stream.hasBytesAvailable {
                let count = stream.read(buffer, maxLength: 4096)
                if count <= 0 { break }
                data.append(buffer, count: count)
            }
            body = data
        } else {
            body = Data()
        }
        let json = try JSONSerialization.jsonObject(with: body) as! [String: Any]
        #expect(json["model"] as? String == "test-model")
        let messages = try #require(json["messages"] as? [[String: Any]])
        #expect(messages.count == 2)
        #expect(messages[0]["role"] as? String == "system")
        #expect(messages[1]["role"] as? String == "user")
    }

    @Test func http500ReturnsFailureWithoutThrowing() async throws {
        MockURLProtocol.handler = { request in
            try self.response(for: request, statusCode: 500, content: "boom")
        }
        defer { MockURLProtocol.handler = nil }

        let tutor = AITutor(session: makeSession())
        let result = await tutor.explain(word: "你好")
        #expect(result == .failure(.endpointUnavailable))
    }

    @Test func connectionErrorReturnsFailureWithoutThrowing() async {
        MockURLProtocol.handler = { _ in
            throw URLError(.cannotConnectToHost)
        }
        defer { MockURLProtocol.handler = nil }

        let tutor = AITutor(session: makeSession())
        let result = await tutor.chat("你好")
        #expect(result == .failure(.endpointUnavailable))
    }

    @Test func malformedResponseReturnsFailure() async throws {
        MockURLProtocol.handler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data("not json".utf8))
        }
        defer { MockURLProtocol.handler = nil }

        let tutor = AITutor(session: makeSession())
        let result = await tutor.explain(word: "你好")
        #expect(result == .failure(.endpointUnavailable))
    }

    @Test func systemPromptContainsRequiredConstraints() {
        let prompt = AITutor.systemPrompt
        #expect(prompt.contains("粤语"))
        #expect(prompt.contains("粤拼"))
        #expect(prompt.contains("简短"))
        #expect(prompt.contains("学习者"))
    }

    @Test func defaultConfigContainsNoCredentials() {
        let config = AIConfig()
        #expect(config.baseURL.isEmpty)
        #expect(config.apiKey.isEmpty)
        #expect(config.model.isEmpty)
    }
}
