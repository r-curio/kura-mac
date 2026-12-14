import AppKit
import ImageIO
import OSLog
import UniformTypeIdentifiers

/// Reads drops and pastes off an `NSPasteboard`.
@MainActor
enum PasteboardReader {
    /// The types the menu bar icon and the library window accept.
    static let acceptedTypes: [NSPasteboard.PasteboardType] =
        [.fileURL, .URL, .string, .tiff, .png]
        + imageTypes.map { NSPasteboard.PasteboardType($0.identifier) }
        + NSFilePromiseReceiver.readableDraggedTypes.map { NSPasteboard.PasteboardType($0) }

    /// Picture formats, best first. TIFF is last: browsers and Preview add it alongside a better format.
    private static let imageTypes: [UTType] = [.gif, .png, .jpeg, .heic, .webP, .tiff]

    static func canRead(_ pasteboard: NSPasteboard) -> Bool {
        pasteboard.availableType(from: acceptedTypes) != nil
    }

    /// Everything on the pasteboard except promised files, read at once: a drag pasteboard
    /// can change as soon as the drop is over.
    static func read(_ pasteboard: NSPasteboard) -> PasteboardContents {
        var contents = PasteboardContents()

        let fileURLs = pasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
        contents.files = fileURLs.map { DroppedFile(url: $0, byteCount: byteCount(of: $0)) }

        let urls = pasteboard.readObjects(forClasses: [NSURL.self]) as? [URL] ?? []
        contents.webURL = urls.first { !$0.isFileURL }
        contents.webURLTitle = pasteboard.string(forType: NSPasteboard.PasteboardType("public.url-name"))

        for type in imageTypes {
            if let data = pasteboard.data(forType: NSPasteboard.PasteboardType(type.identifier)) {
                contents.image = type == .tiff ? pngData(fromTIFF: data) : DroppedImage(data: data, type: type)
                break
            }
        }

        contents.text = pasteboard.string(forType: .string)
        return contents
    }

    /// Asks the drag's source app to write its promised files into `folder`. Must be called
    /// while the drop is being performed. The result finishes when every file has arrived or failed.
    static func receivePromisedFiles(from pasteboard: NSPasteboard, into folder: URL) -> PromisedFiles? {
        let receivers = pasteboard.readObjects(forClasses: [NSFilePromiseReceiver.self]) as? [NSFilePromiseReceiver] ?? []
        guard !receivers.isEmpty else { return nil }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let queue = OperationQueue()
        let collector = PromisedFiles(expected: receivers.reduce(0) { $0 + max($1.fileTypes.count, 1) })
        for receiver in receivers {
            receiver.receivePromisedFiles(atDestination: folder, options: [:], operationQueue: queue) { url, error in
                collector.add(error == nil ? url : nil)
            }
        }
        return collector
    }

    private static func byteCount(of url: URL) -> Int64 {
        Int64((try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0)
    }

    /// TIFF copies are large and uncompressed, so they are kept as PNG.
    private static func pngData(fromTIFF data: Data) -> DroppedImage? {
        guard
            let source = CGImageSourceCreateWithData(data as CFData, nil),
            let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else { return nil }
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, UTType.png.identifier as CFString, 1, nil) else {
            return nil
        }
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil)
        CGImageDestinationAddImage(destination, image, properties)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return DroppedImage(data: output as Data, type: .png)
    }
}

/// Files a drag's source app promised, arriving on a background queue.
final class PromisedFiles: @unchecked Sendable {
    private let lock = NSLock()
    private var expected: Int
    private var urls: [URL] = []
    private var continuation: CheckedContinuation<[URL], Never>?

    init(expected: Int) {
        self.expected = expected
    }

    func add(_ url: URL?) {
        lock.lock()
        if let url { urls.append(url) }
        expected -= 1
        let finish = expected <= 0 ? takeContinuation() : nil
        let urls = self.urls
        lock.unlock()
        finish?.resume(returning: urls)
    }

    /// The files that arrived, once all have or `timeout` passes.
    func files(timeout: Duration = .seconds(30)) async -> [DroppedFile] {
        await urls(timeout: timeout).map {
            DroppedFile(url: $0, byteCount: Int64((try? $0.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0), isPromised: true)
        }
    }

    private func urls(timeout: Duration) async -> [URL] {
        await withCheckedContinuation { continuation in
            lock.lock()
            if expected <= 0 {
                lock.unlock()
                continuation.resume(returning: urls)
                return
            }
            self.continuation = continuation
            lock.unlock()
            Task {
                try? await Task.sleep(for: timeout)
                self.expire()
            }
        }
    }

    /// Gives up waiting for files that haven't arrived.
    private func expire() {
        lock.lock()
        let finish = takeContinuation()
        let urls = self.urls
        lock.unlock()
        finish?.resume(returning: urls)
    }

    /// Call with the lock held.
    private func takeContinuation() -> CheckedContinuation<[URL], Never>? {
        defer { continuation = nil }
        return continuation
    }
}

/// Saves drops and pastes, from the menu bar icon or the library window, and shows the toast.
@MainActor
enum DropImporter {
    private static let logger = Logger(subsystem: "com.rcurio.Kura", category: "Import")

