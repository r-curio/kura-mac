import SwiftUI

/// What is known about the open item, and what can be changed about it.
struct ItemPanel: View {
    let model: LibraryModel
    let item: Item

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NenSpacing.s6) {
                controls
                if item.isTrashed {
                    if !item.title.isEmpty {
                        Text(item.title)
                            .nenText(.title)
                            .foregroundStyle(NenColor.text)
                            .textSelection(.enabled)
                    }
                    trashActions
                } else {
                    TitleField(title: item.title) { title in model.edit([item.id]) { $0.title = title } }
                    if page != nil || copyableText != nil { actions }
                }
                VStack(alignment: .leading, spacing: NenSpacing.s3) {
                    if item.isTrashed {
                        whereItWas
                    } else {
                        PanelRow(icon: .folderLine) { spacePicker }
                        PanelRow(icon: .hashtagLine) {
                            TagEditor(
                                tags: item.tags,
                                allTags: model.tagCounts.map(\.name),
                                add: { model.addTag($0, to: [item.id]) },
                                remove: { model.removeTag($0, from: [item.id]) }
                            )
                        }
                    }
                    if let page {
                        PanelRow(icon: .world2Line) {
                            Button { NSWorkspace.shared.open(page) } label: {
                                Text(ItemDetailText.address(page))
                                    .nenText(.sm)
                                    .underline(color: NenColor.borderStrong)
                                    .foregroundStyle(NenColor.text)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                    .frame(height: NenControlSize.small.height)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .help(page.absoluteString)
                        }
                    }
                    PanelRow(icon: .timeLine) {
                        Text(ItemDetailText.saved(item))
                            .nenText(.sm)
                            .foregroundStyle(NenColor.textMuted)
                            .frame(minHeight: NenControlSize.small.height)
                    }
                    if !item.palette.isEmpty {
                        PanelRow(icon: .palette2Line) { palette }
                    }
                    if let recognised {
                        PanelRow(icon: .scanLine) {
                            Text(recognised)
                                .nenText(.sm)
                                .foregroundStyle(NenColor.text)
                                .textSelection(.enabled)
                                .padding(.vertical, NenSpacing.s1)
                        }
                    }
                }
            }
            .padding(NenSpacing.s6)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.never)
    }

    /// Each colour finds everything else that has it.
    private var palette: some View {
        HStack(spacing: NenSpacing.s2) {
            ForEach(item.palette, id: \.self) { hex in
                let swatch = NenSwatch(colour: Color(hexString: hex) ?? NenColor.surface, size: NenSpacing.s5)
                // Searching for a colour leaves the Trash, so there it is only shown.
                if item.isTrashed {
                    swatch
                        .accessibilityElement()
                        .accessibilityLabel(hex)
                        .help(hex)
                } else {
                    Button { model.searchColour(hex) } label: { swatch }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Find \(hex)")
                        .help(hex)
                }
            }
        }
        .frame(height: NenControlSize.small.height)
    }

    /// The Spaces and tags it goes back to.
    @ViewBuilder private var whereItWas: some View {
        let names = model.spaces(of: item).map(\.name)
        if !names.isEmpty {
            PanelRow(icon: .folderLine) {
                Text(names.formatted(.list(type: .and, width: .narrow)))
                    .nenText(.sm)
                    .foregroundStyle(NenColor.text)
                    .frame(minHeight: NenControlSize.small.height)
            }
        }
        if !item.tags.isEmpty {
            PanelRow(icon: .hashtagLine) {
                FlowLayout { ForEach(item.tags, id: \.self) { NenTagChip($0) } }
            }
        }
    }

    private var trashActions: some View {
        FlowLayout(spacing: NenSpacing.s2) {
            Button { model.putBack([item.id]) } label: { Label("Put back", icon: .back2Line) }
                .buttonStyle(.nen(.primary))
            Button("Delete") { model.confirmDelete([item.id]) }
                .buttonStyle(.nen())
        }
    }

    private var controls: some View {
        HStack(spacing: NenSpacing.s2) {
            Spacer()
            if !item.isTrashed {
                NenIconButton(
                    item.isFavorite ? String(localized: "Remove from Favorites") : String(localized: "Add to Favorites"),
                    icon: item.isFavorite ? .starFill : .starLine
                ) { model.toggleFavorites([item.id]) }
            }
            Menu {
                ItemFileActions(model: model, item: item)
            } label: {
                NenIcon(.more1Line)
            }
            .menuStyle(.button)
            .menuIndicator(.hidden)
            .buttonStyle(NenIconButtonStyle())
            .fixedSize()
            .accessibilityLabel("More")
            NenIconButton(String(localized: "Close"), icon: .closeLine) { model.closeItem() }
        }
    }

    private var actions: some View {
        HStack(spacing: NenSpacing.s2) {
            if let page {
                Button { NSWorkspace.shared.open(page) } label: {
                    Text("Open page")
                }
                .buttonStyle(.nen(.primary))
            }
            if let copyableText {
                Button { ItemPasteboard.copy(copyableText) } label: {
                    Label("Copy text", icon: .copy2Line)
                }
                .buttonStyle(.nen())
            }
        }
    }

    private var spacePicker: some View {
        Menu {
            SpaceChoices(model: model, ids: [item.id])
        } label: {
            HStack(spacing: NenSpacing.s2) {
                let names = model.spaces(of: item).map(\.name)
                Text(names.isEmpty ? String(localized: "Add to Space") : names.formatted(.list(type: .and, width: .narrow)))
                NenIcon(.downLine, size: NenIconSize.small).accessibilityHidden(true)
            }
        }
        .menuStyle(.button)
        .menuIndicator(.hidden)
        .buttonStyle(.nen(size: .small))
        .fixedSize(horizontal: model.spaces(of: item).count < 3, vertical: true)
        .disabled(model.spaces.isEmpty)
        .accessibilityLabel("Spaces")
    }

    /// Only web pages are opened: the address comes from whatever was saved.
    private var page: URL? {
        item.source.url.flatMap { ["http", "https"].contains($0.scheme?.lowercased()) ? $0 : nil }
    }

    private var recognised: String? {
        item.ai.ocrText.flatMap { $0.isEmpty ? nil : $0 }
    }

    private var copyableText: String? {
        item.text.flatMap { $0.isEmpty ? nil : $0 } ?? recognised
    }
}

