import Foundation
import SwiftData

/// Tracks a learner's progress for a single vocabulary word.
///
/// `mastery` uses three states: `0` = 不认识, `1` = 模糊, `2` = 认识.
@Model public class WordProgress {
    public var wordID: String
    public var mastery: Int
    public var reviewCount: Int
    public var lastReviewed: Date?

    public init(
        wordID: String = "",
        mastery: Int = 0,
        reviewCount: Int = 0,
        lastReviewed: Date? = nil
    ) {
        self.wordID = wordID
        self.mastery = mastery
        self.reviewCount = reviewCount
        self.lastReviewed = lastReviewed
    }
}

/// Builds `ModelContainer` instances for the progress store.
public enum ProgressStore {
    /// Returns a container for `WordProgress`.
    ///
    /// - Parameter inMemory: when `true`, the store is kept in memory only
    ///   (useful for tests and previews). Defaults to `false`.
    public static func container(inMemory: Bool = false) -> ModelContainer {
        let configuration = ModelConfiguration(
            for: WordProgress.self,
            isStoredInMemoryOnly: inMemory
        )
        // The schema is a single, statically known model; a failure here can
        // only be a programmer error (invalid schema), so force-try is safe.
        return try! ModelContainer(for: WordProgress.self, configurations: configuration)
    }
}
