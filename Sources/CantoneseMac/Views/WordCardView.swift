import SwiftUI
import CantoneseCore
import JyutpingEngine

/// A flash-card view for a single word.
///
/// Shows the Hanzi with a toggleable Jyutping annotation, a 发音 button that
/// speaks the Hanzi directly through ``SpeechSynthesizer``, and an 「AI 讲解」
/// button that asks ``AITutor`` for a Cantonese explanation. AI failures are
/// surfaced as a friendly message and never crash the app.
struct WordCardView: View {
    @ObservedObject var viewModel: LearnViewModel

    @State private var speech = SpeechSynthesizer()
    @State private var explanation: String?
    @State private var aiMessage: String?

    var body: some View {
        VStack(spacing: 20) {
            if let word = viewModel.currentWord {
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
                        speech.speak(word.word)
                    } label: {
                        Label("发音", systemImage: "speaker.wave.2")
                    }

                    Button {
                        toggleJyutping()
                    } label: {
                        Label(
                            viewModel.showJyutping ? "隐藏粤拼" : "显示粤拼",
                            systemImage: "character.book.closed"
                        )
                    }

                    Button {
                        Task { await requestExplanation(for: word.word) }
                    } label: {
                        Label("AI 讲解", systemImage: "sparkles")
                    }
                }
                .buttonStyle(.bordered)

                if let aiMessage {
                    Text(aiMessage)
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
                    Button("不认识") { clearExplanation(); viewModel.markCurrent(mastery: 0); viewModel.next() }
                    Button("模糊") { clearExplanation(); viewModel.markCurrent(mastery: 1); viewModel.next() }
                    Button("认识") { clearExplanation(); viewModel.markCurrent(mastery: 2); viewModel.next() }
                }
                .buttonStyle(.borderedProminent)
            } else {
                Text("词库为空")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func toggleJyutping() {
        viewModel.toggleJyutping()
    }

    /// Clears any AI explanation/message so the next card starts clean.
    private func clearExplanation() {
        explanation = nil
        aiMessage = nil
    }

    @MainActor
    private func requestExplanation(for word: String) async {
        aiMessage = "AI 讲解生成中…"
        explanation = nil
        // Honor the user's saved AI settings, mirroring AITutorView.perform.
        let config = AIConfigStore.load()
        // Extract Sendable values before crossing into the detached task.
        let baseURL = config.baseURL
        let apiKey = config.apiKey
        let model = config.model

        // AITutor is not Sendable; build and use it inside a detached task so
        // no main-actor-isolated state is sent across the boundary.
        let result = await Task.detached {
            await AITutor(config: AIConfig(
                baseURL: baseURL,
                apiKey: apiKey,
                model: model
            )).explain(word: word)
        }.value
        switch result {
        case .success(let text):
            explanation = text
            aiMessage = nil
        case .failure:
            explanation = nil
            aiMessage = "AI 暂时不可用，请稍后再试。核心学习功能仍可正常使用。"
        }
    }
}
