import SwiftUI

/// The search field, with the filters that are on inside it and the ones to choose from below.
struct SearchBar: View {
    @Bindable var model: LibraryModel
    /// Room for the buttons that sit here while the sidebar is hidden.
    var leadingInset: CGFloat = .zero

    @FocusState private var isFocused: Bool
    /// True while Tab is on one of the filters, which would otherwise go as soon as the field loses focus.
    @FocusState private var isInFilters: Bool
    @State private var isPickingColour = false

    var body: some View {
        VStack(alignment: .leading, spacing: NenSpacing.s3) {
            field
                .frame(maxWidth: NenContainer.md)
            // Only while searching, so the library itself stays in front the rest of the time.
            if isFocused || isInFilters || isPickingColour || model.query.isActive {
                FilterBar(model: model, isPickingColour: $isPickingColour)
                    .focused($isInFilters)
            }
        }
        .padding(.vertical, NenSpacing.s4)
        .padding(.horizontal, LibraryMetrics.contentPadding)
        .padding(.leading, leadingInset)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { NenColor.border.frame(height: NenStroke.hairline) }
        .onChange(of: model.searchFocusRequests) { isFocused = true }
        // Hands the keyboard to the detail view.
        .onChange(of: model.openItemID) { if model.openItemID != nil { isFocused = false } }
    }

    private var field: some View {
        HStack(spacing: NenSpacing.s3) {
            NenIcon(.search2Line)
                .accessibilityHidden(true)
            if LibraryQuery.Filter.allCases.contains(where: model.query.has) {
                ViewThatFits(in: .horizontal) {
                    chips
                    ScrollView(.horizontal) { chips }.scrollIndicators(.never)
                }
            }
            TextField(text: $model.query.text, prompt: Text(placeholder).foregroundStyle(NenColor.textMuted)) { Text(placeholder) }
                .textFieldStyle(.plain)
                .focused($isFocused)
                .frame(minWidth: LibraryMetrics.minSearchTextWidth, maxWidth: .infinity)
                .onChange(of: model.query.text) { takeHexCode(digits: 6...6) }
                .onSubmit(submit)
                .onKeyPress(.escape) {
                    if model.query.isActive { model.clearSearch() } else { isFocused = false }
                    return .handled
                }
                .onKeyPress(.downArrow) { moveCursor(by: 1) }
                .onKeyPress(.upArrow) { moveCursor(by: -1) }
                .onKeyPress(.delete) { removeLastFilter() }
            if model.query.isActive {
                Button { model.clearSearch() } label: {
                    NenIcon(.closeCircleFill)
                        .foregroundStyle(NenColor.textSubtle)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
                .help("Clear search")
            }
        }
        .nenFieldChrome(size: .regular, isFocused: isFocused)
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
    }

    private var chips: some View {
        HStack(spacing: NenSpacing.s1) {
            ForEach(LibraryQuery.Filter.allCases.filter(model.query.has), id: \.self) { filter in
                NenFilterChip(model.name(of: filter)) {
                    model.query.clear(filter)
                } icon: {
                    if filter == .colour {
                        NenSwatch(colour: Color(hexString: model.query.colour) ?? NenColor.surface, size: NenIconSize.small)
                    } else {
                        NenIcon(model.symbol(of: filter), size: NenIconSize.small)
                    }
                }
                .fixedSize()
            }
        }
    }

    /// Says what will be searched: the place that is open, unless that is everything.
    private var placeholder: String {
        switch model.section {
        case .inbox, .all, .tags: String(localized: "Search your library")
        case .favorites, .trash, .space, .tag: String(localized: "Search \(model.title(for: model.section))")
        }
    }

    private func submit() {
        if takeHexCode(digits: 3...6) { return }
        if model.showsResultList, let id = model.currentResult(in: model.visibleItems) { model.open(id) }
    }

    /// A pasted or typed colour such as "#F2A03D" becomes a colour filter. Three digits could be
    /// the start of six, so those wait for Return.
    @discardableResult private func takeHexCode(digits: ClosedRange<Int>) -> Bool {
        let text = model.query.text.trimmingCharacters(in: .whitespaces)
        guard text.hasPrefix("#"), digits.contains(text.count - 1), let hex = HexColour.parse(text) else { return false }
        // "#facade" may be the start of a tag, as the sidebar writes them.
        let name = text.dropFirst()
        if model.tagCounts.contains(where: { $0.name.range(of: name, options: [.anchored, .caseInsensitive]) != nil }) { return false }
        model.query.text = ""
        model.query.colour = hex
        return true
    }

    private func moveCursor(by offset: Int) -> KeyPress.Result {
        if model.showsResultList {
            model.moveCursor(by: offset)
        } else if offset > 0 {
            // Down from the field goes into the grid.
            isFocused = false
            model.moveSelection(.down, extending: false)
        }
        return .handled
    }

    private func removeLastFilter() -> KeyPress.Result {
        guard model.query.text.isEmpty, let last = LibraryQuery.Filter.allCases.last(where: model.query.has) else { return .ignored }
        model.query.clear(last)
        return .handled
    }
}
