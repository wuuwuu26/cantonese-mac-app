import Testing
@testable import JyutpingEngine

@Suite struct TrieTests {
    @Test func insertThenSearchReturnsValue() {
        var trie = Trie<String>()
        trie.insert("你好", "nei5 hou2")
        #expect(trie.search("你好") == "nei5 hou2")
    }

    @Test func searchMissReturnsNil() {
        var trie = Trie<String>()
        trie.insert("你好", "nei5 hou2")
        #expect(trie.search("再見") == nil)
    }

    @Test func longestMatchPrefersLongestKey() {
        var trie = Trie<String>()
        trie.insert("你", "nei5")
        trie.insert("你好", "nei5 hou2")
        trie.insert("好", "hou2")

        let text = "你好世界"
        let match = trie.longestMatch(in: text, from: text.startIndex)
        #expect(match?.key == "你好")
        #expect(match?.value == "nei5 hou2")
        #expect(match?.end == text.index(text.startIndex, offsetBy: 2))
    }
}
