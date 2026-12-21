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
/// Uses a plain `ScrollView` + `GroupBox` layout (not `Form`) so it looks
/// correct both in the macOS Settings scene and as a regular tab in the main
/// window: content fills the tab width, stays left-aligned, and every row uses
/// the same `LabeledContent` style. A 「恢复默认」 button clears the keys so
/// ``AIConfig`` defaults apply again. Provider presets pre-fill address/model.
struct SettingsView: View {
    /// Bound directly to the same key `AppLanguage.current` reads, so a change
    /// takes effect immediately across all views without extra plumbing.
    @AppStorage(AppLanguage.storageKey) private var languageRaw = AppLanguage.simplified.rawValue
    @AppStorage(SpeechRate.storageKey) private var speechRateRaw = SpeechRate.slow.rawValue
    @AppStorage(PronunciationPlayer.Source.storageKey) private var audioSourceRaw = PronunciationPlayer.Source.neural.rawValue
    @AppStorage(AIConfigStore.baseURLKey) private var baseURL = AIConfig().baseURL
    @AppStorage(AIConfigStore.apiKeyKey) private var apiKey = AIConfig().apiKey
    @AppStorage(AIConfigStore.modelKey) private var model = AIConfig().model

    /// Which preset is currently selected; kept in sync with the base URL so
    /// the picker reflects a value typed manually or restored from defaults.
    @State private var selectedProvider: AIProvider = AIProvider.match(baseURL: AIConfig().baseURL)

    private let fieldWidth: CGFloat = 340

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                languageCard
                speechRateCard
                audioSourceCard
                providerCard
                aiConfigCard
                resetRow
            }
            .padding(20)
            .frame(maxWidth: 760, alignment: .leading)
        }
        .navigationTitle(L10n.current.settingsTitle)
    }

    // MARK: - Cards

    private var languageCard: some View {
        GroupBox {
            LabeledContent(L10n.current.settingsLanguage) {
                Picker("", selection: $languageRaw) {
                    ForEach(AppLanguage.allCases) { language in
                        Text(language.displayName).tag(language.rawValue)
                    }
                }
                .labelsHidden()
                .frame(width: fieldWidth, alignment: .leading)
            }
        } label: {
            Text(L10n.current.settingsLanguageHeader).font(.headline)
        }
    }

    private var speechRateCard: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                LabeledContent(L10n.current.settingsSpeechRate) {
                    Picker("", selection: $speechRateRaw) {
                        Text(L10n.current.settingsRateSlow).tag(SpeechRate.slow.rawValue)
                        Text(L10n.current.settingsRateNormal).tag(SpeechRate.normal.rawValue)
                    }
                    .labelsHidden()
                    .frame(width: fieldWidth, alignment: .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Text(L10n.current.settingsSpeechRateHeader).font(.headline)
        }
    }

    private var audioSourceCard: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                LabeledContent(L10n.current.settingsPronunciationSource) {
                    Picker("", selection: $audioSourceRaw) {
                        Text(L10n.current.settingsSourceNeural).tag(PronunciationPlayer.Source.neural.rawValue)
                        Text(L10n.current.settingsSourceSystem).tag(PronunciationPlayer.Source.system.rawValue)
                    }
                    .labelsHidden()
                    .frame(width: fieldWidth, alignment: .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Text(L10n.current.settingsSpeechRateHeader).font(.headline)
        }
    }

    private var providerCard: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                LabeledContent(L10n.current.settingsProvider) {
                    Picker("", selection: $selectedProvider) {
                        ForEach(AIProvider.allCases) { provider in
                            // Display-localized; tag stays the stable rawValue.
                            Text(L10n.current.settingsProviderName(provider)).tag(provider)
                        }
                    }
                    .labelsHidden()
                    .frame(width: fieldWidth, alignment: .leading)
                    .onChange(of: selectedProvider) { _, newProvider in
                        applyPreset(newProvider)
                    }
                }
                Text(L10n.current.settingsProviderHint(selectedProvider))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Text(L10n.current.settingsChooseProvider).font(.headline)
        }
    }

    private var aiConfigCard: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                LabeledContent(L10n.current.settingsBaseURL) {
                    TextField("https://api.deepseek.com/v1", text: $baseURL)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: fieldWidth)
                        .onChange(of: baseURL) { _, newURL in
                            selectedProvider = AIProvider.match(baseURL: newURL)
                        }
                }
                LabeledContent(L10n.current.settingsAPIKey) {
                    SecureField(L10n.current.settingsAPIKeyPlaceholder, text: $apiKey)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: fieldWidth)
                }
                LabeledContent(L10n.current.settingsModel) {
                    TextField("deepseek-chat", text: $model)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: fieldWidth)
                }
                Text(L10n.current.settingsAIHint)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Text(L10n.current.settingsAISection).font(.headline)
        }
    }

    private var resetRow: some View {
        HStack {
            Button(L10n.current.settingsReset) {
                AIConfigStore.reset()
                baseURL = AIConfig().baseURL
                apiKey = AIConfig().apiKey
                model = AIConfig().model
                selectedProvider = .localProxy
            }
            Spacer()
        }
    }

    /// Fills the address and model for a chosen provider, preserving the key
    /// only when the user is staying on the same provider (so switching away
    /// and back doesn't unexpectedly wipe a key the user pasted).
    private func applyPreset(_ provider: AIProvider) {
        baseURL = provider.baseURL
        model = provider.model
        if AIProvider.match(baseURL: baseURL) != provider {
            apiKey = ""
        }
    }
}
