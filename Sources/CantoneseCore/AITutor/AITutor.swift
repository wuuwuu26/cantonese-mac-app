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
    ///
    /// Kept unchanged for backward compatibility with existing callers/tests.
    /// New code should prefer ``systemPrompt(for:)`` so the explanation
    /// follows the user's chosen language.
    public static let systemPrompt = """
    你系一位亲切嘅粤语学习助手。请严格遵守以下规则：
    1. 一律用粤语（广东话）回答，唔好用普通话或书面语。
    2. 每个生词或例句都要附上粤拼（Jyutping），方便学习者认读。
    3. 回答要简短，尽量用一两句话讲完，唔好冗长。
    4. 用适合语言学习者嘅浅白用词，语气友善鼓励。
    """

    /// Language-aware system prompt: the tutor explains in the user's chosen
    /// language while ALWAYS annotating Jyutping — the core learning goal.
    public static func systemPrompt(for language: AppLanguage) -> String {
        switch language {
        case .simplified:
            return """
            你是一位亲切的粤语学习助手。请严格遵守以下规则：
            1. 一律用简体中文（普通话）讲解词义和用法，不要用粤语或书面语讲解。
            2. 每个生词或例句都要附上粤拼（Jyutping），方便学习者认读。
            3. 回答要简短，尽量用一两句话讲完，不要冗长。
            4. 用适合语言学习者的浅白用词，语气友善鼓励。
            """
        case .traditional:
            return """
            你是一位親切的粵語學習助手。請嚴格遵守以下規則：
            1. 一律用繁體中文講解詞義和用法，不要用粵語或書面語講解。
            2. 每個生詞或例句都要附上粵拼（Jyutping），方便學習者認讀。
            3. 回答要簡短，盡量用一兩句話講完，不要冗長。
            4. 用適合語言學習者的淺白用詞，語氣友善鼓勵。
            """
        case .english:
            return """
            You are a friendly Cantonese learning assistant. Strictly follow these rules:
            1. Always explain meanings and usage in English; do not explain in Cantonese.
            2. Always annotate every new word and example sentence with Jyutping so learners can read them.
            3. Keep answers brief — one or two short sentences whenever possible.
            4. Use simple, learner-friendly wording with an encouraging tone.
            """
        }
    }

    /// Picks a request-string variant for the active language.
    private static func pick(_ simplified: String, _ traditional: String, _ english: String, for language: AppLanguage) -> String {
        switch language {
        case .simplified: return simplified
        case .traditional: return traditional
        case .english: return english
        }
    }

    private let config: AIConfig
    private let session: URLSession

    public init(config: AIConfig = AIConfig(), session: URLSession = .shared) {
        self.config = config
        self.session = session
    }

    /// Explains a word with Jyutping, in the user's chosen language.
    public func explain(word: String, language: AppLanguage = .current) async -> Result<String, AITutorError> {
        let request = Self.pick(
            "请解释「\(word)」这个词，附上粤拼和例句。",
            "請解釋「\(word)」這個詞，附上粵拼和例句。",
            "Explain the word \"\(word)\" with Jyutping and an example sentence.",
            for: language
        )
        return await complete(userContent: request, language: language)
    }

    /// Answers an arbitrary learner message in the user's chosen language.
    public func chat(_ message: String, language: AppLanguage = .current) async -> Result<String, AITutorError> {
        return await complete(userContent: message, language: language)
    }

    /// Produces a short quiz question for a given category in the user's chosen language.
    public func makeQuestion(category: String, language: AppLanguage = .current) async -> Result<String, AITutorError> {
        let request = Self.pick(
            "请就「\(category)」这个主题出一条简短的粤语练习题，附上粤拼。",
            "請就「\(category)」這個主題出一條簡短的粵語練習題，附上粵拼。",
            "Give me a short Cantonese practice question about \"\(category)\" with Jyutping.",
            for: language
        )
        return await complete(userContent: request, language: language)
    }

    // MARK: - Internals

    private func complete(userContent: String, language: AppLanguage) async -> Result<String, AITutorError> {
        let base = config.baseURL.hasSuffix("/") ? String(config.baseURL.dropLast()) : config.baseURL
        // Anthropic's native Messages API uses its own protocol; every other
        // endpoint uses OpenAI-compatible Chat Completions.
        if base.lowercased().contains("anthropic.com") {
            return await completeAnthropic(userContent: userContent, language: language, base: base)
        }
        return await completeOpenAI(userContent: userContent, language: language, base: base)
    }

    // MARK: - OpenAI-compatible Chat Completions

    private func completeOpenAI(userContent: String, language: AppLanguage, base: String) async -> Result<String, AITutorError> {
        guard let url = URL(string: base + "/chat/completions") else {
            return .failure(.endpointUnavailable)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "model": config.model,
            "messages": [
                ["role": "system", "content": Self.systemPrompt(for: language)],
                ["role": "user", "content": userContent],
            ],
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode),
                  let content = Self.parseOpenAIContent(data) else {
                return .failure(.endpointUnavailable)
            }
            return .success(content)
        } catch {
            return .failure(.endpointUnavailable)
        }
    }

    /// Extracts `choices[0].message.content` from a Chat Completions payload.
    private static func parseOpenAIContent(_ data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let first = choices.first,
              let message = first["message"] as? [String: Any],
              let content = message["content"] as? String else {
            return nil
        }
        return content
    }

    // MARK: - Anthropic Messages API

    private func completeAnthropic(userContent: String, language: AppLanguage, base: String) async -> Result<String, AITutorError> {
        guard let url = URL(string: base + "/messages") else {
            return .failure(.endpointUnavailable)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(config.apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let body: [String: Any] = [
            "model": config.model,
            "max_tokens": 1024,
            "system": Self.systemPrompt(for: language),
            "messages": [["role": "user", "content": userContent]],
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode),
                  let content = Self.parseAnthropicContent(data) else {
                return .failure(.endpointUnavailable)
            }
            return .success(content)
        } catch {
            return .failure(.endpointUnavailable)
        }
    }

    /// Extracts text blocks from an Anthropic Messages response.
    private static func parseAnthropicContent(_ data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let blocks = json["content"] as? [[String: Any]] else {
            return nil
        }
        let texts = blocks.compactMap { $0["type"] as? String == "text" ? $0["text"] as? String : nil }
        let joined = texts.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        return joined.isEmpty ? nil : joined
    }
}
