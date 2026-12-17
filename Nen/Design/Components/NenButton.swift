import SwiftUI

/// Nen's button. Secondary buttons have a hairline `borderStrong` outline; the theme's
/// `fill` is kept for the one primary action on screen.
struct NenButtonStyle: ButtonStyle {
    enum Prominence: Sendable, CaseIterable {
        case primary, secondary
    }

    var prominence: Prominence = .secondary
    var size: NenControlSize = .regular

    func makeBody(configuration: Configuration) -> some View {
        NenButtonBody(configuration: configuration, prominence: prominence, size: size)
    }
}

private struct NenButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let prominence: NenButtonStyle.Prominence
    let size: NenControlSize

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.nenTheme) private var theme
    @Environment(\.fadesWhenDisabled) private var fadesWhenDisabled
    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        configuration.label
            .labelStyle(NenButtonLabelStyle(iconSize: size.iconSize))
            .nenText(size.textStyle.weight(.medium))
            .lineLimit(1)
            .foregroundStyle(foreground)
            .padding(.horizontal, size.horizontalPadding)
            .frame(height: size.height)
            .background(shape.fill(fill))
            .overlay {
                if prominence == .secondary {
                    shape.strokeBorder(NenColor.borderStrong, lineWidth: NenStroke.hairline)
                }
            }
            .contentShape(shape)
            .opacity((isEnabled || !fadesWhenDisabled) && !configuration.isPressed ? NenOpacity.full : NenOpacity.muted)
            .onHover { isHovered = $0 }
    }

    private var foreground: Color {
        prominence == .primary ? NenColor.onDark : NenColor.text
    }

    private var fill: Color {
        switch prominence {
        case .primary: theme.fill.color
        case .secondary: isHovered && isEnabled ? NenColor.surface : .clear
        }
    }
}

/// Icon then title, `spacing-2` apart, with the icon at the control's icon size.
struct NenButtonLabelStyle: LabelStyle {
    var iconSize: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: NenSpacing.s2) {
            configuration.icon
                .font(.system(size: iconSize, weight: .regular))
                .imageScale(.medium)
                .frame(width: iconSize, height: iconSize)
            configuration.title
        }
    }
}

extension EnvironmentValues {
    /// Off inside something that is already faded as a whole, so its buttons don't fade twice.
    @Entry var fadesWhenDisabled = true
}

extension ButtonStyle where Self == NenButtonStyle {
    static func nen(_ prominence: NenButtonStyle.Prominence = .secondary, size: NenControlSize = .regular) -> NenButtonStyle {
        NenButtonStyle(prominence: prominence, size: size)
    }
}
