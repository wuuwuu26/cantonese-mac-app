import Foundation

/// Public AI backend presets.
///
/// The app speaks two protocols: OpenAI-compatible Chat Completions and
/// Anthropic's native Messages API. No personal endpoints, ports or keys are
/// bundled; users supply their own URL, model and key in Settings.
public enum AIProvider: String, CaseIterable, Identifiable {
    case anthropic = "anthropic"
    case openAICompatible = "openAICompatible"

    public var id: String { rawValue }

    /// Default base URL for this preset (empty for custom).
    public var baseURL: String {
        switch self {
        case .anthropic:        return "https://api.anthropic.com/v1"
        case .openAICompatible: return ""
        }
    }

    /// Default model for this preset (empty for custom).
    public var model: String {
        switch self {
        case .anthropic:        return "claude-3-5-haiku-latest"
        case .openAICompatible: return ""
        }
    }

    /// Human-friendly hint (Chinese fallback for non-UI use).
    public var keyHint: String {
        switch self {
        case .anthropic:
            return "在 console.anthropic.com 申请 API Key，使用原生 Messages API。"
        case .openAICompatible:
            return "填写任意 OpenAI Chat Completions 兼容服务的地址、模型与密钥。"
        }
    }

    /// Matches a saved base URL to a preset.
    public static func match(baseURL: String) -> AIProvider {
        baseURL.lowercased().contains("anthropic.com") ? .anthropic : .openAICompatible
    }
}
