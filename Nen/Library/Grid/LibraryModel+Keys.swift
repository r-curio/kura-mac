import AppKit

extension LibraryModel {
    /// Acts on a key pressed in the library window. Returns false to let the key go on to macOS.
    func handle(_ key: LibraryKey, modifiers: NSEvent.ModifierFlags) -> Bool {
        let modifiers = modifiers.intersection([.command, .shift])
        if openItem != nil { return handleInDetail(key, modifiers: modifiers) }
        switch key {
        case .character("f") where modifiers == .command: focusSearch()
        case .escape where query.isActive: clearSearch()
        default: return false
        }
        return true
    }

    private func handleInDetail(_ key: LibraryKey, modifiers: NSEvent.ModifierFlags) -> Bool {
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
