import SwiftUI

/// A filter that is on. Clicking it takes it off.
struct NenFilterChip<Icon: View>: View {
    let name: String
    let remove: () -> Void
    let icon: Icon

    init(_ name: String, remove: @escaping () -> Void, @ViewBuilder icon: () -> Icon) {
        self.name = name
        self.remove = remove
        self.icon = icon()
    }

    @State private var isHovered = false

    var body: some View {
        let size = NenControlSize.small
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        Button(action: remove) {
            HStack(spacing: NenSpacing.s2) {
                icon
                Text(name)
                    .nenText(size.textStyle.weight(.medium))
                    .lineLimit(1)
                NenIcon(.closeLine, size: NenIconSize.small)
                    .foregroundStyle(isHovered ? NenColor.text : NenColor.textMuted)
            }
            .foregroundStyle(NenColor.text)
            .padding(.horizontal, size.horizontalPadding)
            .frame(height: size.height)
            .background(shape.fill(NenColor.surface))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityLabel("Remove \(name)")
        .help("Remove")
    }
}
