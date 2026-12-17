import SwiftUI

/// A filter that is on, inside the search field. Clicking it takes it off.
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
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        Button(action: remove) {
            HStack(spacing: NenSpacing.s1) {
                // The cross takes the icon's place, so the chip doesn't change width.
                ZStack {
                    icon.opacity(isHovered ? .zero : NenOpacity.full)
                    NenIcon(.closeLine, size: NenIconSize.small).opacity(isHovered ? NenOpacity.full : .zero)
                }
                .frame(width: NenIconSize.regular, height: NenIconSize.regular)
                Text(name)
                    .nenText(NenTextStyle.sm.weight(.medium))
                    .lineLimit(1)
            }
            .foregroundStyle(NenColor.text)
            .padding(.horizontal, NenSpacing.s2)
            .frame(height: NenTextStyle.sm.leading)
            .background(shape.fill(NenColor.surface))
            .overlay(shape.strokeBorder(NenColor.borderStrong, lineWidth: NenStroke.hairline))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityLabel("Remove \(name)")
        .help("Remove")
    }
}
