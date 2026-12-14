import AppKit
import Observation
import SwiftUI

/// Which Space row a drag is over, so the row can light up and the drop can land in it.
@MainActor
@Observable
final class LibraryDropState {
    /// The Space row under the drag, if any.
    var targetedSpace: UUID?

    /// Each visible Space row's frame in the window's content, top-left origin. Not observed:
    /// rows report it as they lay out, and nothing redraws because of it.
    @ObservationIgnored var spaceRowFrames: [UUID: CGRect] = [:]

    func space(at point: CGPoint) -> UUID? {
        spaceRowFrames.first { $0.value.contains(point) }?.key
    }
}

/// Holds the library's SwiftUI content and takes drops and ⌘V for the whole window.
/// AppKit is used here, not SwiftUI's `onDrop`, so drops read the pasteboard the same way
/// as the menu bar icon: with file promises and a browser's source URL.
@MainActor
final class LibraryDropView: NSView {
    private let hostingView: NSView
    private let model: LibraryModel
    private let store: LibraryStore
    private let dropState: LibraryDropState

    init(model: LibraryModel, store: LibraryStore, dropState: LibraryDropState) {
        let hosting = NSHostingView(rootView: LibraryView(model: model, dropState: dropState))
        // The window sets its own minimum size; the grid fits whatever it's given.
        hosting.sizingOptions = []
        self.hostingView = hosting
        self.model = model
        self.store = store
        self.dropState = dropState
        super.init(frame: .zero)

        hosting.translatesAutoresizingMaskIntoConstraints = false
        addSubview(hosting)
        NSLayoutConstraint.activate([
            hosting.leadingAnchor.constraint(equalTo: leadingAnchor),
            hosting.trailingAnchor.constraint(equalTo: trailingAnchor),
            hosting.topAnchor.constraint(equalTo: topAnchor),
            hosting.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        registerForDraggedTypes(PasteboardReader.acceptedTypes)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    // MARK: - Drops

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        dragOperation(for: sender)
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        dragOperation(for: sender)
    }

    override func draggingExited(_ sender: NSDraggingInfo?) {
        dropState.targetedSpace = nil
    }

    override func draggingEnded(_ sender: NSDraggingInfo) {
        dropState.targetedSpace = nil
    }

    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let canRead = PasteboardReader.canRead(sender.draggingPasteboard)
        if !canRead { dropState.targetedSpace = nil }
        return canRead
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let space = spaceRow(under: sender)
        dropState.targetedSpace = nil
        DropImporter.importContents(of: sender.draggingPasteboard, to: target(space: space), acceptsPromises: true)
        return true
    }

    private func dragOperation(for sender: NSDraggingInfo) -> NSDragOperation {
        guard PasteboardReader.canRead(sender.draggingPasteboard) else {
            dropState.targetedSpace = nil
            return []
        }
        let space = spaceRow(under: sender)
        if dropState.targetedSpace != space {
            dropState.targetedSpace = space
        }
        return .copy
    }

    private func spaceRow(under sender: NSDraggingInfo) -> UUID? {
        let point = hostingView.convert(sender.draggingLocation, from: nil)
        let topLeft = hostingView.isFlipped ? point : CGPoint(x: point.x, y: hostingView.bounds.height - point.y)
        return dropState.space(at: topLeft)
    }

    // MARK: - Paste

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let modifiers = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        // A text field being edited keeps ⌘V for itself.
        if modifiers == .command, event.charactersIgnoringModifiers == "v", !(window?.firstResponder is NSText) {
            paste(nil)
            return true
        }
        return super.performKeyEquivalent(with: event)
    }

    @objc func paste(_ sender: Any?) {
        paste(from: NSPasteboard.general)
    }

    func paste(from pasteboard: NSPasteboard) {
        guard PasteboardReader.canRead(pasteboard) else {
            NSSound.beep()
            return
        }
        // Pasting while a Space is shown saves into it, so the paste appears where you are.
        var space: UUID?
        if case .space(let id) = model.section { space = id }
        DropImporter.importContents(of: pasteboard, to: target(space: space), acceptsPromises: false)
    }

    /// Drops on the grid follow the same rule as paste: into the Space being shown, else the Inbox.
    private func target(space: UUID?) -> DropImporter.Target {
        var space = space
        if space == nil, case .space(let shown) = model.section { space = shown }
        guard let space else {
            return DropImporter.Target(destination: .inbox, store: store)
        }
        let name = model.spaces.first { $0.id == space }?.name
        return DropImporter.Target(destination: .space(space), spaceName: name, store: store)
    }
}
