/// The technical core for Cantonese romanization.
///
/// A `JyutpingEngine` is built from a dictionary of entries (single-character
/// defaults and multi-character words) and exposes two APIs: a direct word
/// lookup (`jyutping(for:)`) and per-character text annotation (`annotate`).
/// Word-level readings take priority over single-character defaults because
/// annotation always prefers the longest matching key.
public struct JyutpingEngine {
    private var trie = Trie<[String]>()

    public init(entries: [JyutpingEntry]) {
        for entry in entries {
            trie.insert(entry.word, entry.jyutpings)
        }
    }

    /// Returns the preferred reading for `word`, with the jyutpings of a
    /// multi-character word joined by spaces. Returns `nil` when the word is
    /// not in the dictionary.
    public func jyutping(for word: String) -> String? {
        guard let readings = trie.search(word) else { return nil }
        return readings.joined(separator: " ")
    }

    /// Annotates `text` one character at a time.
    ///
    /// Walks left-to-right and takes the longest dictionary match at each
    /// position, so a word-level entry overrides any single-character default
    /// for the characters it covers. Characters with no dictionary entry get a
    /// `nil` jyutping.
    public func annotate(_ text: String) -> [JyutpingToken] {
        var tokens: [JyutpingToken] = []
        var index = text.startIndex

        while index < text.endIndex {
            if let match = trie.longestMatch(in: text, from: index) {
                var characterIndex = index

                // Assign each matched character its aligned reading. If the
                // entry provides fewer readings than characters, the rest are
                // annotated as unknown rather than dropped.
                for reading in match.value where characterIndex < match.end {
                    tokens.append(
                        JyutpingToken(character: text[characterIndex], jyutping: reading)
                    )
                    characterIndex = text.index(after: characterIndex)
                }
                while characterIndex < match.end {
                    tokens.append(
                        JyutpingToken(character: text[characterIndex], jyutping: nil)
                    )
                    characterIndex = text.index(after: characterIndex)
                }

                index = match.end
            } else {
                tokens.append(JyutpingToken(character: text[index], jyutping: nil))
                index = text.index(after: index)
            }
        }

        return tokens
    }
}
