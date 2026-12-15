import SwiftUI

/// What can be done with the selected items. In the Inbox it is there for a single item too,
/// with the key for each way to sort it.
struct SelectionBar: View {
    let model: LibraryModel

    @State private var isTagging = false

    var body: some View {
        VStack(spacing: NenSpacing.s2) {
            if isTagging { SelectionTags(model: model) }
            bar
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
            if isSorting, let suggestion {
                BarButton(suggestion, systemImage: "checkmark", key: "A") { model.sort(ids, .accept) }
            }
            Menu {
                SpaceChoices(model: model, ids: ids)
            } label: {
                BarLabel(title: String(localized: "Move"), systemImage: "folder")
            }
            .menuStyle(.button)
            .menuIndicator(.hidden)
            .buttonStyle(BarButtonStyle())
            .fixedSize()
            .disabled(model.spaces.isEmpty)
            BarButton(String(localized: "Tag"), systemImage: "number") { isTagging.toggle() }
            if isSorting {
                BarButton(String(localized: "Keep"), systemImage: "square.grid.2x2", key: "K") { model.sort(ids, .keep) }
                BarButton(String(localized: "Move to Trash"), systemImage: "trash", key: "⌫") { model.deleteSelection() }
            } else {
                BarButton(String(localized: "Move to Trash"), systemImage: "trash") { model.deleteSelection() }
            }
            Button { model.clearSelection() } label: {
                NenIcon("xmark", size: NenIconSize.small)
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

private struct BarLabel: View {
    let title: String
    let systemImage: String
    var key: String?

    var body: some View {
        HStack(spacing: NenSpacing.s2) {
            NenIcon(systemImage).accessibilityHidden(true)
            Text(title)
            if let key {
                Text(key)
                    .opacity(NenOpacity.muted)
                    .accessibilityHidden(true)
            }
        }
    }
}

private struct BarButton: View {
    let title: String
    let systemImage: String
    let key: String?
    let action: () -> Void

    init(_ title: String, systemImage: String, key: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.key = key
        self.action = action
    }

    var body: some View {
        Button(action: action) { BarLabel(title: title, systemImage: systemImage, key: key) }
            .buttonStyle(BarButtonStyle())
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
