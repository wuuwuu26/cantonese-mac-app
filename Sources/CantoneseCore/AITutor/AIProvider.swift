import Foundation

/// Well-known OpenAI-compatible providers that the AI tutor can talk to.
///
/// The settings panel uses these presets to pre-fill `baseURL` and `model` so a
/// new user only has to paste their own API key. The `localProxy` preset keeps
/// the developer's original zero-cost setup as the default.
public enum AIProvider: String, CaseIterable, Identifiable {
    case localProxy = "本机代理"
    case deepSeek = "DeepSeek 官方"
    case openRouter = "OpenRouter"

    public var id: String { rawValue }

    /// The Chat Completions base URL for this provider.
    public var baseURL: String {
        switch self {
        case .localProxy: return "http://LOCAL_PROXY_URL/v1"
        case .deepSeek:   return "https://api.deepseek.com/v1"
        case .openRouter: return "https://openrouter.ai/api/v1"
        }
    }

    /// A sensible default model for this provider.
    public var model: String {
        switch self {
        case .localProxy: return "LOCAL_PROXY_MODEL"
        case .deepSeek:   return "deepseek-chat"
        case .openRouter: return "deepseek/deepseek-chat"
        }
    }

    /// Human-friendly hint about where to obtain a key.
    public var keyHint: String {
        switch self {
        case .localProxy:
            return "本机 OpenCode 代理的演示 key，无需真实密钥。"
        case .deepSeek:
            return "在 platform.deepseek.com 申请 API Key。"
        case .openRouter:
            return "在 openrouter.ai 申请 API Key。"
        }
    }

    /// Best-effort match of a saved base URL to a known provider.
    ///
    /// Uses case-insensitive substring matching so a trailing slash or a
    /// slightly different host spelling still resolves. Falls back to the
    /// local proxy when nothing matches.
    public static func match(baseURL: String) -> AIProvider {
        let lower = baseURL.lowercased()
        if lower.contains("deepseek.com") { return .deepSeek }
        if lower.contains("openrouter") { return .openRouter }
        if lower.contains("8786") || lower.contains("127.0.0.1") || lower.contains("localhost") {
            return .localProxy
        }
        return .localProxy
    }
}
