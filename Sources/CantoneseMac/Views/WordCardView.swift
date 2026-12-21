import SwiftUI
import CantoneseCore
import JyutpingEngine

/// A flash-card view for a single word.
///
/// Shows the Hanzi with a toggleable Jyutping annotation, a 发音 button that
/// plays the bundled neural Cantonese audio via ``PronunciationPlayer``, and
/// an 「AI 讲解」 button that asks ``AITutor`` for an explanation. AI failures
/// are surfaced as a friendly message and never crash the app.
struct WordCardView: View {
    @ObservedObject var viewModel: LearnViewModel

    @State private var speech = PronunciationPlayer()
    @State private var explanation: String?
    /// Transient AI status is stored as a semantic state, not a localized
    /// string, so its text follows the selected language at render time.
    @State private var aiStatus: AIStatus?

    enum AIStatus {
        case explaining
        case error
    }

    static func statusText(_ status: AIStatus, language: AppLanguage) -> String {
        let s = Strings(language: language)
        switch status {
        case .explaining: return s.cardAIExplaining
        case .error: return s.cardAIError
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            if let word = viewModel.currentWord {
                wordImage(for: word)

                Text(word.word)
                    .font(.system(size: 56, weight: .semibold))

                if viewModel.showJyutping {
                    Text(viewModel.engine.jyutping(for: word.word) ?? word.jyutping)
                        .font(.title2)
                        .foregroundColor(.secondary)
                }

                Text(word.meaning)
                    .font(.title3)

                Text(word.example)
                    .font(.body)
                    .foregroundColor(.secondary)

                HStack(spacing: 16) {
                    Button {
                        // Feed Hanzi directly — never romanization.
                        speech.speak(id: word.id)
                    } label: {
                        Label(L10n.current.cardSpeak, systemImage: "speaker.wave.2")
                    }

                    Button {
                        toggleJyutping()
                    } label: {
                        Label(
                            viewModel.showJyutping
                                ? L10n.current.cardHideJyutping
                                : L10n.current.cardShowJyutping,
                            systemImage: "character.book.closed"
                        )
                    }

                    Button {
                        Task { await requestExplanation(for: word.word) }
                    } label: {
                        Label(L10n.current.cardAIExplain, systemImage: "sparkles")
                    }
                }
                .buttonStyle(.bordered)

                if let aiStatus {
                    Text(Self.statusText(aiStatus, language: AppLanguage.current))
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                if let explanation {
                    Divider()
                    ScrollView {
                        Text(explanation)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxHeight: 160)
                }

                HStack(spacing: 16) {
                    Button(L10n.current.cardUnknown) { clearExplanation(); viewModel.markCurrent(mastery: 0); viewModel.next() }
                    Button(L10n.current.cardFuzzy) { clearExplanation(); viewModel.markCurrent(mastery: 1); viewModel.next() }
                    Button(L10n.current.cardKnown) { clearExplanation(); viewModel.markCurrent(mastery: 2); viewModel.next() }
                }
                .buttonStyle(.borderedProminent)
            } else {
                Text(L10n.current.cardEmpty)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// Shows the bundled image named after the word's id (e.g. `w001.png`)
    /// when present; otherwise a category-based SF Symbol placeholder. Drop
    /// generated images into Sources/CantoneseCore/Resources/Images/ named by
    /// word id to have them appear here automatically.
    @ViewBuilder
    private func wordImage(for word: WordEntry) -> some View {
        if let nsImage = ImageLoader.image(named: word.id) {
            Image(nsImage: nsImage)
                .resizable()
                .scaledToFit()
                .frame(height: 160)
                .cornerRadius(12)
        } else {
            ZStack {
                Color.accentColor.opacity(0.10)
                Image(systemName: categorySymbol(word.category))
                    .font(.system(size: 48))
                    .foregroundStyle(.secondary)
            }
            .frame(width: 200, height: 120)
            .cornerRadius(12)
        }
    }

    private func categorySymbol(_ category: String) -> String {
        switch category {
        case "Greetings": return "hand.wave"
        case "Verbs": return "figure.walk"
        case "Nouns": return "square.grid.2x2"
        case "Food": return "fork.knife"
        case "Places": return "map"
        case "Numbers": return "number"
        case "Time": return "clock"
        case "People": return "person.2"
        case "Adjectives": return "sparkles"
        case "Questions": return "questionmark.circle"
        default: return "character.book.closed"
        }
    }

    private func toggleJyutping() {
        viewModel.toggleJyutping()
    }

    /// Clears any AI explanation/message so the next card starts clean.
    private func clearExplanation() {
        explanation = nil
        aiStatus = nil
    }

    @MainActor
    private func requestExplanation(for word: String) async {
        aiStatus = .explaining
        explanation = nil
        // Honor the user's saved AI settings, mirroring AITutorView.perform.
        let config = AIConfigStore.load()
        // Extract Sendable values before crossing into the detached task.
        let baseURL = config.baseURL
        let apiKey = config.apiKey
        let model = config.model
        // Capture the selected language as a Sendable value before crossing
        // into the detached task so the AI explains in the user's language.
        let languageRaw = AppLanguage.current.rawValue

        // AITutor is not Sendable; build and use it inside a detached task so
        // no main-actor-isolated state is sent across the boundary.
        let result = await Task.detached {
            await AITutor(config: AIConfig(
                baseURL: baseURL,
                apiKey: apiKey,
                model: model
            )).explain(word: word, language: AppLanguage(rawValue: languageRaw) ?? .simplified)
        }.value
        switch result {
        case .success(let text):
            explanation = text
            aiStatus = nil
        case .failure:
            explanation = nil
            aiStatus = .error
        }
    }
}
