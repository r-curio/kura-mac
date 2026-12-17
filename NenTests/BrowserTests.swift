import Foundation
import Testing
import UniformTypeIdentifiers
@testable import Nen

/// Saves from the Chrome extension, and what they needed from the library: SVG pictures and notes.
struct BrowserTests {
    private let folder: TemporaryFolder
    private let store: LibraryStore
    private let chrome = FrontmostApp(name: "Google Chrome", bundleID: "com.google.Chrome")

    private static let svg = Data(##"<?xml version="1.0"?><svg xmlns="http://www.w3.org/2000/svg" width="40" height="20"><rect width="40" height="20" fill="#D8402A"/></svg>"##.utf8)

    init() throws {
        folder = try TemporaryFolder()
        store = LibraryStore(rootURL: folder.url.appending(path: "Library", directoryHint: .isDirectory))
    }

    private func picture(_ type: UTType = .png, width: Int = 60) throws -> Data {
        let url = folder.url.appending(path: "picture-\(UUID().uuidString)")
        try Fixtures.writeImage(width: width, height: 30, type: type, to: url)
        return try Data(contentsOf: url)
    }

    /// Sends a file in small pieces, as the extension does, and returns the answer.
    private func save(
        _ data: Data, title: String = "Brush study", page: String = "https://example.com/brush", in session: BrowserSession
    ) async -> [String: JSONValue] {
        #expect(await session.reply(to: ["type": "save", "title": .string(title), "pageURL": .string(page)]) == nil)
        for start in stride(from: 0, to: data.count, by: 99) {
            let piece = data[start..<min(start + 99, data.count)]
            #expect(await session.reply(to: ["type": "data", "base64": .string(piece.base64EncodedString())]) == nil)
        }
        return await session.reply(to: ["type": "end"])?.object ?? [:]
    }

    private func session(maxByteCount: Int64 = 100_000_000) -> BrowserSession {
        BrowserSession(store: store, browser: chrome, maxByteCount: maxByteCount)
    }

    // MARK: - Saving

    @Test func anImageIsSavedWholeToTheInbox() async throws {
        let data = try picture()
        let reply = await save(data, title: "  Brush\n study ", in: session())
        #expect(reply["type"] == "saved")
        #expect(reply["title"] == "Brush study")
        #expect(reply["thumbnail"]?.string?.hasPrefix("data:image/jpeg;base64,") == true)

        let item = try #require(try store.allItems().first)
        #expect(reply["id"]?.string == item.id.uuidString)
        #expect(item.type == .image)
        #expect(item.inInbox)
        #expect(item.source == ItemSource(appName: "Google Chrome", bundleID: "com.google.Chrome", url: URL(string: "https://example.com/brush")))
        #expect(item.originalFilename == "original.png")
        #expect(try Data(contentsOf: #require(store.originalURL(for: item))) == data)
    }

    @Test(arguments: [
        (UTType.jpeg, "jpeg", ItemType.image), (.gif, "gif", .gif), (.tiff, "tiff", .image), (.bmp, "bmp", .image), (.heic, "heic", .image),
    ])
    func typesComeFromTheContents(type: UTType, fileExtension: String, itemType: ItemType) async throws {
        #expect(await save(try picture(type), in: session())["type"] == "saved")
        let item = try #require(try store.allItems().first)
        #expect(item.type == itemType)
        #expect(item.originalFilename == "original.\(fileExtension)")
    }

    @Test func anSVGIsSavedWithAPicture() async throws {
        #expect(await save(Self.svg, in: session())["type"] == "saved")
        let item = try #require(try store.allItems().first)
        #expect(item.originalFilename == "original.svg")
        // Nearly the red it was drawn in: the palette is read from a JPEG.
        let colour = try #require(item.palette.first.flatMap { Int($0.dropFirst(), radix: 16) })
        #expect(abs((colour >> 16) - 0xD8) < 6 && abs((colour >> 8 & 0xFF) - 0x40) < 6 && abs((colour & 0xFF) - 0x2A) < 6)
        let size = try #require(Fixtures.pixelSize(of: store.thumbnailURL(for: item.id)))
        #expect(size == (800, 400))
    }

    @Test(arguments: ["1e20", "1e400", "0", "-5", "nan"])
    func anSVGOfAnImpossibleSizeIsStillSaved(size: String) async throws {
        let drawing = Data("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"\(size)\" height=\"\(size)\"><rect width=\"9\" height=\"9\"/></svg>".utf8)
        #expect(await save(drawing, in: session())["type"] == "saved")
        let item = try #require(try store.allItems().first)
        _ = SVGImage.pixelSize(of: try #require(store.originalURL(for: item)))
    }

    @Test(arguments: [
        "<!DOCTYPE html><html><body><svg></svg></body></html>", "<!-- a page --><html><svg></svg></html>",
        "<template><svg viewBox=\"0 0 1 1\"></svg></template>", "just words", "",
        "<!-- a --><html><!-- b --><svg ></svg></html>", "<?xml version=\"1.0\"?><html><?x ?><svg >", "<svgs>",
        String(repeating: "<!-- a -->", count: 400) + "<html>",
    ])
    func anythingElseIsRefused(contents: String) async throws {
        let reply = await save(Data(contents.utf8), in: session())
        #expect(reply == ["type": "failed", "reason": "unsupported"])
        #expect(try store.allItems().isEmpty)
    }

    @Test func aFileOverTheLimitIsRefused() async throws {
        let reply = await save(try picture(), in: session(maxByteCount: 50))
        #expect(reply == ["type": "failed", "reason": "tooLarge"])
        #expect(try store.allItems().isEmpty)
    }

    @Test func onlyWebPagesAreKeptAsTheSource() async throws {
        _ = await save(try picture(), page: "file:///Users/someone/secret.html", in: session())
        #expect(try store.allItems().first?.source.url == nil)
    }

    @Test func savingTheSameFileAgainFindsTheFirst() async throws {
        let data = try picture()
        let first = await save(data, in: session())
        let again = await save(data, title: "Another page", in: session())
        #expect(again["type"] == "duplicate")
        #expect(again["id"] == first["id"])
        #expect(again["title"] == "Brush study")
        #expect(await save(try picture(width: 61), in: session())["type"] == "saved")
        #expect(try store.allItems().count == 2)
    }

    @Test func aFileInTheTrashIsSavedAfresh() async throws {
        let data = try picture()
        _ = await save(data, in: session())
        try store.trash(itemID: #require(try store.allItems().first).id)
        #expect(await save(data, in: session())["type"] == "saved")
    }

    @Test func nonsenseGetsAnAnswer() async {
        for message: JSONValue in ["hello", [:], ["type": "delete"], ["type": "end"], ["type": "note", "id": "x", "text": "y"]] {
            #expect(await session().reply(to: message) == ["type": "failed", "reason": "invalid"])
        }
    }

    @Test func anSVGIsKnownByItsOutermostElement() throws {
        let file = folder.url.appending(path: "drawing.xml")
        let drawing = "\u{FEFF}<?xml version=\"1.0\"?>\n<!-- <html> -->\n<!DOCTYPE\n svg PUBLIC \"-//W3C//DTD SVG 1.1//EN\" \"svg11.dtd\" [<!ENTITY ns \"a[0] b\">\n] >\n<svg width=\"4\" height=\"4\"/>"
        try Data(drawing.utf8).write(to: file)
        let contents = PasteboardReader.prepared(PasteboardContents(files: [DroppedFile(url: file)]))
        let plan = PasteboardImport.plan(for: contents, destination: .inbox, sourceApp: nil, ownBundleID: nil)
        // Named for what it is, or it couldn't be drawn.
        #expect(plan.candidates.first?.original == .file(file, fileExtension: "svg"))

        let packed = folder.url.appending(path: "logo.svgz")
        try Data([0x1F, 0x8B, 8, 0]).write(to: packed)
        let refused = PasteboardReader.prepared(PasteboardContents(files: [DroppedFile(url: packed)]))
        #expect(PasteboardImport.plan(for: refused, destination: .inbox, sourceApp: nil, ownBundleID: nil).refusals == [.unsupported(name: "logo.svgz")])
    }

    // MARK: - Tags and note

    /// The browser saves from its own process, which the app's own lock can't see.
    @Test func anEditWaitsForAnotherProcess() async throws {
        let item = try await store.create(Item(type: .note, text: "Words"))
        // Another opening of the folder is locked out just as another process would be.
        let folder = open(store.rootURL.path, O_RDONLY)
        #expect(flock(folder, LOCK_EX) == 0)
        let store = store
        let edit = Task.detached { try store.edit(itemID: item.id) { $0.tags = ["late"] } }
        try await Task.sleep(for: .milliseconds(200))
        #expect(try store.item(id: item.id).tags.isEmpty)
        close(folder)
        #expect(try await edit.value.tags == ["late"])
    }

    @Test func tagsAndANoteCanBeAdded() async throws {
        try await store.create(Item(type: .note, text: "Older", tags: ["Lettering"]))
        let session = session()
        let id = try #require(await save(try picture(), in: session)["id"])
        #expect(await session.reply(to: ["type": "tags"]) == ["type": "tags", "tags": ["Lettering"]])
        // The library's own spelling is used.
        #expect(await session.reply(to: ["type": "addTag", "id": id, "tag": "#lettering"]) == ["type": "edited", "tags": ["Lettering"]])
        #expect(await session.reply(to: ["type": "addTag", "id": id, "tag": "poster"]) == ["type": "edited", "tags": ["Lettering", "poster"]])
        #expect(await session.reply(to: ["type": "removeTag", "id": id, "tag": "Lettering"]) == ["type": "edited", "tags": ["poster"]])
        _ = await session.reply(to: ["type": "note", "id": id, "text": " Try this weight \n"])

        let item = try store.item(id: #require(id.string.flatMap(UUID.init(uuidString:))))
        #expect(item.tags == ["poster"])
        #expect(item.note == "Try this weight")
        #expect(item.inInbox)
        #expect(await session.reply(to: ["type": "note", "id": id, "text": "Late", "deadline": 1000]) == ["type": "failed", "reason": "library"])
        #expect(try store.item(id: item.id).note == "Try this weight")
        // Changed in the app since, so a late try from the card leaves it alone.
        #expect(await session.reply(to: ["type": "note", "id": id, "text": "Old", "known": [""]]) == ["type": "failed", "reason": "changed"])
        #expect(await session.reply(to: ["type": "note", "id": id, "text": "Newer", "known": ["", "Try this weight"]])?.object?["type"] == "edited")
        _ = await session.reply(to: ["type": "note", "id": id, "text": ""])
        #expect(try store.item(id: item.id).note == nil)
    }

    @Test func notesAreFoundBySearch() async throws {
        let item = try await store.create(Item(type: .image, title: "Poster", note: "for the Kyoto cover"))
        let index = try LibraryIndex(store: store, databaseURL: folder.url.appending(path: "index.sqlite"))
        try index.sync()
        #expect(try index.search("kyoto") == [item.id])
    }

    // MARK: - Connection

    @Test func messagesKeepTheirLengthInFront() throws {
        let pipe = Pipe()
        try BrowserHost.write(["type": "tags", "tags": ["é"]], to: pipe.fileHandleForWriting)
        try pipe.fileHandleForWriting.close()
        let data = try #require(BrowserHost.readMessage(from: pipe.fileHandleForReading))
        #expect(try JSONDecoder().decode(JSONValue.self, from: data) == ["type": "tags", "tags": ["é"]])
        #expect(BrowserHost.readMessage(from: pipe.fileHandleForReading) == nil)
    }

    @Test func chromeIsToldWhereNenIs() throws {
        let chromeFolder = folder.url.appending(path: "Chrome", directoryHint: .isDirectory)
        let file = chromeFolder.appending(path: "NativeMessagingHosts/com.rcurio.nen.json")
        let program = URL(filePath: "/Applications/Nen.app/Contents/MacOS/Nen")
        // Nothing is made for a Mac without Chrome.
        BrowserConnection.register(program: program, chromeFolder: chromeFolder)
        #expect(!FileManager.default.fileExists(atPath: chromeFolder.path))

        try FileManager.default.createDirectory(at: chromeFolder, withIntermediateDirectories: true)
        BrowserConnection.register(program: URL(filePath: "/private/var/folders/x/AppTranslocation/y/Nen"), chromeFolder: chromeFolder)
        #expect(!FileManager.default.fileExists(atPath: file.path))

        BrowserConnection.register(program: program, chromeFolder: chromeFolder)
        let manifest = try JSONDecoder().decode(JSONValue.self, from: Data(contentsOf: file)).object
        #expect(manifest?["path"]?.string == program.path)
        #expect(manifest?["allowed_origins"] == .strings(["chrome-extension://\(BrowserConnection.extensionID)/"]))
    }

    @Test func onlyChromeStartsTheHost() {
        #expect(BrowserConnection.isLaunch(["Nen", BrowserConnection.origin]))
        #expect(!BrowserConnection.isLaunch(["Nen"]))
        #expect(!BrowserConnection.isLaunch(["Nen", "mcp"]))
        #expect(BrowserHost.run(arguments: ["Nen", "chrome-extension://someoneelse/"]) == 1)
    }
}
