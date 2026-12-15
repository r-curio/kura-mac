import SwiftUI

/// The right-click menu on a card.
struct ItemMenu: ViewModifier {
    let model: LibraryModel
    let item: Item

    func body(content: Content) -> some View {
        content
            .contextMenu {
                Button("Open") { model.open(item.id) }
                Menu("Spaces") { SpaceChoices(model: model, item: item) }
                ItemFileActions(model: model, item: item)
            }
    }
}

/// A tick beside each Space the item is in. Choosing one adds or removes the item.
struct SpaceChoices: View {
    let model: LibraryModel
    let item: Item

    var body: some View {
        ForEach(model.spaces) { space in
            Toggle(space.name, isOn: Binding {
                item.spaceIDs.contains(space.id)
            } set: { isMember in
                if isMember { model.add([item.id], toSpace: space.id) } else { model.remove([item.id], fromSpace: space.id) }
            })
        }
    }
}

/// What can be done with the item's files.
struct ItemFileActions: View {
    let model: LibraryModel
    let item: Item

    var body: some View {
        if let original = model.store?.originalURL(for: item) {
            Button("Copy") { ItemPasteboard.copyFile(at: original) }
            Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([original]) }
        }
        Divider()
        Button("Move to Trash…") { model.confirmTrash([item.id]) }
    }
}

enum ItemPasteboard {
    @MainActor static func copyFile(at url: URL) {
        // The file for Finder and chat apps, the picture for editors that paste pixels.
        let item = NSPasteboardItem()
        item.setString(url.absoluteString, forType: .fileURL)
        if let image = NSImage(contentsOf: url), let data = image.tiffRepresentation {
            item.setData(data, forType: .tiff)
        }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.writeObjects([item])
    }

    @MainActor static func copy(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}
