import SwiftUI

/// Picks a Space's icon and colour. Both show in the sidebar at once, so there is nothing to confirm.
struct SpaceIconPicker: View {
    let space: Space
    let chooseIcon: (NenIconName) -> Void
    /// Choosing the colour it already has takes it off.
    let chooseColour: (SpaceColour?) -> Void

    @State private var search = ""

    var body: some View {
        let icons = SpaceIcon.matching(search)
        VStack(spacing: NenSpacing.s3) {
            NenSearchField(String(localized: "Search icons"), text: $search)
                .onSubmit { if !search.isEmpty, let first = icons.first { chooseIcon(first.icon) } }
            HStack(spacing: .zero) {
                ForEach(SpaceColour.allCases, id: \.self) { colour in
                    if colour != SpaceColour.allCases.first { Spacer(minLength: .zero) }
                    colourButton(colour)
                }
            }
            .padding(.horizontal, NenSpacing.s1)
            LazyVGrid(
                columns: Array(repeating: GridItem(.fixed(LibraryMetrics.iconCell), spacing: .zero), count: LibraryMetrics.iconColumns),
                alignment: .leading, spacing: .zero
            ) {
                ForEach(icons) { iconButton($0) }
            }
            // Keeps its size while searching, so the picker doesn't jump about.
            .frame(height: LibraryMetrics.iconCell * CGFloat(LibraryMetrics.iconRows), alignment: .top)
            .overlay {
                if icons.isEmpty {
                    Text("No icons found").nenText(.sm).foregroundStyle(NenColor.textMuted)
                }
            }
        }
        .frame(width: LibraryMetrics.iconPickerWidth)
        .padding(NenSpacing.s3)
        .background(NenColor.bg)
        // The popover's frame and arrow follow the window, which is dark in most themes.
        .preferredColorScheme(.light)
    }

    private func colourButton(_ colour: SpaceColour) -> some View {
        let isChosen = space.shownColour == colour
        return Button { chooseColour(isChosen ? nil : colour) } label: {
            Circle().fill(NenTheme.pastel(colour).color)
                .frame(width: NenIconSize.regular, height: NenIconSize.regular)
                .frame(width: NenControlSize.small.height, height: NenControlSize.small.height)
                .overlay { if isChosen { Circle().stroke(NenColor.brand, lineWidth: NenStroke.ring) } }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(colour.name)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .help(colour.name)
    }

    private func iconButton(_ choice: SpaceIcon) -> some View {
        let isChosen = space.shownIcon == choice.icon
        return Button { chooseIcon(choice.icon) } label: {
            NenIcon(choice.icon)
                .foregroundStyle(isChosen ? space.shownColour.map { NenTheme.pastel($0).color } ?? NenColor.onDark : NenColor.textMuted)
                .frame(width: LibraryMetrics.iconCell, height: LibraryMetrics.iconCell)
                .background { if isChosen { RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous).fill(NenColor.brand) } }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(choice.name)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .help(choice.name)
    }
}
