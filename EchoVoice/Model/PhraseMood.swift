import Foundation

/// One optional recorded take per mood. The default recording has no mood.
enum PhraseMood: String, CaseIterable, Identifiable {
    case happy, annoyed, calm, urgent

    var id: String { rawValue }

    var title: String {
        switch self {
        case .happy: String(localized: "Happy")
        case .annoyed: String(localized: "Annoyed")
        case .calm: String(localized: "Calm")
        case .urgent: String(localized: "Urgent")
        }
    }

    var playTitle: String {
        String(localized: "Play take: \(title)")
    }
}
