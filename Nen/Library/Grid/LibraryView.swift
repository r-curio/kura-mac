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

// MARK: - Sidebar

/// The Nen mark in the title bar area, opposite the window buttons.
private struct SidebarMark: View {
    var body: some View {
        GeometryReader { proxy in
            Image(.nenMark)
                .resizable()
                .scaledToFit()
                .frame(width: LibraryMetrics.markSize, height: LibraryMetrics.markSize)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, NenSpacing.s5)
                // Centred in the title bar, whatever its height.
                .frame(height: proxy.safeAreaInsets.top)
                .offset(y: -proxy.safeAreaInsets.top)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct LibrarySidebar: View {
    @Bindable var model: LibraryModel
    let dropState: LibraryDropState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NenSpacing.s6) {
                VStack(alignment: .leading, spacing: NenSpacing.s1) {
                    row(.inbox, leading: .symbol("tray"), count: model.inboxCount)
                    row(.all, leading: .symbol("square.grid.2x2"))
                }
                if !model.spaces.isEmpty {
                    VStack(alignment: .leading, spacing: NenSpacing.s1) {
                        ForEach(model.spaces) { space in
                            row(.space(space.id), leading: .symbol("folder"), isDropTarget: dropState.targetedSpace == space.id)
                                // Reported so a drop on the row lands in this Space.
                                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                                    dropState.spaceRowFrames[space.id] = frame
                                }
                                .onDisappear { dropState.spaceRowFrames[space.id] = nil }
                        }
                    }
                }
            }
            .padding(.horizontal, NenSpacing.s3)
            .padding(.vertical, NenSpacing.s4)
        }
        .scrollIndicators(.never)
    }

    private func row(_ section: LibrarySection, leading: NenSidebarRow.Leading, count: Int = 0, isDropTarget: Bool = false) -> some View {
        Button {
            model.section = section
        } label: {
            NenSidebarRow(
                title: model.title(for: section),
                leading: leading,
                count: count > 0 ? count : nil,
                showsUnreadDot: count > 0,
                isSelected: model.section == section,
                isDropTarget: isDropTarget
            )
        }
        .buttonStyle(.plain)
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
                        MasonryGrid(items: items, pictures: model.snapshot.pictures, layout: layout)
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
    let items: [Item]
    let pictures: [UUID: CardPicture]
    let layout: MasonryLayout

    var body: some View {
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
        case .all, .space:
            return [String(localized: "Nothing here yet")]
        }
    }
}
