import SwiftUI

/// An item's tags as removable chips, then a field that suggests tags already in the library.
/// Return adds the highlighted suggestion or the typed tag; the arrow keys move the highlight.
struct TagEditor: View {
    let tags: [String]
    /// Every tag in the library, most used first.
    let allTags: [String]
    let add: (String) -> Void
    let remove: (String) -> Void

    @State private var isAdding = false
    @State private var text = ""
    @State private var highlighted: Int?
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: NenSpacing.s2) {
            FlowLayout {
                ForEach(tags, id: \.self) { tag in
                    NenTagChip(tag) { remove(tag) }
                }
                if isAdding {
                    field
                } else {
                    Button {
                        isAdding = true
                    } label: {
                        HStack(spacing: NenSpacing.s1) {
                            NenIcon("plus", size: NenIconSize.small)
                            Text("Tag").nenText(.sm)
                        }
                        .foregroundStyle(NenColor.textMuted)
                        .padding(.horizontal, NenSpacing.s2)
                        .frame(height: NenControlSize.small.height)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Add tag")
                }
            }
            if isAdding, !suggestions.isEmpty {
                VStack(spacing: .zero) {
                    ForEach(Array(suggestions.enumerated()), id: \.element) { index, tag in
                        Button {
                            commit(tag)
                        } label: {
                            NenSidebarRow(
                                title: tag, leading: .glyph("#"), isDropTarget: highlighted == index,
                                emphasis: .regular, size: .small
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var suggestions: [String] {
        Tags.suggestions(for: text, from: allTags, excluding: tags)
    }

    private var field: some View {
        TextField(text: $text, prompt: Text("Tag").foregroundStyle(NenColor.textMuted)) { Text("Tag") }
            .textFieldStyle(.plain)
            .nenText(.sm)
            .foregroundStyle(NenColor.text)
            .focused($isFocused)
            .frame(width: NenSpacing.s9 * 1.5, height: NenControlSize.small.height)
            .padding(.horizontal, NenSpacing.s2)
            // After the field is in the window: focus asked for while it's being added can be lost.
            .task { isFocused = true }
            .onSubmit { commit(highlighted.flatMap { suggestions.indices.contains($0) ? suggestions[$0] : nil } ?? text) }
            .onChange(of: text) {
                highlighted = nil
                // A comma ends a tag, so several can be typed in one go.
                if text.contains(",") {
                    let parts = text.split(separator: ",", omittingEmptySubsequences: false).map(String.init)
                    parts.dropLast().forEach(add)
                    text = parts.last ?? ""
                }
            }
            .onKeyPress(.downArrow) { moveHighlight(by: 1) }
            .onKeyPress(.upArrow) { moveHighlight(by: -1) }
            .onExitCommand(perform: close)
            .onChange(of: isFocused) { if !isFocused, text.isEmpty { close() } }
    }

    private func moveHighlight(by step: Int) -> KeyPress.Result {
        guard !suggestions.isEmpty else { return .ignored }
        let start = highlighted ?? (step > 0 ? -1 : suggestions.count)
        highlighted = min(max(start + step, 0), suggestions.count - 1)
        return .handled
    }

    private func commit(_ tag: String) {
        guard Tags.normalised(tag) != nil else { return close() }
        add(tag)
        text = ""
        highlighted = nil
        // Stays open for the next tag.
        isFocused = true
    }

    private func close() {
        isAdding = false
        text = ""
        highlighted = nil
    }
}
