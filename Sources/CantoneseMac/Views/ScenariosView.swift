import SwiftUI
import AppKit
import CantoneseCore

/// A two-column browser for the bundled self-contained dialogues.
///
/// The left column lists scenarios loaded from `scenarios.json`; the detail
/// column shows a header image followed by every dialogue line with its
/// speaker, Hanzi, Jyutping and a 发音 button. The button feeds the Hanzi
/// directly to ``SpeechSynthesizer`` (never the romanization). If no image
/// asset exists for a scenario, a neutral SF Symbol placeholder is used so the
/// view can never crash on a missing resource.
struct ScenariosView: View {
    @State private var scenarios: [Scenario] = ContentLoader.loadScenarios()
    @State private var selectedScenarioID: Scenario.ID?

    var body: some View {
        NavigationSplitView {
            List(scenarios, selection: $selectedScenarioID) { scenario in
                Label(scenario.title, systemImage: "bubble.left.and.bubble.right")
                    .tag(scenario.id)
            }
            .navigationTitle(L10n.current.scenariosTitle)
        } detail: {
            if let scenario = selectedScenario ?? scenarios.first {
                ScenarioDetailView(scenario: scenario)
            } else {
                ContentUnavailableView(
                    L10n.current.scenariosEmpty,
                    systemImage: "bubble.left.and.bubble.right",
                    description: Text(L10n.current.scenariosUnavailable)
                )
            }
        }
    }

    private var selectedScenario: Scenario? {
        guard let id = selectedScenarioID else { return nil }
        return scenarios.first { $0.id == id }
    }
}

// MARK: - Detail

private struct ScenarioDetailView: View {
    let scenario: Scenario

    @State private var speech = SpeechSynthesizer()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerImage
                    .frame(height: 160)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Text(scenario.title)
                    .font(.largeTitle.weight(.semibold))

                ForEach(scenario.lines) { line in
                    dialogueLine(line)
                }
            }
            .padding()
        }
        .navigationTitle(scenario.title)
    }

    /// Uses a real image asset when one is bundled, otherwise a placeholder.
    @ViewBuilder
    private var headerImage: some View {
        if let nsImage = NSImage(named: scenario.imageName) {
            Image(nsImage: nsImage)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                Color.accentColor.opacity(0.12)
                VStack(spacing: 6) {
                    Image(systemName: "photo")
                        .font(.system(size: 44))
                    Text(L10n.current.scenariosImagePlaceholder)
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
            }
        }
    }

    private func dialogueLine(_ line: DialogueLine) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(line.speaker)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.accentColor)

            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(line.text)
                    .font(.title3)

                Spacer(minLength: 4)

                Button {
                    // Feed Hanzi to the synthesizer — never the Jyutping string.
                    speech.speak(line.text, rate: SpeechRate.current.rate)
                } label: {
                    Label(L10n.current.cardSpeak, systemImage: "speaker.wave.2")
                        .font(.caption)
                }
                .buttonStyle(.borderless)
                .help(L10n.current.scenariosSpeakHelp)
            }

            Text(line.jyutping)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 10))
    }
}
