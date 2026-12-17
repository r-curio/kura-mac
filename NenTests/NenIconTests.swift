import AppKit
import Foundation
import Testing
@testable import Nen

struct NenIconTests {
    @Test(arguments: NenIconName.allCases) func everyIconIsInTheApp(_ name: NenIconName) throws {
        let image = try #require(NSImage(named: name.rawValue))
        #expect(image.size == NSSize(width: 24, height: 24))
        #expect(image.isTemplate)
    }

    @Test func sidebarsUseOrigami() {
        for page in SettingsPage.allCases { #expect(page.icon.isOrigami) }
        #expect(SpaceIcon.standard.isOrigami)
    }

    @Test func theLicenceIsInTheApp() throws {
        let url = try #require(Bundle.main.url(forResource: "MingCute", withExtension: "txt"))
        #expect(try String(contentsOf: url, encoding: .utf8).contains("Apache License"))
    }

    /// Every icon comes from Origami or MingCute, so nothing falls back to SF Symbols.
    @Test func noSFSymbols() throws {
        let root = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appending(path: "Nen")
        let files = try #require(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil))
        for case let file as URL in files where file.pathExtension == "swift" {
            let source = try String(contentsOf: file, encoding: .utf8)
            #expect(!source.contains("systemName:") && !source.contains("systemImage:") && !source.contains("systemSymbolName"), "\(file.lastPathComponent)")
        }
    }
}
