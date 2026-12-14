import SwiftUI

@main
struct KuraApp: App {
    var body: some Scene {
        MenuBarExtra("Kura", systemImage: "tray.full") {
            Button("Quit Kura") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}
