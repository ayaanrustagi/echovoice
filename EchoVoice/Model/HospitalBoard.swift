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

    /// Most urgent first. Page one leads with breathing, suction, pain and the
    /// nurse; Yes and No follow directly. Boards that already hold an older
    /// pack are never rewritten to match: see `AppStore.addPhrases`.
    private static let entries: [(symbol: PhraseSymbol, en: Translation, es: Translation)] = [
        (.breathing, .init("Trouble breathing", "I'm having trouble breathing."), .init("Me cuesta respirar", "Me cuesta respirar.")),
        (.suction, .init("Suction", "I need suction."), .init("Aspiración", "Necesito aspiración de secreciones.")),
        (.pain, .init("Pain", "I am in pain, please help"), .init("Dolor", "Tengo dolor, ayúdame por favor")),
        (.callNurse, .init("Call my nurse", "Please call my nurse."), .init("Llamar a enfermería", "Por favor, llame a enfermería.")),
        (.yes, .init("Yes", "Yes"), .init("Sí", "Sí")),
        (.no, .init("No", "No"), .init("No", "No")),
        (.reposition, .init("Reposition me", "Please help me change positions."), .init("Cambiar de posición", "Por favor, ayúdeme a cambiar de posición.")),
        (.understand, .init("I understand", "I understand you."), .init("Entiendo", "Le entiendo.")),
        (.notSure, .init("Not sure", "I'm not sure."), .init("No sé", "No sé.")),
        (.painWorse, .init("Pain is worse", "The pain is getting worse."), .init("Más dolor", "El dolor está empeorando.")),
        (.pointToPain, .init("Point to pain", "I'd like to point to where it hurts."), .init("Señalar dolor", "Quiero señalar dónde me duele.")),
        (.numbers, .init("Numbers", "Numbers"), .init("Números", "Números")),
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
        (.sleep, .init("Sleep", "I want to sleep."), .init("Dormir", "Quiero dormir.")),
        // Food, TV on and Music reuse the starter board's wording where it
        // exists, so those cards are not added twice.
        (.hungry, .init("Food", "I'm hungry"), .init("Comida", "Tengo hambre")),
        (.walk, .init("Walk", "I'd like to walk."), .init("Caminar", "Quisiera caminar.")),
        (.lightsOn, .init("Lights on", "Please turn on the lights."), .init("Prender la luz", "Por favor, prenda la luz.")),
        (.lightsOff, .init("Lights off", "Please turn off the lights."), .init("Apagar la luz", "Por favor, apague la luz.")),
        (.tv, .init("TV on", "Can you turn on the TV?"), .init("Prender la tele", "¿Puede prender la tele, por favor?")),
        (.tvOff, .init("TV off", "Please turn off the TV."), .init("Apagar la tele", "Por favor, apague la tele.")),
        (.music, .init("Music", "Can you put some music on?"), .init("Música", "¿Puede poner música, por favor?")),
        (.whatIsHappening, .init("What's happening?", "What's happening?"), .init("¿Qué está pasando?", "¿Qué está pasando?")),
        (.slowDown, .init("Slow down", "Please speak more slowly."), .init("Más despacio", "Por favor, hable más despacio.")),
        (.wait, .init("Wait", "Wait, please."), .init("Espere", "Espere, por favor.")),
        (.bePatient, .init("Be patient", "Please be patient with me."), .init("Paciencia", "Por favor, téngame paciencia.")),
        (.dontUnderstand, .init("I don't understand", "I don't understand."), .init("No entiendo", "No entiendo.")),
        (.sayAgain, .init("Say it again", "Could you say that again, please?"), .init("Repita, por favor", "¿Podría repetirlo, por favor?")),
        (.didntMean, .init("Didn't mean that", "I didn't mean to say that."), .init("No quise decir eso", "No quise decir eso.")),
        (.thanks, .init("Thank you", "Thank you."), .init("Gracias", "Gracias.")),
        (.love, .init("I love you", "I love you"), .init("Te quiero", "Te quiero"))
    ]

    /// Labels that share their English text with a Build word or suggested
    /// reply whose Spanish wording differs.
    private static let labelKeys: [PhraseSymbol: String] = [
        .dontUnderstand: "hospital.dontUnderstand.label", .understand: "hospital.understand.label"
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
            let labelKey = labelKeys[entry.symbol] ?? entry.en.label
            // Different wording from the suggested reply that shares its English text.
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

    // MARK: Pain scale and numbers

    /// A card that opens a 1-10 choice after it is spoken.
    enum Scale: String, Identifiable {
        case pain, numbers
        var id: String { rawValue }
    }

    static let scaleRange = 1...10

    static func scale(for symbol: PhraseSymbol) -> Scale? {
        switch symbol {
        case .pain: return .pain
        case .numbers: return .numbers
        default: return nil
        }
    }

    /// Spoken when a pain number is chosen. A plain self-report in the person's
    /// own words; not a validated clinical scale.
    static func painReport(_ level: Int, language: String) -> String {
        let level = min(max(level, scaleRange.lowerBound), scaleRange.upperBound)
        return language == "es" ? "Mi dolor es un \(level) de 10." : "My pain is \(level) out of 10."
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
