import Foundation

/// A single vocabulary entry with its Cantonese reading and a sample sentence.
public struct WordEntry: Codable, Identifiable {
    public let id: String
    public let word: String
    public let jyutping: String
    public let meaning: String
    public let example: String
    public let category: String

    public init(
        id: String,
        word: String,
        jyutping: String,
        meaning: String,
        example: String,
        category: String
    ) {
        self.id = id
        self.word = word
        self.jyutping = jyutping
        self.meaning = meaning
        self.example = example
        self.category = category
    }
}

/// A self-contained conversational scenario made up of dialogue lines.
public struct Scenario: Codable, Identifiable {
    public let id: String
    public let title: String
    public let imageName: String
    public let lines: [DialogueLine]

    public init(id: String, title: String, imageName: String, lines: [DialogueLine]) {
        self.id = id
        self.title = title
        self.imageName = imageName
        self.lines = lines
    }
}

/// One line of dialogue in a scenario, annotated with Jyutping.
public struct DialogueLine: Codable, Identifiable {
    public let id: String
    public let speaker: String
    public let text: String
    public let jyutping: String

    public init(id: String, speaker: String, text: String, jyutping: String) {
        self.id = id
        self.speaker = speaker
        self.text = text
        self.jyutping = jyutping
    }
}
