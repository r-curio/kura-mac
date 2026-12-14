import KeyboardShortcuts
import SwiftUI

@main
struct KuraApp: App {
    private var actions: AppActions { .shared }

    init() {
        AppActions.shared.registerGlobalShortcuts()
    }

    var body: some Scene {
        MenuBarExtra("Kura", systemImage: "tray.full") {
            Button("Open library") {
                actions.perform(.openLibrary)
            }

            Button("New capture") {
                actions.perform(.showCapturePanel)
            }
            .globalKeyboardShortcut(.capturePanel)

            Button("Take screenshot") {
                actions.perform(.takeScreenshot)
            }
            .globalKeyboardShortcut(.screenshot)

            Button("Settings…") {
                actions.perform(.openSettings)
            }
            .keyboardShortcut(",")

            Button("Quit Kura") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}
