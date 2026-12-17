import AppKit
import KeyboardShortcuts
import SwiftUI

/// A shortcut as key caps. Click it to type a new one, or to clear it.
struct ShortcutControl: View {
    let shortcut: NenShortcut
    let recorder: ShortcutRecorder

    var body: some View {
        // Read again after each change.
        let _ = recorder.changes
        let keys = KeyboardShortcuts.getShortcut(for: shortcut.name)?.keys ?? []
        if recorder.recording == shortcut {
            recording(canClear: !keys.isEmpty)
        } else if keys.isEmpty {
            Button("Add shortcut", action: start)
                .buttonStyle(.nen())
                .accessibilityLabel("Add shortcut for \(shortcut.setting.title)")
        } else {
            Button(action: start) { NenKeyCaps(keys: keys) }
                .buttonStyle(.plain)
                .help("Change shortcut")
                .accessibilityLabel(shortcut.setting.title)
                .accessibilityValue(keys.joined(separator: " "))
                .accessibilityAction(named: Text("Clear shortcut")) { recorder.set(nil, for: shortcut) }
        }
    }

    private func recording(canClear: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        return HStack(spacing: NenSpacing.s2) {
            Text("Type a shortcut")
                .nenText(.sm)
                .foregroundStyle(NenColor.textMuted)
            if canClear {
                Button(action: recorder.clear) {
                    NenIcon(.closeCircleFill)
                        .foregroundStyle(NenColor.textMuted)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear shortcut")
                .help("Clear shortcut")
            }
        }
        .padding(.leading, NenSpacing.s3)
        .padding(.trailing, canClear ? NenSpacing.s1 * 1.5 : NenSpacing.s3)
        .frame(height: NenKeyCapSize.side)
        .background(shape.fill(NenColor.bg))
        .overlay { shape.inset(by: -NenStroke.hairline).strokeBorder(NenColor.brand, lineWidth: NenStroke.hairline) }
        .fixedSize()
    }

    private func start() {
        // Recording ends when its window loses the keyboard, so it can't start without one.
        guard let window = NSApp.keyWindow else { return }
        recorder.start(shortcut, in: window)
    }
}
