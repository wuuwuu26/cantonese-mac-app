import SwiftUI
import CantoneseCore

/// A four-choice quiz: pick the correct meaning of the current word.
///
/// On each answer the mastery is updated (correct → `2` 认识,
/// incorrect → `0` 不认识) and the view advances to the next word.
struct QuizView: View {
    @ObservedObject var viewModel: LearnViewModel

    var body: some View {
        VStack(spacing: 20) {
            if let word = viewModel.currentWord {
                Text(L10n.current.quizPrompt)
                    .font(.headline)

                Text(word.word)
                    .font(.system(size: 48, weight: .semibold))

                if viewModel.showJyutping {
                    Text(viewModel.engine.jyutping(for: word.word) ?? word.jyutping)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }

                QuizOptionsView(
                    word: word,
                    words: viewModel.words,
                    viewModel: viewModel
                )
                // A new identity per word makes SwiftUI create a fresh child
                // (and a fresh shuffle). Re-renders for the SAME word (e.g.
                // selectedIndex/feedback changes or a Jyutping toggle) keep the
                // identity, so the @State options ordering is preserved.
                .id(word.id)
            } else {
                Text(L10n.current.quizEmpty)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// The option buttons, answer feedback and next-word action for one word.
///
/// `options` is `@State` seeded once in `init`; because the parent keys this
/// view by the word's `id`, it is seeded exactly once per word. Mutating
/// `selectedIndex`/`feedback` re-renders the body but never re-seeds `options`,
/// so the green/red feedback always matches the button the user tapped.
private struct QuizOptionsView: View {
    private let optionCount = 4
    private let word: WordEntry
    private let viewModel: LearnViewModel

    /// Stores the answer result, not localized text, so the feedback copy is
    /// produced by `L10n.current` at render time and follows language changes.
    private enum Feedback {
        case correct
        case incorrect(String)
    }

    @State private var options: [String]
    @State private var selectedIndex: Int?
    @State private var feedback: Feedback?

    init(word: WordEntry, words: [WordEntry], viewModel: LearnViewModel) {
        self.word = word
        self.viewModel = viewModel
        _options = State(initialValue: Self.makeOptions(for: word, in: words))
    }

    var body: some View {
        VStack(spacing: 20) {
            ForEach(0..<optionCount, id: \.self) { index in
                Button {
                    answer(index)
                } label: {
                    Text(options[index])
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(selectedIndex != nil)
                .foregroundColor(feedbackColor(for: index))
            }

            if let feedback {
                Text(feedbackText(feedback))
                    .font(.headline)
            }

            Button(L10n.current.quizNext) {
                selectedIndex = nil
                feedback = nil
                viewModel.next()
            }
            .buttonStyle(.borderedProminent)
            .disabled(selectedIndex == nil)
        }
    }

    private func feedbackText(_ feedback: Feedback) -> String {
        switch feedback {
        case .correct: return L10n.current.quizCorrect
        case .incorrect(let answer): return L10n.current.quizIncorrect(correctAnswer: answer)
        }
    }

    private func answer(_ index: Int) {
        guard selectedIndex == nil else { return }
        selectedIndex = index
        let correct = options[index] == word.meaning
        feedback = correct ? .correct : .incorrect(word.meaning)
        viewModel.markCurrent(mastery: correct ? 2 : 0)
    }

    private func feedbackColor(for index: Int) -> Color {
        guard let selectedIndex else { return .primary }
        if options[index] == word.meaning { return .green }
        if index == selectedIndex { return .red }
        return .primary
    }

    /// Builds `optionCount` distinct meanings with the correct answer included,
    /// drawing distractors from the rest of the word list where possible.
    private static func makeOptions(for word: WordEntry, in words: [WordEntry]) -> [String] {
        let optionCount = 4
        var result = [word.meaning]
        // Prefer real meanings from the word list (better learning value);
        // generic English filler is used only as a last-resort fallback.
        let distractors = words
            .map(\.meaning)
            .filter { $0 != word.meaning }
            .uniqued()
        let filler = ["hello", "goodbye", "thank you", "sorry", "yes", "no"]
        let pool = distractors + filler
        var index = 0
        while result.count < optionCount, index < pool.count {
            let candidate = pool[index]
            index += 1
            if !result.contains(candidate) {
                result.append(candidate)
            }
        }
        let assembled = Array(result.prefix(optionCount))
        // Shuffle so the correct meaning lands at a random position. This runs
        // once per word (see `.id(word.id)` in `QuizView`); callers match by
        // value, so reordering never breaks answer checking.
        return assembled.shuffled()
    }
}

private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
