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
            "Can you call Ana María, please?",
            "I'd like to see Ana María.",
            "Can you call El Nombre, please?",
            "I'd like to see El Nombre.",
            "Can you call Dr. Smith, please?",
            "I'd like to see Dr. Smith.",
            "I'd like to talk about La Paz.",
            "Can we talk about chess?",
            "Can we talk about travel?",
            "A cool room helps me feel better."
        ])
        precondition(personal.map(\.symbol) == [
            .personalName, .callPerson, .seePerson, .callPerson, .seePerson, .callPerson, .seePerson,
            .personalPlace, .conversation, .conversation, .comfort
        ])
        precondition(personal.allSatisfy { $0.symbol.systemImage != nil && $0.label.count <= 24 })
        precondition(personal[1].label != personal[2].label)
        let spanishForm = QuickSetup.Form(name: "Álex", people: "el Dr. Ruiz\nLuz",
                                         places: "El Paso\nel parque", topics: "el ajedrez?\nél", comfort: "la luz tenue")
        precondition(QuickSetup.suggestions(from: spanishForm, language: "es").map(\.text) == [
            "Por favor, llámeme Álex.",
            "¿Puede llamar al Dr. Ruiz, por favor?",
            "Me gustaría ver al Dr. Ruiz.",
            "¿Puede llamar a Luz, por favor?",
            "Me gustaría ver a Luz.",
            "Me gustaría hablar de El Paso.",
            "Me gustaría hablar del parque.",
            "¿Podemos hablar del ajedrez?",
            "¿Podemos hablar de él?",
            "Esto me ayuda a sentirme mejor: la luz tenue."
        ])
        precondition(QuickSetup.suggestions(from: .init(name: String(repeating: "a", count: QuickSetup.maxEntryLength)), language: "en").count == 1)
        precondition(QuickSetup.suggestions(from: .init(name: " \n "), language: "es").isEmpty)
        precondition(QuickSetup.suggestions(from: .init(name: String(repeating: "a", count: QuickSetup.maxEntryLength + 1)), language: "en").isEmpty)

        var review = QuickSetup.Review()
        review.prepare(for: form, language: "en")
        precondition(review.drafts.allSatisfy { !$0.included })
        let id = review.drafts[0].id
        review.drafts[0].label = "My name"
        review.drafts[0].text = "Call me J.R."
        review.drafts[0].included = true
        review.prepare(for: form, language: "en")
        precondition(review.drafts[0].id == id && review.drafts[0].included)
        precondition(review.drafts[0].label == "My name" && review.drafts[0].text == "Call me J.R.")
        review.prepare(for: .init(name: "Ana"), language: "en")
        precondition(review.drafts.count == 1 && review.drafts[0].text == "Please call me Ana.")
        precondition(!review.drafts[0].included)

        let board = ["My first card", "NO!", "Another card", "Yes", "No", "I need suction.", "Personal addition"]
        precondition(HospitalBoard.prioritized(board, for: "en", text: \.self) == [
            "Yes", "NO!", "No", "I need suction.", "My first card", "Another card", "Personal addition"
        ])
        precondition(HospitalBoard.prioritized(["Yes", "Personal", " ¡Sí! "], for: "es", text: \.self) == [
            " ¡Sí! ", "Yes", "Personal"
        ])
        print("Hospital board and quick setup smoke tests passed")
    }
}
