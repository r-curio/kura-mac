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

/// The window buttons' strip, the places in the library, the Spaces, and Settings at the foot.
struct LibrarySidebar: View {
    @Bindable var model: LibraryModel
    let dropState: LibraryDropState
    let hide: () -> Void

    @State private var height: CGFloat = 0
    @State private var rowsHeight: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            NenButtonGroup(isOnWindow: true) {
                NewCaptureButton()
                NenGroupButton(String(localized: "Hide sidebar"), icon: .sidebarLeftLine, action: hide)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .frame(height: LibraryMetrics.titleBarHeight)
            .padding(.top, LibraryMetrics.titleBarInset)
            ScrollView {
                VStack(alignment: .leading, spacing: LibraryMetrics.rowGap) {
                    LibrarySidebarRow(
                        model: model, section: .inbox, icon: .inboxFill, count: model.inboxCount,
                        showsUnreadDot: model.inboxCount > 0, dropState: dropState
                    )
                    LibrarySidebarRow(model: model, section: .all, icon: .gridFill, count: model.items.count)
                    Text("Spaces")
                        .modifier(SpacesHeading())
                    SpaceList(model: model, dropState: dropState)
                }
                .padding(.top, NenSpacing.s3 + LibraryMetrics.rowGap)
                .padding(.bottom, NenSpacing.s3)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { rowsHeight = $0 }
            }
            .scrollIndicators(.never)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                height = $0.height
                dropState.rowsViewport = $0
            }
            Button { AppActions.shared.perform(.openSettings) } label: {
                NenSidebarRow(title: String(localized: "Settings"), leading: .icon(.settings3Fill), keyHint: "⌘,")
            }
            .buttonStyle(.plain)
        }
        .background(alignment: .bottomLeading) {
            // Settings sits on the foot of the stamp, so only the rows above need to clear it.
            if rowsHeight + LibraryMetrics.stampHeight <= height + NenControlSize.regular.height { SidebarStamp() }
        }
    }
}

/// What the sidebar's buttons become while it is hidden: one group on the sheet, beside the
/// window buttons. Settings joins them, because its row has gone.
struct HiddenSidebarActions: View {
    let show: () -> Void

    var body: some View {
        NenButtonGroup {
            NenGroupButton(String(localized: "Show sidebar"), icon: .sidebarLeftLine, action: show)
            NewCaptureButton()
            NenGroupButton(String(localized: "Settings"), icon: .settings3Line) { AppActions.shared.perform(.openSettings) }
        }
    }
}

private struct NewCaptureButton: View {
    var body: some View {
        NenGroupButton(String(localized: "New"), icon: .addLine) { AppActions.shared.perform(.showCapturePanel) }
            // Off until there is a capture panel to open (#7).
            .disabled(!AppActions.shared.hasHandler(for: .showCapturePanel))
    }
}

private struct SpacesHeading: ViewModifier {
    @Environment(\.nenTheme) private var theme

    func body(content: Content) -> some View {
        content
            .nenText(.xs.weight(.medium))
            .foregroundStyle(theme.onWindowMuted.color)
            .frame(height: NenSpacing.s4)
            .padding(.horizontal, NenSpacing.s3)
            .padding(.top, NenSpacing.s4 + NenSpacing.s1)
            .padding(.bottom, NenSpacing.s1 + LibraryMetrics.rowGap)
            .accessibilityAddTraits(.isHeader)
    }
}

private struct LibrarySidebarRow: View {
    let model: LibraryModel
    let section: LibrarySection
    let icon: NenIconName
    var count = 0
    var showsUnreadDot = false
    var isDragged = false
    var keyHint: String?
    /// Given for rows that take drops.
    var dropState: LibraryDropState?

    var body: some View {
        Button {
            endTextEditing()
            model.section = section
            // A place chosen by hand is where clearing the search should stay.
            model.returnsToInbox = false
        } label: {
            NenSidebarRow(
                title: model.title(for: section),
                leading: .icon(icon),
                count: count > 0 && keyHint == nil ? count : nil,
                showsUnreadDot: showsUnreadDot,
                isSelected: model.section == section,
                isDropTarget: isDragged || dropState?.targetedRow == section,
                keyHint: keyHint
            )
        }
        .buttonStyle(.plain)
        .accessibilityValue(keyHint == nil || count == 0 ? "" : count.formatted())
        // Reported so a drop on the row lands in this place.
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { dropState?.rowFrames[section] = $0 }
        .onDisappear { dropState?.rowFrames[section] = nil }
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
    private static let rowStep = NenControlSize.regular.height + LibraryMetrics.rowGap

    var body: some View {
        VStack(alignment: .leading, spacing: LibraryMetrics.rowGap) {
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
                    NenSidebarRow(title: String(localized: "New Space"), leading: .icon(.addLine), isQuiet: true)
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
            model: model, section: .space(space.id), icon: .folderFill, count: model.spaceCounts[space.id] ?? 0,
            isDragged: drag?.space == space.id, keyHint: model.sortingKey(at: index), dropState: dropState
        )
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
        HStack(spacing: NenRowSpacing.gap) {
            NenIcon(.folderFill)
            TextField(text: $name, prompt: Text("Name").foregroundStyle(theme.onWindowMuted.color)) { Text("Space name") }
                .textFieldStyle(.plain)
                .nenText(.sm)
                .focused($isFocused)
                .onSubmit { end(name) }
                .onExitCommand { end(nil) }
        }
        .foregroundStyle(theme.onWindow.color)
        .padding(.leading, NenRowSpacing.leading)
        .padding(.trailing, NenRowSpacing.trailing)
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
        // Hiding the sidebar takes the field away before it notices it lost the keyboard.
        .onDisappear { end(name) }
    }

    private func end(_ name: String?) {
        guard !isFinished else { return }
        isFinished = true
        finish(name)
    }
}
