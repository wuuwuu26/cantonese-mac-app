/// A single character from an annotated text together with its jyutping.
///
/// `jyutping` is `nil` when the character is not present in the engine's
/// dictionary. Word-level readings take priority over single-character
/// defaults (see `JyutpingEngine.annotate`).
struct JyutpingToken {
    let character: Character
    let jyutping: String?
}

/// A dictionary record mapping a word to the jyutpings of its characters.
///
/// `jyutpings` is aligned by character: `jyutpings[i]` is the reading of the
/// `i`-th character of `word`. A single-character entry therefore has exactly
/// one jyutping and represents that character's default reading.
struct JyutpingEntry {
    let word: String
    let jyutpings: [String]
}
