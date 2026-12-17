import SwiftUI

// The rest of this page is #58, once there is sync (#5).

extension Setting {
    static let syncWithICloud = Setting(
        id: "syncWithICloud", page: .sync, title: String(localized: "Sync with iCloud Drive"),
        summary: String(localized: "Keep the same library on all your Macs"), isAvailable: false
    )
    static let syncFrequency = Setting(
        id: "syncFrequency", page: .sync, title: String(localized: "How often to sync"),
        summary: String(localized: "iCloud chooses the best time"), isAvailable: false
    )
    static let conflictingEdits = Setting(
        id: "conflictingEdits", page: .sync, title: String(localized: "Conflicting edits"),
        summary: String(localized: "Which edit to keep when two clash"), isAvailable: false
    )
    static let phoneApp = Setting(
        id: "phoneApp", page: .sync, title: String(localized: "iPhone app"),
        summary: String(localized: "Save things from your phone"), isAvailable: false
    )
    static let libraryLocation = Setting(
        id: "libraryLocation", page: .sync, title: String(localized: "Library location"),
        summary: String(localized: "The folder your saves are in"), keywords: String(localized: "files Finder"), isAvailable: false
    )
    static let exportLibrary = Setting(
        id: "exportLibrary", page: .sync, title: String(localized: "Export library"),
        summary: String(localized: "Save a copy of everything as files"), keywords: String(localized: "backup"), isAvailable: false
    )

    static let sync = [syncWithICloud, syncFrequency, conflictingEdits, phoneApp, libraryLocation, exportLibrary]
}

struct SyncSettings: View {
    var body: some View {
        SettingsSection(String(localized: "iCloud")) {
            SettingRow(.syncWithICloud) { NenSwitch(Setting.syncWithICloud.title, isOn: .constant(false)) }
            SettingRow(.syncFrequency) { NenMenuValue(String(localized: "Automatic")) }
            SettingRow(.conflictingEdits) { NenMenuValue(String(localized: "Newest")) }
            SettingRow(.phoneApp) { SettingNote(String(localized: "Coming later")) }
        }
        SettingsSection(String(localized: "Library")) {
            SettingRow(.libraryLocation) { Button("Show in Finder") {}.buttonStyle(.nen()) }
            SettingRow(.exportLibrary) { Button("Export") {}.buttonStyle(.nen()) }
        }
    }
}
