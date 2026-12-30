import Foundation

@main
struct HospitalBoardSmoke {
    static func main() {
        let english = HospitalBoard.phrases(for: "en")
        let spanish = HospitalBoard.phrases(for: "es")
        // Most urgent first. Page one leads with breathing, suction, pain and
        // the nurse; Yes and No follow directly.
        let symbols: [PhraseSymbol] = [
            .breathing, .suction, .pain, .callNurse, .yes, .no, .reposition, .understand,
            .notSure, .painWorse, .pointToPain, .numbers, .callFamily, .water, .dryMouth, .bathroom,
            .hot, .cold, .nausea, .dizzy, .scared, .rest, .sleep, .hungry,
            .walk, .lightsOn, .lightsOff, .tv, .tvOff, .music,
            .whatIsHappening, .slowDown, .wait, .bePatient, .dontUnderstand, .sayAgain, .didntMean, .thanks, .love
        ]
        precondition(english.map(\.symbol) == symbols)
        precondition(spanish.map(\.symbol) == symbols)
        precondition(Set(symbols).count == symbols.count)
        for pack in [english, spanish] {
            precondition(Set(pack.map { BoardPhraseText.key($0.text) }).count == pack.count)
            precondition(pack.allSatisfy { !$0.label.isEmpty && !$0.text.isEmpty })
        }
        precondition(english.prefix(6).map(\.label) == ["Trouble breathing", "Suction", "Pain", "Call my nurse", "Yes", "No"])
        precondition(spanish.prefix(6).map(\.label) == ["Me cuesta respirar", "Aspiración", "Dolor", "Llamar a enfermería", "Sí", "No"])
        precondition(english[7].label == "I understand" && english[7].text == "I understand you.")
        precondition(spanish[7].label == "Entiendo" && spanish[7].text == "Le entiendo.")
        // "Can't speak" left the pack, but boards saved with it still decode.
        precondition(!symbols.contains(.cantSpeak))
        precondition(PhraseSymbol(rawValue: "cantSpeak") == .cantSpeak && PhraseSymbol.cantSpeak.systemImage != nil)
        precondition(!(english + spanish).contains { $0.text.contains("can't speak") || $0.text.contains("puedo hablar") })
        func labels(_ pack: [HospitalBoard.Entry], _ wanted: [PhraseSymbol]) -> [String] {
            wanted.map { symbol in pack.first { $0.symbol == symbol }!.label }
        }
        let added: [PhraseSymbol] = [.numbers, .sleep, .hungry, .walk, .lightsOn, .lightsOff, .tv, .tvOff, .music]
        precondition(labels(english, added) == ["Numbers", "Sleep", "Food", "Walk", "Lights on", "Lights off", "TV on", "TV off", "Music"])
        precondition(labels(spanish, added) == ["Números", "Dormir", "Comida", "Caminar", "Prender la luz", "Apagar la luz", "Prender la tele", "Apagar la tele", "Música"])
        // Conversation repair, suggested by a clinician.
        let repair: [PhraseSymbol] = [.wait, .bePatient, .didntMean]
        precondition(repair.map { symbol in english.first { $0.symbol == symbol }!.text } == [
            "Wait, please.", "Please be patient with me.", "I didn't mean to say that."
        ])
        precondition(repair.map { symbol in spanish.first { $0.symbol == symbol }!.text } == [
            "Espere, por favor.", "Por favor, téngame paciencia.", "No quise decir eso."
        ])
        // Food, TV on and Music say what the English starter board already says,
        // so a board that has those cards does not get a second copy.
        precondition(english.first { $0.symbol == .hungry }?.text == "I'm hungry")
        precondition(english.first { $0.symbol == .tv }?.text == "Can you turn on the TV?")
        precondition(english.first { $0.symbol == .music }?.text == "Can you put some music on?")
        // Every picture is either an SF Symbol or drawn by PhraseGlyph, never both.
        let drawn: Set<PhraseSymbol> = [.yes, .no, .pain, .water, .bathroom, .cold, .tv, .music, .love,
                                        .suction, .reposition, .nausea, .dizzy]
        precondition(symbols.allSatisfy { ($0.systemImage == nil) == drawn.contains($0) })
        let systemImages = symbols.compactMap(\.systemImage)
        precondition(Set(systemImages).count == systemImages.count)
        precondition(PhraseSymbol.suction.systemImage == nil)

        // Pain scale and number grid.
        precondition(HospitalBoard.scaleRange == 1...10)
        precondition(HospitalBoard.painReport(7, language: "en") == "My pain is 7 out of 10.")
        precondition(HospitalBoard.painReport(7, language: "es") == "Mi dolor es un 7 de 10.")
        precondition(HospitalBoard.painReport(0, language: "en") == "My pain is 1 out of 10.")
        precondition(HospitalBoard.painReport(11, language: "es") == "Mi dolor es un 10 de 10.")
        precondition(HospitalBoard.scale(for: .pain) == .pain && HospitalBoard.scale(for: .numbers) == .numbers)
        precondition(HospitalBoard.scale(for: .painWorse) == nil && HospitalBoard.scale(for: .custom) == nil)

        precondition(PhraseSymbol(rawValue: "hungry") == .hungry)
        for raw in ["yes", "no", "water", "bathroom", "pain", "cold", "blanket",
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
            "I need suction.", "Yes", "NO!", "No", "My first card", "Another card", "Personal addition"
        ])
        precondition(HospitalBoard.prioritized(["Yes", "Personal", " ¡Sí! "], for: "es", text: \.self) == [
            " ¡Sí! ", "Yes", "Personal"
        ])

        // A board that already holds the v1.0 pack. "Add hospital phrases"
        // appends only what is missing; nothing saved is rewritten or dropped.
        let oldEnglish = [
            "Yes", "No", "I'm having trouble breathing.", "I need suction.", "I am in pain, please help",
            "Please call my nurse.", "I can't speak, but I understand you.", "Please help me change positions.",
            "I'm not sure.", "The pain is getting worse.", "I'd like to point to where it hurts.",
            "Please call my family.", "I'd like some water, please", "My mouth is dry.", "I need to use the bathroom",
            "I'm feeling hot.", "I'm feeling cold", "I feel nauseated.", "I feel dizzy.", "I'm scared.",
            "I need to rest.", "What's happening?", "Please speak more slowly.", "I don't understand.",
            "Could you say that again, please?", "Thank you.", "I love you"
        ]
        let saved = Set(oldEnglish.map(BoardPhraseText.key))
        let missing = english.filter { !saved.contains(BoardPhraseText.key($0.text)) }
        precondition(missing.map(\.label) == [
            "I understand", "Numbers", "Sleep", "Food", "Walk", "Lights on", "Lights off", "TV on", "TV off", "Music",
            "Wait", "Be patient", "Didn't mean that"
        ])
        // "Put hospital phrases first" is the one explicit reorder. The retired
        // card keeps its wording and follows the pack with other personal cards.
        let upgraded = HospitalBoard.prioritized(oldEnglish + ["My own card"] + missing.map(\.text), for: "en", text: \.self)
        precondition(upgraded.prefix(8) == [
            "I'm having trouble breathing.", "I need suction.", "I am in pain, please help", "Please call my nurse.",
            "Yes", "No", "Please help me change positions.", "I understand you."
        ])
        precondition(upgraded.suffix(2) == ["I can't speak, but I understand you.", "My own card"])
        precondition(upgraded.count == oldEnglish.count + 1 + missing.count)
        print("Hospital board and quick setup smoke tests passed")
    }
}
