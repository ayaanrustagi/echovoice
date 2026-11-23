import Foundation

enum HospitalBoard {
    struct Entry {
        let label: String
        let text: String
        let symbol: PhraseSymbol
    }

    private struct Translation {
        let label: String
        let text: String

        init(_ label: String, _ text: String) {
            self.label = label
            self.text = text
        }
    }

    private static let entries: [(symbol: PhraseSymbol, en: Translation, es: Translation)] = [
        (.yes, .init("Yes", "Yes"), .init("Sí", "Sí")),
        (.no, .init("No", "No"), .init("No", "No")),
        (.breathing, .init("Trouble breathing", "I'm having trouble breathing."), .init("Me cuesta respirar", "Me cuesta respirar.")),
        (.suction, .init("Suction", "I need suction."), .init("Aspiración", "Necesito aspiración de secreciones.")),
        (.pain, .init("Pain", "I am in pain, please help"), .init("Dolor", "Tengo dolor, ayúdame por favor")),
        (.callNurse, .init("Call my nurse", "Please call my nurse."), .init("Llamar a enfermería", "Por favor, llame a enfermería.")),
        (.cantSpeak, .init("Can't speak", "I can't speak, but I understand you."), .init("No puedo hablar", "No puedo hablar, pero le entiendo.")),
        (.reposition, .init("Reposition me", "Please help me change positions."), .init("Cambiar de posición", "Por favor, ayúdeme a cambiar de posición.")),
        (.notSure, .init("Not sure", "I'm not sure."), .init("No sé", "No sé.")),
        (.painWorse, .init("Pain is worse", "The pain is getting worse."), .init("Más dolor", "El dolor está empeorando.")),
        (.pointToPain, .init("Point to pain", "I'd like to point to where it hurts."), .init("Señalar dolor", "Quiero señalar dónde me duele.")),
        (.callFamily, .init("Call my family", "Please call my family."), .init("Llamar a mi familia", "Por favor, llame a mi familia.")),
        (.water, .init("Water", "I'd like some water, please"), .init("Agua", "Quisiera un poco de agua, por favor")),
        (.dryMouth, .init("Dry mouth", "My mouth is dry."), .init("Boca seca", "Tengo la boca seca.")),
        (.bathroom, .init("Bathroom", "I need to use the bathroom"), .init("Baño", "Necesito ir al baño")),
        (.hot, .init("Hot", "I'm feeling hot."), .init("Calor", "Tengo calor.")),
        (.cold, .init("Cold", "I'm feeling cold"), .init("Frío", "Tengo frío")),
        (.nausea, .init("Nausea", "I feel nauseated."), .init("Náuseas", "Tengo náuseas.")),
        (.dizzy, .init("Dizzy", "I feel dizzy."), .init("Mareo", "Siento mareo.")),
        (.scared, .init("Scared", "I'm scared."), .init("Miedo", "Tengo miedo.")),
        (.rest, .init("Rest", "I need to rest."), .init("Descansar", "Necesito descansar.")),
        (.whatIsHappening, .init("What's happening?", "What's happening?"), .init("¿Qué está pasando?", "¿Qué está pasando?")),
        (.slowDown, .init("Slow down", "Please speak more slowly."), .init("Más despacio", "Por favor, hable más despacio.")),
        (.dontUnderstand, .init("I don't understand", "I don't understand."), .init("No entiendo", "No entiendo.")),
        (.sayAgain, .init("Say it again", "Could you say that again, please?"), .init("Repita, por favor", "¿Podría repetirlo, por favor?")),
        (.thanks, .init("Thank you", "Thank you."), .init("Gracias", "Gracias.")),
        (.love, .init("I love you", "I love you"), .init("Te quiero", "Te quiero"))
    ]

    private static let english = localizedEntries(for: "en")
    private static let spanish = localizedEntries(for: "es")

    static func phrases(for language: String) -> [Entry] {
        language == "es" ? spanish : english
    }

    private static func localizedEntries(for language: String) -> [Entry] {
        let bundle = BoardPhraseText.bundle(for: language)
        return entries.map { entry in
            let translation = language == "es" ? entry.es : entry.en
            // These two pack strings have different wording from the Build vocabulary
            // and suggested replies that share their English text.
            let labelKey = entry.symbol == .dontUnderstand ? "hospital.dontUnderstand.label" : entry.en.label
            let textKey = entry.symbol == .notSure ? "hospital.notSure.text" : entry.en.text
            return Entry(
                label: bundle?.localizedString(forKey: labelKey, value: translation.label, table: nil) ?? translation.label,
                text: bundle?.localizedString(forKey: textKey, value: translation.text, table: nil) ?? translation.text,
                symbol: entry.symbol
            )
        }
    }

    static func label(for symbol: PhraseSymbol, language: String) -> String? {
        phrases(for: language).first(where: { $0.symbol == symbol })?.label
    }

    static func prioritized<Card>(_ board: [Card], for language: String, text: KeyPath<Card, String>) -> [Card] {
        // Pack order, most urgent first, so page one holds what matters most.
        let rank = Dictionary(
            phrases(for: language).enumerated().map { (BoardPhraseText.key($1.text), $0) },
            uniquingKeysWith: { first, _ in first }
        )
        func position(_ card: Card) -> Int { rank[BoardPhraseText.key(card[keyPath: text])] ?? rank.count }
        return board.enumerated()
            .sorted { (position($0.element), $0.offset) < (position($1.element), $1.offset) }
            .map(\.element)
    }
}
