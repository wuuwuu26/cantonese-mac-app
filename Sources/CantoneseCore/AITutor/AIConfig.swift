import Foundation

/// Configuration for the AI study companion.
///
/// No credentials or endpoints are hardcoded: users configure the base URL,
/// model and API key themselves in the Settings tab. Empty values simply mean
/// AI features are not configured; all offline features keep working.
public struct AIConfig {
    public var baseURL: String
    public var apiKey: String
    public var model: String

    public init(baseURL: String = "", apiKey: String = "", model: String = "") {
        self.baseURL = baseURL
        self.apiKey = apiKey
        self.model = model
    }
}
