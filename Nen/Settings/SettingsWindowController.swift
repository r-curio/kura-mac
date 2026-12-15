import AppKit
import SwiftUI

/// Opens the Settings window for the "Settings…" menu item.
@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    static let shared = SettingsWindowController()

    private var window: NSWindow?

    /// Hooks the window up to `AppAction.openSettings`. Called once when the app launches.
    static func registerHandler() {
        AppActions.shared.setHandler(for: .openSettings) { shared.show() }
        #if DEBUG
        // `-NenOpenSettingsAtLaunch YES` opens the window behind the others, for looking at it
        // without taking over the Mac.
        if UserDefaults.standard.bool(forKey: "NenOpenSettingsAtLaunch") {
            Task { shared.makeWindowIfNeeded().orderBack(nil) }
        }
        #endif
    }

    func show() {
        let window = makeWindowIfNeeded()
        // Nen is a menu bar app with no Dock icon, so it has to bring itself forward.
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private func makeWindowIfNeeded() -> NSWindow {
        if let window { return window }
        // The window takes its height from the current tab.
        let content = NSHostingController(rootView: SettingsView())
        content.sizingOptions = .preferredContentSize
        // The title bar is part of the view, so it must not be added to the height again.
        content.safeAreaRegions = []
        let window = NSWindow(contentViewController: content)
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.title = String(localized: "Settings")
        // The view draws the title, because macOS puts its own at the left.
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.backgroundColor = NenPalette.bg.nsColor
        // Nen has only light colours for now.
        window.appearance = NSAppearance(named: .aqua)
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        self.window = window
        return window
    }

    func windowWillClose(_ notification: Notification) {
        window = nil
    }
}
