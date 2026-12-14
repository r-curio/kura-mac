import AppKit
import KeyboardShortcuts

/// Kura's menu bar icon and its menu. Built in AppKit rather than with SwiftUI's
/// `MenuBarExtra`, whose icon can't take drops: anything dropped on the icon is saved to the Inbox.
@MainActor
final class StatusItemController: NSObject, NSWindowDelegate, NSDraggingDestination {
    static let shared = StatusItemController()

    private var statusItem: NSStatusItem?
    private var actions: AppActions { .shared }

    /// Puts the icon in the menu bar. Called once the app has finished launching.
    func install() {
        guard statusItem == nil else { return }
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            let image = NSImage(systemSymbolName: "tray.full", accessibilityDescription: "Kura")
            image?.isTemplate = true
            button.image = image
            // The button's window passes drag events to its delegate.
            button.window?.registerForDraggedTypes(PasteboardReader.acceptedTypes)
            button.window?.delegate = self
        }
        item.menu = makeMenu()
        statusItem = item
    }

    private func makeMenu() -> NSMenu {
        let menu = NSMenu()
        menu.addItem(ActionMenuItem(String(localized: "Open library")) { [actions] in
            actions.perform(.openLibrary)
        })

        let capture = ActionMenuItem(String(localized: "New capture")) { [actions] in
            actions.perform(.showCapturePanel)
        }
        capture.setShortcut(for: KuraShortcut.capturePanel.name)
        menu.addItem(capture)

        let screenshot = ActionMenuItem(String(localized: "Take screenshot")) { [actions] in
            actions.perform(.takeScreenshot)
        }
        screenshot.setShortcut(for: KuraShortcut.screenshot.name)
        menu.addItem(screenshot)

        menu.addItem(ActionMenuItem(String(localized: "Settings…"), keyEquivalent: ",") { [actions] in
            actions.perform(.openSettings)
        })

        #if DEBUG
        menu.addItem(ActionMenuItem("Design gallery") {
            DesignGalleryWindow.show()
        })
        #endif

        menu.addItem(ActionMenuItem(String(localized: "Quit Kura"), keyEquivalent: "q") {
            NSApplication.shared.terminate(nil)
        })
        return menu
    }

    // MARK: - Drops

    func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        dragOperation(for: sender)
    }

    func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        dragOperation(for: sender)
    }

    func draggingExited(_ sender: NSDraggingInfo?) {
        statusItem?.button?.highlight(false)
    }

    func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool {
        PasteboardReader.canRead(sender.draggingPasteboard)
    }

    func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        statusItem?.button?.highlight(false)
        DropImporter.importContents(of: sender.draggingPasteboard, to: .inbox, acceptsPromises: true)
        return true
    }

    private func dragOperation(for sender: NSDraggingInfo) -> NSDragOperation {
        guard PasteboardReader.canRead(sender.draggingPasteboard) else { return [] }
        statusItem?.button?.highlight(true)
        return .copy
    }
}

/// A menu item that runs a closure.
private final class ActionMenuItem: NSMenuItem {
    private let handler: @MainActor @Sendable () -> Void

    init(_ title: String, keyEquivalent: String = "", handler: @escaping @MainActor @Sendable () -> Void) {
        self.handler = handler
        super.init(title: title, action: #selector(run), keyEquivalent: keyEquivalent)
        target = self
    }

    @available(*, unavailable)
    required init(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    @objc private func run() {
        // Menu actions arrive on the main thread.
        let handler = self.handler
        MainActor.assumeIsolated { handler() }
    }
}
