import AppKit
import KeyboardShortcuts

/// The global shortcuts Nen registers, with their default key combinations.
///
/// Every default uses Control-Option-Command plus a letter. That chord is rarely
/// used by apps (they favour Command, Shift-Command and Option-Command), macOS
/// reserves only a handful of non-letter combinations with it, and window
/// managers such as Rectangle and Magnet stick to Control-Option or arrow keys.
/// Users can change or clear each one in Settings.
enum NenShortcut: String, CaseIterable, Sendable {
    case capturePanel
    case screenshot
    case savePage
    case saveQuote

    /// The KeyboardShortcuts name, which is also the key the user's choice is stored under.
    var name: KeyboardShortcuts.Name {
        switch self {
        case .capturePanel: .capturePanel
        case .screenshot: .screenshot
        case .savePage: .savePage
        case .saveQuote: .saveQuote
        }
    }

    /// The combination used until the user changes or clears it.
    var defaultShortcut: KeyboardShortcuts.Shortcut {
        let modifiers: NSEvent.ModifierFlags = [.control, .option, .command]
        return switch self {
        case .capturePanel: .init(.k, modifiers: modifiers)
        case .screenshot: .init(.s, modifiers: modifiers)
        case .savePage: .init(.l, modifiers: modifiers)
        case .saveQuote: .init(.t, modifiers: modifiers)
        }
    }

    /// The label shown next to the recorder in Settings.
    var title: String {
        switch self {
        case .capturePanel: "New capture"
        case .screenshot: "Take screenshot"
        case .savePage: "Save page"
        case .saveQuote: "Save quote"
        }
    }

    /// The SF Symbol next to the label in Settings.
    var icon: String {
        switch self {
        case .capturePanel: "plus"
        case .screenshot: "camera.viewfinder"
        case .savePage: "link"
        case .saveQuote: "quote.opening"
        }
    }

    /// What pressing the shortcut does.
    var action: AppAction {
        switch self {
        case .capturePanel: .showCapturePanel
        case .screenshot: .takeScreenshot
        case .savePage: .savePage
        case .saveQuote: .saveQuote
        }
    }
}

extension KeyboardShortcuts.Name {
    static let capturePanel = Self(NenShortcut.capturePanel.rawValue, initial: NenShortcut.capturePanel.defaultShortcut)
    static let screenshot = Self(NenShortcut.screenshot.rawValue, initial: NenShortcut.screenshot.defaultShortcut)
    static let savePage = Self(NenShortcut.savePage.rawValue, initial: NenShortcut.savePage.defaultShortcut)
    static let saveQuote = Self(NenShortcut.saveQuote.rawValue, initial: NenShortcut.saveQuote.defaultShortcut)
}
