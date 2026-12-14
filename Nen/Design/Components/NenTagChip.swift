import SwiftUI

/// A tag value: `surface` fill, the tag name, and a remove cross when it can be removed.
struct NenTagChip: View {
    let name: String
    var size: NenControlSize = .small
    var onRemove: (() -> Void)?

    init(_ name: String, size: NenControlSize = .small, onRemove: (() -> Void)? = nil) {
        self.name = name
        self.size = size
        self.onRemove = onRemove
    }

    var body: some View {
        HStack(spacing: NenSpacing.s2) {
            Text(name)
                .nenText(size.textStyle)
                .foregroundStyle(NenColor.text)
                .lineLimit(1)
            if let onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .resizable()
                        .scaledToFit()
                        .fontWeight(.medium)
                        .frame(width: NenIconSize.small / 2, height: NenIconSize.small / 2)
                        .frame(width: NenIconSize.small, height: NenIconSize.small)
                        .foregroundStyle(NenColor.textMuted)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove \(name)")
            }
        }
        .padding(.leading, size.horizontalPadding)
        // The cross sits closer to the edge than the text, as in the Paper file.
        .padding(.trailing, onRemove == nil ? size.horizontalPadding : size.horizontalPadding - NenSpacing.s1)
        .frame(height: size.height)
        .background(
            RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous).fill(NenColor.surface)
        )
    }
}
