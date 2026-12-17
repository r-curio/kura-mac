import AppKit
import Foundation
import Testing
@testable import Nen

struct NenThemeTests {
    @Test(arguments: [
        (.midnight, 0x12233C), (.denim, 0x3A5378), (.aizome, 0x1B4350), (.sumi, 0x1E2127), (.sakura, 0xF0C4CE),
    ] as [(NenTheme, UInt32)])
    func windowColoursMatchPaper(theme: NenTheme, hex: UInt32) {
        #expect(theme.window.value == hex)
    }

    @Test func everyThemeHasEveryToken() {
        let names = NenTheme.midnight.tokens.map(\.name)
        #expect(Set(names).count == names.count)
        for theme in NenTheme.allCases { #expect(theme.tokens.map(\.name) == names) }
    }

    /// WCAG AA: 4.5 for text, 3 for icons and marks. Rows are read plain, hovered and selected;
    /// a selected row shows no muted text.
    @Test(arguments: NenTheme.allCases)
    func everythingOnTheWindowIsReadable(theme: NenTheme) {
        let window = RGB(theme.window)
        for ground in [window, RGB(theme.wash, over: window), RGB(theme.selected, over: window)] {
            #expect(RGB(theme.onWindow).contrast(with: ground) >= 4.5)
            #expect(RGB(theme.onWindowIcon).contrast(with: ground) >= 3)
        }
        for ground in [window, RGB(theme.wash, over: window)] {
            #expect(RGB(theme.onWindowMuted).contrast(with: ground) >= 4.5)
        }
        #expect(RGB(theme.unsorted).contrast(with: window) >= 3)
        for ground in [RGB(theme.wash, over: window), RGB(theme.selected, over: window)] {
            #expect(RGB(theme.unsortedOnWash).contrast(with: ground) >= 3)
        }
        #expect(RGB(NenPalette.onDark).contrast(with: RGB(theme.fill)) >= 4.5)
        for colour in SpaceColour.allCases {
            for ground in [window, RGB(theme.wash, over: window), RGB(theme.selected, over: window)] {
                #expect(RGB(theme.space(colour)).contrast(with: ground) >= 3, "\(colour)")
            }
        }
    }

    @Test func textOnTheSheetIsReadable() {
        for token in [NenPalette.text, NenPalette.textMuted, NenPalette.brand] {
            #expect(RGB(token).contrast(with: RGB(NenPalette.sheet)) >= 4.5, "\(token.name)")
        }
    }

    /// The window keeps its content and takes the new colour and appearance in place.
    @Test @MainActor func openWindowChangesTheme() {
        let window = NSWindow(contentRect: .init(x: 0, y: 0, width: 10, height: 10), styleMask: .titled, backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        for theme in NenTheme.allCases {
            LibraryWindowController.dress(window, in: theme)
            #expect(window.backgroundColor == theme.window.nsColor)
            #expect(window.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == (theme == .sakura ? .aqua : .darkAqua))
        }
    }

    @Test @MainActor func themeIsRememberedAndStartsAtMidnight() throws {
        let name = "NenThemeTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let store = ThemeStore(defaults: defaults)
        #expect(store.theme == .midnight)
        store.theme = .sakura
        #expect(ThemeStore(defaults: defaults).theme == .sakura)
        // A theme from a newer Nen falls back rather than failing.
        defaults.set("tangerine", forKey: ThemeStore.key)
        #expect(ThemeStore(defaults: defaults).theme == .midnight)
    }
}

/// A colour as macOS would show it, for measuring contrast.
private struct RGB {
    var r, g, b: Double

    init(_ token: ColorToken, over ground: RGB? = nil) {
        func channel(_ shift: UInt32, _ under: Double) -> Double {
            Double((token.value >> shift) & 0xFF) / 255 * token.opacity + under * (1 - token.opacity)
        }
        r = channel(16, ground?.r ?? 0)
        g = channel(8, ground?.g ?? 0)
        b = channel(0, ground?.b ?? 0)
    }

    private var luminance: Double {
        func linear(_ c: Double) -> Double { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    }

    func contrast(with other: RGB) -> Double {
        let (high, low) = (max(luminance, other.luminance), min(luminance, other.luminance))
        return (high + 0.05) / (low + 0.05)
    }
}
