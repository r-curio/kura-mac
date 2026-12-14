import AppKit
import KeyboardShortcuts
import Testing
@testable import Kura

struct KuraShortcutTests {
    @Test func coversEveryCaptureShortcutFromTheSpec() {
        #expect(Set(KuraShortcut.allCases) == [.capturePanel, .screenshot, .savePage, .saveQuote])
    }

    @Test func storageNamesAreUniqueAndValid() {
        let names = KuraShortcut.allCases.map(\.name.rawValue)
        #expect(Set(names).count == names.count)
        for name in names {
            #expect(!name.isEmpty)
            #expect(!name.contains("."), "KeyboardShortcuts names can't contain a dot")
        }
    }

    @Test func namesCarryTheirDefaults() {
        for shortcut in KuraShortcut.allCases {
            #expect(shortcut.name.initialShortcut == shortcut.defaultShortcut)
        }
    }

    @Test func defaultShortcutsAreUnique() {
        let defaults = KuraShortcut.allCases.map(\.defaultShortcut)
        #expect(Set(defaults).count == defaults.count)
    }

    @Test(arguments: KuraShortcut.allCases)
    func defaultUsesControlOptionCommand(shortcut: KuraShortcut) {
        let modifiers = shortcut.defaultShortcut.modifiers
            .intersection([.control, .option, .command, .shift])
        #expect(modifiers == [.control, .option, .command])
        #expect(shortcut.defaultShortcut.key != nil)
    }

    @MainActor
    @Test(arguments: KuraShortcut.allCases)
    func defaultIsNotTakenBySystem(shortcut: KuraShortcut) {
        #expect(!shortcut.defaultShortcut.isTakenBySystem)
    }

    @Test func titlesAreUniqueAndFollowTheDesignRules() {
        let titles = KuraShortcut.allCases.map(\.title)
        #expect(Set(titles).count == titles.count)
        for title in titles {
            #expect(!title.hasSuffix("."))
            #expect(title.first?.isUppercase == true)
        }
    }

    @Test func eachShortcutTriggersItsOwnAction() {
        let actions = KuraShortcut.allCases.map(\.action)
        #expect(Set(actions).count == actions.count)
        #expect(KuraShortcut.capturePanel.action == .showCapturePanel)
        #expect(KuraShortcut.screenshot.action == .takeScreenshot)
        #expect(KuraShortcut.savePage.action == .savePage)
        #expect(KuraShortcut.saveQuote.action == .saveQuote)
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
