import Foundation

/// Unified AI backend presets.
///
/// The app speaks one protocol — OpenAI-compatible Chat Completions — so all
/// providers (OpenAI, DeepSeek, Anthropic via a compatible proxy, Gemini via
/// a compatible proxy, local Ollama, etc.) work through a single
/// `openAICompatible` option: the user just fills in base URL, model and key.
/// `localProxy` keeps the zero-cost on-device default.
public enum AIProvider: String, CaseIterable, Identifiable {
    case localProxy = "localProxy"
    case anthropic = "anthropic"
    case openAICompatible = "openAICompatible"

    public var id: String { rawValue }

    /// Default base URL for this preset.
    public var baseURL: String {
        switch self {
        case .localProxy:       return "http://LOCAL_PROXY_URL/v1"
        case .anthropic:        return "https://api.anthropic.com/v1"
        case .openAICompatible: return ""
        }
    }

    /// Default model for this preset (empty for custom).
    public var model: String {
        switch self {
        case .localProxy:       return "LOCAL_PROXY_MODEL"
        case .anthropic:        return "claude-3-5-haiku-latest"
        case .openAICompatible: return ""
        }
    }

    /// Human-friendly hint (Chinese fallback for non-UI use).
    public var keyHint: String {
        switch self {
        case .localProxy:
            return "本机 OpenCode 代理的演示 key，无需真实密钥。"
        case .anthropic:
            return "在 console.anthropic.com 申请 API Key，使用原生 Messages API。"
        case .openAICompatible:
            return "填写任意 OpenAI Chat Completions 兼容服务的地址、模型与密钥。"
        }
    }

    /// Matches a saved base URL to a preset.
    public static func match(baseURL: String) -> AIProvider {
        let lower = baseURL.lowercased()
        if lower.contains("8786") {
            return .localProxy
        }
        if lower.contains("anthropic.com") {
            return .anthropic
        }
        return .openAICompatible
    }
}
