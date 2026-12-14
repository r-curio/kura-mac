import SwiftUI

/// A row in the library sidebar: a fixed icon slot, the title, and an optional count.
/// The amber dot appears only when the row holds unsorted items (the Inbox).
struct KuraSidebarRow: View {
    enum Leading: Sendable, Equatable {
        /// An SF Symbol, drawn in `text`.
        case symbol(String)
        /// A short glyph such as "#" for tags, drawn in `textMuted`.
        case glyph(String)
        case none
    }

    enum Emphasis: Sendable {
        /// Library places (Inbox, All saves) and Spaces.
        case medium
        /// Tags.
        case regular
    }

    let title: String
    var leading: Leading = .none
    var count: Int?
    var showsUnreadDot = false
    var isSelected = false
    /// Something is being dragged over the row and will be saved into it when dropped.
    var isDropTarget = false
    var emphasis: Emphasis = .medium
    var size: KuraControlSize = .regular

    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: KuraRadius.sm, style: .continuous)
        HStack(spacing: KuraSpacing.s3) {
            leadingView
                .frame(width: size.iconSize, height: size.iconSize)
            Text(title)
                .kuraText(textStyle)
                .foregroundStyle(KuraColor.text)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            if showsUnreadDot || count != nil {
                HStack(spacing: KuraSpacing.s2) {
                    if showsUnreadDot {
                        Circle()
                            .fill(KuraColor.accent)
                            .frame(width: KuraSpacing.s2, height: KuraSpacing.s2)
                            .accessibilityLabel("Unsorted")
                    }
                    if let count {
                        Text(count, format: .number)
                            .kuraText(textStyle)
                            .monospacedDigit()
                            .foregroundStyle(KuraColor.text)
                    }
                }
                .fixedSize()
            }
        }
        .padding(.horizontal, KuraSpacing.s3)
        .frame(height: size.height)
        .background(shape.fill(isSelected ? KuraColor.bg : (isHovered || isDropTarget ? KuraColor.border : .clear)))
        .overlay {
            if isSelected {
                shape.strokeBorder(KuraColor.border, lineWidth: KuraStroke.hairline)
            }
        }
        .contentShape(shape)
        .onHover { isHovered = $0 }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var textStyle: KuraTextStyle {
        size.textStyle.weight(emphasis == .medium ? .medium : .regular)
    }

    @ViewBuilder private var leadingView: some View {
        switch leading {
        case .symbol(let name):
            KuraIcon(name, size: size.iconSize)
                .foregroundStyle(KuraColor.text)
        case .glyph(let glyph):
            Text(glyph)
                .kuraText(size.textStyle)
                .foregroundStyle(KuraColor.textMuted)
        case .none:
            Color.clear
        }
    }
}
