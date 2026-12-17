import SwiftUI

// The rest of this page is #57.

extension Setting {
    static let theme = Setting(
        id: "theme", page: .appearance, title: String(localized: "Theme"),
        summary: String(localized: "Choose the colour of the window"), keywords: String(localized: "color dark light"), isAvailable: false
    )
    static let playVideosOnHover = Setting(
        id: "playVideosOnHover", page: .appearance, title: String(localized: "Play videos on hover"),
        summary: String(localized: "Videos stay still until you point at them"), isAvailable: false
    )
    static let cardSize = Setting(
        id: "cardSize", page: .appearance, title: String(localized: "Card size"),
        summary: String(localized: "How large saves appear in the grid"), isAvailable: false
    )
    static let titlesOnCards = Setting(
        id: "titlesOnCards", page: .appearance, title: String(localized: "Titles on cards"),
        summary: String(localized: "Show the title under each save"), isAvailable: false
    )
    static let font = Setting(
        id: "font", page: .appearance, title: String(localized: "Font"),
        summary: String(localized: "Choose the typeface Nen uses"), isAvailable: false
    )

    static let appearance = [theme, playVideosOnHover, cardSize, titlesOnCards, font]
}

struct AppearanceSettings: View {
    @Environment(\.nenTheme) private var theme

    var body: some View {
        SettingsSection(String(localized: "Theme")) {
            SettingRow(.theme) { NenMenuValue(theme.name) }
        }
        SettingsSection(String(localized: "Library")) {
            SettingRow(.playVideosOnHover) { NenSwitch(Setting.playVideosOnHover.title, isOn: .constant(false)) }
            SettingRow(.cardSize) { NenMenuValue(String(localized: "Medium")) }
            SettingRow(.titlesOnCards) { NenSwitch(Setting.titlesOnCards.title, isOn: .constant(false)) }
            SettingRow(.font) { NenMenuValue(String(localized: "Zen Old Mincho")) }
        }
    }
}
