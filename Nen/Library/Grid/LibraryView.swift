import SwiftUI

/// The main library window: the sidebar on the left, the grid of the chosen place on the right.
struct LibraryView: View {
    @Bindable var model: LibraryModel
    var dropState = LibraryDropState()

    var body: some View {
        HStack(spacing: .zero) {
            LibrarySidebar(model: model, dropState: dropState)
                .frame(width: LibraryMetrics.sidebarWidth)
                .frame(maxHeight: .infinity, alignment: .top)
                .background(NenColor.sidebar.ignoresSafeArea())
                .overlay(alignment: .topTrailing) { SidebarMark() }
            LibraryContent(model: model)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(NenColor.bg.ignoresSafeArea())
        }
    }
}

// MARK: - Content

private struct LibraryContent: View {
    let model: LibraryModel

    var body: some View {
        let items = model.visibleItems
        if !model.hasLoaded {
            Color.clear
        } else if items.isEmpty {
            EmptyLibraryView(model: model)
        } else {
            GeometryReader { proxy in
                let layout = MasonryLayout(
                    availableWidth: proxy.size.width - LibraryMetrics.contentPadding * 2,
                    minColumnWidth: LibraryMetrics.minColumnWidth,
                    spacing: LibraryMetrics.gridSpacing
                )
                ScrollView {
                    VStack(alignment: .leading, spacing: NenSpacing.s5) {
                        Text(model.title(for: model.section))
                            .nenText(.title)
                            .foregroundStyle(NenColor.brand)
                        MasonryGrid(model: model, items: items, layout: layout)
                    }
                    .padding(.horizontal, LibraryMetrics.contentPadding)
                    .padding(.vertical, NenSpacing.s6)
                }
                // A fresh scroll position for each place in the sidebar.
                .id(model.section)
            }
        }
    }
}

/// Columns of cards. Each column is its own lazy stack, so only cards near the visible
/// area are built, however large the library is.
private struct MasonryGrid: View {
    let model: LibraryModel
    let items: [Item]
    let layout: MasonryLayout

    var body: some View {
        let pictures = model.snapshot.pictures
        let heights = items.map {
            CardSizing.estimatedHeight(of: CardContent(item: $0, aspectRatio: pictures[$0.id]?.aspectRatio), width: layout.columnWidth)
        }
        let columns = layout.columns(forHeights: heights).map { $0.map { items[$0] } }
        HStack(alignment: .top, spacing: layout.spacing) {
            ForEach(columns.indices, id: \.self) { column in
                LazyVStack(spacing: layout.spacing) {
                    // Keyed by item, so a new save only adds its own card.
                    ForEach(columns[column]) { item in
                        ItemCard(item: item, picture: pictures[item.id], width: layout.columnWidth)
                            .modifier(ItemMenu(model: model, item: item))
                    }
                }
                .frame(width: layout.columnWidth)
            }
        }
    }
}

/// What an empty place says. One line, no illustration.
private struct EmptyLibraryView: View {
    let model: LibraryModel

    var body: some View {
        VStack(spacing: .zero) {
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                Text(line)
                    .nenText(.display)
                    .foregroundStyle(index == 0 ? NenColor.text : NenColor.textSubtle)
            }
        }
        .multilineTextAlignment(.center)
        .padding(LibraryMetrics.contentPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var lines: [String] {
        if model.items.isEmpty {
            return [String(localized: "Save your first thing")]
        }
        switch model.section {
        case .inbox:
            return [String(localized: "All sorted"), String(localized: "Nothing left in your Inbox")]
        case .all, .space, .tag:
            return [String(localized: "Nothing here yet")]
        }
    }
}
