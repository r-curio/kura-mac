import SwiftUI

enum SettingsMetrics {
    static let windowWidth = NenSpacing.s5 * 25
    static let rowHeight = NenSpacing.s7 + NenSpacing.s1
    /// Tabs are equally wide, whatever their label.
    static let tabWidth = NenSpacing.s9
}

enum SettingsTab: String, CaseIterable {
    case shortcuts
    case ai

    var title: String {
        switch self {
        case .shortcuts: String(localized: "Shortcuts")
        case .ai: String(localized: "AI")
        }
    }

    var icon: NenIconName {
        switch self {
        case .shortcuts: .keyboardLine
        case .ai: .sparklesFill
        }
    }
}

struct SettingsView: View {
    @AppStorage("SettingsTab") private var tab = SettingsTab.shortcuts

    var body: some View {
        VStack(spacing: NenSpacing.s5) {
            // Level with the window's close button.
            Text("Settings")
                .nenText(.sm.weight(.semibold))
                .foregroundStyle(NenColor.text)
                .frame(height: NenSpacing.s6)
                .padding(.bottom, -NenSpacing.s4)
                .accessibilityHidden(true)
            HStack(spacing: NenSpacing.s2) {
                ForEach(SettingsTab.allCases, id: \.self) { item in
                    SettingsTabButton(tab: item, isSelected: item == tab) { tab = item }
                }
            }
            switch tab {
            case .shortcuts: ShortcutsSettingsView()
            case .ai: AISettingsView()
            }
        }
        .padding(.horizontal, NenSpacing.s6)
        .padding(.bottom, NenSpacing.s6)
        .frame(width: SettingsMetrics.windowWidth)
        .background(NenColor.bg)
    }
}

private struct SettingsTabButton: View {
    let tab: SettingsTab
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        Button(action: action) {
            VStack(spacing: NenSpacing.s1) {
                NenIcon(tab.icon)
                Text(tab.title)
                    .nenText(.xs.weight(.medium))
            }
            .foregroundStyle(NenColor.text)
            .padding(.vertical, NenSpacing.s2)
            .frame(width: SettingsMetrics.tabWidth)
            .background(shape.fill(isSelected ? NenColor.surface : .clear))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// One setting: icon and name on the left, its control on the right.
struct SettingsRow<Control: View>: View {
    let title: String
    let icon: NenIconName
    @ViewBuilder var control: Control

    var body: some View {
        HStack(spacing: NenSpacing.s3) {
            NenIcon(icon)
            Text(title)
                .nenText(.sm)
            Spacer()
            control
        }
        .foregroundStyle(NenColor.text)
        .frame(height: SettingsMetrics.rowHeight)
    }
}
