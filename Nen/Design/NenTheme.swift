import Observation
import SwiftUI

/// The colour the window wears. The sheet inside it is the same in every theme; only the window
/// around it, what is drawn on the window, and solid fills such as the primary button change.
/// Every value comes from the Paper file "Nen · Midnight", board "Icons, sidebar in every theme".
enum NenTheme: String, CaseIterable, Sendable {
    case midnight, denim, aizome, sumi, sakura

    var name: String {
        switch self {
        case .midnight: String(localized: "Midnight")
        case .denim: String(localized: "Denim")
        case .aizome: String(localized: "Aizome")
        case .sumi: String(localized: "Sumi")
        case .sakura: String(localized: "Sakura")
        }
    }

    /// Whether the window is dark, so macOS draws its buttons, menus and alerts to match.
    var isDark: Bool { self != .sakura }

    /// The window itself, behind the sidebar and around the sheet.
    var window: ColorToken {
        switch self {
        case .midnight: token("window", 0x12233C)
        case .denim: token("window", 0x3A5378)
        case .aizome: token("window", 0x1B4350)
        case .sumi: token("window", 0x1E2127)
        case .sakura: token("window", 0xF0C4CE)
        }
    }

    /// Text on the window.
    var onWindow: ColorToken { token("on-window", isDark ? 0xF5F0E6 : 0x3A1523) }

    /// Counts, headings and quiet actions on the window.
    var onWindowMuted: ColorToken {
        switch self {
        case .midnight: token("on-window-muted", 0xA8B6CB)
        case .denim: token("on-window-muted", 0xD0D9E5)
        case .aizome: token("on-window-muted", 0xB4CACF)
        case .sumi: token("on-window-muted", 0xABAFB8)
        case .sakura: token("on-window-muted", 0x75394E)
        }
    }

    /// Icons on the window.
    var onWindowIcon: ColorToken { token("on-window-icon", isDark ? 0xF5F0E6 : 0x5B2138) }

    /// Behind the current place in the sidebar.
    var selected: ColorToken { token("selected", 0xFFFFFF, isDark ? 0.12 : 0.5) }

    /// Behind grouped buttons on the window.
    var group: ColorToken { token("group", 0xFFFFFF, isDark ? 0.1 : 0.5) }

    /// Behind a hovered row.
    var wash: ColorToken { token("wash", 0xFFFFFF, isDark ? 0.06 : 0.3) }

    /// The unsorted dot on the window. Lighter on the mid-tone windows, where the usual
    /// vermilion sinks in.
    var unsorted: ColorToken {
        switch self {
        case .midnight, .sumi: token("unsorted", 0xD8402A)
        case .denim, .aizome: token("unsorted", 0xFF7B63)
        case .sakura: token("unsorted", 0xC9301C)
        }
    }

    /// The same dot on a hovered or selected row, whose wash would otherwise swallow it.
    var unsortedOnWash: ColorToken {
        switch self {
        case .midnight, .sumi: token("unsorted-on-wash", 0xFF7B63)
        case .denim, .aizome: token("unsorted-on-wash", 0xFFA896)
        case .sakura: token("unsorted-on-wash", 0xC9301C)
        }
    }

    /// The faint 念 at the foot of the sidebar.
    var stamp: ColorToken { isDark ? token("stamp", 0xFFFFFF, 0.05) : token("stamp", 0x5B2138, 0.07) }

    /// A solid fill on the sheet: the primary button and switches that are on. The window colour,
    /// except on Sakura, where white text would not be readable on it.
    var fill: ColorToken { isDark ? token("fill", window.value) : token("fill", 0x5B2138) }

    var tokens: [ColorToken] {
        [window, onWindow, onWindowMuted, onWindowIcon, selected, group, wash, unsorted, unsortedOnWash, stamp, fill]
    }

    private func token(_ name: String, _ value: UInt32, _ opacity: Double = 1) -> ColorToken {
        ColorToken(name: name, value: value, opacity: opacity)
    }
}

/// The theme in use, remembered between launches. Views read it from the environment.
@MainActor
@Observable
final class ThemeStore {
    static let shared = ThemeStore()
    static let key = "Theme"

    var theme: NenTheme {
        didSet { defaults.set(theme.rawValue, forKey: Self.key) }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        theme = defaults.string(forKey: Self.key).flatMap(NenTheme.init) ?? .midnight
    }
}

extension EnvironmentValues {
    @Entry var nenTheme = NenTheme.midnight
}
