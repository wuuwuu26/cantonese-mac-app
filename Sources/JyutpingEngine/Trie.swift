/// A generic prefix tree mapping string keys to values of type `Value`.
///
/// Characters are stored as child nodes; each node may hold a terminal value
/// for the key formed by the path from the root to that node.
struct Trie<Value> {
    private var children: [Character: Trie] = [:]
    private var value: Value?

    init() {}

    /// Inserts `value` under `key`, overwriting any existing value for that key.
    mutating func insert(_ key: String, _ value: Value) {
        guard let first = key.first else {
            self.value = value
            return
        }
        children[first, default: Trie()].insert(String(key.dropFirst()), value)
    }

    /// Returns the value previously inserted under `key`, or `nil` on a miss.
    func search(_ key: String) -> Value? {
        var node = self
        for character in key {
            guard let child = node.children[character] else { return nil }
            node = child
        }
        return node.value
    }

    /// Finds the longest key starting at `index` in `text` that has a value.
    ///
    /// - Returns: the matched key, its value, and the index immediately after
    ///   the last matched character, or `nil` if no key matches at `index`.
    func longestMatch(
        in text: String,
        from index: String.Index
    ) -> (key: String, value: Value, end: String.Index)? {
        var node = self
        var best: (key: String, value: Value, end: String.Index)?
        var current = index

        while current < text.endIndex {
            guard let child = node.children[text[current]] else { break }
            current = text.index(after: current)
            node = child
            if let value = node.value {
                best = (key: String(text[index..<current]), value: value, end: current)
            }
        }

        return best
    }
}
