import AppKit

extension LibraryModel {
    /// Acts on a key pressed in the library window. Returns false to let the key go on to macOS.
    func handle(_ key: LibraryKey, modifiers: NSEvent.ModifierFlags) -> Bool {
        let modifiers = modifiers.intersection([.command, .shift])
        if settings.isOpen { return settings.handle(key, modifiers: modifiers) }
        if key == .character("f"), modifiers == .command {
            focusSearch()
            return true
        }
        if openItem != nil { return handleInDetail(key, modifiers: modifiers) }
        switch key {
        case .character("a") where modifiers == .command: selectAll()
        case .escape where !selection.isEmpty: clearSelection()
        case .escape where query.isActive: clearSearch()
        case .left where modifiers != .command: moveSelection(.left, extending: modifiers == .shift)
        case .right where modifiers != .command: moveSelection(.right, extending: modifiers == .shift)
        case .up where modifiers != .command: moveSelection(.up, extending: modifiers == .shift)
        case .down where modifiers != .command: moveSelection(.down, extending: modifiers == .shift)
        case .enter, .space:
            guard let id = selection.count == 1 ? selection.first : showsResultList ? currentResult(in: visibleItems) : nil else { return false }
            open(id)
        case .delete where !selection.isEmpty: deleteSelection()
        default:
            guard section == .inbox, modifiers.isEmpty, let action = SortAction(key, spaces: listedSpaces) else { return false }
            // With nothing selected yet, the first key only shows where sorting starts.
            if selection.isEmpty { visibleItems.first.map { reveal($0.id) } } else { sort(selection, action) }
        }
        return true
    }

    /// One item in the Inbox goes straight to the Trash, like the other sorting keys. Anything else asks first.
    func deleteSelection() {
        if section == .inbox, selection.count == 1 { sort(selection, .trash) } else { confirmTrash(selection) }
    }

    private func handleInDetail(_ key: LibraryKey, modifiers: NSEvent.ModifierFlags) -> Bool {
        if let item = openItem, item.inInbox, section == .inbox, modifiers.isEmpty, let action = SortAction(key, spaces: listedSpaces) {
            sortOpenItem(item.id, action)
            return true
        }
        switch key {
        case .left, .up: showItem(offset: -1)
        case .right, .down: showItem(offset: 1)
        case .escape: closeItem()
        case .delete where modifiers == .command: openItemID.map { confirmTrash([$0]) }
        default: return false
        }
        return true
    }
}