/// An icon in a fixed lane, then the value.
private struct PanelRow<Content: View>: View {
    let icon: NenIconName
    @ViewBuilder let content: Content

    var body: some View {
        HStack(alignment: .top, spacing: NenSpacing.s3) {
            NenIcon(icon)
                .foregroundStyle(NenColor.textMuted)
                .frame(height: NenControlSize.small.height)
                .accessibilityHidden(true)
            content
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// The title, edited in place. Saved on Return or when the field loses focus.
private struct TitleField: View {
    let title: String
    let save: (String) -> Void

    @State private var text: String
    /// The title the field started from. Only a difference from this is an edit.
    @State private var original: String
    @FocusState private var isFocused: Bool

    init(title: String, save: @escaping (String) -> Void) {
        self.title = title
        self.save = save
        _text = State(initialValue: title)
        _original = State(initialValue: title)
    }

    var body: some View {
        TextField(text: $text, prompt: Text("Title").foregroundStyle(NenColor.textSubtle), axis: .vertical) { Text("Title") }
            .textFieldStyle(.plain)
            .nenText(.title)
            .foregroundStyle(NenColor.text)
            .focused($isFocused)
            .onSubmit { isFocused = false }
            .onExitCommand {
                text = title
                original = title
                isFocused = false
            }
            .onChange(of: isFocused) { if !isFocused { commit() } }
            // Changed elsewhere, such as on another Mac. A title being typed is left alone.
            .onChange(of: title) {
                guard text == original else { return }
                text = title
                original = title
            }
            // Closing the view or moving on doesn't always take focus away first.
            .onDisappear(perform: commit)
    }

    private func commit() {
        let edited = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard edited != original else { return }
        original = edited
        text = edited
        save(edited)
    }
}

enum ItemDetailText {
    /// The address without the parts everyone skips: "fieldnotes.app/pricing".
    static func address(_ url: URL) -> String {
        var text = url.absoluteString.removingPercentEncoding ?? url.absoluteString
        for prefix in ["https://", "http://", "www."] where text.lowercased().hasPrefix(prefix) {
            text.removeFirst(prefix.count)
        }
        return text.hasSuffix("/") ? String(text.dropLast()) : text
    }

    static func saved(_ item: Item) -> String {
        let isThisYear = Calendar.current.isDate(item.createdAt, equalTo: .now, toGranularity: .year)
        let day = item.createdAt.formatted(isThisYear ? .dateTime.month().day() : .dateTime.month().day().year())
        let time = item.createdAt.formatted(date: .omitted, time: .shortened)
        if let app = item.source.appName {
            return String(localized: "Saved from \(app) on \(day) at \(time)")
        }
        return String(localized: "Saved on \(day) at \(time)")
    }
}
