import AppKit
import SwiftUI

/// The AI tab: the read-only MCP server, off until turned on here.
struct AISettingsView: View {
    @AppStorage(MCPSetting.key) private var isServerOn = false

    var body: some View {
        VStack(spacing: NenSpacing.s2) {
            SettingsRow(title: String(localized: "MCP server"), icon: .plugin2Line) {
                Toggle("MCP server", isOn: $isServerOn)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .tint(NenColor.brand)
            }
            if isServerOn {
                ConfigurationBox(text: MCPSetting.configuration)
            }
        }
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
