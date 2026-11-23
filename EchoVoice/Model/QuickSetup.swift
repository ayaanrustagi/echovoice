import Foundation

enum QuickSetup {
    struct Form: Equatable {
        var name = ""
        var people = ""
        var places = ""
        var topics = ""
        var comfort = ""
    }

    struct Suggestion {
        let label: String
        let text: String
        let symbol: PhraseSymbol
    }

    struct Draft: Identifiable {
        let id = UUID()
        let symbol: PhraseSymbol
        var label: String
        var text: String
        var included = false

        init(_ suggestion: Suggestion) {
            symbol = suggestion.symbol
            label = suggestion.label
            text = suggestion.text
        }

        var canAdd: Bool {
            !label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !BoardPhraseText.key(text).isEmpty
        }
    }

    struct Review {
        private var reviewedForm: Form?
        var drafts: [Draft] = []

        mutating func prepare(for form: Form, language: String) {
            guard reviewedForm != form else { return }
            drafts = QuickSetup.suggestions(from: form, language: language).map(Draft.init)
            reviewedForm = form
        }
    }

    static let maxEntryLength = 100
    static let maxEntriesPerField = 3

    static func suggestions(from form: Form, language: String) -> [Suggestion] {
        let spanish = language == "es"
        let bundle = BoardPhraseText.bundle(for: language)
        func format(_ english: String, _ spanishText: String, _ value: String, key: String? = nil) -> String {
            let fallback = spanish ? spanishText : english
            let template = bundle?.localizedString(forKey: key ?? english, value: fallback, table: nil) ?? fallback
            return String(format: template, value)
        }
        let name = form.name.trimmingCharacters(in: .whitespacesAndNewlines)
        var suggestions: [Suggestion] = []
        if !name.contains(where: \.isNewline), isValidEntry(name) {
            let text = format("Please call me %@", "Por favor, llámeme %@", name)
            suggestions.append(suggestion(label: name, text: sentence(text), symbol: .personalName))
        }
        for person in entries(in: form.people) {
            let object = spanish ? spanishComplement("a", person) : person
            let callLabel = format("Call %@", "Llamar %@", object, key: "quickSetup.callLabel")
            let seeLabel = format("See %@", "Ver %@", object)
            let call = format("Can you call %@, please?", "¿Puede llamar %@, por favor?", object)
            let see = format("I'd like to see %@", "Me gustaría ver %@", object)
            suggestions.append(suggestion(label: callLabel, text: call, symbol: .callPerson))
            suggestions.append(suggestion(label: seeLabel, text: sentence(see), symbol: .seePerson))
        }
        for place in entries(in: form.places) {
            let object = spanish ? spanishComplement("de", place) : place
            let text = format("I'd like to talk about %@", "Me gustaría hablar %@", object)
            suggestions.append(suggestion(label: place, text: sentence(text), symbol: .personalPlace))
        }
        for topic in entries(in: form.topics) {
            let cleaned = topic.trimmingCharacters(in: CharacterSet(charactersIn: "¿?"))
                .trimmingCharacters(in: .whitespaces)
            let object = spanish ? spanishComplement("de", cleaned) : cleaned
            let text = format("Can we talk about %@?", "¿Podemos hablar %@?", object)
            suggestions.append(suggestion(label: cleaned, text: text, symbol: .conversation))
        }
        for comfort in entries(in: form.comfort) {
            let subject = comfort.trimmingCharacters(in: CharacterSet(charactersIn: ".?!…"))
            let capitalized = subject.prefix(1).uppercased() + subject.dropFirst()
            let text = format("%@ helps me feel better.", "Esto me ayuda a sentirme mejor: %@.", spanish ? subject : capitalized)
            suggestions.append(suggestion(label: comfort, text: text, symbol: .comfort))
        }
        return suggestions
    }

    private static func spanishComplement(_ preposition: String, _ entry: String) -> String {
        // The lowercase article contracts. Keep uppercase El in proper names
        // (El Paso) and the accented pronoun él as written.
        let article = entry.prefix { !$0.isWhitespace }
        guard article == "el", entry.count > article.count else {
            return "\(preposition) \(entry)"
        }
        let contraction = preposition == "a" ? "al" : "del"
        let remainder = entry.dropFirst(article.count).drop(while: \.isWhitespace)
        return "\(contraction) \(remainder)"
    }

    private static func entries(in field: String) -> [String] {
        var seen = Set<String>()
        var entries: [String] = []
        for line in field.split(whereSeparator: \.isNewline) {
            let entry = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard isValidEntry(entry), seen.insert(BoardPhraseText.key(entry)).inserted else { continue }
            entries.append(entry)
            if entries.count == maxEntriesPerField { break }
        }
        return entries
    }

    private static func isValidEntry(_ entry: String) -> Bool {
        entry.count <= maxEntryLength && !BoardPhraseText.key(entry).isEmpty
    }

    private static func suggestion(label: String, text: String, symbol: PhraseSymbol) -> Suggestion {
        let shortLabel = label.count > 24 ? String(label.prefix(23)) + "…" : label
        return Suggestion(label: shortLabel, text: text, symbol: symbol)
    }

    private static func sentence(_ text: String) -> String {
        text.last.map { ".?!…".contains($0) } == true ? text : text + "."
    }
}

enum BoardPhraseText {
    // Board language can differ from the app's UI language.
    static func bundle(for language: String) -> Bundle? {
        let code = language == "es" ? "es" : "en"
        guard let url = Bundle.main.url(forResource: code, withExtension: "lproj") else { return nil }
        return Bundle(url: url)
    }

    /// Match spoken text without treating punctuation or capitalization as new cards.
    /// Preserve accents and internal punctuation because those can change meaning.
    static func key(_ text: String) -> String {
        text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            .trimmingCharacters(in: CharacterSet(charactersIn: " .?!¿¡…"))
            .replacingOccurrences(of: "’", with: "'")
            .lowercased()
    }
}
