import Foundation

/// Opening one item over the grid and moving between its neighbours.
extension LibraryModel {
    /// The open item, or `nil` when none is open or it has since been removed.
    var openItem: Item? {
        openItemID.flatMap { id in snapshot.items.first { $0.id == id } }
    }

    /// Opens an item from what the grid shows now. The order is remembered, so sorting or
    /// retagging the open item doesn't change what comes next.
    func open(_ id: UUID) {
        openOrder = visibleItems.map(\.id)
        openItemID = id
    }

    func closeItem() {
        openItemID = nil
        openOrder = []
    }

    func showItem(offset: Int) {
        if let id = neighbour(offset: offset) { openItemID = id }
    }

    /// The nearest item in that direction that still exists.
    func neighbour(offset: Int) -> UUID? {
        guard let openItemID, let index = openOrder.firstIndex(of: openItemID) else { return nil }
        let existing = Set(snapshot.items.map(\.id))
        let candidates = offset > 0 ? Array(openOrder[(index + 1)...]) : openOrder[..<index].reversed()
        return candidates.first(where: existing.contains)
    }

    /// Sorts the open Inbox item and opens the next one.
    func sortOpenItem(_ id: UUID, _ action: SortAction) {
        if action == .accept, suggestedSpace(for: id) == nil { return }
        let next = neighbour(offset: 1) ?? neighbour(offset: -1)
        sort([id], action)
        if let next { openItemID = next } else { closeItem() }
    }

    // MARK: - Trash

    /// Asks once before moving items to the Trash.
    func confirmTrash(_ ids: Set<UUID>) {
        if !ids.isEmpty { pendingTrash = ids }
    }

    func trash(_ ids: Set<UUID>) {
        if let openItemID, ids.contains(openItemID) {
            // Stay in the detail view while there's something else to look at.
            let next = neighbour(offset: 1) ?? neighbour(offset: -1)
            if let next { self.openItemID = next } else { closeItem() }
        }
        perform { snapshot in
            snapshot.items.removeAll { ids.contains($0.id) }
            ids.forEach { snapshot.pictures[$0] = nil }
        } write: { store in
            try Self.forEach(ids) { try store.trash(itemID: $0) }
        }
    }
}
