import Foundation

/// Searching and filtering. The query narrows whichever place is open, and stays while moving between them.
extension LibraryModel {
    /// What the grid or the result list shows, in order.
    var visibleItems: [Item] {
        let items = items(in: section)
        guard query.isActive else { return items }
        return query.matches(in: items, ranked: textMatches, pixelSizes: snapshot.pixelSizes)
    }

    /// True once there are results for typed words, which are listed with the match in view.
    /// Filters and colours alone keep the grid, where pictures are easier to compare.
    var showsResultList: Bool { query.hasText && textMatches != nil }

    /// The result the keyboard is on.
    func currentResult(in items: [Item]) -> UUID? {
        items.contains { $0.id == cursor } ? cursor : items.first?.id
    }

    func moveCursor(by offset: Int) {
        let items = visibleItems
        guard let current = currentResult(in: items), let index = items.firstIndex(where: { $0.id == current }) else { return }
        cursor = items[min(max(index + offset, 0), items.count - 1)].id
    }

    func clearSearch() {
        query = LibraryQuery()
    }

    func focusSearch() {
        closeItem()
        searchFocusRequests += 1
    }

    /// Shows everything in the library with a colour like this one.
    func searchColour(_ hex: String) {
        closeItem()
        section = .all
        query = LibraryQuery(colour: hex)
    }

    /// Called whenever the query changes.
    func queryChanged(from old: LibraryQuery) {
        if query.isActive, !old.isActive {
            // The window opens on the Inbox, but a search is for the whole library.
            if section == .inbox {
                section = .all
                returnsToInbox = true
            }
        } else if !query.isActive, old.isActive {
            if returnsToInbox, section == .all { section = .inbox }
            returnsToInbox = false
        }
        if query.text != old.text {
            cursor = nil
            updateTextMatches()
        }
    }

    /// Looks the words up again, after typing or when the library has changed.
    /// The previous results stay until the new ones are in.
    func updateTextMatches() {
        textSearch?.cancel()
        guard query.hasText else {
            textMatches = nil
            return
        }
        let text = query.text
        let index = index
        let items = snapshot.items
        textSearch = Task {
            let found = await Task.detached(priority: .userInitiated) {
                (try? index?.search(text)) ?? Self.plainSearch(text, in: items)
            }.value
            if !Task.isCancelled { textMatches = found }
        }
    }

    /// Used when the index can't be opened: the same words, without the ranking.
    nonisolated private static func plainSearch(_ text: String, in items: [Item]) -> [UUID] {
        let words = SearchMatch.words(in: text)
        let found = items.filter { item -> Bool in
            var fields: [String?] = [item.title, item.text, item.ai.ocrText, item.source.appName, item.source.url?.absoluteString]
            fields += item.tags
            fields += item.ai.imageLabels
            let haystack: String = fields.compactMap { $0 }.joined(separator: "\n")
            return words.allSatisfy { !SearchMatch.ranges(of: [$0], in: haystack).isEmpty }
        }
        return found.map(\.id)
    }

    /// Drops filters on a Space or tag that no longer exists, so nothing is hidden by a chip with no name.
    func keepFiltersValid() {
        if !query.spaceIDs.isEmpty, !spaces.contains(where: { query.spaceIDs.contains($0.id) }) { query.clear(.space) }
        if let tag = query.tag, !snapshot.items.contains(where: { $0.tags.contains { Tags.matches($0, tag) } }) { query.clear(.tag) }
    }

    // MARK: - What can be filtered by

    /// The types in the library, in their usual order.
    var usedTypes: [ItemType] {
        let used = Set(snapshot.items.map(\.type))
        return ItemType.allCases.filter(used.contains)
    }

    /// Apps and sites things were saved from, most used first.
    var usedApps: [String] { Self.mostUsed(snapshot.items.compactMap(\.source.appName)) }
    var usedSites: [String] { Self.mostUsed(snapshot.items.compactMap(\.source.site)) }

    private static func mostUsed(_ names: [String]) -> [String] {
        var counts: [String: Int] = [:]
        for name in names { counts[name, default: 0] += 1 }
        return counts.keys.sorted { first, second in
            let (firstCount, secondCount) = (counts[first, default: 0], counts[second, default: 0])
            return firstCount != secondCount
                ? firstCount > secondCount : first.localizedStandardCompare(second) == .orderedAscending
        }
    }
}
