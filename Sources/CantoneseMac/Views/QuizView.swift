import SwiftUI
import CantoneseCore

/// A four-choice quiz: pick the correct meaning of the current word.
///
/// On each answer the mastery is updated (correct → `2` 认识,
/// incorrect → `0` 不认识) and the view advances to the next word.
struct QuizView: View {
    @ObservedObject var viewModel: LearnViewModel

    @State private var selectedIndex: Int?
    @State private var feedback: String?

    private let optionCount = 4

    var body: some View {
        VStack(spacing: 20) {
            if let word = viewModel.currentWord {
                let options = Self.options(for: word, in: viewModel.words)

                Text("呢个词系咩意思？")
                    .font(.headline)

                Text(word.word)
                    .font(.system(size: 48, weight: .semibold))

                if viewModel.showJyutping {
                    Text(viewModel.engine.jyutping(for: word.word) ?? word.jyutping)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }

                ForEach(0..<optionCount, id: \.self) { index in
                    Button {
                        answer(index, options: options, word: word)
                    } label: {
                        Text(options[index])
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(selectedIndex != nil)
                    .foregroundColor(feedbackColor(for: index, options: options, word: word))
                }

                if let feedback {
                    Text(feedback)
                        .font(.headline)
                }

                Button("下一题") {
                    selectedIndex = nil
                    feedback = nil
                    viewModel.next()
                }
                .buttonStyle(.borderedProminent)
                .disabled(selectedIndex == nil)
            } else {
                Text("词库为空")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func answer(_ index: Int, options: [String], word: WordEntry) {
        guard selectedIndex == nil else { return }
        selectedIndex = index
        let correct = options[index] == word.meaning
        feedback = correct ? "答对了！" : "答错了，正确答案：\(word.meaning)"
        viewModel.markCurrent(mastery: correct ? 2 : 0)
    }

    private func feedbackColor(for index: Int, options: [String], word: WordEntry) -> Color {
        guard let selectedIndex else { return .primary }
        if options[index] == word.meaning { return .green }
        if index == selectedIndex { return .red }
        return .primary
    }

    /// Builds `optionCount` distinct meanings with the correct answer included,
    /// drawing distractors from the rest of the word list where possible.
    private static func options(for word: WordEntry, in words: [WordEntry]) -> [String] {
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
        // Shuffle so the correct meaning lands at a random position; callers
        // match by value, so reordering never breaks answer checking.
        return assembled.shuffled()
    }
}

private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
