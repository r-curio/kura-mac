import Foundation

/// All the MCP server can do with the library. The store and the index stay private and no
/// method here writes to the library, so nothing in the server can change it.
/// Reading may bring the index up to date; that lives outside the library folder.
final class LibraryReader {
    private let store: LibraryStore
    private let index: LibraryIndex?
    /// Sidecars already read, so each question only reads the ones that changed since the last.
    private var known: [UUID: (stamp: FileStamp, item: Item)] = [:]

    init(rootURL: URL) {
        store = LibraryStore(rootURL: rootURL)
        index = try? LibraryIndex(store: store, databaseURL: LibraryIndex.defaultDatabaseURL(for: rootURL))
    }

    enum ReadError: Error {
        case noIndex
    }

    /// Every readable item, newest first. Empty when there is no library yet.
    func items() throws -> [Item] {
        var current: [UUID: (stamp: FileStamp, item: Item)] = [:]
        for id in try store.subfolderIDs(of: store.itemsURL) {
            guard let stamp = FileStamp(of: store.sidecarURL(for: id)) else { continue }
            if let existing = known[id], existing.stamp == stamp {
                current[id] = existing
            } else if let item = try? store.item(id: id) {
                current[id] = (stamp, item)
            }
        }
        known = current
        return current.values.map(\.item)
            .sorted { ($0.createdAt, $0.id.uuidString) > ($1.createdAt, $1.id.uuidString) }
    }

    func spaces() throws -> [Space] {
        try store.allSpaces()
    }

    /// The items whose words match, best first. Can name items that have just been deleted.
    func search(_ text: String) throws -> [UUID] {
        guard let index else { throw ReadError.noIndex }
        // If another process is busy with the index, slightly old results beat none.
        try? index.sync()
        return try index.search(text)
    }

    func pixelSizes() -> [UUID: PixelSize] {
        index?.syncedPixelSizes() ?? [:]
    }

    /// Where the original is, if there is one and it is on this Mac.
    func originalPath(for item: Item) -> String? {
        guard let path = store.originalURL(for: item)?.path, FileManager.default.fileExists(atPath: path) else { return nil }
        return path
    }

    /// The thumbnail's JPEG data.
    func thumbnail(for item: Item) -> Data? {
        try? Data(contentsOf: store.thumbnailURL(for: item.id))
    }
}
