import AppKit
import Testing
@testable import Kura

/// Drops onto the real library window content: the grid saves to the Inbox, a Space row saves into that Space.
@MainActor
struct LibraryDropTests {
    let folder: TemporaryFolder
    let store: LibraryStore

    init() throws {
        folder = try TemporaryFolder()
        store = LibraryStore(rootURL: folder.url.appending(path: "Library", directoryHint: .isDirectory))
    }

    private func makeWindow() async throws -> (NSWindow, LibraryDropView, LibraryDropState, Space) {
        let space = try store.createSpace(named: "Brand refresh")
        let model = LibraryModel(store: store)
        await model.reload()
        let dropState = LibraryDropState()
        let view = LibraryDropView(model: model, store: store, dropState: dropState)
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 900, height: 600), styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = view
        window.layoutIfNeeded()
        view.layoutSubtreeIfNeeded()
        // Let SwiftUI lay out and report the rows.
        for _ in 0..<20 where dropState.spaceRowFrames[space.id] == nil {
            window.displayIfNeeded()
            try await Task.sleep(for: .milliseconds(50))
        }
        return (window, view, dropState, space)
    }

    private func pictureOnPasteboard() throws -> NSPasteboard {
        let url = folder.url.appending(path: "poster.png")
        try Fixtures.writeImage(width: 40, height: 20, to: url)
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("KuraTests-\(UUID().uuidString)"))
        pasteboard.clearContents()
        pasteboard.writeObjects([url as NSURL])
        return pasteboard
    }

    private func savedItems(count: Int) async throws -> [Item] {
        for _ in 0..<100 {
            let items = (try? store.allItems()) ?? []
            if items.count >= count { return items }
            try await Task.sleep(for: .milliseconds(50))
        }
        return try store.allItems()
    }

    /// A window point over `topLeft`, given in the content's top-left coordinates.
    private func windowPoint(_ topLeft: CGPoint, in view: NSView) -> CGPoint {
        view.convert(CGPoint(x: topLeft.x, y: view.bounds.height - topLeft.y), to: nil)
    }

    @Test func dropOnASpaceRowSavesIntoThatSpace() async throws {
        let (window, view, dropState, space) = try await makeWindow()
        defer { window.close() }
        let frame = try #require(dropState.spaceRowFrames[space.id])
        let pasteboard = try pictureOnPasteboard()
        defer { pasteboard.releaseGlobally() }

        let drag = FakeDrag(pasteboard: pasteboard, location: windowPoint(CGPoint(x: frame.midX, y: frame.midY), in: view), window: window)
        #expect(view.draggingEntered(drag) == .copy)
        #expect(dropState.targetedSpace == space.id)
        #expect(view.performDragOperation(drag))
        #expect(dropState.targetedSpace == nil)

        let item = try #require(try await savedItems(count: 1).first)
        #expect(item.type == .image)
        #expect(item.spaceIDs == [space.id])
        #expect(!item.inInbox)
        #expect(item.originalFilename == "original.png")
    }

    @Test func dropOnTheGridSavesToTheInbox() async throws {
        let (window, view, dropState, _) = try await makeWindow()
        defer { window.close() }
        let pasteboard = try pictureOnPasteboard()
        defer { pasteboard.releaseGlobally() }

        let drag = FakeDrag(pasteboard: pasteboard, location: windowPoint(CGPoint(x: 700, y: 300), in: view), window: window)
        #expect(view.draggingEntered(drag) == .copy)
        #expect(dropState.targetedSpace == nil)
        #expect(view.performDragOperation(drag))

        let item = try #require(try await savedItems(count: 1).first)
        #expect(item.spaceIDs.isEmpty)
        #expect(item.inInbox)
    }

    @Test func pasteSavesToTheInbox() async throws {
        let (window, view, _, _) = try await makeWindow()
        defer { window.close() }
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("KuraTests-\(UUID().uuidString)"))
        defer { pasteboard.releaseGlobally() }
        pasteboard.clearContents()
        pasteboard.setString("Warm colours for the spring launch", forType: .string)

        view.paste(from: pasteboard)
        let item = try #require(try await savedItems(count: 1).first)
        #expect(item.type == .note)
        #expect(item.text == "Warm colours for the spring launch")
        #expect(item.inInbox)
    }

    @Test func unreadableDragsAreNotAccepted() async throws {
        let (window, view, _, _) = try await makeWindow()
        defer { window.close() }
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("KuraTests-\(UUID().uuidString)"))
        defer { pasteboard.releaseGlobally() }
        pasteboard.clearContents()
        pasteboard.setData(Data([1]), forType: NSPasteboard.PasteboardType("com.example.private"))
        let drag = FakeDrag(pasteboard: pasteboard, location: windowPoint(CGPoint(x: 700, y: 300), in: view), window: window)
        #expect(view.draggingEntered(drag) == [])
    }
}

