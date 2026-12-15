import KeyboardShortcuts
import SwiftUI

/// One recorder per global shortcut, shown in the Settings window.
///
/// Each recorder saves straight to Nen's stored shortcuts, so a change takes
/// effect at once. Its clear button removes the shortcut entirely.
struct ShortcutsSettingsView: View {
    var body: some View {
        VStack(spacing: 0) {
            ForEach(NenShortcut.allCases, id: \.self) { shortcut in
                SettingsRow(title: shortcut.title, icon: shortcut.icon) {
                    KeyboardShortcuts.Recorder(for: shortcut.name)
                        .accessibilityLabel(shortcut.title)
                }
            }
        }
    }
}

#Preview {
    ShortcutsSettingsView()
        .frame(width: 420)
}
