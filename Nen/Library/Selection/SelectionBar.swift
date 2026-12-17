import SwiftUI

/// What can be done with the selected items. In the Inbox and the Trash it is there for a single
/// item too, with the key for each thing to do.
struct SelectionBar: View {
    let model: LibraryModel

    @State private var isTagging = false

    var body: some View {
        VStack(spacing: NenSpacing.s2) {
            if isTagging { SelectionTags(model: model) }
            // In a small window the buttons are down to their icons.
            ViewThatFits(in: .horizontal) {
                bar
                bar.environment(\.showsBarTitles, false)
            }
        }
        .onChange(of: model.selection) { isTagging = false }
    }

    private var bar: some View {
        let ids = model.selection
        let isSorting = model.section == .inbox
        return HStack(spacing: NenSpacing.s1) {
            if ids.count > 1 {
                Text("\(ids.count) selected")
                    .nenText(NenTextStyle.sm.weight(.medium))
                    .monospacedDigit()
                    .padding(.horizontal, NenSpacing.s4)
            }
            if model.section == .trash {
                BarButton(String(localized: "Put back"), icon: .back2Line) { model.putBack(ids) }
                BarButton(String(localized: "Delete"), icon: .delete2Line, key: "⌫") { model.confirmDelete(ids) }
            } else {
                organising(ids, isSorting: isSorting)
            }
            Button { model.clearSelection() } label: {
                NenIcon(.closeLine, size: NenIconSize.small)
                    .frame(width: NenControlSize.regular.height, height: NenControlSize.regular.height)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Clear selection")
        }
        .foregroundStyle(NenColor.onDark)
        .padding(NenSpacing.s2)
        .background(cardShape.fill(NenColor.brand))
        .fixedSize()
    }

    @ViewBuilder private func organising(_ ids: Set<UUID>, isSorting: Bool) -> some View {
        if isSorting, let suggestion {
            BarButton(suggestion, icon: .checkLine, key: "A") { model.sort(ids, .accept) }
        }
        Menu {
            SpaceChoices(model: model, ids: ids)
        } label: {
            BarLabel(title: String(localized: "Move"), icon: .folderLine)
        }
        .menuStyle(.button)
        .menuIndicator(.hidden)
        .buttonStyle(BarButtonStyle())
        .fixedSize()
        .accessibilityLabel("Move")
        .help("Move")
        .disabled(model.spaces.isEmpty)
        BarButton(String(localized: "Tag"), icon: .hashtagLine) { isTagging.toggle() }
        BarButton(
            String(localized: "Favorite"), icon: model.areFavorites(ids) ? .starFill : .starLine, key: "F",
            hint: model.areFavorites(ids) ? String(localized: "Remove from Favorites") : String(localized: "Add to Favorites")
        ) { model.toggleFavorites(ids) }
        if isSorting {
            BarButton(String(localized: "Keep"), icon: .gridLine, key: "K") { model.sort(ids, .keep) }
            BarButton(String(localized: "Move to Trash"), icon: .delete2Line, key: "⌫") { model.deleteSelection() }
        } else {
            BarButton(String(localized: "Move to Trash"), icon: .delete2Line) { model.deleteSelection() }
        }
    }

    /// The suggested Space's name, or a general name when the items' suggestions differ.
    private var suggestion: String? {
        let names = Set(model.selection.compactMap { model.suggestedSpace(for: $0)?.name })
        return names.count > 1 ? String(localized: "Suggested") : names.first
    }
}

/// Above the bar rather than in a popover, which hands the keyboard to the search field as it opens.
/// Every tag on the selected items. Adding or removing one does it to them all.
private struct SelectionTags: View {
    let model: LibraryModel

    var body: some View {
        let ids = model.selection
        TagEditor(
            tags: Tags.counts(in: model.items.filter { ids.contains($0.id) }).map(\.name),
            allTags: model.tagCounts.map(\.name),
            add: { model.addTag($0, to: ids) },
            remove: { model.removeTag($0, from: ids) },
            startsFocused: true
        )
        .frame(width: LibraryMetrics.tagPanelWidth, alignment: .leading)
        .padding(NenSpacing.s3)
        .background(cardShape.fill(NenColor.bg))
        .overlay(cardShape.strokeBorder(NenColor.border, lineWidth: NenStroke.hairline))
    }
}

private extension EnvironmentValues {
    @Entry var showsBarTitles = true
}

private struct BarLabel: View {
    let title: String
    let icon: NenIconName
    var key: String?

    @Environment(\.showsBarTitles) private var showsTitle

    var body: some View {
        HStack(spacing: NenSpacing.s2) {
            NenIcon(icon).accessibilityHidden(true)
            if showsTitle { Text(title) }
            if showsTitle, let key {
                Text(key)
                    .opacity(NenOpacity.muted)
                    .accessibilityHidden(true)
            }
        }
    }
}

private struct BarButton: View {
    let title: String
    let icon: NenIconName
    let key: String?
    let hint: String
    let action: () -> Void

    init(_ title: String, icon: NenIconName, key: String? = nil, hint: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.key = key
        self.hint = hint ?? title
        self.action = action
    }

    var body: some View {
        Button(action: action) { BarLabel(title: title, icon: icon, key: key) }
            .buttonStyle(BarButtonStyle())
            .accessibilityLabel(hint)
            .help(hint)
    }
}

private struct BarButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        configuration.label
            .nenText(NenTextStyle.sm.weight(.medium))
            .foregroundStyle(NenColor.onDark)
            .padding(.horizontal, NenSpacing.s3)
            .frame(height: NenControlSize.regular.height)
            .background(shape.fill(NenColor.onDark.opacity(NenOpacity.wash)))
            .contentShape(shape)
            .opacity(isEnabled && !configuration.isPressed ? NenOpacity.full : NenOpacity.muted)
    }
}
