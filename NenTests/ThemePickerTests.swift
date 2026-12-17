import Testing
@testable import Nen

struct ThemePickerTests {
    @Test func arrowsMoveAlongTheRowAndStopAtTheEnds() {
        func move(_ theme: NenTheme, _ key: LibraryKey) -> NenTheme? { ThemePicker.theme(from: theme, toward: key, columns: 5) }
        #expect(move(.midnight, .right) == .denim)
        #expect(move(.sakura, .left) == .sumi)
        #expect(move(.midnight, .left) == nil)
        #expect(move(.sakura, .right) == nil)
        // One row, so these are left for scrolling.
        #expect(move(.aizome, .up) == nil && move(.aizome, .down) == nil)
    }

    @Test func arrowsMoveBetweenRowsInASmallWindow() {
        func move(_ theme: NenTheme, _ key: LibraryKey) -> NenTheme? { ThemePicker.theme(from: theme, toward: key, columns: 3) }
        #expect(move(.midnight, .down) == .sumi)
        #expect(move(.sakura, .up) == .denim)
        #expect(move(.aizome, .right) == .sumi)
        #expect(move(.aizome, .down) == nil)
    }

    @Test func namesWrapBeforeTheyStopFitting() {
        let padding = SettingsMetrics.rowPadding * 2
        #expect(ThemePicker.columns(in: SettingsMetrics.columnWidth - padding) == 5)
        // The narrowest the window goes.
        #expect(ThemePicker.columns(in: NenContainer.sm - NenSpacing.s6 * 2 - padding) == 3)
    }

    /// The ring marks the chosen theme, so it has to show on the white card in every one.
    @Test(arguments: NenTheme.allCases)
    func theRingShowsOnWhite(theme: NenTheme) {
        #expect(RGB(theme.fill).contrast(with: RGB(NenPalette.bg)) >= 3)
    }
}
