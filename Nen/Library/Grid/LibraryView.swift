import SwiftUI

/// The main library window, in the theme's colour: the sidebar on the left, and the grid of the
/// chosen place on a light sheet set into the window.
struct LibraryView: View {
    @Bindable var model: LibraryModel
    var dropState = LibraryDropState()
    var themes = ThemeStore.shared
    @AppStorage("SidebarHidden") private var isSidebarHidden = false

    var body: some View {
        HStack(spacing: LibraryMetrics.sheetInset) {
            if !isSidebarHidden {
                LibrarySidebar(model: model, dropState: dropState) { setSidebarHidden(true) }
                    .frame(width: LibraryMetrics.sidebarWidth)
            }
            VStack(spacing: .zero) {
                SearchBar(
                    model: model,
                    leadingInset: isSidebarHidden ? LibraryMetrics.sheetActionsClearance - LibraryMetrics.contentPadding : .zero
                )
                LibraryContent(model: model)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay(alignment: .bottom) {
                        if model.selection.count > 1 || ([.inbox, .trash].contains(model.section) && !model.selection.isEmpty) {
                            SelectionBar(model: model)
                                .padding(.bottom, NenSpacing.s6)
                        }
                    }
            }
            .overlay(alignment: .topLeading) {
                if isSidebarHidden {
                    HiddenSidebarActions { setSidebarHidden(false) }
                        .frame(height: LibraryMetrics.titleBarHeight)
                        .padding(.top, LibraryMetrics.titleBarInset)
                        .padding(.leading, LibraryMetrics.sheetActionsLeading)
                }
            }
            .background(NenColor.sheet)
            .clipShape(RoundedRectangle(cornerRadius: NenRadius.lg, style: .continuous))
            // The sheet is light in every theme, whatever the window around it.
            .environment(\.colorScheme, .light)
        }
        .padding(LibraryMetrics.sheetInset)
        // Into the title bar, level with the window buttons.
        .ignoresSafeArea(edges: .top)
        .background(themes.theme.window.color.ignoresSafeArea())
        // Keeps Tab and VoiceOver inside the open item or Settings.
        .disabled(model.openItem != nil || model.settings.isOpen)
        .accessibilityHidden(model.openItem != nil || model.settings.isOpen)
        // Over the window rather than in place of the grid, so the grid keeps its scroll position.
        .overlay {
            if let item = model.openItem {
                ItemDetailView(model: model, item: item)
                    .environment(\.colorScheme, .light)
                    .ignoresSafeArea()
                    .disabled(model.settings.isOpen)
                    .accessibilityHidden(model.settings.isOpen)
            }
        }
        // Also over it, so the library is as you left it when Settings closes.
        .overlay {
            if model.settings.isOpen { SettingsView(navigation: model.settings) }
        }
        .environment(\.nenTheme, themes.theme)
        .alert(
            model.pendingTrash.count == 1
                ? Text("Move this save to the Trash?") : Text("Move \(model.pendingTrash.count) saves to the Trash?"),
            isPresented: Binding { !model.pendingTrash.isEmpty } set: { if !$0 { model.pendingTrash = [] } },
            presenting: model.pendingTrash
        ) { ids in
            Button("Move to Trash", role: .destructive) { model.trash(ids) }
            Button("Cancel", role: .cancel) {}
        }
        .alert(
            model.pendingDelete.count == 1 ? Text("Delete this save?") : Text("Delete \(model.pendingDelete.count) saves?"),
            isPresented: Binding { !model.pendingDelete.isEmpty } set: { if !$0 { model.pendingDelete = [] } },
            presenting: model.pendingDelete
        ) { ids in
            Button("Delete", role: .destructive) { model.deleteForGood(ids) }
            Button("Cancel", role: .cancel) {}
        } message: { ids in
            Text(ids.count == 1 ? "It goes to the macOS Trash" : "They go to the macOS Trash")
        }
    }
}

private extension LibraryView {
    func setSidebarHidden(_ isHidden: Bool) {
        // Keeps a Space name that is being typed.
        endTextEditing()
        isSidebarHidden = isHidden
    }
}

// MARK: - Content

private struct LibraryContent: View {
    let model: LibraryModel

    @State private var frames = CardFrames()

