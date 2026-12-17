import Foundation

/// Sizes from the Paper page "Settings variants".
enum SettingsMetrics {
    static let columnWidth = NenSpacing.s9 * 10
    static let sectionGap = NenSpacing.s6 + NenSpacing.s2
    static let rowHeight = NenSpacing.s8 + NenSpacing.s4
    static let rowPadding = NenSpacing.s4 + NenSpacing.s1
    static let toolbarHeight = NenSpacing.s8
    static let toolbarPadding = NenSpacing.s4 + NenSpacing.s1
    static let searchWidth = NenSpacing.s9 * 3
    /// What the search field shrinks to in a small window.
    static let minSearchWidth = NenSpacing.s9 * 1.5
    /// Narrower than this, ⌘F would cover the words.
    static let searchHintWidth = NenSpacing.s9 * 2.25
    static let searchGap = NenSpacing.s1 * 1.5
}
