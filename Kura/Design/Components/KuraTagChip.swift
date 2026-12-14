import SwiftUI

/// A tag value: `surface` fill, the tag name, and a remove cross when it can be removed.
struct KuraTagChip: View {
    let name: String
    var size: KuraControlSize = .small
    var onRemove: (() -> Void)?

    init(_ name: String, size: KuraControlSize = .small, onRemove: (() -> Void)? = nil) {
        self.name = name
        self.size = size
        self.onRemove = onRemove
    }

    var body: some View {
        HStack(spacing: KuraSpacing.s2) {
            Text(name)
                .kuraText(size.textStyle)
                .foregroundStyle(KuraColor.text)
                .lineLimit(1)
            if let onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .resizable()
                        .scaledToFit()
                        .fontWeight(.medium)
                        .frame(width: KuraIconSize.small / 2, height: KuraIconSize.small / 2)
                        .frame(width: KuraIconSize.small, height: KuraIconSize.small)
                        .foregroundStyle(KuraColor.textMuted)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove \(name)")
            }
        }
        .padding(.leading, size.horizontalPadding)
        // The cross sits closer to the edge than the text, as in the Paper file.
        .padding(.trailing, onRemove == nil ? size.horizontalPadding : size.horizontalPadding - KuraSpacing.s1)
        .frame(height: size.height)
        .background(
            RoundedRectangle(cornerRadius: KuraRadius.sm, style: .continuous).fill(KuraColor.surface)
        )
    }
}
