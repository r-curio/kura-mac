import KeyboardShortcuts
import SwiftUI

/// One recorder per global shortcut, for the Settings window (#29) to embed.
///
/// Each recorder saves straight to Kura's stored shortcuts, so a change takes
/// effect at once. Its clear button removes the shortcut entirely.
struct ShortcutsSettingsView: View {
    var body: some View {
        Form {
            ForEach(KuraShortcut.allCases, id: \.self) { shortcut in
                KeyboardShortcuts.Recorder(shortcut.title, name: shortcut.name)
            }
        }
        .formStyle(.grouped)
    }
}

#Preview {
    ShortcutsSettingsView()
        .frame(width: 420)
}
