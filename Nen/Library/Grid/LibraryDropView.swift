import AppKit
import Observation
import SwiftUI

/// Which sidebar row a drag is over, so the row can light up and the drop can land in it.
@MainActor
@Observable
final class LibraryDropState {
    /// The row under the drag, if any: Unsorted or a Space.
    var targetedRow: LibrarySection?

    /// Each visible row's frame in the window's content, top-left origin. Not observed:
    /// rows report it as they lay out, and nothing redraws because of it.
    @ObservationIgnored var rowFrames: [LibrarySection: CGRect] = [:]
    /// The part of the sidebar the rows scroll in, so a row scrolled out of sight takes no drops.
    @ObservationIgnored var rowsViewport = CGRect.infinite

    func row(at point: CGPoint) -> LibrarySection? {
        guard rowsViewport.contains(point) else { return nil }
        return rowFrames.first { $0.value.contains(point) }?.key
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
        dropState.targetedRow = nil
    }

    override func draggingEnded(_ sender: NSDraggingInfo) {
        dropState.targetedRow = nil
    }

    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let canRead = PasteboardReader.canRead(sender.draggingPasteboard)
        if !canRead { dropState.targetedRow = nil }
        return canRead
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let row = row(under: sender)
        dropState.targetedRow = nil
        DropImporter.importContents(of: sender.draggingPasteboard, to: target(row: row), acceptsPromises: true)
        return true
    }

    private func dragOperation(for sender: NSDraggingInfo) -> NSDragOperation {
        guard PasteboardReader.canRead(sender.draggingPasteboard) else {
            dropState.targetedRow = nil
            return []
        }
        let row = row(under: sender)
        if dropState.targetedRow != row {
            dropState.targetedRow = row
        }
        return .copy
    }

    private func row(under sender: NSDraggingInfo) -> LibrarySection? {
        let point = hostingView.convert(sender.draggingLocation, from: nil)
        let topLeft = hostingView.isFlipped ? point : CGPoint(x: point.x, y: hostingView.bounds.height - point.y)
        return dropState.row(at: topLeft)
    }

    // MARK: - Paste

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let modifiers = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        // A text field being edited keeps ⌘V for itself.
        if modifiers == .command, event.charactersIgnoringModifiers == "v", !(window?.firstResponder is NSText) {
            paste(nil)
            return true
        }
        // Here rather than on the sidebar's row, so it works while typing and with a save open.
        if modifiers == .command, event.charactersIgnoringModifiers == "," {
            AppActions.shared.perform(.openSettings)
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
        DropImporter.importContents(of: pasteboard, to: target(row: nil), acceptsPromises: false)
    }

    /// A row takes what is dropped on it. Drops on the grid and pastes go into the Space being
    /// shown, so they appear where you are, else to Unsorted.
    private func target(row: LibrarySection?) -> DropImporter.Target {
        guard case .space(let id) = row ?? model.section else {
            return DropImporter.Target(destination: .inbox, store: store)
        }
        let name = model.spaces.first { $0.id == id }?.name
        return DropImporter.Target(destination: .space(id), spaceName: name, store: store)
    }
}
