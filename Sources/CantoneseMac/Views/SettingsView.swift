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
    /// Bound directly to the same key `AppLanguage.current` reads, so a change
    /// takes effect immediately across all views without extra plumbing.
    @AppStorage(AppLanguage.storageKey) private var languageRaw = AppLanguage.simplified.rawValue
    @AppStorage(AIConfigStore.baseURLKey) private var baseURL = AIConfig().baseURL
    @AppStorage(AIConfigStore.apiKeyKey) private var apiKey = AIConfig().apiKey
    @AppStorage(AIConfigStore.modelKey) private var model = AIConfig().model

    /// Which preset is currently selected; kept in sync with the base URL so
    /// the picker reflects a value typed manually or restored from defaults.
    @State private var selectedProvider: AIProvider = AIProvider.match(baseURL: AIConfig().baseURL)

    var body: some View {
        Form {
            Section {
                Picker(L10n.current.settingsLanguage, selection: $languageRaw) {
                    ForEach(AppLanguage.allCases) { language in
                        Text(language.displayName).tag(language.rawValue)
                    }
                }
            } header: {
                Text(L10n.current.settingsLanguageHeader)
            }

            Section {
                Picker(L10n.current.settingsProvider, selection: $selectedProvider) {
                    ForEach(AIProvider.allCases) { provider in
                        // Display-localized; the tag stays the stable rawValue
                        // so persistence and preset matching are unaffected.
                        Text(L10n.current.settingsProviderName(provider)).tag(provider)
                    }
                }
                .onChange(of: selectedProvider) { _, newProvider in
                    applyPreset(newProvider)
                }
                Text(L10n.current.settingsProviderHint(selectedProvider))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } header: {
                Text(L10n.current.settingsChooseProvider)
            }

            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.current.settingsBaseURL).font(.headline)
                    TextField("https://api.deepseek.com/v1", text: $baseURL)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: baseURL) { _, newURL in
                            selectedProvider = AIProvider.match(baseURL: newURL)
                        }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.current.settingsAPIKey).font(.headline)
                    SecureField(L10n.current.settingsAPIKeyPlaceholder, text: $apiKey)
                        .textFieldStyle(.roundedBorder)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.current.settingsModel).font(.headline)
                    TextField("deepseek-chat", text: $model)
                        .textFieldStyle(.roundedBorder)
                }
            } header: {
                Text(L10n.current.settingsAISection)
            } footer: {
                Text(L10n.current.settingsAIHint)
                    .font(.footnote)
            }

            Section {
                Button(L10n.current.settingsReset) {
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
        .navigationTitle(L10n.current.settingsTitle)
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
