import Foundation

/// Configuration for the on-device OpenAI-compatible DeepSeek proxy.
///
/// Defaults point at the local proxy the controller verified works. The
/// settings panel can override any of the three fields.
public struct AIConfig {
    public var baseURL: String
    public var apiKey: String
    public var model: String

    public init(
        baseURL: String = "http://LOCAL_PROXY_URL/v1",
        apiKey: String = "REDACTED_API_KEY",
        model: String = "LOCAL_PROXY_MODEL"
    ) {
        self.baseURL = baseURL
        self.apiKey = apiKey
        self.model = model
    }
}
