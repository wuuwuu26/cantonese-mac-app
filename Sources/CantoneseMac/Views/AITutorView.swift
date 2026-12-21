import SwiftUI
import CantoneseCore

/// A friendly chat interface for the on-device AI tutor.
///
/// Messages are kept in local `@State`. Sending a message reads the latest
/// saved ``AIConfig`` from ``AIConfigStore`` and constructs ``AITutor`` inside a
/// detached task (the tutor is non-Sendable). Only Sendable values cross the
/// task boundary, and all UI-state mutations happen on the main actor. Any
/// failure is shown as a gentle Chinese hint and never crashes the app.
struct AITutorView: View {
    struct Message: Identifiable {
        enum Role {
            case user
            case tutor
            case system
            /// The greeting shown when the chat opens. Its text is rendered
            /// dynamically from `L10n.current` so it follows language changes
            /// instead of staying in the language active at view init.
            case welcome
        }

        let id = UUID()
        let role: Role
        let text: String
    }

    /// Returns the text to display for a message in a given language.
    ///
    /// Welcome messages are resolved at render time from `L10n.current` (the
    /// stored `text` is intentionally ignored), so switching the app language
    /// updates the greeting immediately. Other messages keep their own text.
    static func displayText(for message: Message, language: AppLanguage) -> String {
        switch message.role {
        case .welcome:
            return Strings(language: language).aiWelcome
        default:
            return message.text
        }
    }

    /// Learning-category labels come from `L10n` so the picker follows the
    /// selected language at render time. Selection is kept as an index so it
    /// stays valid when the language (and therefore the labels) changes.
    private var categories: [String] { L10n.current.aiCategories }
    private var category: String {
        let all = categories
        return all[min(categoryIndex, all.count - 1)]
    }

    /// The greeting is stored as a `.welcome` marker; its visible text is
    /// resolved at render time (see `displayText`), so it follows the selected
    /// language even after a runtime switch. Other messages keep their text.
    @State private var messages: [Message] = [
        Message(role: .welcome, text: "")
    ]
    @State private var input: String = ""
    @State private var categoryIndex: Int = 0
    @State private var isBusy = false

    /// Reading `app.language` registers a SwiftUI dependency so this view
    /// re-renders — and re-resolves the welcome text — when the language changes.
    @AppStorage(AppLanguage.storageKey) private var languageRaw = AppLanguage.simplified.rawValue

    var body: some View {
        let _ = languageRaw
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(messages) { message in
                            bubble(for: message)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: messages.count) { _, _ in
                    if let last = messages.last?.id {
                        withAnimation { proxy.scrollTo(last, anchor: .bottom) }
                    }
                }
            }

            Divider()

            VStack(spacing: 10) {
                if isBusy {
                    Text(L10n.current.aiBusy)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 8) {
                    Picker(L10n.current.aiTopic, selection: $categoryIndex) {
                        ForEach(categories.indices, id: \.self) { index in
                            Text(categories[index]).tag(index)
                        }
                    }
                    .frame(width: 150)

                    Button {
                        askQuestion()
                    } label: {
                        Label(L10n.current.aiDynamicQuestion, systemImage: "questionmark.bubble")
                    }
                    .buttonStyle(.bordered)
                    .disabled(isBusy)

                    Spacer()
                }

                HStack(spacing: 8) {
                    TextField(L10n.current.aiInputPlaceholder, text: $input)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit(sendMessage)

                    Button {
                        sendMessage()
                    } label: {
                        Label(L10n.current.aiSend, systemImage: "paperplane")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isBusy || input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .padding()
        }
        .navigationTitle(L10n.current.aiTitle)
    }

    // MARK: - Bubble rendering

    @ViewBuilder
    private func bubble(for message: Message) -> some View {
        HStack {
            if message.role == .user { Spacer(minLength: 40) }

            Text(Self.displayText(for: message, language: AppLanguage(rawValue: languageRaw) ?? .simplified))
                .font(.body)
                .padding(10)
                .background(background(for: message.role), in: RoundedRectangle(cornerRadius: 12))
                .foregroundStyle(foreground(for: message.role))
                .frame(maxWidth: 420, alignment: message.role == .user ? .trailing : .leading)

            if message.role != .user { Spacer(minLength: 40) }
        }
    }

    private func background(for role: Message.Role) -> Color {
        switch role {
        case .user: return .accentColor.opacity(0.85)
        case .tutor: return .secondary.opacity(0.18)
        case .system, .welcome: return .orange.opacity(0.15)
        }
    }

    private func foreground(for role: Message.Role) -> Color {
        switch role {
        case .user: return .white
        case .tutor, .system, .welcome: return .primary
        }
    }

    // MARK: - Actions

    @MainActor
    private func sendMessage() {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isBusy else { return }
        messages.append(Message(role: .user, text: text))
        input = ""
        // Capture a Sendable value before crossing into the detached task.
        let languageRaw = AppLanguage.current.rawValue
        perform { tutor in
            await tutor.chat(text, language: AppLanguage(rawValue: languageRaw) ?? .simplified)
        }
    }

    @MainActor
    private func askQuestion() {
        guard !isBusy else { return }
        let chosen = category
        messages.append(Message(role: .user, text: L10n.current.aiQuestionRequest(category: chosen)))
        // Capture a Sendable value before crossing into the detached task.
        let languageRaw = AppLanguage.current.rawValue
        perform { tutor in
            await tutor.makeQuestion(category: chosen, language: AppLanguage(rawValue: languageRaw) ?? .simplified)
        }
    }

    /// Runs an AI operation off the main actor with a fresh tutor built from
    /// the saved settings, then folds the result into chat messages on-screen.
    /// `AITutor` is created and used entirely inside a detached task so the
    /// non-Sendable tutor never crosses the actor boundary.
    @MainActor
    private func perform(
        _ operation: @escaping @Sendable (AITutor) async -> Result<String, AITutorError>
    ) {
        isBusy = true
        let config = AIConfigStore.load()
        // Extract Sendable values before crossing into the detached task.
        let baseURL = config.baseURL
        let apiKey = config.apiKey
        let model = config.model

        // This Task inherits MainActor isolation from `perform`.
        Task {
            let result = await Task.detached {
                await operation(AITutor(config: AIConfig(
                    baseURL: baseURL,
                    apiKey: apiKey,
                    model: model
                )))
            }.value

            switch result {
            case .success(let reply):
                messages.append(Message(role: .tutor, text: reply))
            case .failure:
                messages.append(Message(
                    role: .system,
                    text: L10n.current.aiError
                ))
            }
            isBusy = false
        }
    }
}
