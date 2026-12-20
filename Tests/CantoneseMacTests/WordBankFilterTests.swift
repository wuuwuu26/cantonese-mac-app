import Testing
@testable import CantoneseMac
@testable import CantoneseCore

@Suite("WordBankFilterTests")
struct WordBankFilterTests {
    private func sampleWords() -> [WordEntry] {
        [
            WordEntry(id: "1", word: "你好", jyutping: "nei5 hou2", meaning: "hello", example: "你好，我系小明。", category: "Greetings"),
            WordEntry(id: "2", word: "早晨", jyutping: "zou2 san4", meaning: "good morning", example: "早晨！", category: "Greetings"),
            WordEntry(id: "3", word: "行", jyutping: "hang4", meaning: "walk", example: "行路。", category: "Verbs"),
        ]
    }

    @Test("empty filters return all words")
    func emptyFiltersReturnAll() {
        #expect(WordBankView.filter(sampleWords(), search: "", category: "全部").count == 3)
    }

    @Test("search matches jyutping case-insensitively")
    func searchMatchesJyutping() {
        let result = WordBankView.filter(sampleWords(), search: "NEI5", category: "全部")
        #expect(result.count == 1)
        #expect(result.first?.word == "你好")
    }

    @Test("search matches meaning")
    func searchMatchesMeaning() {
        let result = WordBankView.filter(sampleWords(), search: "morning", category: "全部")
        #expect(result.count == 1)
        #expect(result.first?.word == "早晨")
    }

    @Test("category filter narrows results")
    func categoryFilters() {
        let result = WordBankView.filter(sampleWords(), search: "", category: "Greetings")
        #expect(result.count == 2)
    }

    @Test("search and category compose")
    func searchAndCategoryCompose() {
        let result = WordBankView.filter(sampleWords(), search: "zou2", category: "Greetings")
        #expect(result.count == 1)
        let none = WordBankView.filter(sampleWords(), search: "zou2", category: "Verbs")
        #expect(none.isEmpty)
    }
}
