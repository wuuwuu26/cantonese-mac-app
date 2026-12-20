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
/// Provider presets pre-fill the address and model so a new user only pastes
/// their own key.
struct SettingsView: View {
    @AppStorage(AIConfigStore.baseURLKey) private var baseURL = AIConfig().baseURL
    @AppStorage(AIConfigStore.apiKeyKey) private var apiKey = AIConfig().apiKey
    @AppStorage(AIConfigStore.modelKey) private var model = AIConfig().model

    /// Which preset is currently selected; kept in sync with the base URL so
    /// the picker reflects a value typed manually or restored from defaults.
    @State private var selectedProvider: AIProvider = AIProvider.match(baseURL: AIConfig().baseURL)

    var body: some View {
        Form {
            Section {
                Picker("服务商", selection: $selectedProvider) {
                    ForEach(AIProvider.allCases) { provider in
                        Text(provider.rawValue).tag(provider)
                    }
                }
                .onChange(of: selectedProvider) { _, newProvider in
                    applyPreset(newProvider)
                }
                Text(selectedProvider.keyHint)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } header: {
                Text("选择服务商")
            }

            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text("服务地址").font(.headline)
                    TextField("https://api.deepseek.com/v1", text: $baseURL)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: baseURL) { _, newURL in
                            selectedProvider = AIProvider.match(baseURL: newURL)
                        }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("密钥").font(.headline)
                    SecureField("粘贴你的 API Key", text: $apiKey)
                        .textFieldStyle(.roundedBorder)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("模型").font(.headline)
                    TextField("deepseek-chat", text: $model)
                        .textFieldStyle(.roundedBorder)
                }
            } header: {
                Text("AI 伴学设置")
            } footer: {
                Text("核心功能（词卡、测验、发音、场景、统计）无需 AI 即可使用。AI 伴学需要有效的服务地址与密钥；连接失败时会显示友好提示，不影响其他功能。")
                    .font(.footnote)
            }

            Section {
                Button("恢复默认设置") {
                    AIConfigStore.reset()
                    baseURL = AIConfig().baseURL
                    apiKey = AIConfig().apiKey
                    model = AIConfig().model
                    selectedProvider = .localProxy
                }
            }
        }
        .padding()
        .frame(minWidth: 420)
    }

    /// Fills the address and model for a chosen provider, preserving the key
    /// only when the user is staying on the same provider (so switching away
    /// and back doesn't unexpectedly wipe a key the user pasted).
    private func applyPreset(_ provider: AIProvider) {
        baseURL = provider.baseURL
        model = provider.model
        if AIProvider.match(baseURL: baseURL) != provider {
            // Different provider: clear the old key to avoid sending it to a
            // service it doesn't belong to.
            apiKey = ""
        }
    }
}
