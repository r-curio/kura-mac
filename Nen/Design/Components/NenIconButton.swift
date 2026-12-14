import SwiftUI

/// A square button holding one icon. Its accessibility label is required, because the
/// icon carries no visible text.
struct NenIconButton: View {
    let systemImage: String
    let label: String
    var size: NenControlSize = .regular
    let action: () -> Void

    init(_ label: String, systemImage: String, size: NenControlSize = .regular, action: @escaping () -> Void) {
        self.label = label
        self.systemImage = systemImage
        self.size = size
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            NenIcon(systemImage, size: size.iconSize)
        }
        .buttonStyle(NenIconButtonStyle(size: size))
        .accessibilityLabel(label)
        .help(label)
    }
}

struct NenIconButtonStyle: ButtonStyle {
    var size: NenControlSize = .regular

    func makeBody(configuration: Configuration) -> some View {
        NenIconButtonBody(configuration: configuration, size: size)
    }
}

private struct NenIconButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let size: NenControlSize

    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        configuration.label
            .foregroundStyle(NenColor.text)
            .frame(width: size.height, height: size.height)
            .background(shape.fill(isHovered && isEnabled ? NenColor.surface : .clear))
            .overlay(shape.strokeBorder(NenColor.borderStrong, lineWidth: NenStroke.hairline))
            .contentShape(shape)
            .opacity(isEnabled && !configuration.isPressed ? 1 : NenOpacity.muted)
            .onHover { isHovered = $0 }
    }
}
