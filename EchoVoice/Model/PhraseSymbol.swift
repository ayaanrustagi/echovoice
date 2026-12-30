import Foundation

/// Persisted as a raw string by Phrase. Keep existing values stable.
enum PhraseSymbol: String, Codable, CaseIterable {
    case yes, no, water, bathroom, pain, hungry, cold, blanket
    case sitUp, love, tv, music, custom
    case notSure, painWorse, pointToPain, breathing, suction, reposition
    case callNurse, callFamily, dryMouth, hot, nausea, dizzy, scared, rest
    case whatIsHappening, slowDown, dontUnderstand, sayAgain, thanks, cantSpeak
    case personalName, callPerson, seePerson, personalPlace, conversation, comfort
    case understand, numbers, sleep, walk, lightsOn, lightsOff, tvOff
    case wait, bePatient, didntMean

    /// SF Symbols available at the iOS 17 deployment target. Cases that return
    /// nil are drawn by PhraseGlyph.
    var systemImage: String? {
        switch self {
        case .notSure: return "questionmark.circle"
        case .painWorse: return "chart.line.uptrend.xyaxis"
        case .pointToPain: return "hand.point.up.left"
        case .breathing: return "lungs"
        case .callNurse: return "bell.badge"
        case .callFamily: return "person.2"
        case .dryMouth: return "mouth"
        case .hot: return "thermometer.sun"
        case .scared: return "exclamationmark.triangle"
        case .rest: return "bed.double"
        case .whatIsHappening: return "info.circle"
        case .slowDown: return "tortoise"
        case .dontUnderstand: return "questionmark.bubble"
        case .sayAgain: return "repeat"
        case .thanks: return "hand.thumbsup"
        case .cantSpeak: return "speaker.slash"
        case .personalName: return "person.crop.rectangle"
        case .callPerson: return "phone"
        case .seePerson: return "person.2.fill"
        case .personalPlace: return "mappin.circle"
        case .conversation: return "bubble.left.and.bubble.right"
        case .comfort: return "heart.circle"
        case .understand: return "ear.badge.checkmark"
        case .numbers: return "123.rectangle"
        case .sleep: return "moon.zzz.fill"
        case .walk: return "figure.walk"
        case .lightsOn: return "lightbulb.max.fill"
        case .lightsOff: return "lightbulb.slash"
        case .tvOff: return "tv.slash"
        case .wait: return "hand.raised"
        case .bePatient: return "hourglass"
        case .didntMean: return "arrow.uturn.backward.circle"
        // The bowl drawn for this read as a face; a fork and knife is clearer.
        case .hungry: return "fork.knife"
        case .suction, .reposition, .nausea, .dizzy: return nil
        case .yes, .no, .water, .bathroom, .pain, .cold, .blanket, .sitUp, .love, .tv, .music, .custom:
            return nil
        }
    }
}
