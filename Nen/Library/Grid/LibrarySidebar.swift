import SwiftUI

/// The faint 念 pressed into the window at the foot of the sidebar. It gives way when the
/// rows above need the room.
private struct SidebarStamp: View {
    @Environment(\.nenTheme) private var theme

    var body: some View {
        Text(verbatim: "念")
            .font(NenFonts.display(size: NenTextSize.stamp))
            .foregroundStyle(theme.stamp.color)
            .fixedSize()
            .frame(height: LibraryMetrics.stampHeight)
            .padding(.leading, NenSpacing.s3)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// The places in the library: Inbox and All saves, the Spaces, then the most used tags.
struct LibrarySidebar: View {
    @Bindable var model: LibraryModel
    let dropState: LibraryDropState

    @State private var height: CGFloat = 0
    @State private var rowsHeight: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NenSpacing.s6) {
                VStack(alignment: .leading, spacing: NenSpacing.s1) {
                    LibrarySidebarRow(model: model, section: .inbox, leading: .symbol("tray"), count: model.inboxCount)
                    LibrarySidebarRow(model: model, section: .all, leading: .symbol("square.grid.2x2"))
                }
                SpaceList(model: model, dropState: dropState)
                let tags = model.tagCounts.prefix(LibraryMetrics.sidebarTagLimit)
                if !tags.isEmpty {
                    VStack(alignment: .leading, spacing: NenSpacing.s1) {
                        ForEach(tags, id: \.name) { tag in
                            LibrarySidebarRow(model: model, section: .tag(tag.name), leading: .glyph("#"))
                        }
                    }
                }
            }
            .padding(.vertical, NenSpacing.s4)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { rowsHeight = $0 }
        }
        .scrollIndicators(.never)
        .background(alignment: .bottomLeading) {
            if rowsHeight + LibraryMetrics.stampHeight <= height { SidebarStamp() }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
    }
}

private struct LibrarySidebarRow: View {
    let model: LibraryModel
    let section: LibrarySection
    let leading: NenSidebarRow.Leading
    var count = 0
    var isDropTarget = false
    var keyHint: String?

