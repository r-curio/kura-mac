import CoreGraphics
import Foundation
import ImageIO
import OSLog
import UniformTypeIdentifiers

/// What the Chrome extension can ask for, and the answers. A file arrives in pieces, because Chrome
/// limits how long one message can be:
///
///     save   title, pageURL     starts a file
///     data   base64             the next piece of it, not answered
///     end                       saved, duplicate or failed
///     tags                      every tag in the library, most used first
///     addTag, removeTag         id, tag: the item's tags after the change
///     note                      id, text: done, unless `known` is given and the note is none of those
///
/// The edits can carry a `deadline` in milliseconds since 1970, after which they aren't made.
actor BrowserSession {
    private let store: LibraryStore
    private let browser: FrontmostApp?
    private let maxByteCount: Int64
    private var incoming: Incoming?

    private static let logger = Logger(subsystem: "com.rcurio.Nen", category: "Browser")
    private static let maxTitleLength = 200
    private static let maxNoteLength = 10_000
    /// Far more than anyone picks from, and keeps the answer well under Chrome's 1 MB limit.
    private static let maxTags = 500
    private static let thumbnailPixelSize = 168

    private struct Incoming {
        var title: String
        var pageURL: URL?
        var folder: URL
        var file: URL
        var handle: FileHandle
        var byteCount: Int64 = 0
        var failure: Failure?
    }

    /// Sent to the extension, which has the words for each.
    private enum Failure: String, Error {
        case unsupported, tooLarge, library, invalid, changed
    }

    init(store: LibraryStore, browser: FrontmostApp?, maxByteCount: Int64 = PasteboardImport.maxByteCount) {
        self.store = store
        self.browser = browser
        self.maxByteCount = maxByteCount
    }

    func reply(to message: JSONValue) async -> JSONValue? {
        let fields = message.object ?? [:]
        do {
            switch fields["type"]?.string {
            case "save":
                try start(fields)
                return nil
            case "data":
                receive(fields)
                return nil
            case "end":
                return try await finish()
            case "tags":
                return ["type": "tags", "tags": .strings(try allTags())]
            case "addTag":
                guard let tag = fields["tag"]?.string.flatMap(Tags.normalised) else { throw Failure.invalid }
                let known = try allTags(limit: .max).first { Tags.matches($0, tag) } ?? tag
                return try edit(fields) { $0.tags = Tags.adding(known, to: $0.tags) }
            case "removeTag":
                guard let tag = fields["tag"]?.string else { throw Failure.invalid }
                return try edit(fields) {
                    let left = Tags.removing(tag, from: $0.tags)
                    $0.tags = left == $0.tags ? Tags.removing(Tags.normalised(tag) ?? tag, from: left) : left
                }
            case "note":
                guard let text = fields["text"]?.string else { throw Failure.invalid }
                let note = Self.note(text)
                let known = fields["known"]?.array.map { $0.map { Self.note($0.string ?? "") } + [note] }
                var wasChanged = false
                let reply = try edit(fields) {
                    // Written in the app since: the newer words stay.
                    wasChanged = known.map { [current = $0.note] in !$0.contains(current) } ?? false
                    if !wasChanged { $0.note = note }
                }
                guard !wasChanged else { throw Failure.changed }
                return reply
            default:
                throw Failure.invalid
            }
        } catch let failure as Failure {
            return Self.failed(failure)
        } catch {
            Self.logger.error("Could not answer the extension: \(error)")
            return Self.failed(.library)
        }
    }

    /// Throws away a file that never finished arriving.
    func close() {
        guard let incoming else { return }
        try? incoming.handle.close()
        try? FileManager.default.removeItem(at: incoming.folder)
        self.incoming = nil
    }

    private static func failed(_ failure: Failure) -> JSONValue {
        ["type": "failed", "reason": .string(failure.rawValue)]
    }

    // MARK: - Saving

    private func start(_ fields: [String: JSONValue]) throws {
        close()
        let folder = FileManager.default.temporaryDirectory
            .appending(path: "Nen-browser-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        // No extension: what it is comes from its contents, never from what the web page says.
        let file = folder.appending(path: "download", directoryHint: .notDirectory)
        try Data().write(to: file)
        let title = (fields["title"]?.string ?? "").split(whereSeparator: \.isWhitespace).joined(separator: " ")
        incoming = Incoming(
            title: String(title.prefix(Self.maxTitleLength)),
            pageURL: fields["pageURL"]?.string.flatMap(URL.init(string:)),
            folder: folder,
            file: file,
            handle: try FileHandle(forWritingTo: file)
        )
    }

    /// Problems are kept for `finish()`, since the extension isn't listening until then.
    private func receive(_ fields: [String: JSONValue]) {
        guard var current = incoming, current.failure == nil else { return }
        defer { incoming = current }
        guard let data = fields["base64"]?.string.flatMap({ Data(base64Encoded: $0) }) else {
            current.failure = .invalid
            return
        }
        current.byteCount += Int64(data.count)
        guard current.byteCount <= maxByteCount else {
            current.failure = .tooLarge
            return
        }
        do {
            try current.handle.write(contentsOf: data)
        } catch {
            Self.logger.error("Could not keep a piece of a file: \(error)")
            current.failure = .library
        }
    }

    private func finish() async throws -> JSONValue {
        guard let current = incoming else { throw Failure.invalid }
        defer { close() }
        if let failure = current.failure { throw failure }
        try current.handle.close()

        var contents = PasteboardContents(files: [DroppedFile(url: current.file, isPromised: true)], webURL: current.pageURL)
        contents = PasteboardReader.prepared(contents)
        let plan = PasteboardImport.plan(
            for: contents, destination: .inbox, sourceApp: browser, ownBundleID: Bundle.main.bundleIdentifier
        )
        guard var candidate = plan.candidates.first, case .file(_, let fileExtension)? = candidate.original else {
            throw Failure.unsupported
        }
        if let existing = store.item(withOriginal: current.file, fileExtension: fileExtension) {
            return saved(existing, as: "duplicate")
        }
        candidate.item.title = current.title
        return saved(try await DropImporter.write(candidate, to: store), as: "saved")
    }

    private func saved(_ item: Item, as type: String) -> JSONValue {
        var fields: [String: JSONValue] = [
            "type": .string(type), "id": .string(item.id.uuidString), "title": .string(item.title), "tags": .strings(item.tags),
        ]
        if let thumbnail = thumbnail(for: item) { fields["thumbnail"] = .string(thumbnail) }
        return .object(fields)
    }

    /// Small enough to send back, as an address the card can show directly.
    private func thumbnail(for item: Item) -> String? {
        guard let image = ThumbnailCache.decode(store.thumbnailURL(for: item.id), maxPixelSize: Self.thumbnailPixelSize) else { return nil }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: 0.8] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return "data:image/jpeg;base64,\((data as Data).base64EncodedString())"
    }

    // MARK: - Tags and note

    private func allTags(limit: Int = maxTags) throws -> [String] {
        Tags.counts(in: try store.allItems()).prefix(limit).map(\.name)
    }

    private static func note(_ text: String) -> String? {
        let note = String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxNoteLength))
        return note.isEmpty ? nil : note
    }

    private func edit(_ fields: [String: JSONValue], _ change: (inout Item) -> Void) throws -> JSONValue {
        guard let id = fields["id"]?.string.flatMap(UUID.init(uuidString:)) else { throw Failure.invalid }
        // The card gives up waiting and says so, so a change that was held up mustn't be made after all.
        let deadline = fields["deadline"]?.number.map { Date(timeIntervalSince1970: $0 / 1000) } ?? .distantFuture
        var isLate = false
        let item = try store.edit(itemID: id) {
            isLate = Date.now > deadline
            if !isLate { change(&$0) }
        }
        guard !isLate else { throw Failure.library }
        return ["type": "edited", "tags": .strings(item.tags)]
    }
}

extension LibraryStore {
    /// The item that already has exactly this file, leaving out the Trash. Sizes are compared first,
    /// so hardly any file is opened.
    func item(withOriginal file: URL, fileExtension: String) -> Item? {
        let fileManager = FileManager.default
        func size(_ url: URL) -> Int? { (try? fileManager.attributesOfItem(atPath: url.path))?[.size] as? Int }
        guard let wanted = size(file), let ids = try? subfolderIDs(of: itemsURL) else { return nil }
        // The same picture can have been saved under either name.
        let ext = fileExtension.lowercased()
        let extensions = ["jpg", "jpeg"].contains(ext) ? ["jpg", "jpeg"] : [ext]
        for id in ids {
            for ext in extensions {
                let original = folderURL(for: id).appending(path: "original.\(ext)", directoryHint: .notDirectory)
                guard size(original) == wanted, fileManager.contentsEqual(atPath: original.path, andPath: file.path) else { continue }
                if let item = try? item(id: id), !item.isTrashed { return item }
            }
        }
        return nil
    }
}
