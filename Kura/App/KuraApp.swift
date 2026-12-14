import KeyboardShortcuts
import SwiftUI

@main
struct KuraApp: App {
    private var actions: AppActions { .shared }

    init() {
        AppActions.shared.registerGlobalShortcuts()
        ScreenCapture.register()
        LibraryWindowController.registerHandler()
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

            #if DEBUG
            Button("Design gallery") {
                DesignGalleryWindow.show()
            }
            #endif

            Button("Quit Kura") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}
