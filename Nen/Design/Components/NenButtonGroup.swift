import SwiftUI

/// Icon buttons that belong together, side by side on one rounded ground. On the sheet the ground
/// is white with a hairline; on the window it is a light wash in the theme's colours.
struct NenButtonGroup<Buttons: View>: View {
    var isOnWindow = false
    @ViewBuilder var buttons: Buttons

    @Environment(\.nenTheme) private var theme

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.md, style: .continuous)
        HStack(spacing: NenSpacing.s1 / 2) { buttons }
            .padding(NenSpacing.s1 / 2)
            .background(shape.fill(isOnWindow ? theme.group.color : NenColor.bg))
            .overlay {
                if !isOnWindow { shape.strokeBorder(NenColor.ring, lineWidth: NenStroke.hairline).padding(-NenStroke.hairline) }
            }
            .environment(\.isOnWindow, isOnWindow)
            .accessibilityElement(children: .contain)
    }
}

/// One button in a `NenButtonGroup`.
struct NenGroupButton: View {
    let label: String
    let icon: NenIconName
    let action: () -> Void

    init(_ label: String, icon: NenIconName, action: @escaping () -> Void) {
        self.label = label
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) { NenIcon(icon) }
            .buttonStyle(NenGroupButtonStyle())
            .accessibilityLabel(label)
            .help(label)
    }
}

/// The look of a button in a group, also worn by menus that open from one.
struct NenGroupButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        NenGroupButtonBody(configuration: configuration)
    }
}

private struct NenGroupButtonBody: View {
    let configuration: ButtonStyleConfiguration

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.isOnWindow) private var isOnWindow
    @Environment(\.nenTheme) private var theme
    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        let size = isOnWindow ? NenGroupSize.onWindow : NenGroupSize.onSheet
        configuration.label
            .foregroundStyle(isOnWindow ? theme.onWindowIcon.color : isEnabled ? NenColor.brand : NenColor.iconOff)
            .frame(width: size.width, height: size.height)
            .background(shape.fill(hover))
            .contentShape(shape)
            .opacity(configuration.isPressed || (isOnWindow && !isEnabled) ? NenOpacity.muted : NenOpacity.full)
            .onHover { isHovered = $0 }
    }

    private var hover: Color {
        guard isHovered, isEnabled else { return .clear }
        return isOnWindow ? theme.selected.color : NenColor.surface
    }
}

private extension EnvironmentValues {
    @Entry var isOnWindow = false
}
