import AppKit
import Foundation
import Testing
@testable import Nen

struct DesignTokensTests {
    /// The palette must match the Paper file "Nen · Midnight".
    @Test(arguments: [
        (NenPalette.bg, 0xFFFFFF),
        (NenPalette.surface, 0xF5F0E6),
        (NenPalette.sheet, 0xFCFBF7),
        (NenPalette.border, 0xE6E6E6),
        (NenPalette.borderStrong, 0xDADADA),
        (NenPalette.text, 0x161616),
        (NenPalette.textMuted, 0x566377),
        (NenPalette.textSubtle, 0xA3A3A3),
        (NenPalette.brand, 0x12233C),
        (NenPalette.onDark, 0xFFFFFF),
        (NenPalette.accent, 0xD8402A),
    ] as [(ColorToken, UInt32)])
    func paletteMatchesPaper(token: ColorToken, hex: UInt32) {
        #expect(token.value == hex)
    }

    @Test func colorsResolveToTheirTokenValue() {
        for token in NenPalette.all {
            #expect(srgb(token.nsColor) == token.value, "\(token.name)")
        }
    }

    @Test func spacingScaleMatchesPaper() {
        let scale = [NenSpacing.s1, NenSpacing.s2, NenSpacing.s3, NenSpacing.s4, NenSpacing.s5, NenSpacing.s6, NenSpacing.s7, NenSpacing.s8, NenSpacing.s9]
        #expect(scale == [4, 8, 12, 16, 24, 32, 48, 56, 80])
    }

    @Test func radiiMatchPaper() {
        #expect(NenRadius.sm == 6)
        #expect(NenRadius.md == 10)
        #expect(NenRadius.lg == 12)
    }

    @Test func controlHeights() {
        #expect(NenControlSize.regular.height == 36)
        #expect(NenControlSize.small.height == 28)
    }

    @Test func bundledFontsRegisterAndResolve() {
        #expect(NenFonts.register().isEmpty)
        for weight in NenFontWeight.allCases {
            let font = NSFont(name: NenFonts.postScriptName(weight: weight), size: NenTextSize.sm)
            #expect(font?.familyName == NenFonts.sansFamily)
        }
        let display = NSFont(name: NenFonts.displayPostScriptName, size: NenTextSize.display)
        #expect(display?.familyName == NenFonts.displayFamily)
    }

    @Test func textStylesUseTheRightFamilies() {
        #expect(NenTextStyle.display.nsFont.familyName == NenFonts.displayFamily)
        #expect(NenTextStyle.title.nsFont.familyName == NenFonts.displayFamily)
        #expect(NenTextStyle.sm.nsFont.familyName == NenFonts.sansFamily)
        #expect(NenTextStyle.display.trackingPoints == NenTracking.tight * NenTextSize.display)
    }

    private func srgb(_ color: NSColor) -> UInt32? {
        guard let color = color.usingColorSpace(.sRGB) else { return nil }
        let r = UInt32((color.redComponent * 255).rounded())
        let g = UInt32((color.greenComponent * 255).rounded())
        let b = UInt32((color.blueComponent * 255).rounded())
        return (r << 16) | (g << 8) | b
    }
}

/// Views must use tokens, never raw hex codes or point sizes.
struct NoRawValuesInViewsTests {
    @Test func componentsUseOnlyTokens() throws {
        let componentsDir = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Nen/Design/Components")
        let files = try FileManager.default.contentsOfDirectory(at: componentsDir, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "swift" }
        #expect(!files.isEmpty)

        // A hex literal, or a number passed to a layout or font call.
        let raw = try Regex(#"0x[0-9A-Fa-f]{6}|#[0-9A-Fa-f]{6}|(padding|spacing|width|height|size|cornerRadius|lineWidth|opacity)\s*:?\s*\(?\s*[0-9]+(\.[0-9]+)?\b"#)
        for file in files {
            let source = try String(contentsOf: file, encoding: .utf8)
            for (number, line) in source.split(separator: "\n", omittingEmptySubsequences: false).enumerated() where line.contains(raw) {
                Issue.record("Raw value in \(file.lastPathComponent):\(number + 1): \(line.trimmingCharacters(in: .whitespaces))")
            }
        }
    }

    @Test func interfaceTextHasNoSeparatorCharacters() throws {
        let designDir = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Nen/Design")
        let enumerator = try #require(FileManager.default.enumerator(at: designDir, includingPropertiesForKeys: nil))
        let literal = try Regex(#""[^"]*[·•|—][^"]*""#)
        for case let file as URL in enumerator where file.pathExtension == "swift" {
            let source = try String(contentsOf: file, encoding: .utf8)
            for line in source.split(separator: "\n") where !line.trimmingCharacters(in: .whitespaces).hasPrefix("//") && line.contains(literal) {
                Issue.record("Separator in \(file.lastPathComponent): \(line.trimmingCharacters(in: .whitespaces))")
            }
        }
    }
}