    var body: some View {
        Button {
            endTextEditing()
            model.section = section
            // A place chosen by hand is where clearing the search should stay.
            model.returnsToInbox = false
        } label: {
            NenSidebarRow(
                title: model.title(for: section),
                leading: leading,
                count: count > 0 ? count : nil,
                showsUnreadDot: count > 0,
                isSelected: model.section == section,
                isDropTarget: isDropTarget,
                keyHint: keyHint
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Spaces

/// The Spaces, with "New Space" below them. Drag a row to reorder; right-click to rename or delete.
private struct SpaceList: View {
    let model: LibraryModel
    let dropState: LibraryDropState

    private struct Drag: Equatable {
        var space: UUID
        var offset: CGFloat
        var target: Int
    }

    @Environment(\.nenTheme) private var theme
    @State private var isCreating = false
    @State private var renaming: UUID?
    @State private var deleting: Space?
    @State private var drag: Drag?

    /// From the top of one row to the top of the next.
    private static let rowStep = NenControlSize.regular.height + NenSpacing.s1

    var body: some View {
        VStack(alignment: .leading, spacing: NenSpacing.s1) {
            ForEach(Array(model.spaces.enumerated()), id: \.element.id) { index, space in
                if renaming == space.id {
                    SpaceNameField(name: space.name) { name in
                        if let name { model.renameSpace(space.id, to: name) }
                        renaming = nil
                    }
                } else {
                    row(space, at: index)
                }
            }
            if isCreating {
                SpaceNameField(name: "") { name in
                    if let name { model.createSpace(named: name) }
                    isCreating = false
                }
            } else {
                Button {
                    isCreating = true
                } label: {
                    NenSidebarRow(title: String(localized: "New Space"), leading: .symbol("plus"), isQuiet: true)
                }
                .buttonStyle(.plain)
            }
        }
        .alert(
            Text("Delete “\(deleting?.name ?? "")”?"),
            isPresented: Binding { deleting != nil } set: { if !$0 { deleting = nil } },
            presenting: deleting
        ) { space in
            Button("Delete Space", role: .destructive) { model.deleteSpace(space.id) }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("Everything in it stays in All saves")
        }
    }

    private func row(_ space: Space, at index: Int) -> some View {
        LibrarySidebarRow(
            model: model, section: .space(space.id), leading: .symbol("folder"),
            isDropTarget: dropState.targetedSpace == space.id || drag?.space == space.id,
            keyHint: model.sortingKey(at: index)
        )
        // Reported so a drop on the row lands in this Space.
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
            dropState.spaceRowFrames[space.id] = frame
        }
        .onDisappear { dropState.spaceRowFrames[space.id] = nil }
        .contextMenu {
            Button("Rename") { renaming = space.id }
            // The same as dragging, for the keyboard and VoiceOver.
            Button("Move Up") { model.moveSpace(space.id, to: index - 1) }.disabled(index == 0)
            Button("Move Down") { model.moveSpace(space.id, to: index + 1) }.disabled(index == model.spaces.count - 1)
            Button("Delete…") { deleting = space }
        }
        // Solid while it is dragged, so the rows it passes don't show through.
        .background {
            if drag?.space == space.id {
                RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous).fill(theme.window.color)
            }
        }
        .offset(y: offset(of: space, at: index))
        .zIndex(drag?.space == space.id ? 1 : 0)
        .animation(drag?.space == space.id ? nil : .easeOut(duration: LibraryMetrics.reorderDuration), value: drag?.target)
        // High priority, so dragging a row doesn't also press it.
        .highPriorityGesture(reorder(space, from: index))
    }

    private func reorder(_ space: Space, from index: Int) -> some Gesture {
        DragGesture(minimumDistance: NenSpacing.s2, coordinateSpace: .global)
            .onChanged { value in
                let target = index + Int((value.translation.height / Self.rowStep).rounded())
                drag = Drag(space: space.id, offset: value.translation.height, target: min(max(target, 0), model.spaces.count - 1))
            }
            .onEnded { _ in
                let target = drag?.target
                drag = nil
                if let target { model.moveSpace(space.id, to: target) }
            }
    }

    /// The dragged row follows the pointer, and the rows it passes step out of its way.
    private func offset(of space: Space, at index: Int) -> CGFloat {
        guard let drag, let from = model.spaces.firstIndex(where: { $0.id == drag.space }) else { return 0 }
        if space.id == drag.space { return drag.offset }
        if from < index, index <= drag.target { return -Self.rowStep }
        if drag.target <= index, index < from { return Self.rowStep }
        return 0
    }
}

/// Names a Space in place. Return or clicking away keeps the name; Escape drops it.
private struct SpaceNameField: View {
    /// Called once, with the name or `nil` if it was dropped.
    let finish: (String?) -> Void

    @State private var name: String
    @State private var isFinished = false
    @FocusState private var isFocused: Bool
    @Environment(\.nenTheme) private var theme

    init(name: String, finish: @escaping (String?) -> Void) {
        self.finish = finish
        _name = State(initialValue: name)
    }

    var body: some View {
        HStack(spacing: NenSpacing.s3) {
            NenIcon("folder")
            TextField(text: $name, prompt: Text("Name").foregroundStyle(theme.onWindowMuted.color)) { Text("Space name") }
                .textFieldStyle(.plain)
                .nenText(.sm)
                .focused($isFocused)
                .onSubmit { end(name) }
                .onExitCommand { end(nil) }
        }
        .foregroundStyle(theme.onWindow.color)
        .padding(.horizontal, NenSpacing.s3)
        .frame(height: NenControlSize.regular.height)
        .background(RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous).fill(theme.wash.color))
        .overlay {
            RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
                .strokeBorder(theme.onWindowMuted.color, lineWidth: NenStroke.hairline)
        }
        .onAppear {
            // A turn later, when the field is in the window. Focus asked for before that goes to
            // the window's first text field, which is search.
            DispatchQueue.main.async { isFocused = true }
        }
        .onChange(of: isFocused) { if !isFocused { end(name) } }
    }

    private func end(_ name: String?) {
        guard !isFinished else { return }
        isFinished = true
        finish(name)
    }
}
