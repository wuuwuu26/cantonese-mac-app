import Foundation
import Testing
@testable import CantoneseCore

@Suite("WordBankDataTests")
struct WordBankDataTests {
    private let words = ContentLoader.loadWords()

    @Test("word bank has 400 entries")
    func has400Entries() {
        #expect(words.count == 400)
    }

    @Test("word ids are unique and well formed")
    func idsUnique() {
        let ids = words.map(\.id)
        #expect(Set(ids).count == ids.count)
        for id in ids {
            #expect(id.hasPrefix("w"))
            #expect(id.count == 4)
        }
    }

    @Test("no duplicate words")
    func noDuplicateWords() {
        let values = words.map(\.word)
        #expect(Set(values).count == values.count)
    }

    @Test("every field is non-empty and jyutping is well formed")
    func fieldsValid() {
        for w in words {
            #expect(!w.word.isEmpty)
            #expect(!w.jyutping.isEmpty)
            #expect(!w.meaning.isEmpty)
            #expect(!w.example.isEmpty)
            #expect(!w.category.isEmpty)
            for syllable in w.jyutping.split(separator: " ") {
                let pattern = #"^[a-z]+[1-6]?$"#
                #expect(syllable.range(of: pattern, options: .regularExpression) != nil,
                        "bad jyutping '\(w.jyutping)' for \(w.word)")
            }
        }
    }

    @Test("every category has a localized display name in all languages")
    func categoriesLocalized() {
        for language in AppLanguage.allCases {
            let s = Strings(language: language)
            for category in Set(words.map(\.category)) {
                let name = s.categoryName(category)
                #expect(!name.isEmpty)
                // In English the display name may legitimately equal the key;
                // in the Chinese languages it must differ (be translated).
                if language != .english {
                    #expect(name != category,
                            "category '\(category)' not localized in \(language.rawValue)")
                }
            }
        }
    }
}
