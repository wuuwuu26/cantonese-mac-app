import Foundation

/// Loads the bundled word list and scenarios. Malformed or missing content
/// degrades gracefully to an empty collection so the rest of the app keeps
/// working.
public enum ContentLoader {
    public static func loadWords() -> [WordEntry] {
        guard let url = Bundle.module.url(forResource: "words", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return []
        }
        return parseWords(data)
    }

    public static func loadScenarios() -> [Scenario] {
        guard let url = Bundle.module.url(forResource: "scenarios", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return []
        }
        return parseScenarios(data)
    }

    static func parseWords(_ data: Data) -> [WordEntry] {
        (try? JSONDecoder().decode([WordEntry].self, from: data)) ?? []
    }

    static func parseScenarios(_ data: Data) -> [Scenario] {
        (try? JSONDecoder().decode([Scenario].self, from: data)) ?? []
    }
}
