import Foundation

/// Run twice in a resource bundle so this exercises Foundation's real language
/// selection and interpolation, rather than a test-only translation lookup.
@main
struct SpanishLocalizationSmoke {
    static func main() {
        let spanish = CommandLine.arguments.contains("--spanish")
        precondition(AppLanguage.isSpanish == spanish)
        precondition(String(localized: "Speak") == (spanish ? "Hablar" : "Speak"))
        precondition(String(localized: "EchoVoice") == "EchoVoice")
        precondition(String(localized: "Call %@", defaultValue: "Call \(String("Ana"))") == (spanish ? "Llamar a Ana" : "Call Ana"))
        precondition(PhraseMood.allCases.map(\.title) == (spanish
            ? ["Alegre", "Con molestia", "Con calma", "Urgente"]
            : ["Happy", "Annoyed", "Calm", "Urgent"]))
        precondition(PhraseMood.happy.playTitle == (spanish ? "Reproducir toma: Alegre" : "Play take: Happy"))
        let moodTitle = PhraseMood.urgent.title
        precondition(String(localized: "Deleted take: \(moodTitle)") == (spanish
            ? "Toma eliminada: Urgente" : "Deleted take: Urgent"))
        precondition(String(localized: "Put hospital phrases first") == (spanish
            ? "Poner primero las frases para el hospital" : "Put hospital phrases first"))
        precondition(String(localized: "Student-made starter phrases. Not reviewed by a clinician yet. Keep using the nurse call button.") == (spanish
            ? "Frases iniciales creadas por estudiantes. Aún no las ha revisado un profesional de la salud. Sigue usando el botón para llamar al personal de enfermería."
            : "Student-made starter phrases. Not reviewed by a clinician yet. Keep using the nurse call button."))
        // Both board languages are available independently of the UI language.
        let spanishPack = HospitalBoard.phrases(for: "es")
        precondition(spanishPack.first { $0.symbol == .notSure }?.text == "No sé.")
        precondition(spanishPack.first { $0.symbol == .dontUnderstand }?.label == "No entiendo")
        precondition(HospitalBoard.phrases(for: "en").first?.text == "I'm having trouble breathing.")
        // "I understand" is also a Build word ("entiendo"); the card has its own label.
        precondition(spanishPack.first { $0.symbol == .understand }?.label == "Entiendo")
        precondition(spanishPack.first { $0.symbol == .understand }?.text == "Le entiendo.")
        precondition(spanishPack.first { $0.symbol == .tvOff }?.text == "Por favor, apague la tele.")
        precondition(HospitalBoard.phrases(for: "en").first { $0.symbol == .understand }?.label == "I understand")
        precondition(String(localized: "Bigger") == (spanish ? "Más grande" : "Bigger"))
        precondition(String(localized: "Fewer, bigger buttons: about 4 on each page.") == (spanish
            ? "Menos botones y más grandes: unos 4 por página." : "Fewer, bigger buttons: about 4 on each page."))
        precondition(String(localized: "How much pain?") == (spanish ? "¿Cuánto dolor?" : "How much pain?"))
        precondition(String(localized: "1 is a little. 10 is the worst.") == (spanish
            ? "1 es poco. 10 es el peor." : "1 is a little. 10 is the worst."))
        precondition(String(localized: "Numbers") == (spanish ? "Números" : "Numbers"))
        let setup = QuickSetup.Form(people: "el Dr. Ruiz", topics: "el ajedrez")
        precondition(QuickSetup.suggestions(from: setup, language: "es").map(\.text) == [
            "¿Puede llamar al Dr. Ruiz, por favor?", "Me gustaría ver al Dr. Ruiz.", "¿Podemos hablar del ajedrez?"
        ])
        precondition(QuickSetup.suggestions(from: .init(people: "Ana"), language: "en").map(\.label) == ["Call Ana", "See Ana"])
        precondition(AACVocabulary.coreWords.contains(spanish ? "yo" : "I"))
        precondition(AACVocabulary.coreWords.contains(spanish ? "sí" : "yes"))
        let vocabulary = Set(AACVocabulary.categories.flatMap(\.words))
        precondition(vocabulary.isSuperset(of: WordSymbol.words.keys))
        precondition(WordSymbol.words[spanish ? "sí" : "yes"] == "checkmark.circle")
        precondition(WordSymbol.words[spanish ? "más" : "more"] == "plus.circle")
        precondition(WordSymbol.words["no"] == "xmark.circle")
        precondition(WordSymbol.words[spanish ? "pero" : "but"] == nil)
        let food = AACVocabulary.categories.first { $0.id == "food-drinks" }!
        precondition(food.words.contains(spanish ? "tengo sed" : "thirsty"))
        let social = AACVocabulary.categories.first { $0.id == "social-repair" }!
        precondition(social.words.contains(spanish ? "no entiendo" : "I don't understand"))
        let personal = AACVocabulary.personalMessages(
            name: "Ana", dateOfBirth: "", address: "", phone: "", email: "",
            medicalConditions: "", medications: "", allergies: "", emergencyContact: ""
        )
        precondition(personal == [spanish ? "Me llamo Ana." : "My name is Ana."])
        let yes = PartnerReplySuggester.Candidate(id: UUID(), label: spanish ? "Sí" : "Yes", text: spanish ? "Sí" : "Yes")
        let result = PartnerReplySuggester.suggest(heard: spanish ? "¿Quieres agua?" : "Do you want water?", candidates: [yes])
        precondition(result.kind == .yesNo)
        precondition(result.replies.first == .phrase(yes.id))
        precondition(result.replies.contains(.text(spanish ? "No sé bien." : "I'm not sure.")))
        let key = "Speaking rate is %@ words/min (usual pace: %@ words/min)"
        let rate = String(localized: String.LocalizationValue(key))
        precondition(String(format: rate, "60", "90") == (spanish
            ? "La velocidad es de 60 palabras/min (tu ritmo habitual: 90 palabras/min)"
            : "Speaking rate is 60 words/min (usual pace: 90 words/min)"))
        let core = Set(AACVocabulary.coreWords)
        print("\(spanish ? "Spanish" : "English") bundled localization smoke tests passed")
        print("Build symbols: \(WordSymbol.words.count)/\(vocabulary.count) unique vocabulary labels, \(core.intersection(WordSymbol.words.keys).count)/\(core.count) core labels")
    }
}
