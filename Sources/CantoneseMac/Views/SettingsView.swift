import SwiftUI
import CantoneseCore

/// Persists the three AI settings to `UserDefaults`.
///
/// This is the bridge for the Task 8 carry-forward: ``AITutorView`` reads its
/// config through ``AIConfigStore/load()`` every time it starts a request, so
/// the values edited here take effect immediately without a restart. The key
/// names match the brief: `ai.baseURL`, `ai.apiKey`, `ai.model`.
enum AIConfigStore {
    static let baseURLKey = "ai.baseURL"
    static let apiKeyKey = "ai.apiKey"
    static let modelKey = "ai.model"

    /// Loads saved values, falling back to ``AIConfig`` defaults for anything
    /// that was never set (e.g. first launch).
    static func load() -> AIConfig {
        let defaults = AIConfig()
        let ud = UserDefaults.standard
        return AIConfig(
            baseURL: ud.string(forKey: baseURLKey) ?? defaults.baseURL,
            apiKey: ud.string(forKey: apiKeyKey) ?? defaults.apiKey,
            model: ud.string(forKey: modelKey) ?? defaults.model
        )
    }

    static func save(_ config: AIConfig) {
        let ud = UserDefaults.standard
        ud.set(config.baseURL, forKey: baseURLKey)
        ud.set(config.apiKey, forKey: apiKeyKey)
        ud.set(config.model, forKey: modelKey)
    }

    static func reset() {
        let ud = UserDefaults.standard
        ud.removeObject(forKey: baseURLKey)
        ud.removeObject(forKey: apiKeyKey)
        ud.removeObject(forKey: modelKey)
    }
}

/// An editable settings panel bound to `UserDefaults`.
///
/// Uses `@AppStorage` so each field persists automatically as the user types.
/// A 「恢复默认」 button clears the keys so ``AIConfig`` defaults apply again.
struct SettingsView: View {
    @AppStorage(AIConfigStore.baseURLKey) private var baseURL = AIConfig().baseURL
    @AppStorage(AIConfigStore.apiKeyKey) private var apiKey = AIConfig().apiKey
    @AppStorage(AIConfigStore.modelKey) private var model = AIConfig().model

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text("服务地址").font(.headline)
                    TextField("http://LOCAL_PROXY_URL/v1", text: $baseURL)
                        .textFieldStyle(.roundedBorder)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("密钥").font(.headline)
                    SecureField("API Key", text: $apiKey)
                        .textFieldStyle(.roundedBorder)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("模型").font(.headline)
                    TextField("LOCAL_PROXY_MODEL", text: $model)
                        .textFieldStyle(.roundedBorder)
                }
            } header: {
                Text("AI 伴学设置")
            } footer: {
                Text("默认连接本机 DeepSeek 代理。修改后，AI 伴学下次请求即使用新设置；其他功能不依赖 AI。")
                    .font(.footnote)
            }

            Section {
                Button("恢复默认设置") {
                    AIConfigStore.reset()
                    baseURL = AIConfig().baseURL
                    apiKey = AIConfig().apiKey
                    model = AIConfig().model
                }
            }
        }
        .padding()
        .frame(minWidth: 420)
    }
}
