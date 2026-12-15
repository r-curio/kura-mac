import SwiftUI

/// A row in the library sidebar: a fixed icon slot, the title, and an optional count.
/// The vermilion dot appears only when the row holds unsorted items (the Inbox).
struct NenSidebarRow: View {
    enum Leading: Sendable, Equatable {
        /// An SF Symbol, drawn in the same colour as the title.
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
    var size: NenControlSize = .regular
    /// An action rather than a place ("New Space"), so it stays in the background.
    var isQuiet = false
    /// The key that does the same as clicking or dropping here, while it applies.
    var keyHint: String?

    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        HStack(spacing: NenSpacing.s3) {
            leadingView
                .frame(width: size.iconSize, height: size.iconSize)
            Text(title)
                .nenText(textStyle)
                .foregroundStyle(titleColor)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            if showsUnreadDot || count != nil {
                HStack(spacing: NenSpacing.s2) {
                    if showsUnreadDot {
                        Circle()
                            .fill(NenColor.accent)
                            .frame(width: NenSpacing.s2, height: NenSpacing.s2)
                            .accessibilityLabel("Unsorted")
                    }
                    if let count {
                        Text(count, format: .number)
                            .nenText(textStyle)
                            .monospacedDigit()
                            .foregroundStyle(NenColor.text)
                    }
                }
                .fixedSize()
            }
            if let keyHint {
                Text(keyHint)
                    .nenText(size.textStyle)
                    .monospacedDigit()
                    .foregroundStyle(NenColor.textMuted)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, NenSpacing.s3)
        .frame(height: size.height)
        .background(shape.fill(isSelected ? NenColor.bg : (isHovered || isDropTarget ? NenColor.border : .clear)))
        .overlay {
            if isSelected {
                shape.strokeBorder(NenColor.border, lineWidth: NenStroke.hairline)
            }
        }
        .contentShape(shape)
        .onHover { isHovered = $0 }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    /// The current place is indigo.
    private var titleColor: Color { isSelected ? NenColor.brand : isQuiet ? NenColor.textMuted : NenColor.text }

    private var textStyle: NenTextStyle {
        size.textStyle.weight(emphasis == .medium ? .medium : .regular)
    }

    @ViewBuilder private var leadingView: some View {
        switch leading {
        case .symbol(let name):
            NenIcon(name, size: size.iconSize)
                .foregroundStyle(titleColor)
        case .glyph(let glyph):
            Text(glyph)
                .nenText(size.textStyle)
                .foregroundStyle(NenColor.textMuted)
        case .none:
            Color.clear
        }
    }
}
