import Foundation

enum QuickSetup {
    struct Form {
        var name = ""
        var people = ""
        var places = ""
        var topics = ""
        var comfort = ""
    }

    struct Suggestion {
        let label: String
        let text: String
    }

    static let maxEntryLength = 100
    static let maxEntriesPerField = 3

    static func suggestions(from form: Form, language: String) -> [Suggestion] {
        let spanish = language == "es"
        let name = form.name.trimmingCharacters(in: .whitespacesAndNewlines)
        var suggestions: [Suggestion] = []
        if !name.contains(where: \.isNewline), isValidEntry(name) {
            suggestions.append(suggestion(name, after: spanish ? "Por favor, llámeme " : "Please call me "))
        }
        let fields = [
            (form.people, spanish ? "Por favor, póngase en contacto con esta persona: " : "Please contact this person: "),
            (form.places, spanish ? "Me gustaría hablar de este lugar: " : "I'd like to talk about this place: "),
            (form.topics, spanish ? "Me gustaría hablar de esto: " : "I'd like to talk about this: "),
            (form.comfort, spanish ? "Esto me ayuda a sentirme a gusto: " : "This helps me feel comfortable: ")
        ]
        for (field, prefix) in fields {
            suggestions += entries(in: field).map { suggestion($0, after: prefix) }
        }
        return suggestions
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

    private static func suggestion(_ entry: String, after prefix: String) -> Suggestion {
        let label = entry.count > 24 ? String(entry.prefix(23)) + "…" : entry
        let ending = entry.last.map { ".?!…".contains($0) } == true ? "" : "."
        return Suggestion(label: label, text: prefix + entry + ending)
    }
}

enum BoardPhraseText {
    /// Match spoken text without treating punctuation or capitalization as new cards.
    /// Preserve accents and internal punctuation because those can change meaning.
    static func key(_ text: String) -> String {
        text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            .trimmingCharacters(in: CharacterSet(charactersIn: " .?!¿¡…"))
            .replacingOccurrences(of: "’", with: "'")
            .lowercased()
    }
}
