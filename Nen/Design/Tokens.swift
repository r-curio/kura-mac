import AppKit
import SwiftUI

// Nen's design tokens. Every value comes from the Paper files "Nen · Design exploration" and
// "Nen · Midnight", which wins where they differ. The window's colours are in `NenTheme`.
// Views use these names and never raw hex codes or point sizes, so a change here
// changes the whole app. Names follow the Paper CSS variables (`--color-surface` → `NenColor.surface`).

// MARK: - Colour

/// One colour token.
struct ColorToken: Sendable, Equatable {
    let name: String
    let value: UInt32
    var opacity: Double = 1

    var color: Color { Color(nsColor: nsColor) }
    var nsColor: NSColor { NSColor(rgb: value).withAlphaComponent(opacity) }
}

extension NSColor {
    convenience init(rgb: UInt32) {
        self.init(
            srgbRed: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}

/// The palette: the Paper colour tokens. The interface stays neutral; saved content carries the colour.
enum NenPalette {
    static let bg = ColorToken(name: "bg", value: 0xFFFFFF)
    /// Warm paper: note cards, tag chips and hovered controls.
    static let surface = ColorToken(name: "surface", value: 0xF5F0E6)
    /// The sheet inside the window, which holds the content in every theme.
    static let sheet = ColorToken(name: "sheet", value: 0xFCFBF7)
    static let border = ColorToken(name: "border", value: 0xE6E6E6)
    /// The hairline around grouped buttons and the search field on the sheet.
    static let ring = ColorToken(name: "ring", value: 0x12233C, opacity: 0.1)
    /// Icons of buttons that are off.
    static let iconOff = ColorToken(name: "icon-off", value: 0xA9B4C4)
    static let borderStrong = ColorToken(name: "border-strong", value: 0xDADADA)
    static let text = ColorToken(name: "text", value: 0x161616)
    static let textMuted = ColorToken(name: "text-muted", value: 0x566377)
    static let textSubtle = ColorToken(name: "text-subtle", value: 0xA3A3A3)
    /// Indigo: view titles, icons on the sheet, focus and selection, in every theme.
    /// Reading text stays `text`, and solid fills take the theme's `fill`.
    static let brand = ColorToken(name: "brand", value: 0x12233C)
    /// Text and icons on `brand`, or on a theme's `fill` (the selection bar, the one primary action).
    static let onDark = ColorToken(name: "on-dark", value: 0xFFFFFF)
    /// Vermilion, the sun in the logo, means only "unread / unsorted". A small dot, never text,
    /// a large fill or an error.
    static let accent = ColorToken(name: "accent", value: 0xD8402A)
    /// The slider's track, and its filled part while it is off.
    static let track = ColorToken(name: "track", value: 0xCDD3DC)
    static let trackOff = ColorToken(name: "track-off", value: 0xE8E6E0)
    /// Highlighter yellow behind the lines of a saved highlight. Only there, so a highlight reads as one.
    static let marker = ColorToken(name: "marker", value: 0xF8E7A4)

    static let all: [ColorToken] = [
        bg, sheet, surface, border, ring, iconOff, borderStrong, text, textMuted, textSubtle, brand, onDark, accent,
        track, trackOff, marker,
    ]
}

enum NenColor {
    static let bg = NenPalette.bg.color
    static let surface = NenPalette.surface.color
    static let sheet = NenPalette.sheet.color
    static let border = NenPalette.border.color
    static let ring = NenPalette.ring.color
    static let iconOff = NenPalette.iconOff.color
    static let borderStrong = NenPalette.borderStrong.color
    static let text = NenPalette.text.color
    static let textMuted = NenPalette.textMuted.color
    static let textSubtle = NenPalette.textSubtle.color
    static let brand = NenPalette.brand.color
    static let onDark = NenPalette.onDark.color
    static let accent = NenPalette.accent.color
    static let track = NenPalette.track.color
    static let trackOff = NenPalette.trackOff.color
    static let marker = NenPalette.marker.color
}

// MARK: - Spacing, radius, size

enum NenSpacing {
    static let s1: CGFloat = 4
    static let s2: CGFloat = 8
    static let s3: CGFloat = 12
    static let s4: CGFloat = 16
    static let s5: CGFloat = 24
    static let s6: CGFloat = 32
    static let s7: CGFloat = 48
    static let s8: CGFloat = 56
    static let s9: CGFloat = 80
}

enum NenRadius {
    /// Anything you can click: buttons, fields, sidebar rows, tag chips, icon buttons.
    static let sm: CGFloat = 6
    /// Containers: cards, sheets, the selection bar, saved images, text boxes.
    static let md: CGFloat = 10
    /// The sheet inside the window.
    static let lg: CGFloat = 12
}

enum NenContainer {
    static let sm: CGFloat = 420
    static let md: CGFloat = 720
    static let lg: CGFloat = 1000
}

enum NenStroke {
    /// The single hairline used for outlines.
    static let hairline: CGFloat = 1
    /// The ring around a selected card, and the white edge around marks on pictures.
    static let ring: CGFloat = 2
    /// The slider's thumb.
    static let thumb: CGFloat = 1.5
}

enum NenOpacity {
    static let full: Double = 1
    static let muted: Double = 0.6
    /// A setting that isn't built yet, or waits on another one.
    static let unavailable: Double = 0.42
    /// The light wash on dark fills (`color-mix(--color-on-dark 12%)` in Paper).
    static let wash: Double = 0.12
}

enum NenIconSize {
    static let regular: CGFloat = 20
    /// Icons of nested Spaces.
    static let nested: CGFloat = 18
    static let small: CGFloat = 14
    static let menuArrow: CGFloat = 16
}

enum NenMotion {
    static let quick = 0.15
}

enum NenSliderSize {
    static let width: CGFloat = 132
    static let track: CGFloat = 3
    static let thumb: CGFloat = 16
}

// MARK: - Type

enum NenTextSize {
    static let xs: CGFloat = 12
    /// Shortcuts written beside what they do, such as ⌘F.
    static let key: CGFloat = 13
    static let sm: CGFloat = 14
    static let base: CGFloat = 15
    /// The heading above a group of settings.
    static let heading: CGFloat = 16
    static let lg: CGFloat = 17
    /// The words of a saved quote, in the display font.
    static let quote: CGFloat = 19
    static let title: CGFloat = 22
    static let display: CGFloat = 56
    /// The 念 at the foot of the sidebar.
    static let stamp: CGFloat = 208
}

enum NenLeading {
    static let sm: CGFloat = 20
    static let base: CGFloat = 24
    static let heading: CGFloat = 24
    static let lg: CGFloat = 26
    static let quote: CGFloat = 28
    static let title: CGFloat = 32
    static let display: CGFloat = 66
}

enum NenTracking {
    /// Em values; multiply by the font size for SwiftUI's point-based tracking.
    static let tight: CGFloat = -0.02
    static let normal: CGFloat = 0
}

enum NenFontWeight: Sendable, CaseIterable {
    case regular, medium, semibold
}

/// A complete text style: family, size, line height, tracking and weight.
struct NenTextStyle: Sendable, Equatable {
    enum Family: Sendable { case display, sans }

    let family: Family
    let size: CGFloat
    let leading: CGFloat
    let tracking: CGFloat
    let weight: NenFontWeight

    func weight(_ weight: NenFontWeight) -> NenTextStyle {
        NenTextStyle(family: family, size: size, leading: leading, tracking: tracking, weight: weight)
    }

    var font: Font {
        switch family {
        case .display: NenFonts.display(size: size)
        case .sans: NenFonts.sans(size: size, weight: weight)
        }
    }

    var nsFont: NSFont {
        switch family {
        case .display: NenFonts.nsDisplay(size: size)
        case .sans: NenFonts.nsSans(size: size, weight: weight)
        }
    }

    /// Tracking in points for SwiftUI.
    var trackingPoints: CGFloat { tracking * size }

    /// Extra space between lines so lines sit `leading` apart.
    var lineSpacing: CGFloat { max(0, leading - nsFont.nenLineHeight) }

    /// Display headlines: Zen Old Mincho, only for big moments.
    static let display = NenTextStyle(family: .display, size: NenTextSize.display, leading: NenLeading.display, tracking: NenTracking.tight, weight: .regular)
    /// View titles.
    static let title = NenTextStyle(family: .display, size: NenTextSize.title, leading: NenLeading.title, tracking: NenTracking.normal, weight: .regular)
    /// A saved quote on its card: Zen Old Mincho, so quotes read apart from highlights and notes.
    static let quote = NenTextStyle(family: .display, size: NenTextSize.quote, leading: NenLeading.quote, tracking: NenTracking.normal, weight: .regular)
    /// A saved highlight in the detail view.
    static let titleSans = NenTextStyle(family: .sans, size: NenTextSize.title, leading: NenLeading.title, tracking: NenTracking.normal, weight: .regular)
    static let lg = NenTextStyle(family: .sans, size: NenTextSize.lg, leading: NenLeading.lg, tracking: NenTracking.normal, weight: .regular)
    static let heading = NenTextStyle(family: .sans, size: NenTextSize.heading, leading: NenLeading.heading, tracking: NenTracking.normal, weight: .semibold)
    static let base = NenTextStyle(family: .sans, size: NenTextSize.base, leading: NenLeading.base, tracking: NenTracking.normal, weight: .regular)
    /// Interface text: controls, rows, labels.
    static let sm = NenTextStyle(family: .sans, size: NenTextSize.sm, leading: NenLeading.sm, tracking: NenTracking.normal, weight: .regular)
    static let key = NenTextStyle(family: .sans, size: NenTextSize.key, leading: NenLeading.sm, tracking: NenTracking.normal, weight: .regular)
    static let xs = NenTextStyle(family: .sans, size: NenTextSize.xs, leading: NenLeading.sm, tracking: NenTracking.normal, weight: .regular)
}

extension NSFont {
    /// The height SwiftUI gives a line, which rounds each part by itself.
    var nenLineHeight: CGFloat { ascender.rounded() - descender.rounded() + leading.rounded() }
}

extension View {
    /// Applies a Nen text style: font, tracking and line height.
    func nenText(_ style: NenTextStyle) -> some View {
        font(style.font)
            .tracking(style.trackingPoints)
            .lineSpacing(style.lineSpacing)
    }
}

// MARK: - Controls

/// Inside a sidebar row.
enum NenRowSpacing {
    static let leading: CGFloat = 10
    static let trailing: CGFloat = NenSpacing.s3
    static let gap: CGFloat = 10
    static let nestedGap: CGFloat = NenSpacing.s2
    /// How far nested rows sit in, and the line beside them.
    static let nestedIndent: CGFloat = 30
    static let nestedLine: CGFloat = 19
}

/// A button in a `NenButtonGroup`.
enum NenGroupSize {
    static let onSheet = CGSize(width: 36, height: 32)
    static let onWindow = CGSize(width: 32, height: 28)
}

enum NenSwitchSize {
    static let track = CGSize(width: 40, height: 24)
    static let knob: CGFloat = 20
}

/// One key of a shortcut, on the sheet.
enum NenKeyCapSize {
    static let side: CGFloat = 32
}

/// Controls come in two heights: regular (36) and small (28).
enum NenControlSize: Sendable, CaseIterable {
    case regular, small

    var verticalPadding: CGFloat {
        switch self {
        case .regular: NenSpacing.s2
        case .small: NenSpacing.s1
        }
    }

    var horizontalPadding: CGFloat {
        switch self {
        case .regular: NenSpacing.s4
        case .small: NenSpacing.s3
        }
    }

    var textStyle: NenTextStyle { .sm }

    var height: CGFloat { textStyle.leading + verticalPadding * 2 }

    var iconSize: CGFloat { NenIconSize.regular }
}
