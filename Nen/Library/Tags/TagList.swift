import SwiftUI

/// Every tag with how many saves have it, most used first, in the grid's own columns.
struct TagList: View {
    let model: LibraryModel

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width - LibraryMetrics.contentPadding * 2
            let layout = MasonryLayout.library(width: width)
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: NenSpacing.s5) {
                        Text(model.title(for: .tags))
                            .nenText(.title)
                            .foregroundStyle(NenColor.brand)
                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: layout.spacing), count: layout.columnCount),
                            spacing: LibraryMetrics.rowGap
                        ) {
                            ForEach(model.tagCounts, id: \.name) { tag in
                                Button {
                                    endTextEditing()
                                    model.section = .tag(tag.name)
                                } label: {
                                    NenSidebarRow(
                                        title: tag.name, leading: .icon(.hashtagLine), count: tag.count,
                                        isDropTarget: model.highlightedTag == tag.name, isOnSheet: true
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(model.highlightedTag == tag.name ? .isSelected : [])
                            }
                        }
                    }
                    .padding(.horizontal, LibraryMetrics.contentPadding)
                    .padding(.vertical, NenSpacing.s6)
                }
                .onChange(of: model.highlightedTag) {
                    if let tag = model.highlightedTag { scroll.scrollTo(tag) }
                }
            }
            .onChange(of: width, initial: true) { model.gridWidth = width }
        }
    }
}
