import AppKit
import SwiftUI

// Kura's design tokens. Every value comes from the Paper file "Kura · Design exploration".
// Views use these names and never raw hex codes or point sizes, so a change here
// changes the whole app. Names follow the Paper CSS variables (`--color-surface` → `KuraColor.surface`).

// MARK: - Colour

/// One colour token with a value for light and dark appearance.
struct ColorToken: Sendable, Equatable {
    let name: String
    let light: UInt32
    let dark: UInt32

    var color: Color { Color(nsColor: nsColor) }

    var nsColor: NSColor {
        let light = light
        let dark = dark
        return NSColor(name: NSColor.Name(name)) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return NSColor(rgb: isDark ? dark : light)
        }
    }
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

/// The palette. The interface stays neutral; saved content carries the colour.
///
/// Light values are the Paper tokens. The Paper file has no dark set yet, so the dark
/// values are provisional until they are added there.
enum KuraPalette {
    static let bg = ColorToken(name: "bg", light: 0xFFFFFF, dark: 0x161616)
    static let surface = ColorToken(name: "surface", light: 0xF4F4F2, dark: 0x1F1F1E)
    static let border = ColorToken(name: "border", light: 0xE6E6E6, dark: 0x2A2A2A)
    static let borderStrong = ColorToken(name: "border-strong", light: 0xDADADA, dark: 0x3A3A3A)
    static let text = ColorToken(name: "text", light: 0x161616, dark: 0xF4F4F2)
    static let textMuted = ColorToken(name: "text-muted", light: 0x6E6E6E, dark: 0xA3A3A3)
    static let textSubtle = ColorToken(name: "text-subtle", light: 0xA3A3A3, dark: 0x6E6E6E)
    /// Text and icons on a `text` fill (the one primary action, the selection bar).
    static let onDark = ColorToken(name: "on-dark", light: 0xFFFFFF, dark: 0x161616)
    /// Amber means only "unread / unsorted". A small dot, never text or a large fill.
    static let accent = ColorToken(name: "accent", light: 0xFFB000, dark: 0xFFB000)

    static let all: [ColorToken] = [
        bg, surface, border, borderStrong, text, textMuted, textSubtle, onDark, accent,
    ]
}

enum KuraColor {
    static let bg = KuraPalette.bg.color
    static let surface = KuraPalette.surface.color
    static let border = KuraPalette.border.color
    static let borderStrong = KuraPalette.borderStrong.color
    static let text = KuraPalette.text.color
    static let textMuted = KuraPalette.textMuted.color
    static let textSubtle = KuraPalette.textSubtle.color
    static let onDark = KuraPalette.onDark.color
    static let accent = KuraPalette.accent.color
}

// MARK: - Spacing, radius, size

enum KuraSpacing {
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

enum KuraRadius {
    /// Anything you can click: buttons, fields, sidebar rows, tag chips, icon buttons.
    static let sm: CGFloat = 6
    /// Containers: cards, sheets, the selection bar, saved images, text boxes.
    static let md: CGFloat = 10
    static let lg: CGFloat = 12
}

enum KuraContainer {
    static let sm: CGFloat = 420
    static let md: CGFloat = 720
    static let lg: CGFloat = 1000
}

enum KuraStroke {
    /// The single hairline used for outlines.
    static let hairline: CGFloat = 1
}

enum KuraOpacity {
    static let muted: Double = 0.6
    /// The light wash on dark fills (`color-mix(--color-on-dark 12%)` in Paper).
    static let wash: Double = 0.12
}

enum KuraIconSize {
    static let regular: CGFloat = KuraSpacing.s4
    static let small: CGFloat = KuraSpacing.s3
}

// MARK: - Type

enum KuraTextSize {
    static let xs: CGFloat = 12
    static let sm: CGFloat = 14
    static let base: CGFloat = 15
    static let lg: CGFloat = 17
    static let xl: CGFloat = 24
    static let display: CGFloat = 56
}

enum KuraLeading {
    static let sm: CGFloat = 20
    static let base: CGFloat = 23
    static let lg: CGFloat = 26
    static let display: CGFloat = 66
}

enum KuraTracking {
    /// Em values; multiply by the font size for SwiftUI's point-based tracking.
    static let tight: CGFloat = -0.02
    static let normal: CGFloat = 0
}

enum KuraFontWeight: Sendable, CaseIterable {
    case regular, medium, semibold
}

/// A complete text style: family, size, line height, tracking and weight.
struct KuraTextStyle: Sendable, Equatable {
    enum Family: Sendable { case display, sans }

    let family: Family
    let size: CGFloat
    let leading: CGFloat
    let tracking: CGFloat
    let weight: KuraFontWeight

    func weight(_ weight: KuraFontWeight) -> KuraTextStyle {
        KuraTextStyle(family: family, size: size, leading: leading, tracking: tracking, weight: weight)
    }

    var font: Font {
        switch family {
        case .display: KuraFonts.display(size: size)
        case .sans: KuraFonts.sans(size: size, weight: weight)
        }
    }

    var nsFont: NSFont {
        switch family {
        case .display: KuraFonts.nsDisplay(size: size)
        case .sans: KuraFonts.nsSans(size: size, weight: weight)
        }
    }

    /// Tracking in points for SwiftUI.
    var trackingPoints: CGFloat { tracking * size }

    /// Extra space between lines so lines sit `leading` apart.
    var lineSpacing: CGFloat { max(0, leading - nsFont.kuraLineHeight) }

    /// Display headlines: Zen Old Mincho, only for big moments.
    static let display = KuraTextStyle(family: .display, size: KuraTextSize.display, leading: KuraLeading.display, tracking: KuraTracking.tight, weight: .regular)
    /// View titles.
    static let title = KuraTextStyle(family: .display, size: KuraTextSize.xl, leading: KuraLeading.lg, tracking: KuraTracking.tight, weight: .regular)
    static let lg = KuraTextStyle(family: .sans, size: KuraTextSize.lg, leading: KuraLeading.lg, tracking: KuraTracking.normal, weight: .regular)
    static let base = KuraTextStyle(family: .sans, size: KuraTextSize.base, leading: KuraLeading.base, tracking: KuraTracking.normal, weight: .regular)
    /// Interface text: controls, rows, labels.
    static let sm = KuraTextStyle(family: .sans, size: KuraTextSize.sm, leading: KuraLeading.sm, tracking: KuraTracking.normal, weight: .regular)
    static let xs = KuraTextStyle(family: .sans, size: KuraTextSize.xs, leading: KuraLeading.sm, tracking: KuraTracking.normal, weight: .regular)
}

extension NSFont {
    var kuraLineHeight: CGFloat { ceil(ascender - descender + leading) }
}

extension View {
    /// Applies a Kura text style: font, tracking and line height.
    func kuraText(_ style: KuraTextStyle) -> some View {
        font(style.font)
            .tracking(style.trackingPoints)
            .lineSpacing(style.lineSpacing)
    }
}

// MARK: - Controls

/// Controls come in two heights: regular (36) and small (28).
enum KuraControlSize: Sendable, CaseIterable {
    case regular, small

    var verticalPadding: CGFloat {
        switch self {
        case .regular: KuraSpacing.s2
        case .small: KuraSpacing.s1
        }
    }

    var horizontalPadding: CGFloat {
        switch self {
        case .regular: KuraSpacing.s4
        case .small: KuraSpacing.s3
        }
    }

    var textStyle: KuraTextStyle { .sm }

    var height: CGFloat { textStyle.leading + verticalPadding * 2 }

    var iconSize: CGFloat { KuraIconSize.regular }
}
