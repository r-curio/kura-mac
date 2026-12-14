import SwiftUI

/// Kura's button. Secondary buttons have a hairline `borderStrong` outline; the dark
/// `text` fill is kept for the one primary action on screen.
struct KuraButtonStyle: ButtonStyle {
    enum Prominence: Sendable, CaseIterable {
        case primary, secondary
    }

    var prominence: Prominence = .secondary
    var size: KuraControlSize = .regular

    func makeBody(configuration: Configuration) -> some View {
        KuraButtonBody(configuration: configuration, prominence: prominence, size: size)
    }
}

private struct KuraButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let prominence: KuraButtonStyle.Prominence
    let size: KuraControlSize

    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: KuraRadius.sm, style: .continuous)
        configuration.label
            .labelStyle(KuraButtonLabelStyle(iconSize: size.iconSize))
            .kuraText(size.textStyle.weight(.medium))
            .lineLimit(1)
            .foregroundStyle(foreground)
            .padding(.horizontal, size.horizontalPadding)
            .frame(height: size.height)
            .background(shape.fill(fill))
            .overlay {
                if prominence == .secondary {
                    shape.strokeBorder(KuraColor.borderStrong, lineWidth: KuraStroke.hairline)
                }
            }
            .contentShape(shape)
            .opacity(isEnabled && !configuration.isPressed ? 1 : KuraOpacity.muted)
            .onHover { isHovered = $0 }
    }

    private var foreground: Color {
        prominence == .primary ? KuraColor.onDark : KuraColor.text
    }

    private var fill: Color {
        switch prominence {
        case .primary: KuraColor.text
        case .secondary: isHovered && isEnabled ? KuraColor.surface : .clear
        }
    }
}

/// Icon then title, `spacing-2` apart, with the icon at the control's icon size.
struct KuraButtonLabelStyle: LabelStyle {
    var iconSize: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: KuraSpacing.s2) {
            configuration.icon
                .font(.system(size: iconSize, weight: .regular))
                .imageScale(.medium)
                .frame(width: iconSize, height: iconSize)
            configuration.title
        }
    }
}

extension ButtonStyle where Self == KuraButtonStyle {
    static func kura(_ prominence: KuraButtonStyle.Prominence = .secondary, size: KuraControlSize = .regular) -> KuraButtonStyle {
        KuraButtonStyle(prominence: prominence, size: size)
    }
}
