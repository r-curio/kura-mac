import SwiftUI

/// The themes as small windows. Click one, or move with the arrow keys and press Return or Space.
struct ThemePicker: View {
    @Binding var selection: NenTheme
    let navigation: SettingsNavigation

    @FocusState private var focused: NenTheme?
    /// The theme picked with the pointer, which needs no keyboard outline until a key is pressed.
    @State private var clicked: NenTheme?
    @State private var columns = NenTheme.allCases.count

    var body: some View {
        let column = GridItem(.flexible(), spacing: NenSpacing.s4)
        LazyVGrid(columns: Array(repeating: column, count: columns), spacing: NenSpacing.s4) {
            ForEach(NenTheme.allCases, id: \.self, content: option)
        }
        .onGeometryChange(for: Int.self) { Self.columns(in: $0.size.width) } action: { columns = $0 }
        .onChange(of: focused) {
            if focused != clicked { clicked = nil }
            navigation.pageKeys = focused == nil ? nil : { press($0) }
            // In a small window the theme can be out of view.
            if clicked == nil { navigation.revealed = focused?.rawValue }
        }
        .onDisappear { navigation.pageKeys = nil }
        .padding(SettingsMetrics.rowPadding)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Setting.theme.title)
    }

    private func option(_ theme: NenTheme) -> some View {
        let isSelected = theme == selection
        return VStack(spacing: NenSpacing.s2 + NenSpacing.s1 / 2) {
            ThemePreview(theme: theme)
                .overlay {
                    if isSelected {
                        // Not the window's own colour, as Sakura's is too pale to see on white.
                        RoundedRectangle(cornerRadius: NenRadius.sm + Self.ringReach, style: .continuous)
                            .strokeBorder(theme.fill.color, lineWidth: NenStroke.ring)
                            .padding(-Self.ringReach)
                    }
                }
            Text(theme.name)
                .nenText(.sm.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(NenColor.text)
                .lineLimit(1)
                .frame(height: NenLeading.sm)
        }
        .contentShape(Rectangle())
        .overlay {
            if focused == theme, clicked != theme {
                RoundedRectangle(cornerRadius: NenRadius.sm + NenSpacing.s2, style: .continuous)
                    .strokeBorder(NenColor.brand, lineWidth: NenStroke.hairline)
                    .padding(-NenSpacing.s2)
            }
        }
        .id(theme.rawValue)
        .focusable()
        .focusEffectDisabled()
        .focused($focused, equals: theme)
        .onTapGesture {
            clicked = theme
            focused = theme
            selection = theme
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(theme.name)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { selection = theme }
    }

    private func press(_ key: LibraryKey) -> Bool {
        guard let theme = focused else { return false }
        clicked = nil
        switch key {
        case .enter, .space: selection = theme
        case .left, .right, .up, .down:
            guard let next = Self.theme(from: theme, toward: key, columns: columns) else {
                // Up and down go on to the page, which may need to scroll.
                return key == .left || key == .right
            }
            focused = next
        default: return false
        }
        return true
    }

    /// How far the ring around the chosen window sits outside it.
    private static let ringReach = NenStroke.ring * 2

    /// All five side by side, or three to a row where the names would not fit.
    nonisolated static func columns(in width: CGFloat) -> Int {
        let count = CGFloat(NenTheme.allCases.count)
        return width >= count * NenSpacing.s9 + (count - 1) * NenSpacing.s4 ? NenTheme.allCases.count : 3
    }

    /// The theme an arrow key moves to, or `nil` at the edge.
    nonisolated static func theme(from theme: NenTheme, toward key: LibraryKey, columns: Int) -> NenTheme? {
        let all = NenTheme.allCases
        let step = switch key {
        case .left: -1
        case .right: 1
        case .up: -columns
        case .down: columns
        default: 0
        }
        guard step != 0, let index = all.firstIndex(of: theme), all.indices.contains(index + step) else { return nil }
        return all[index + step]
    }
}

/// Nen's window in a theme, with a few saves on the sheet.
private struct ThemePreview: View {
    let theme: NenTheme

    var body: some View {
        HStack(alignment: .top, spacing: NenSpacing.s1) {
            column([(0xE6DFC8, 34), (0xDAE1EC, 40)])
            column([(0xA5502D, 20), (0x3C5B48, 30), (0xE6C9CF, 24)])
        }
        .padding(NenSpacing.s1 * 1.5)
        // The last save runs off the bottom of the sheet, as in the real grid.
        .frame(minHeight: .zero, maxHeight: .infinity, alignment: .top)
        .background(NenColor.sheet)
        .clipShape(RoundedRectangle(cornerRadius: NenSpacing.s1, style: .continuous))
        .padding(.vertical, NenSpacing.s1)
        .padding(.leading, NenSpacing.s6)
        .padding(.trailing, NenSpacing.s1)
        .frame(height: NenSpacing.s9 + NenSpacing.s4)
        .background(theme.window.color)
        .clipShape(RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous))
    }

    /// The colours and heights of the saves drawn in Paper.
    private func column(_ saves: [(colour: UInt32, height: CGFloat)]) -> some View {
        VStack(spacing: NenSpacing.s1) {
            ForEach(saves, id: \.colour) { save in
                RoundedRectangle(cornerRadius: NenSpacing.s1 / 2, style: .continuous)
                    .fill(Color(nsColor: NSColor(rgb: save.colour)))
                    .frame(height: save.height)
            }
        }
    }
}
