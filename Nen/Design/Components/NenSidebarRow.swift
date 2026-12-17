import SwiftUI

/// A row in the library sidebar: a fixed icon slot, the title, and an optional count. It sits on
/// the window and takes its colours from the theme, unless `isOnSheet`.
/// The vermilion dot appears only when the row holds unsorted items (Unsorted).
struct NenSidebarRow: View {
    enum Leading: Sendable, Equatable {
        /// A MingCute icon, drawn in the same colour as the title.
        case icon(NenIconName)
        /// A short glyph such as "#" for tags, drawn muted.
        case glyph(String)
        case none
    }

    let title: String
    var leading: Leading = .none
    var count: Int?
    var showsUnreadDot = false
    var isSelected = false
    /// Something is being dragged over the row and will be saved into it when dropped.
    var isDropTarget = false
    var size: NenControlSize = .regular
    /// In a list on the sheet, such as tag suggestions, rather than in the sidebar.
    var isOnSheet = false
    /// An action rather than a place ("New Space"), so it stays in the background.
    var isQuiet = false
    /// The key that does the same as clicking or dropping here, while it applies.
    var keyHint: String?

    @Environment(\.nenTheme) private var theme
    @State private var isHovered = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        HStack(spacing: NenRowSpacing.gap) {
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
                            .fill((isHighlighted || isHovered ? theme.unsortedOnWash : theme.unsorted).color)
                            .frame(width: NenSpacing.s2, height: NenSpacing.s2)
                            .accessibilityHidden(true)
                    }
                    if let count {
                        Text(count, format: .number)
                            .nenText(textStyle)
                            .monospacedDigit()
                            .foregroundStyle(showsUnreadDot ? primary : muted)
                    }
                }
                .fixedSize()
            }
            if let keyHint {
                Text(keyHint)
                    .nenText(.key)
                    .monospacedDigit()
                    .foregroundStyle(keyHint.count == 1 ? primary : muted)
                    .modifier(KeyCap(isShown: keyHint.count == 1))
                    .accessibilityHidden(true)
            }
        }
        .padding(.leading, NenRowSpacing.leading)
        .padding(.trailing, NenRowSpacing.trailing)
        .frame(height: size.height)
        .background(shape.fill(background))
        .contentShape(shape)
        .onHover { isHovered = $0 }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var titleColor: Color { isQuiet ? muted : primary }
    private var primary: Color { isOnSheet ? NenColor.text : theme.onWindow.color }
    /// Muted text is too faint on the highlight in Denim and Aizome, so there it is full strength.
    private var muted: Color { isOnSheet ? NenColor.textMuted : (isHighlighted ? theme.onWindow : theme.onWindowMuted).color }
    private var isHighlighted: Bool { isSelected || isDropTarget }

    private var textStyle: NenTextStyle {
        size.textStyle.weight(isSelected ? .medium : .regular)
    }

    private var background: Color {
        if isOnSheet { return isHighlighted || isHovered ? NenColor.surface : .clear }
        if isHighlighted { return theme.selected.color }
        return isHovered ? theme.wash.color : .clear
    }

    @ViewBuilder private var leadingView: some View {
        switch leading {
        case .icon(let name):
            NenIcon(name, size: size.iconSize)
                .foregroundStyle(isQuiet ? muted : isOnSheet ? NenColor.brand : theme.onWindowIcon.color)
        case .glyph(let glyph):
            Text(glyph)
                .nenText(size.textStyle)
                .foregroundStyle(muted)
        case .none:
            Color.clear
        }
    }
}

/// Frames a single key, so "2" on a Space reads as a key to press and not as a count.
private struct KeyCap: ViewModifier {
    let isShown: Bool

    @Environment(\.nenTheme) private var theme

    func body(content: Content) -> some View {
        if isShown {
            content
                .frame(width: NenIconSize.regular, height: NenIconSize.regular)
                .background(RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous).fill(theme.group.color))
        } else {
            content
        }
    }
}