    /// Where a drop or paste is going, as the toast names it.
    struct Target {
        var destination: ImportDestination
        /// The Space's name, for the toast. Ignored for the Inbox.
        var spaceName: String?
        /// The library to save into. `nil` means the default library.
        var store: LibraryStore?

        static let inbox = Target(destination: .inbox)
    }

    /// Call from `performDragOperation` (`acceptsPromises: true`) or a paste. Reads the pasteboard
    /// straight away, then saves in the background.
    static func importContents(of pasteboard: NSPasteboard, to target: Target, acceptsPromises: Bool) {
        // During a drop or a paste the app in front is still the one the content came from.
        let sourceApp = NSWorkspace.shared.frontmostApplication.map {
            FrontmostApp(name: $0.localizedName, bundleID: $0.bundleIdentifier)
        }
        let display = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }
            .flatMap(CaptureDisplay.init(screen:))

        var contents = PasteboardReader.read(pasteboard)
        let promiseFolder = FileManager.default.temporaryDirectory
            .appending(path: "Kura-drop-\(UUID().uuidString)", directoryHint: .isDirectory)
        // Promises are asked for now, while the drop is still being performed.
        let promised = contents.files.isEmpty && acceptsPromises
            ? PasteboardReader.receivePromisedFiles(from: pasteboard, into: promiseFolder)
            : nil

        Task {
            defer { try? FileManager.default.removeItem(at: promiseFolder) }
            if let promised {
                contents.files = await promised.files()
            }
            let plan = PasteboardImport.plan(
                for: contents,
                destination: target.destination,
                sourceApp: sourceApp,
                ownBundleID: Bundle.main.bundleIdentifier
            )
            await save(plan, to: target, display: display)
        }
    }

    private static func save(_ plan: ImportPlan, to target: Target, display: CaptureDisplay?) async {
        let store: LibraryStore
        do {
            store = try target.store ?? LibraryStore(rootURL: defaultRootURL())
        } catch {
            logger.error("Could not open the library: \(error)")
            CapturePanels.showMessage(String(localized: "Couldn’t save that"), on: display)
            return
        }

        var saved: [Item] = []
        for candidate in plan.candidates {
            do {
                saved.append(try await write(candidate, to: store))
            } catch {
                logger.error("Could not save a dropped item: \(error)")
            }
        }

        switch ImportFeedback(plan: plan) {
        case .refused(let message):
            CapturePanels.showMessage(message, on: display)
        case .saved where saved.isEmpty:
            CapturePanels.showMessage(String(localized: "Couldn’t save that"), on: display)
        case .saved:
            let place: SavedPlace = switch target.destination {
            case .inbox: .inbox
            case .space: .space(target.spaceName ?? "")
            }
            let thumbnail = saved.lazy.compactMap { thumbnailImage(for: $0, in: store) }.first
            CapturePanels.showSaved(thumbnail: thumbnail, on: display, place: place)
        }
    }

    /// The library the menu bar icon saves into. Debug builds follow `-KuraLibraryPath`, as the window does.
    private static func defaultRootURL() throws -> URL {
        #if DEBUG
        if let path = UserDefaults.standard.string(forKey: "KuraLibraryPath") {
            return URL(filePath: path, directoryHint: .isDirectory)
        }
        #endif
        return try LibraryStore.defaultRootURL()
    }

    nonisolated private static func write(_ candidate: ImportCandidate, to store: LibraryStore) async throws -> Item {
        switch candidate.original {
        case nil:
            return try await store.create(candidate.item)
        case .file(let url):
            return try await store.create(candidate.item, original: url)
        case .data(let data, let fileExtension):
            let temporary = FileManager.default.temporaryDirectory
                .appending(path: "Kura-\(candidate.item.id.uuidString).\(fileExtension)", directoryHint: .notDirectory)
            defer { try? FileManager.default.removeItem(at: temporary) }
            try data.write(to: temporary)
            return try await store.create(candidate.item, original: temporary)
        }
    }

    private static func thumbnailImage(for item: Item, in store: LibraryStore) -> CGImage? {
        let url = store.thumbnailURL(for: item.id)
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }
}
