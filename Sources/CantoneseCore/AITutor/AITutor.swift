import Foundation

/// Errors returned by ``AITutor``. The tutor never throws — every failure is
/// folded into a `Result` so the app can degrade gracefully when the local AI
/// endpoint is unavailable.
public enum AITutorError: Error {
    case endpointUnavailable
    case invalidResponse
}

/// An OpenAI-compatible Chat Completions client targeting a local proxy.
///
/// All failures (network errors, non-2xx statuses, malformed payloads) map to
/// `.failure(.endpointUnavailable)` so a missing AI backend can never crash the
/// app or interrupt the core learning features.
public final class AITutor {
    /// System instructions that force the model to answer in Cantonese, with
    /// Jyutping, briefly, and at a level suitable for learners.
    public static let systemPrompt = """
    你系一位亲切嘅粤语学习助手。请严格遵守以下规则：
    1. 一律用粤语（广东话）回答，唔好用普通话或书面语。
    2. 每个生词或例句都要附上粤拼（Jyutping），方便学习者认读。
    3. 回答要简短，尽量用一两句话讲完，唔好冗长。
    4. 用适合语言学习者嘅浅白用词，语气友善鼓励。
    """

    private let config: AIConfig
    private let session: URLSession

    public init(config: AIConfig = AIConfig(), session: URLSession = .shared) {
        self.config = config
        self.session = session
    }

    /// Explains a word in Cantonese with Jyutping.
    public func explain(word: String) async -> Result<String, AITutorError> {
        await complete(userContent: "请解释「\(word)」呢个词，附上粤拼同例句。")
    }

    /// Answers an arbitrary learner message in Cantonese.
    public func chat(_ message: String) async -> Result<String, AITutorError> {
        await complete(userContent: message)
    }

    /// Produces a short quiz question for a given category.
    public func makeQuestion(category: String) async -> Result<String, AITutorError> {
        await complete(userContent: "请就「\(category)」呢个主题出一条简短嘅粤语练习题，附上粤拼。")
    }

    // MARK: - Internals

    private func complete(userContent: String) async -> Result<String, AITutorError> {
        let endpoint = config.baseURL.hasSuffix("/")
            ? config.baseURL + "chat/completions"
            : config.baseURL + "/chat/completions"
        guard let url = URL(string: endpoint) else {
            return .failure(.endpointUnavailable)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "model": config.model,
            "messages": [
                ["role": "system", "content": Self.systemPrompt],
                ["role": "user", "content": userContent],
            ],
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode),
                  let content = Self.parseContent(data) else {
                return .failure(.endpointUnavailable)
            }
            return .success(content)
        } catch {
            return .failure(.endpointUnavailable)
        }
    }

    /// Extracts `choices[0].message.content` from a Chat Completions payload.
    private static func parseContent(_ data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let first = choices.first,
              let message = first["message"] as? [String: Any],
              let content = message["content"] as? String else {
            return nil
        }
        return content
    }
}
