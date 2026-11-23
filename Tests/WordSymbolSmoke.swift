import Foundation

@main
struct WordSymbolSmoke {
    static func main() {
        let vocabulary = Set(AACVocabulary.categories.flatMap(\.words))
        precondition(vocabulary.isSuperset(of: WordSymbol.words.keys))

        let categoryIDs = Set(AACVocabulary.categories.map(\.id)).union(["personal", "all-words"])
        precondition(Set(WordSymbol.categories.keys) == categoryIDs)
        precondition(WordSymbol.categories.values.allSatisfy { !$0.isEmpty })

        precondition(WordSymbol.words[String(localized: "yes")] == "checkmark.circle")
        precondition(WordSymbol.words[String(localized: "drink")] == "cup.and.saucer")
        precondition(WordSymbol.words[String(localized: "but")] == nil)
        precondition(WordSymbol.words[String(localized: "be")] == nil)
        let core = Set(AACVocabulary.coreWords)
        print("Build symbols: \(WordSymbol.words.count)/\(vocabulary.count) unique vocabulary labels, \(core.intersection(WordSymbol.words.keys).count)/\(core.count) core labels, \(categoryIDs.count)/\(categoryIDs.count) categories")
    }
}
