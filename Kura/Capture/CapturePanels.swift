import AppKit
import SwiftUI

/// What Kura shows after a capture or a drop. Confirmations go out as macOS notifications
/// (`SaveNotifier`); the toast here is only the fallback when notifications are off. Floating
/// windows keep the standard macOS window shadow and have no border, per the design rules.
@MainActor
enum CapturePanels {
    private static var toast: NSPanel?
    private static var toastDismissal: Task<Void, Never>?
    private static var permissionPanel: NSPanel?

    // MARK: - Save confirmations

    /// Confirms a save with a macOS notification, such as “Saved to Inbox”. When notifications
    /// are off for Kura, a brief toast near the top of `display` says the same thing instead.
    static func showSaved(thumbnail: CGImage?, on display: CaptureDisplay?, place: SavedPlace = .inbox) {
        SaveNotifier.shared.post(.saved(place), thumbnail: thumbnail) {
            showToast(SavedToast(thumbnail: thumbnail, place: place), on: display)
        }
    }

    static func showFailed(on display: CaptureDisplay?) {
        showMessage(String(localized: "Couldn’t save the screenshot"), on: display)
    }

    /// Says why something wasn't saved, as a notification, or a toast when notifications are off.
    static func showMessage(_ message: String, on display: CaptureDisplay?) {
        SaveNotifier.shared.post(.problem(message)) {
            showToast(MessageToast(message: message), on: display)
        }
    }

    private static func showToast(_ content: some View, on display: CaptureDisplay?) {
        toastDismissal?.cancel()
        toast?.orderOut(nil)

        let panel = floatingPanel(content: content)
        let screenFrame = screen(for: display)?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero
        let size = panel.frame.size
        panel.setFrameOrigin(CGPoint(x: screenFrame.midX - size.width / 2, y: screenFrame.maxY - size.height - KuraSpacing.s5))
        panel.alphaValue = 0
        panel.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { $0.duration = 0.15; panel.animator().alphaValue = 1 }
        toast = panel

        toastDismissal = Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.6))
            guard !Task.isCancelled, toast === panel else { return }
            await NSAnimationContext.runAnimationGroup { $0.duration = 0.3; panel.animator().alphaValue = 0 }
            guard toast === panel else { return }
            panel.orderOut(nil)
            toast = nil
        }
    }

    // MARK: - Screen Recording

    /// Explains how to turn Screen Recording back on, with a button straight to the right pane.
    static func showScreenRecordingOff() {
        permissionPanel?.orderOut(nil)
        let panel = floatingPanel(content: ScreenRecordingOffView(
            openSettings: {
                closePermissionPanel()
                // Puts Kura back in the Screen Recording list if it was reset, so there is a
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
            .background(KuraColor.bg)
            .clipShape(RoundedRectangle(cornerRadius: KuraRadius.md, style: .continuous)))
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

    private static func screen(for display: CaptureDisplay?) -> NSScreen? {
        guard let display else { return nil }
        return NSScreen.screens.first { CaptureDisplay(screen: $0)?.id == display.id }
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

/// Where something was saved, as the saved toast names it.
enum SavedPlace: Equatable, Sendable {
    case inbox
    case space(String)
}

private struct SavedToast: View {
    let thumbnail: CGImage?
    let place: SavedPlace

    private var title: String { SaveNote.saved(place).title }

    var body: some View {
        HStack(spacing: KuraSpacing.s3) {
            if let thumbnail {
                Image(decorative: thumbnail, scale: 1)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: KuraSpacing.s6, height: KuraSpacing.s6)
                    .clipShape(RoundedRectangle(cornerRadius: KuraRadius.sm, style: .continuous))
            }
            Text(title)
                .kuraText(.sm.weight(.medium))
                .foregroundStyle(KuraColor.text)
            // The amber dot means unsorted, so it only shows for the Inbox.
            if place == .inbox {
                Circle()
                    .fill(KuraColor.accent)
                    .frame(width: KuraSpacing.s2, height: KuraSpacing.s2)
            }
        }
        .padding(.vertical, KuraSpacing.s2)
        .padding(.leading, thumbnail == nil ? KuraSpacing.s4 : KuraSpacing.s2)
        .padding(.trailing, KuraSpacing.s4)
    }
}

private struct MessageToast: View {
    let message: String

    var body: some View {
        Text(message)
            .kuraText(.sm.weight(.medium))
            .foregroundStyle(KuraColor.text)
            .padding(.vertical, KuraSpacing.s3)
            .padding(.horizontal, KuraSpacing.s4)
    }
}

private struct ScreenRecordingOffView: View {
    let openSettings: () -> Void
    let dismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: KuraSpacing.s5) {
            Text("Turn on Kura in Screen Recording to take screenshots")
                .kuraText(.title)
                .foregroundStyle(KuraColor.text)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: KuraSpacing.s2) {
                Spacer()
                Button("Not now", action: dismiss)
                    .buttonStyle(.kura())
                    .keyboardShortcut(.cancelAction)
                Button("Open System Settings", action: openSettings)
                    .buttonStyle(.kura(.primary))
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(KuraSpacing.s5)
        .frame(width: KuraContainer.sm)
    }
}
