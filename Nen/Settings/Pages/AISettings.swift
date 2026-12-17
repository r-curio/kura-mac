import AppKit
import SwiftUI

// The rest of this page is #59.

extension Setting {
    static let writeTitles = Setting(
        id: "writeTitles", page: .ai, title: String(localized: "Write titles and tags"),
        summary: String(localized: "Name and tag each new save"), isAvailable: false
    )
    static let suggestSpace = Setting(
        id: "suggestSpace", page: .ai, title: String(localized: "Suggest a Space"),
        summary: String(localized: "Offer a place for each new save"), isAvailable: false
    )
    static let similarSaves = Setting(
        id: "similarSaves", page: .ai, title: String(localized: "Similar saves"),
        summary: String(localized: "Show saves that look alike"), isAvailable: false
    )
    static let searchByMeaning = Setting(
        id: "searchByMeaning", page: .ai, title: String(localized: "Search by meaning"),
        summary: String(localized: "Find saves without the exact words"), isAvailable: false
    )
    static let textInScreenshots = Setting(
        id: "textInScreenshots", page: .ai, title: String(localized: "Text in screenshots"),
        summary: String(localized: "Find words inside your screenshots"), keywords: String(localized: "OCR"), isAvailable: false
    )
    static let mcpServer = Setting(
        id: "mcpServer", page: .ai, title: String(localized: "MCP server"),
        summary: String(localized: "Let your other AI apps search and read your library"),
        keywords: String(localized: "connect setup configuration Claude ChatGPT")
    )

    static let ai = [writeTitles, suggestSpace, similarSaves, searchByMeaning, textInScreenshots, mcpServer]
}

struct AISettings: View {
    /// The read-only MCP server, off until turned on here.
    @AppStorage(MCPSetting.key) private var isServerOn = false

    var body: some View {
        SettingsSection(String(localized: "Organising")) {
            later(.writeTitles)
            later(.suggestSpace)
        }
        SettingsSection(String(localized: "Finding")) {
            later(.similarSaves)
            later(.searchByMeaning)
            later(.textInScreenshots)
        }
        SettingsSection(String(localized: "Connect your AI")) {
            SettingRow(.mcpServer) { NenSwitch(Setting.mcpServer.title, isOn: $isServerOn) }
            if isServerOn {
                ConfigurationBox(text: MCPSetting.configuration)
                    .padding([.horizontal, .bottom], SettingsMetrics.rowPadding)
            }
        }
    }

    private func later(_ setting: Setting) -> some View {
        SettingRow(setting) { NenSwitch(setting.title, isOn: .constant(false)) }
    }
}

/// Text to paste somewhere else, with a button that copies it.
private struct ConfigurationBox: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: NenTextSize.xs, design: .monospaced))
            .lineSpacing(NenSpacing.s1)
            .foregroundStyle(NenColor.text)
            .textSelection(.enabled)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(NenSpacing.s4)
            .background(NenColor.surface, in: RoundedRectangle(cornerRadius: NenRadius.md, style: .continuous))
            .overlay(alignment: .topTrailing) {
                Button("Copy") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(text, forType: .string)
                }
                .buttonStyle(.nen(size: .small))
                .padding(NenSpacing.s3)
            }
    }
}
