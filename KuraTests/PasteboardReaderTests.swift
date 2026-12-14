import AppKit
import Testing
import UniformTypeIdentifiers
@testable import Kura

/// Reads real pasteboards set up the way browsers and Finder fill them.
@MainActor
struct PasteboardReaderTests {
    private func withPasteboard(_ body: (NSPasteboard) throws -> Void) rethrows {
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("KuraTests-\(UUID().uuidString)"))
        defer { pasteboard.releaseGlobally() }
        pasteboard.clearContents()
        try body(pasteboard)
    }

    private func pngData() throws -> Data {
        let image = NSImage(size: NSSize(width: 4, height: 2), flipped: false) { rect in
            NSColor.orange.setFill()
            rect.fill()
            return true
        }
        let tiff = try #require(image.tiffRepresentation)
        return try #require(NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]))
    }

    @Test func browserPictureCopyKeepsTheAddressAndPrefersPNG() throws {
        try withPasteboard { pasteboard in
            let png = try pngData()
            let tiff = try #require(NSImage(data: png)?.tiffRepresentation)
            pasteboard.declareTypes([.URL, .tiff, .png], owner: nil)
            pasteboard.setString("https://example.com/poster.png", forType: .URL)
            pasteboard.setData(tiff, forType: .tiff)
            pasteboard.setData(png, forType: .png)

            #expect(PasteboardReader.canRead(pasteboard))
            let contents = PasteboardReader.read(pasteboard)
            #expect(contents.webURL == URL(string: "https://example.com/poster.png"))
            #expect(contents.image == DroppedImage(data: png, type: .png))
            #expect(contents.files.isEmpty)

            let plan = PasteboardImport.plan(for: contents, destination: .inbox, sourceApp: nil, ownBundleID: nil)
            #expect(plan.candidates.first?.item.type == .image)
            #expect(plan.candidates.first?.item.source.url == URL(string: "https://example.com/poster.png"))
        }
    }

    @Test func tiffOnlyPicturesAreKeptAsPNG() throws {
        try withPasteboard { pasteboard in
            let tiff = try #require(NSImage(data: try pngData())?.tiffRepresentation)
            pasteboard.setData(tiff, forType: .tiff)
            let image = try #require(PasteboardReader.read(pasteboard).image)
            #expect(image.type == .png)
            #expect(NSImage(data: image.data)?.size == NSSize(width: 4, height: 2))
        }
    }

    @Test func finderFilesAreReadWithTheirSize() throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "Kura-\(UUID().uuidString).png")
        let png = try pngData()
        try png.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        try withPasteboard { pasteboard in
            pasteboard.writeObjects([url as NSURL])
            let contents = PasteboardReader.read(pasteboard)
            #expect(contents.files.map(\.url.standardizedFileURL) == [url.standardizedFileURL])
            #expect(contents.files.first?.byteCount == Int64(png.count))
            #expect(contents.files.first?.isPromised == false)
            #expect(contents.webURL == nil)
        }
    }

    @Test func linksAndTheirTitlesAreRead() {
        withPasteboard { pasteboard in
            pasteboard.declareTypes([.URL, NSPasteboard.PasteboardType("public.url-name"), .string], owner: nil)
            pasteboard.setString("https://example.com/article", forType: .URL)
            pasteboard.setString("A calm article", forType: NSPasteboard.PasteboardType("public.url-name"))
            pasteboard.setString("https://example.com/article", forType: .string)
            let contents = PasteboardReader.read(pasteboard)
            #expect(contents.webURL == URL(string: "https://example.com/article"))
            #expect(contents.webURLTitle == "A calm article")
        }
    }

    @Test func plainTextIsRead() {
        withPasteboard { pasteboard in
            pasteboard.setString("A note to self", forType: .string)
            #expect(PasteboardReader.canRead(pasteboard))
            #expect(PasteboardReader.read(pasteboard).text == "A note to self")
        }
    }

    @Test func otherContentIsNotAccepted() {
        withPasteboard { pasteboard in
            pasteboard.setData(Data([1]), forType: NSPasteboard.PasteboardType("com.example.private"))
            #expect(!PasteboardReader.canRead(pasteboard))
        }
    }
}
