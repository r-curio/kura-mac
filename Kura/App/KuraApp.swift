import AppKit
import SwiftUI

@main
struct KuraApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: KuraAppDelegate

    init() {
        AppActions.shared.registerGlobalShortcuts()
        ScreenCapture.register()
        LibraryWindowController.registerHandler()
    }

    var body: some Scene {
        // The menu bar icon and its menu are AppKit (`StatusItemController`), so the icon
        // can take drops. SwiftUI still needs a scene; this one shows no window.
        Settings {
            EmptyView()
        }
    }
}

final class KuraAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        MainActor.assumeIsolated {
            StatusItemController.shared.install()
            SaveNotifier.shared.install()
        }
    }
}
