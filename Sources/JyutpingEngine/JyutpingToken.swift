/// A single character from an annotated text together with its jyutping.
///
/// `jyutping` is `nil` when the character is not present in the engine's
/// dictionary. Word-level readings take priority over single-character
/// defaults (see `JyutpingEngine.annotate`).
public struct JyutpingToken {
    public let character: Character
    public let jyutping: String?

    public init(character: Character, jyutping: String?) {
        self.character = character
        self.jyutping = jyutping
    }
}

/// A dictionary record mapping a word to the jyutpings of its characters.
///
/// `jyutpings` is aligned by character: `jyutpings[i]` is the reading of the
/// `i`-th character of `word`. A single-character entry therefore has exactly
/// one jyutping and represents that character's default reading.
public struct JyutpingEntry {
    public let word: String
    public let jyutpings: [String]

    public init(word: String, jyutpings: [String]) {
        self.word = word
        self.jyutpings = jyutpings
    }
}