/// The menu bar icon's button window passes drags to its delegate, `StatusItemController`.
@MainActor
struct StatusItemDropTests {
    @Test func windowPassesDragsToTheStatusItemController() throws {
        let controller = StatusItemController()
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 22, height: 22), styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        defer { window.close() }
        window.registerForDraggedTypes(PasteboardReader.acceptedTypes)
        window.delegate = controller

        let pasteboard = NSPasteboard(name: NSPasteboard.Name("KuraTests-\(UUID().uuidString)"))
        defer { pasteboard.releaseGlobally() }
        pasteboard.clearContents()
        pasteboard.setString("A note", forType: .string)
        #expect(dragEntered(window, FakeDrag(pasteboard: pasteboard, location: .zero, window: window)) == .copy)

        pasteboard.clearContents()
        pasteboard.setData(Data([1]), forType: NSPasteboard.PasteboardType("com.example.private"))
        #expect(dragEntered(window, FakeDrag(pasteboard: pasteboard, location: .zero, window: window)) == [])
    }

    /// Sends AppKit's own `draggingEntered:` to the window, as a real drag would.
    private func dragEntered(_ window: NSWindow, _ drag: NSDraggingInfo) -> NSDragOperation {
        let selector = #selector(NSDraggingDestination.draggingEntered(_:))
        #expect(window.responds(to: selector))
        typealias Send = @convention(c) (AnyObject, Selector, NSDraggingInfo) -> UInt
        let send = unsafeBitCast(window.method(for: selector), to: Send.self)
        return NSDragOperation(rawValue: send(window, selector, drag))
    }
}

/// Just enough of a drag for the drop view.
@MainActor
private final class FakeDrag: NSObject, @MainActor NSDraggingInfo {
    let draggingPasteboard: NSPasteboard
    let draggingLocation: NSPoint
    let draggingDestinationWindow: NSWindow?

    init(pasteboard: NSPasteboard, location: NSPoint, window: NSWindow) {
        draggingPasteboard = pasteboard
        draggingLocation = location
        draggingDestinationWindow = window
    }

    var draggingSourceOperationMask: NSDragOperation { .copy }
    var draggedImageLocation: NSPoint { draggingLocation }
    var draggedImage: NSImage? { nil }
    var draggingSource: Any? { nil }
    var draggingSequenceNumber: Int { 1 }
    var draggingFormation: NSDraggingFormation = .default
    var animatesToDestination = false
    var numberOfValidItemsForDrop = 1
    var springLoadingHighlight: NSSpringLoadingHighlight { .none }

    func slideDraggedImage(to screenPoint: NSPoint) {}
    func resetSpringLoading() {}
    func enumerateDraggingItems(
        options enumOpts: NSDraggingItemEnumerationOptions = [],
        for view: NSView?,
        classes classArray: [AnyClass],
        searchOptions: [NSPasteboard.ReadingOptionKey: Any] = [:],
        using block: (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void
    ) {}
}
