import Foundation

@main
struct HospitalBoardSmoke {
    static func main() {
        let english = HospitalBoard.phrases(for: "en")
        let spanish = HospitalBoard.phrases(for: "es")
        let symbols: [PhraseSymbol] = [
            .yes, .no, .notSure, .pain, .painWorse, .pointToPain, .breathing, .suction,
            .reposition, .callNurse, .callFamily, .water, .dryMouth, .bathroom, .hot,
            .cold, .nausea, .dizzy, .scared, .rest, .whatIsHappening, .slowDown,
            .dontUnderstand, .sayAgain, .thanks, .love, .cantSpeak
        ]
        precondition(english.map(\.symbol) == symbols)
        precondition(spanish.map(\.symbol) == symbols)
        precondition(Set(symbols).count == symbols.count)
        for pack in [english, spanish] {
            precondition(Set(pack.map { BoardPhraseText.key($0.text) }).count == pack.count)
            precondition(pack.allSatisfy { !$0.label.isEmpty && !$0.text.isEmpty })
        }
        precondition(english[0].text == "Yes" && spanish[0].text == "Sí")
        precondition(english.last?.text == "I can't speak, but I understand you.")
        precondition(spanish.last?.text == "No puedo hablar, pero le entiendo.")
        let systemImages = symbols.compactMap(\.systemImage)
        precondition(systemImages.count == 20 && Set(systemImages).count == systemImages.count)
        for raw in ["yes", "no", "water", "bathroom", "pain", "hungry", "cold", "blanket",
                    "sitUp", "love", "tv", "music", "custom"] {
            precondition(PhraseSymbol(rawValue: raw)?.rawValue == raw)
            precondition(PhraseSymbol(rawValue: raw)?.systemImage == nil)
        }

        precondition(BoardPhraseText.key("  I can’t speak.\n") == BoardPhraseText.key("i can't  speak"))
        precondition(BoardPhraseText.key("¿Agua?") == BoardPhraseText.key("agua"))
        precondition(BoardPhraseText.key("Sí") != BoardPhraseText.key("Si"))

        precondition(QuickSetup.suggestions(from: .init(), language: "en").isEmpty)
        let form = QuickSetup.Form(
            name: "  O’Connor, Jr.  ",
            people: " Ana María \r\n ana maría\n\n El Nombre\nDr. Smith\nOver the limit",
            places: "La Paz", topics: "chess\n travel ",
            comfort: "  a cool room  \n\(String(repeating: "a", count: QuickSetup.maxEntryLength + 1))"
        )
        let personal = QuickSetup.suggestions(from: form, language: "en")
        precondition(personal.map(\.text) == [
            "Please call me O’Connor, Jr.",
            "Please contact this person: Ana María.",
            "Please contact this person: El Nombre.",
            "Please contact this person: Dr. Smith.",
            "I'd like to talk about this place: La Paz.",
            "I'd like to talk about this: chess.",
            "I'd like to talk about this: travel.",
            "This helps me feel comfortable: a cool room."
        ])
        let spanishForm = QuickSetup.Form(name: "Álex", people: "El Nombre\nLuz",
                                         places: "El Paso", topics: "ajedrez", comfort: "la luz tenue")
        precondition(QuickSetup.suggestions(from: spanishForm, language: "es").map(\.text) == [
            "Por favor, llámeme Álex.",
            "Por favor, póngase en contacto con esta persona: El Nombre.",
            "Por favor, póngase en contacto con esta persona: Luz.",
            "Me gustaría hablar de este lugar: El Paso.",
            "Me gustaría hablar de esto: ajedrez.",
            "Esto me ayuda a sentirme a gusto: la luz tenue."
        ])
        precondition(QuickSetup.suggestions(from: .init(name: String(repeating: "a", count: QuickSetup.maxEntryLength)), language: "en").count == 1)
        precondition(QuickSetup.suggestions(from: .init(name: " \n "), language: "es").isEmpty)
        precondition(QuickSetup.suggestions(from: .init(name: String(repeating: "a", count: QuickSetup.maxEntryLength + 1)), language: "en").isEmpty)
        print("Hospital board and quick setup smoke tests passed")
    }
}
