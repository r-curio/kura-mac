import SwiftUI

/// Level with the library's toolbar: back and forward, the page's name, and search.
struct SettingsToolbar: View {
    @Bindable var navigation: SettingsNavigation

    var body: some View {
        HStack(spacing: NenSpacing.s3) {
            NenButtonGroup {
                NenGroupButton(String(localized: "Back"), icon: .leftLine) { navigation.goBack() }
                NenGroupButton(String(localized: "Forward"), icon: .rightLine) { navigation.goForward() }
                    .disabled(!navigation.canGoForward)
            }
            Text(navigation.isSearching ? String(localized: "Search") : navigation.page.title)
                .nenText(.title)
                .foregroundStyle(NenColor.brand)
                .lineLimit(1)
                .fixedSize()
                // Centres the letters rather than their line, which sits low in this font.
                .padding(.bottom, NenSpacing.s1)
                .padding(.leading, NenSpacing.s1)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: .zero)
            SettingsSearchField(navigation: navigation)
                .frame(minWidth: SettingsMetrics.minSearchWidth, maxWidth: SettingsMetrics.searchWidth)
        }
        .padding(.horizontal, SettingsMetrics.toolbarPadding)
        .frame(height: SettingsMetrics.toolbarHeight)
        .overlay(alignment: .bottom) { NenColor.ring.frame(height: NenStroke.hairline) }
    }
}

private struct SettingsSearchField: View {
    @Bindable var navigation: SettingsNavigation

    @FocusState private var isFocused: Bool
    @State private var width: CGFloat = 0

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.md, style: .continuous)
        HStack(spacing: SettingsMetrics.searchGap) {
            NenIcon(.search2Line)
                .foregroundStyle(NenColor.brand)
                .accessibilityHidden(true)
            TextField(text: $navigation.query, prompt: Text("Search settings").foregroundStyle(NenColor.textMuted)) {
                Text("Search settings")
            }
            .textFieldStyle(.plain)
            .focused($isFocused)
            .onSubmit { navigation.openHighlighted() }
            .onExitCommand {
                if navigation.query.isEmpty { isFocused = false } else { navigation.query = "" }
            }
            .onKeyPress(.downArrow) { move(by: 1) }
            .onKeyPress(.upArrow) { move(by: -1) }
            if !navigation.query.isEmpty {
                Button { navigation.query = "" } label: {
                    NenIcon(.closeCircleFill)
                        .foregroundStyle(NenColor.textSubtle)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
                .help("Clear search")
            } else if !isFocused, width >= SettingsMetrics.searchHintWidth {
                Text(verbatim: "⌘F")
                    .nenText(.key)
                    .foregroundStyle(NenColor.textMuted)
                    .accessibilityHidden(true)
            }
        }
        .nenText(.sm)
        .foregroundStyle(NenColor.text)
        .lineLimit(1)
        .padding(.leading, NenRowSpacing.leading)
        .padding(.trailing, NenSpacing.s3)
        .frame(height: NenControlSize.regular.height)
        .background(shape.fill(NenColor.bg))
        .overlay {
            shape.inset(by: -NenStroke.hairline)
                .strokeBorder(isFocused ? NenColor.brand : NenColor.ring, lineWidth: NenStroke.hairline)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .contentShape(shape)
        .onTapGesture { isFocused = true }
        .onChange(of: navigation.searchFocusRequests) { isFocused = true }
        // A result opened with Return hands the keyboard back, so Esc leaves Settings.
        .onChange(of: navigation.revealed) { if navigation.revealed != nil { isFocused = false } }
    }

    private func move(by offset: Int) -> KeyPress.Result {
        navigation.moveHighlight(by: offset)
        return .handled
    }
}
