import AppKit
import SwiftUI

/// What Nen shows after a capture or a drop. Save confirmations and errors are macOS
/// notifications (`SaveNotifier`). The one window here, the Screen Recording panel, keeps the
/// standard macOS window shadow and has no border, per the design rules.
@MainActor
enum CapturePanels {
    private static var permissionPanel: NSPanel?

    // MARK: - Save confirmations

    /// Confirms a save with a macOS notification, such as “Saved to Inbox”.
    static func showSaved(thumbnail: CGImage?, place: SavedPlace = .inbox) {
        SaveNotifier.shared.post(.saved(place), thumbnail: thumbnail)
    }

    static func showFailed() {
        showMessage(String(localized: "Couldn’t save the screenshot"))
    }

    /// Says why something wasn't saved, as a macOS notification.
    static func showMessage(_ message: String) {
        SaveNotifier.shared.post(.problem(message))
    }

    // MARK: - Screen Recording

    /// Explains how to turn Screen Recording back on, with a button straight to the right pane.
    static func showScreenRecordingOff() {
        permissionPanel?.orderOut(nil)
        let panel = floatingPanel(content: ScreenRecordingOffView(
            openSettings: {
                closePermissionPanel()
                // Puts Nen back in the Screen Recording list if it was reset, so there is a
                // switch to turn on. Done after the panel closes, so it can't cover a macOS prompt.
                ScreenRecordingPermission.request()
                NSWorkspace.shared.open(ScreenRecordingPermission.settingsURL)
            },
            dismiss: { closePermissionPanel() }
        ), canBecomeKey: true, onCancel: { closePermissionPanel() })
        panel.center()
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
        permissionPanel = panel
    }

    private static func closePermissionPanel() {
        permissionPanel?.orderOut(nil)
        permissionPanel = nil
    }

    // MARK: - Helpers

    private static func floatingPanel(content: some View, canBecomeKey: Bool = false, onCancel: (() -> Void)? = nil) -> NSPanel {
        let hosting = NSHostingView(rootView: content
            .environment(\.nenTheme, ThemeStore.shared.theme)
            .background(NenColor.bg)
            .clipShape(RoundedRectangle(cornerRadius: NenRadius.md, style: .continuous)))
        hosting.layoutSubtreeIfNeeded()
        let panel = FloatingPanel(
            contentRect: CGRect(origin: .zero, size: hosting.fittingSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.allowsKey = canBecomeKey
        panel.onCancel = onCancel
        panel.contentView = hosting
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .floating
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        panel.invalidateShadow()
        return panel
    }

}

private final class FloatingPanel: NSPanel {
    var allowsKey = false
    var onCancel: (() -> Void)?
    override var canBecomeKey: Bool { allowsKey }

    override func cancelOperation(_ sender: Any?) {
        onCancel?()
    }
}

/// Where something was saved, as the confirmation names it.
enum SavedPlace: Equatable, Sendable {
    case inbox
    case space(String)
}

private struct ScreenRecordingOffView: View {
    let openSettings: () -> Void
    let dismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: NenSpacing.s5) {
            Text("Turn on Nen in Screen Recording to take screenshots")
                .nenText(.title)
                .foregroundStyle(NenColor.text)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: NenSpacing.s2) {
                Spacer()
                Button("Not now", action: dismiss)
                    .buttonStyle(.nen())
                    .keyboardShortcut(.cancelAction)
                Button("Open System Settings", action: openSettings)
                    .buttonStyle(.nen(.primary))
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(NenSpacing.s5)
        .frame(width: NenContainer.sm)
    }
}
