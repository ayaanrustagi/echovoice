import Foundation

/// Persisted as a raw string by Phrase. Keep existing values stable.
enum PhraseSymbol: String, Codable, CaseIterable {
    case yes, no, water, bathroom, pain, hungry, cold, blanket
    case sitUp, love, tv, music, custom
    case notSure, painWorse, pointToPain, breathing, suction, reposition
    case callNurse, callFamily, dryMouth, hot, nausea, dizzy, scared, rest
    case whatIsHappening, slowDown, dontUnderstand, sayAgain, thanks, cantSpeak
    case personalName, callPerson, seePerson, personalPlace, conversation, comfort

    /// Legacy cases are drawn by PhraseGlyph.
    var systemImage: String? {
        switch self {
        case .notSure: return "questionmark.circle"
        case .painWorse: return "chart.line.uptrend.xyaxis"
        case .pointToPain: return "hand.point.up.left"
        case .breathing: return "lungs"
        case .suction: return "drop.circle"
        case .reposition: return "arrow.left.and.right"
        case .callNurse: return "bell.badge"
        case .callFamily: return "person.2"
        case .dryMouth: return "mouth"
        case .hot: return "thermometer.sun"
        case .nausea: return "arrow.uturn.up.circle"
        case .dizzy: return "tornado"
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
        case .yes, .no, .water, .bathroom, .pain, .hungry, .cold, .blanket, .sitUp, .love, .tv, .music, .custom:
            return nil
        }
    }
}
