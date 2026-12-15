import CoreGraphics
import Foundation
import ImageIO
import Observation
import os

/// A place in the sidebar.
enum LibrarySection: Hashable, Sendable {
    case inbox
    case all
    case space(UUID)
}

/// The picture a card draws, with its shape, so the grid can lay out before it loads.
struct CardPicture: Equatable, Sendable {
    var url: URL
    /// Width over height.
    var aspectRatio: CGFloat
}

/// Everything the library window shows, read from disk in one go.
struct LibrarySnapshot: Equatable, Sendable {
    var items: [Item]
    var spaces: [Space]
    var pictures: [UUID: CardPicture]
    /// Each picture's size in pixels, from the index. Empty without one.
    var pixelSizes: [UUID: PixelSize] = [:]

    static let empty = LibrarySnapshot(items: [], spaces: [], pictures: [:])

    /// Reads the library. Pictures already in `known` aren't measured again: thumbnails
    /// and originals are written once, so their size never changes.
    static func load(from store: LibraryStore, known: [UUID: CardPicture] = [:], index: LibraryIndex? = nil) throws -> LibrarySnapshot {
        let items = try store.allItems()
        let spaces = try store.allSpaces()
        var pictures: [UUID: CardPicture] = [:]
        for item in items where item.type.isVisual || item.type == .link {
            if let picture = known[item.id] {
                pictures[item.id] = picture
            } else if let picture = store.cardPicture(for: item) {
                pictures[item.id] = picture
            }
        }
        // After reading the items, so the index is never behind what the grid shows.
        let pixelSizes = index?.syncedPixelSizes() ?? [:]
        return LibrarySnapshot(items: items, spaces: spaces, pictures: pictures, pixelSizes: pixelSizes)
    }
}

extension LibraryStore {
    /// The thumbnail, or the original image when there is no thumbnail, with its shape.
    func cardPicture(for item: Item) -> CardPicture? {
        let fileManager = FileManager.default
        var candidates = [thumbnailURL(for: item.id)]
        if item.type.isVisual, item.type != .video, let original = originalURL(for: item) {
            candidates.append(original)
        }
        for url in candidates where fileManager.fileExists(atPath: url.path) {
            if let ratio = ImageMetrics.aspectRatio(of: url) {
                return CardPicture(url: url, aspectRatio: ratio)
            }
        }
        return nil
    }
}

enum ImageMetrics {
    /// Width over height, read from the file's header without decoding the image.
    static func aspectRatio(of url: URL) -> CGFloat? {
        pixelSize(of: url).map { CGFloat($0.width) / CGFloat($0.height) }
    }

    /// The size the image is displayed at, read the same way.
    static func pixelSize(of url: URL) -> PixelSize? {
        guard
            let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary),
            let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
            let width = properties[kCGImagePropertyPixelWidth] as? Int,
            let height = properties[kCGImagePropertyPixelHeight] as? Int,
            width > 0, height > 0
        else {
            return nil
        }
        // EXIF orientations 5 to 8 are turned a quarter, so width and height swap.
        let orientation = properties[kCGImagePropertyOrientation] as? Int ?? 1
        return orientation >= 5 ? PixelSize(width: height, height: width) : PixelSize(width: width, height: height)
    }
}

/// The library window's state. Reads happen off the main thread; a reload asked for
/// while one is running is folded into a single follow-up read.
@MainActor
@Observable
final class LibraryModel {
    typealias Loader = @Sendable (_ known: [UUID: CardPicture]) async throws -> LibrarySnapshot

    private(set) var snapshot = LibrarySnapshot.empty
    private(set) var hasLoaded = false
    /// Finds items by their words. `nil` if it could not be opened.
    @ObservationIgnored let index: LibraryIndex?
    var section: LibrarySection = .inbox

    /// How many times the library was actually read. Used by tests.
    @ObservationIgnored private(set) var loadCount = 0
    @ObservationIgnored private let loader: Loader
    @ObservationIgnored private var isLoading = false
    @ObservationIgnored private var needsAnotherLoad = false

    private static let logger = Logger(subsystem: "com.rcurio.Nen", category: "Library")

    init(index: LibraryIndex? = nil, loader: @escaping Loader) {
        self.index = index
        self.loader = loader
    }

    convenience init(store: LibraryStore, index: LibraryIndex? = nil) {
        self.init(index: index) { known in
            // A dispatch queue rather than a task: syncing the index can wait on another
            // process, and tasks must not block the few threads they share.
            try await withCheckedThrowingContinuation { continuation in
                DispatchQueue.global(qos: .userInitiated).async {
                    continuation.resume(with: Result {
                        try LibrarySnapshot.load(from: store, known: known, index: index)
                    })
                }
            }
        }
    }

    /// Reads the library again. Returns once the newest state is shown.
    func reload() async {
        guard !isLoading else {
            needsAnotherLoad = true
            return
        }
        isLoading = true
        defer { isLoading = false }
        repeat {
            needsAnotherLoad = false
            loadCount += 1
            do {
                let next = try await loader(snapshot.pictures)
                if next != snapshot {
                    snapshot = next
                    keepSectionValid()
                }
                // Only after a successful read, so an unreadable library never looks empty.
                hasLoaded = true
            } catch {
                Self.logger.error("Could not read the library: \(error)")
            }
        } while needsAnotherLoad
    }

    // MARK: - What the window shows

    var items: [Item] { snapshot.items }
    var spaces: [Space] { snapshot.spaces }

    var inboxCount: Int { snapshot.items.reduce(0) { $0 + ($1.inInbox ? 1 : 0) } }

    func items(in section: LibrarySection) -> [Item] {
        switch section {
        case .inbox: snapshot.items.filter(\.inInbox)
        case .all: snapshot.items
        case .space(let id): snapshot.items.filter { $0.spaceIDs.contains(id) }
        }
    }

    var visibleItems: [Item] { items(in: section) }

    func title(for section: LibrarySection) -> String {
        switch section {
        case .inbox: String(localized: "Inbox")
        case .all: String(localized: "All saves")
        case .space(let id): snapshot.spaces.first { $0.id == id }?.name ?? ""
        }
    }

    func picture(for item: Item) -> CardPicture? {
        snapshot.pictures[item.id]
    }

    /// Falls back to All when the selected Space is deleted.
    func keepSectionValid() {
        if case .space(let id) = section, !snapshot.spaces.contains(where: { $0.id == id }) {
            section = .all
        }
    }
}
