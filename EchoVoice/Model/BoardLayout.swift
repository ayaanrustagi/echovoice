import Foundation

/// Matches GridItem.adaptive's column calculation, so paged boards show only
/// the choices that fit the current window rather than a device's screen size.
enum BoardLayout {
    static func columnCount(width: CGFloat, minimum: CGFloat, spacing: CGFloat) -> Int {
        guard width.isFinite, minimum.isFinite, spacing.isFinite,
              width > 0, minimum > 0, spacing >= 0 else { return 1 }
        return max(1, Int((width + spacing) / (minimum + spacing)))
    }

    /// Most rows of phrases on one page. Touch users get every row that fits,
    /// up to five on a phone. Hands-free targets stay on two rows so drift
    /// never turns a phrase into a small target. "Fewer, bigger buttons" keeps
    /// a phone at four choices, whether they sit in two columns or one.
    static func maxPhraseRows(columns: Int, isWide: Bool, isHandsFree: Bool, fewer: Bool) -> Int {
        if isWide { return fewer ? 2 : 6 }
        if isHandsFree { return 2 }
        if fewer { return columns == 1 ? 4 : 2 }
        return 5
    }
}
