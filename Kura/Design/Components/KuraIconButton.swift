import SwiftUI

/// A square button holding one icon. Its accessibility label is required, because the
/// icon carries no visible text.
struct KuraIconButton: View {
    let systemImage: String
    let label: String
    var size: KuraControlSize = .regular
    let action: () -> Void

    init(_ label: String, systemImage: String, size: KuraControlSize = .regular, action: @escaping () -> Void) {
        self.label = label
        self.systemImage = systemImage
        self.size = size
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            KuraIcon(systemImage, size: size.iconSize)
        }
        .buttonStyle(KuraIconButtonStyle(size: size))
        .accessibilityLabel(label)
        .help(label)
    }
}

struct KuraIconButtonStyle: ButtonStyle {
    var size: KuraControlSize = .regular

    func makeBody(configuration: Configuration) -> some View {
        KuraIconButtonBody(configuration: configuration, size: size)
    }
}

private struct KuraIconButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let size: KuraControlSize

    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: KuraRadius.sm, style: .continuous)
        configuration.label
            .foregroundStyle(KuraColor.text)
            .frame(width: size.height, height: size.height)
            .background(shape.fill(isHovered && isEnabled ? KuraColor.surface : .clear))
            .overlay(shape.strokeBorder(KuraColor.borderStrong, lineWidth: KuraStroke.hairline))
            .contentShape(shape)
            .opacity(isEnabled && !configuration.isPressed ? 1 : KuraOpacity.muted)
            .onHover { isHovered = $0 }
    }
}
