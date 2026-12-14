import Foundation
import ImageIO
import UniformTypeIdentifiers

/// What a drop or paste carried, read off the pasteboard by `PasteboardReader`.
/// Plain values only, so turning it into items can be tested without a pasteboard.
struct PasteboardContents: Equatable, Sendable {
    /// Files on disk: dragged from Finder, copied in Finder, or promised by the app the
    /// drag came from (a browser or Photos) and written to a temporary folder.
    var files: [DroppedFile] = []
    /// Picture bytes with no file, as when a picture is copied in a browser or Preview.
    var image: DroppedImage?
    /// A web address that came along, such as the page or picture a browser drag came from.
    var webURL: URL?
    /// The title a browser gives that address, when it gives one.
    var webURLTitle: String?
    var text: String?
}

struct DroppedFile: Equatable, Sendable {
    var url: URL
    var byteCount: Int64
    /// True when the source app wrote the file for this drop (a file promise), as browsers
    /// do for pictures. Such a file came from `webURL`; a file from Finder did not.
    var isPromised = false
}

struct DroppedImage: Equatable, Sendable {
    var data: Data
    var type: UTType
}

/// Where a drop or paste is saved.
enum ImportDestination: Equatable, Sendable {
    case inbox
    case space(UUID)
}

/// What to copy into the new item's folder.
enum ImportOriginal: Equatable, Sendable {
    case file(URL)
    case data(Data, fileExtension: String)
}

/// One item to save, with its original.
struct ImportCandidate: Equatable, Sendable {
    var item: Item
    var original: ImportOriginal?
}

/// Something Kura won't save, and why.
enum ImportRefusal: Equatable, Sendable {
    case unsupported(name: String)
    /// `name` is `nil` for a picture with no file name.
    case tooLarge(name: String?)
    case nothingToSave
}

struct ImportPlan: Equatable, Sendable {
    var candidates: [ImportCandidate] = []
    var refusals: [ImportRefusal] = []
}

/// Turns what was dropped or pasted into items, following the same rules wherever it lands.
enum PasteboardImport {
    /// GIFs and videos are capped at about 100 MB (#13). Pictures and other files share it.
    static let maxByteCount: Int64 = 100_000_000

    static func plan(
        for contents: PasteboardContents,
        destination: ImportDestination,
        sourceApp: FrontmostApp?,
        ownBundleID: String?,
        now: Date = .now
    ) -> ImportPlan {
        let webURL = contents.webURL.flatMap(webAddress)
        // The same rule as screenshots: Kura itself is never recorded as the source.
        let app = Screenshot.makeItem(source: sourceApp, ownBundleID: ownBundleID).source

        func item(_ type: ItemType, title: String = "", text: String? = nil, url: URL? = nil) -> Item {
            var source = app
            source.url = url
            return Item(
                type: type,
                title: title,
                text: text,
                spaceIDs: destination.spaceIDs,
                inInbox: destination == .inbox,
                source: source,
                createdAt: now
            )
        }

        var plan = ImportPlan()

        if !contents.files.isEmpty {
            for file in contents.files {
                let name = file.url.lastPathComponent
                guard file.byteCount <= maxByteCount else {
                    plan.refusals.append(.tooLarge(name: name))
                    continue
                }
                let url = file.isPromised ? webURL : nil
                switch kind(ofFileAt: file.url) {
                case .picture(let type):
                    plan.candidates.append(ImportCandidate(item: item(type, url: url), original: .file(file.url)))
                case .text:
                    guard let text = try? String(contentsOf: file.url, encoding: .utf8), !text.trimmed.isEmpty else {
                        plan.refusals.append(.unsupported(name: name))
                        continue
                    }
                    plan.candidates.append(ImportCandidate(item: item(.note, text: text.trimmed, url: url), original: nil))
                case nil:
                    plan.refusals.append(.unsupported(name: name))
                }
            }
            return plan
        }

        if let image = contents.image {
            guard Int64(image.data.count) <= maxByteCount else {
                plan.refusals.append(.tooLarge(name: nil))
                return plan
            }
            guard let type = pictureType(for: image.type), type != .video else {
                plan.refusals.append(.nothingToSave)
                return plan
            }
            let fileExtension = image.type.preferredFilenameExtension ?? "png"
            plan.candidates.append(ImportCandidate(
                item: item(type, url: webURL),
                original: .data(image.data, fileExtension: fileExtension)
            ))
            return plan
        }

        if let webURL {
            let title = contents.webURLTitle?.trimmed ?? ""
            plan.candidates.append(ImportCandidate(item: item(.link, title: title, url: webURL), original: nil))
            return plan
        }

        if let text = contents.text?.trimmed, !text.isEmpty {
            if !text.contains(where: \.isWhitespace), let url = URL(string: text).flatMap(webAddress) {
                plan.candidates.append(ImportCandidate(item: item(.link, url: url), original: nil))
            } else {
                plan.candidates.append(ImportCandidate(item: item(.note, text: text), original: nil))
            }
            return plan
        }

        plan.refusals.append(.nothingToSave)
        return plan
    }

    // MARK: - Types

    private enum FileKind: Equatable {
        case picture(ItemType)
        case text
    }

    private static func kind(ofFileAt url: URL) -> FileKind? {
        guard let type = UTType(filenameExtension: url.pathExtension) else { return nil }
        if let pictureType = pictureType(for: type) { return .picture(pictureType) }
        if type.conforms(to: .plainText) { return .text }
        return nil
    }

    /// The item type for a picture or video, or `nil` when Kura can't show it. Pictures must
    /// be a format ImageIO reads, so every saved picture gets a card (an SVG would not).
    static func pictureType(for type: UTType) -> ItemType? {
        if type.conforms(to: .gif) { return .gif }
        if type.conforms(to: .image) {
            let readable = CGImageSourceCopyTypeIdentifiers() as? [String] ?? []
            return readable.contains(type.identifier) ? .image : nil
        }
        if type.conforms(to: .movie) { return .video }
        return nil
    }

    private static func webAddress(_ url: URL) -> URL? {
        guard let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https", url.host() != nil else {
            return nil
        }
        return url
    }
}

extension ImportDestination {
    var spaceIDs: [UUID] {
        switch self {
        case .inbox: []
        case .space(let id): [id]
        }
    }
}

/// What the toast says after a drop or paste.
enum ImportFeedback: Equatable, Sendable {
    case saved
    case refused(String)

    init(plan: ImportPlan) {
        guard !plan.refusals.isEmpty else {
            self = .saved
            return
        }
        if plan.refusals.count == 1 {
            self = .refused(plan.refusals[0].message)
        } else if plan.candidates.isEmpty {
            self = .refused(String(localized: "Kura can’t save these files"))
        } else {
            self = .refused(String(localized: "Kura can’t save \(plan.refusals.count) of these files"))
        }
    }
}

extension ImportRefusal {
    var message: String {
        switch self {
        case .unsupported(let name):
            String(localized: "Kura can’t save “\(name)”")
        case .tooLarge(let name?):
            String(localized: "“\(name)” is over 100 MB")
        case .tooLarge(nil):
            String(localized: "This picture is over 100 MB")
        case .nothingToSave:
            String(localized: "Kura can’t save this")
        }
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
