import Foundation

/// A single vocabulary entry with its Cantonese reading and a sample sentence.
struct WordEntry: Codable, Identifiable {
    let id: String
    let word: String
    let jyutping: String
    let meaning: String
    let example: String
    let category: String
}

/// A self-contained conversational scenario made up of dialogue lines.
struct Scenario: Codable, Identifiable {
    let id: String
    let title: String
    let imageName: String
    let lines: [DialogueLine]
}

/// One line of dialogue in a scenario, annotated with Jyutping.
struct DialogueLine: Codable, Identifiable {
    let id: String
    let speaker: String
    let text: String
    let jyutping: String
}
