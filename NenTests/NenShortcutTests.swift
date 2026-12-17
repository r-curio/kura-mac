import AppKit
import KeyboardShortcuts
import Testing
@testable import Nen

struct NenShortcutTests {
    @Test func coversEveryCaptureShortcutFromTheSpec() {
        #expect(Set(NenShortcut.allCases) == [.capturePanel, .screenshot, .savePage, .saveQuote])
    }

    @Test func storageNamesAreUniqueAndValid() {
        let names = NenShortcut.allCases.map(\.name.rawValue)
        #expect(Set(names).count == names.count)
        for name in names {
            #expect(!name.isEmpty)
            #expect(!name.contains("."), "KeyboardShortcuts names can't contain a dot")
        }
    }

    @Test func namesCarryTheirDefaults() {
        for shortcut in NenShortcut.allCases {
            #expect(shortcut.name.initialShortcut == shortcut.defaultShortcut)
        }
    }

    @Test func defaultShortcutsAreUnique() {
        let defaults = NenShortcut.allCases.map(\.defaultShortcut)
        #expect(Set(defaults).count == defaults.count)
    }

    @Test(arguments: NenShortcut.allCases)
    func defaultUsesAQuietChord(shortcut: NenShortcut) {
        let modifiers = shortcut.defaultShortcut.modifiers
            .intersection([.control, .option, .command, .shift])
        #expect(modifiers == (shortcut == .screenshot ? [.option, .command] : [.control, .option, .command]))
        #expect(shortcut.defaultShortcut.key != nil)
    }

    @Test func screenshotIsOptionCommandFour() {
        #expect(NenShortcut.screenshot.defaultShortcut == .init(.four, modifiers: [.option, .command]))
    }

    @MainActor
    @Test(arguments: NenShortcut.allCases)
    func defaultIsNotTakenBySystem(shortcut: NenShortcut) {
        #expect(!shortcut.defaultShortcut.isTakenBySystem)
    }

    @Test func titlesAreUniqueAndFollowTheDesignRules() {
        let titles = NenShortcut.allCases.map(\.setting.title)
        #expect(Set(titles).count == titles.count)
        for title in titles {
            #expect(!title.hasSuffix("."))
            #expect(title.first?.isUppercase == true)
        }
    }

    @Test func eachShortcutTriggersItsOwnAction() {
        let actions = NenShortcut.allCases.map(\.action)
        #expect(Set(actions).count == actions.count)
        #expect(NenShortcut.capturePanel.action == .showCapturePanel)
        #expect(NenShortcut.screenshot.action == .takeScreenshot)
        #expect(NenShortcut.savePage.action == .savePage)
        #expect(NenShortcut.saveQuote.action == .saveQuote)
    }
}

@MainActor
struct AppActionsTests {
    @Test func performRunsTheHandlerForThatActionOnly() {
        let actions = AppActions()
        var performed: [AppAction] = []
        actions.setHandler(for: .takeScreenshot) { performed.append(.takeScreenshot) }
        actions.setHandler(for: .openLibrary) { performed.append(.openLibrary) }

        actions.perform(.takeScreenshot)

        #expect(performed == [.takeScreenshot])
    }

    @Test func performWithoutAHandlerDoesNothing() {
        let actions = AppActions()
        #expect(!actions.hasHandler(for: .showCapturePanel))
        actions.perform(.showCapturePanel)
    }

    @Test func settingAHandlerReplacesTheOldOne() {
        let actions = AppActions()
        var calls: [String] = []
        actions.setHandler(for: .openSettings) { calls.append("old") }
        actions.setHandler(for: .openSettings) { calls.append("new") }

        actions.perform(.openSettings)

        #expect(calls == ["new"])
    }
}

/// Macs that ran Nen before have the first default, ⌃⌥⌘S, stored as if it had been chosen.
struct ScreenshotDefaultMoveTests {
    private let defaults = UserDefaults(suiteName: "NenTests-\(UUID().uuidString)")!
    private let key = NenShortcut.screenshot.storageKey
    private let old = KeyboardShortcuts.Shortcut(.s, modifiers: [.control, .option, .command])
    private let new = KeyboardShortcuts.Shortcut(.four, modifiers: [.option, .command])

    private func store(_ shortcut: KeyboardShortcuts.Shortcut, for action: NenShortcut = .screenshot) throws {
        defaults.set(String(decoding: try JSONEncoder().encode(shortcut), as: UTF8.self), forKey: action.storageKey)
    }

    private var stored: KeyboardShortcuts.Shortcut? {
        defaults.string(forKey: key).flatMap { try? JSONDecoder().decode(KeyboardShortcuts.Shortcut.self, from: Data($0.utf8)) }
    }

    /// The move reads KeyboardShortcuts' own storage, so it has to agree with it on where and how.
    @MainActor @Test func readsWhatKeyboardShortcutsWrites() throws {
        let saved = UserDefaults.standard.object(forKey: key)
        defer { UserDefaults.standard.set(saved, forKey: key) }
        _ = NenShortcut.screenshot.name
        UserDefaults.standard.set(String(decoding: try JSONEncoder().encode(old), as: UTF8.self), forKey: key)
        #expect(KeyboardShortcuts.getShortcut(for: .screenshot) == old)
    }

    @Test func theOldDefaultMoves() throws {
        try store(old)
        NenShortcut.moveScreenshotDefault(in: defaults)
        #expect(stored == new)
    }

    @Test func aNewMacIsLeftToTheNewDefault() {
        NenShortcut.moveScreenshotDefault(in: defaults)
        #expect(defaults.object(forKey: key) == nil)
    }

    @Test func aChosenShortcutIsKept() throws {
        let chosen = KeyboardShortcuts.Shortcut(.x, modifiers: [.control, .command])
        try store(chosen)
        NenShortcut.moveScreenshotDefault(in: defaults)
        #expect(stored == chosen)
    }

    @Test func aClearedShortcutStaysCleared() {
        defaults.set(false, forKey: key)
        NenShortcut.moveScreenshotDefault(in: defaults)
        #expect(defaults.object(forKey: key) as? Bool == false)
    }

    @Test func choosingTheOldDefaultAfterTheMoveIsKept() throws {
        try store(old)
        NenShortcut.moveScreenshotDefault(in: defaults)
        try store(old)
        NenShortcut.moveScreenshotDefault(in: defaults)
        #expect(stored == old)
    }

    @Test func choosingTheOldDefaultOnANewMacIsKept() throws {
        NenShortcut.moveScreenshotDefault(in: defaults)
        try store(old)
        NenShortcut.moveScreenshotDefault(in: defaults)
        #expect(stored == old)
    }

    @Test func staysPutWhenAnotherActionHasTheNewOne() throws {
        try store(old)
        try store(new, for: .savePage)
        NenShortcut.moveScreenshotDefault(in: defaults)
        #expect(stored == old)
    }
}
