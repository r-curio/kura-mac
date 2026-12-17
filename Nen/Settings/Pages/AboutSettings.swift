import SwiftUI

// The rest of this page is #60, with licences (#30) and updates (#31).

extension Setting {
    static let version = Setting(
        id: "version", page: .about, title: String(localized: "Version"),
        summary: String(localized: "The copy of Nen on this Mac")
    )
    static let updateAutomatically = Setting(
        id: "updateAutomatically", page: .about, title: String(localized: "Update automatically"),
        summary: String(localized: "Install new versions when you quit Nen"), keywords: String(localized: "check for updates"), isAvailable: false
    )
    static let licenceKey = Setting(
        id: "licenceKey", page: .about, title: String(localized: "Licence key"),
        summary: String(localized: "Use Nen after the trial"), keywords: String(localized: "license buy"), isAvailable: false
    )
    static let account = Setting(
        id: "account", page: .about, title: String(localized: "Account"),
        summary: String(localized: "Nen works without one"), isAvailable: false
    )
    static let sendFeedback = Setting(
        id: "sendFeedback", page: .about, title: String(localized: "Send feedback"),
        summary: String(localized: "Tell us what to fix or add"), isAvailable: false
    )
    static let credits = Setting(
        id: "credits", page: .about, title: String(localized: "Credits"),
        summary: String(localized: "The open source work inside Nen"), keywords: String(localized: "licences licenses"), isAvailable: false
    )

    static let about = [version, updateAutomatically, licenceKey, account, sendFeedback, credits]
}

struct AboutSettings: View {
    var body: some View {
        SettingsSection(String(localized: "Updates")) {
            SettingRow(.version) { SettingNote(Self.appVersion) }
            SettingRow(.updateAutomatically) { NenSwitch(Setting.updateAutomatically.title, isOn: .constant(false)) }
        }
        SettingsSection(String(localized: "Licence")) {
            SettingRow(.licenceKey) { SettingNote(String(localized: "Coming later")) }
            SettingRow(.account) { SettingNote(String(localized: "Not needed")) }
        }
        SettingsSection(String(localized: "More")) {
            SettingRow(.sendFeedback) { Button("Write") {}.buttonStyle(.nen()) }
            SettingRow(.credits) { Button("Show") {}.buttonStyle(.nen()) }
        }
    }

    static var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }
}
