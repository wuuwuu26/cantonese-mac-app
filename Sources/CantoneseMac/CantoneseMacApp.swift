import SwiftUI
import CantoneseCore

@main
struct CantoneseMacApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        Settings {
            SettingsView()
        }
    }
}

/// The six-tab root interface: 词卡 / 词库 / 测验 / 场景 / AI 伴学 / 统计.
@MainActor
private struct RootView: View {
    /// `LearnViewModel` builds a persistent container with an in-memory
    /// fallback. Reusing its context for the environment means the stats
    /// screen's `@Query` observes the very same store the word card / quiz
    /// write to — and no launch-time failure can crash the app.
    @StateObject private var viewModel = LearnViewModel()

    /// Settings is a separate scene, so changing the language by default only
    /// re-renders `SettingsView`. Observing `app.language` here makes SwiftUI
    /// rebuild `RootView` (and every tab view's `L10n.current` reads) the moment
    /// the stored language changes — the "即时生效" requirement. The value is
    /// intentionally only read, never used, purely to register the dependency.
    @AppStorage(AppLanguage.storageKey) private var languageRaw = AppLanguage.simplified.rawValue

    var body: some View {
        let _ = languageRaw
        TabView {
            WordCardView(viewModel: viewModel)
                .tabItem {
                    Label(L10n.current.tabWordCard, systemImage: "rectangle.on.rectangle")
                }

            WordBankView()
                .tabItem {
                    Label(L10n.current.tabWordBank, systemImage: "book.fill")
                }

            QuizView(viewModel: viewModel)
                .tabItem {
                    Label(L10n.current.tabQuiz, systemImage: "checkmark.circle")
                }

            ScenariosView()
                .tabItem {
                    Label(L10n.current.tabScenarios, systemImage: "bubble.left.and.bubble.right")
                }

            AITutorView()
                .tabItem {
                    Label(L10n.current.tabAITutor, systemImage: "sparkles")
                }

            StatsView()
                .tabItem {
                    Label(L10n.current.tabStats, systemImage: "chart.bar")
                }

            SettingsView()
                .tabItem {
                    Label(L10n.current.settingsTitle, systemImage: "gearshape")
                }
        }
        .modelContext(viewModel.modelContext)
        .frame(minWidth: 760, minHeight: 520)
    }
}
