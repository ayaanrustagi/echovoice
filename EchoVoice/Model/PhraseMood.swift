import Foundation

/// One optional recorded take per mood. The default recording has no mood.
enum PhraseMood: String, CaseIterable, Identifiable {
    case happy, annoyed, calm, urgent

    var id: String { rawValue }

    var title: String {
        switch self {
        case .happy: String(localized: "Happy", defaultValue: AppLanguage.isSpanish ? "Alegre" : "Happy")
        case .annoyed: String(localized: "Annoyed", defaultValue: AppLanguage.isSpanish ? "Con molestia" : "Annoyed")
        case .calm: String(localized: "Calm", defaultValue: AppLanguage.isSpanish ? "Con calma" : "Calm")
        case .urgent: String(localized: "Urgent", defaultValue: AppLanguage.isSpanish ? "Urgente" : "Urgent")
        }
    }

    var playTitle: String {
        String(localized: "Play take: %@", defaultValue: AppLanguage.isSpanish ? "Reproducir toma: \(title)" : "Play take: \(title)")
    }
}
