import AppKit
import os
import SwiftUI

/// Opens the library window for the "Open library" menu item and shortcut, and keeps
/// the grid current by watching the library folder while the window is open.
@MainActor
final class LibraryWindowController: NSObject, NSWindowDelegate {
    static let shared = LibraryWindowController()

    private var window: NSWindow?
    private var model: LibraryModel?
    private var watcher: LibraryWatcher?
    /// The window being built. Opening it again meanwhile waits for this instead of building a second one.
    private var opening: Task<Void, Error>?

    private static let logger = Logger(subsystem: "com.rcurio.Kura", category: "Library")

    /// Hooks the window up to `AppAction.openLibrary`. Called once when the app launches.
    static func registerHandler() {
        AppActions.shared.setHandler(for: .openLibrary) {
            Task { await shared.show() }
        }
        #if DEBUG
        // `-KuraOpenLibraryAtLaunch YES` opens the window straight away, for trying the grid.
        if UserDefaults.standard.bool(forKey: "KuraOpenLibraryAtLaunch") {
            Task { await shared.show() }
        }
        #endif
    }

    func show() async {
        if window == nil {
            let opening = self.opening ?? Task { try await makeWindow() }
            self.opening = opening
            defer { self.opening = nil }
            do {
                try await opening.value
            } catch {
                Self.logger.error("Could not open the library: \(error)")
                return
            }
        }
        // Kura is a menu bar app with no Dock icon, so it has to bring itself forward.
        NSApp.activate()
        window?.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() async throws {
        let store = LibraryStore(rootURL: try await Self.libraryRootURL())
        let model = LibraryModel(store: store)
        let watcher = LibraryWatcher(rootURL: store.rootURL) { [weak model] in
            Task { @MainActor in await model?.reload() }
        }
        try watcher.start()

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: KuraContainer.lg + LibraryMetrics.sidebarWidth, height: KuraContainer.md),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = String(localized: "Kura")
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.minSize = NSSize(width: LibraryMetrics.sidebarWidth + KuraContainer.sm, height: KuraContainer.sm)
        window.contentView = LibraryDropView(model: model, store: store, dropState: LibraryDropState())
        window.setFrameAutosaveName("KuraLibrary")
        if !window.setFrameUsingName("KuraLibrary") {
            window.center()
        }
        window.delegate = self

        self.window = window
        self.model = model
        self.watcher = watcher
        await model.reload()
    }

    func windowWillClose(_ notification: Notification) {
        // Nothing to keep current while the window is closed; the next open reads afresh.
        watcher?.stop()
        watcher = nil
        model = nil
        window = nil
    }

    /// The library folder. Debug builds can point it elsewhere with `-KuraLibraryPath <folder>`,
    /// or fill a throwaway library with `-KuraFixtureItems <count>` to try a large grid.
    private static func libraryRootURL() async throws -> URL {
        #if DEBUG
        let defaults = UserDefaults.standard
        if let path = defaults.string(forKey: "KuraLibraryPath") {
            return URL(filePath: path, directoryHint: .isDirectory)
        }
        let count = defaults.integer(forKey: "KuraFixtureItems")
        if count > 0 {
            let root = FileManager.default.temporaryDirectory
                .appending(path: "KuraFixtures-\(count)", directoryHint: .isDirectory)
            // The marker is written last, so a run that was cut short is generated again.
            let finished = root.appending(path: ".fixtures-complete", directoryHint: .notDirectory)
            if !FileManager.default.fileExists(atPath: finished.path) {
                try await Task.detached {
                    try? FileManager.default.removeItem(at: root)
                    try LibraryFixtures.generate(count: count, in: LibraryStore(rootURL: root))
                    try Data().write(to: finished)
                }.value
            }
            return root
        }
        #endif
        return try LibraryStore.defaultRootURL()
    }
}