    var body: some View {
        let items = model.visibleItems
        if !model.hasLoaded {
            Color.clear
        } else if items.isEmpty, model.query.isActive {
            NoResults(model: model)
        } else if model.section == .tags, !model.tagCounts.isEmpty {
            TagList(model: model)
        } else if items.isEmpty {
            EmptyLibraryView(model: model)
        } else {
            GeometryReader { proxy in
                let width = proxy.size.width - LibraryMetrics.contentPadding * 2
                ScrollViewReader { scroll in
                    ScrollView {
                        VStack(alignment: .leading, spacing: NenSpacing.s5) {
                            HStack(spacing: NenSpacing.s4) {
                                Text(title(count: items.count))
                                    .nenText(.title)
                                    .foregroundStyle(NenColor.brand)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                if model.section == .trash, !model.query.isActive {
                                    Button("Empty Trash") { model.confirmEmptyTrash() }
                                        .buttonStyle(.nen(size: .small))
                                }
                            }
                            if model.showsResultList {
                                SearchResults(model: model, items: items)
                            } else {
                                MasonryGrid(model: model, items: items, layout: .library(width: width), frames: frames)
                            }
                        }
                        .padding(.horizontal, LibraryMetrics.contentPadding)
                        .padding(.vertical, NenSpacing.s6)
                        .frame(minHeight: proxy.size.height, alignment: .top)
                        .modifier(BoxSelection(model: model, frames: frames))
                    }
                    .onChange(of: model.revealed) {
                        guard let id = model.revealed else { return }
                        scroll.scrollTo(id)
                        model.revealed = nil
                    }
                }
                .onChange(of: width, initial: true) { model.gridWidth = width }
                // A fresh scroll position for each place in the sidebar and each search.
                .id(ScrollPlace(section: model.section, query: model.query))
            }
        }
    }

    private struct ScrollPlace: Hashable {
        let section: LibrarySection
        let query: LibraryQuery
    }

    private func title(count: Int) -> String {
        guard model.query.isActive else { return model.title(for: model.section) }
        return count == 1 ? String(localized: "1 save") : String(localized: "\(count) saves")
    }
}

/// Columns of cards. Each column is its own lazy stack, so only cards near the visible
/// area are built, however large the library is.
private struct MasonryGrid: View {
    let model: LibraryModel
    let items: [Item]
    let layout: MasonryLayout
    let frames: CardFrames

    var body: some View {
        let heights = model.cardHeights(of: items, width: layout.columnWidth)
        let columns = layout.columns(forHeights: heights).map { $0.map { items[$0] } }
        HStack(alignment: .top, spacing: layout.spacing) {
            ForEach(columns.indices, id: \.self) { column in
                LazyVStack(spacing: layout.spacing) {
                    // Keyed by item, so a new save only adds its own card.
                    ForEach(columns[column]) { item in
                        GridCard(model: model, item: item, width: layout.columnWidth)
                            .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(CardFrames.space)) } action: { frames.set($0, for: item.id) }
                            .onDisappear { frames.remove(item.id) }
                    }
                }
                .frame(width: layout.columnWidth)
            }
        }
    }
}

/// A card that can be selected and opened. Its own view, so a click redraws the cards on
/// screen and not the whole grid, which would measure every item again.
private struct GridCard: View {
    let model: LibraryModel
    let item: Item
    let width: CGFloat

    var body: some View {
        ItemCard(item: item, picture: model.picture(for: item), width: width)
            .modifier(SelectionMarks(
                isSelected: model.selection.contains(item.id),
                showsCheck: model.selection.count > 1,
                isOnText: model.picture(for: item) == nil
            ))
            .modifier(ItemClicks(model: model, id: item.id))
            .modifier(ItemMenu(model: model, item: item))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { model.open(item.id) }
    }
}

/// Click selects, with Shift and Command for more than one. Double-click opens.
struct ItemClicks: ViewModifier {
    let model: LibraryModel
    let id: UUID

    func body(content: Content) -> some View {
        content.onTapGesture {
            let event = NSApp.currentEvent
            let kind = LibraryModel.ClickKind(event?.modifierFlags ?? [])
            endTextEditing()
            // Counted here: a separate double-click gesture would hold up every single click.
            if event?.clickCount == 2, kind == .plain { model.open(id) } else { model.select(id, kind) }
        }
    }
}
