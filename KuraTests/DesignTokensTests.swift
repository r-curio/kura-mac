import AppKit
import Foundation
import Testing
@testable import Kura

struct DesignTokensTests {
    /// The light palette must match the Paper file "Kura · Design exploration".
    @Test(arguments: [
        (KuraPalette.bg, 0xFFFFFF),
        (KuraPalette.surface, 0xF4F4F2),
        (KuraPalette.border, 0xE6E6E6),
        (KuraPalette.borderStrong, 0xDADADA),
        (KuraPalette.text, 0x161616),
        (KuraPalette.textMuted, 0x6E6E6E),
        (KuraPalette.textSubtle, 0xA3A3A3),
        (KuraPalette.onDark, 0xFFFFFF),
        (KuraPalette.accent, 0xFFB000),
    ] as [(ColorToken, UInt32)])
    func lightPaletteMatchesPaper(token: ColorToken, hex: UInt32) {
        #expect(token.light == hex)
    }

    @Test func colorsResolvePerAppearance() throws {
        let token = KuraPalette.text
        let light = try resolved(token, .aqua)
        let dark = try resolved(token, .darkAqua)
        #expect(light == token.light)
        #expect(dark == token.dark)
        #expect(light != dark)
    }

    @Test func onDarkContrastsWithTextFillInBothAppearances() {
        #expect(KuraPalette.onDark.light != KuraPalette.text.light)
        #expect(KuraPalette.onDark.dark != KuraPalette.text.dark)
    }

    @Test func spacingScaleMatchesPaper() {
        let scale = [KuraSpacing.s1, KuraSpacing.s2, KuraSpacing.s3, KuraSpacing.s4, KuraSpacing.s5, KuraSpacing.s6, KuraSpacing.s7, KuraSpacing.s8, KuraSpacing.s9]
        #expect(scale == [4, 8, 12, 16, 24, 32, 48, 56, 80])
    }

    @Test func radiiMatchPaper() {
        #expect(KuraRadius.sm == 6)
        #expect(KuraRadius.md == 10)
    }

    @Test func controlHeights() {
        #expect(KuraControlSize.regular.height == 36)
        #expect(KuraControlSize.small.height == 28)
    }

    @Test func bundledFontsRegisterAndResolve() {
        #expect(KuraFonts.register().isEmpty)
        for weight in KuraFontWeight.allCases {
            let font = NSFont(name: KuraFonts.postScriptName(weight: weight), size: KuraTextSize.sm)
            #expect(font?.familyName == KuraFonts.sansFamily)
        }
        let display = NSFont(name: KuraFonts.displayPostScriptName, size: KuraTextSize.display)
        #expect(display?.familyName == KuraFonts.displayFamily)
    }

    @Test func textStylesUseTheRightFamilies() {
        #expect(KuraTextStyle.display.nsFont.familyName == KuraFonts.displayFamily)
        #expect(KuraTextStyle.title.nsFont.familyName == KuraFonts.displayFamily)
        #expect(KuraTextStyle.sm.nsFont.familyName == KuraFonts.sansFamily)
        #expect(KuraTextStyle.display.trackingPoints == KuraTracking.tight * KuraTextSize.display)
    }

    private func resolved(_ token: ColorToken, _ name: NSAppearance.Name) throws -> UInt32 {
        let appearance = try #require(NSAppearance(named: name))
        var rgb: UInt32 = 0
        appearance.performAsCurrentDrawingAppearance {
            if let color = token.nsColor.usingColorSpace(.sRGB) {
                let r = UInt32((color.redComponent * 255).rounded())
                let g = UInt32((color.greenComponent * 255).rounded())
                let b = UInt32((color.blueComponent * 255).rounded())
                rgb = (r << 16) | (g << 8) | b
            }
        }
        return rgb
    }
}

/// Views must use tokens, never raw hex codes or point sizes.
struct NoRawValuesInViewsTests {
    @Test func componentsUseOnlyTokens() throws {
        let componentsDir = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Kura/Design/Components")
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
            .appendingPathComponent("Kura/Design")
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
