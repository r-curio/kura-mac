import SwiftUI

/// The right-click menu on a card.
struct ItemMenu: ViewModifier {
    let model: LibraryModel
    let item: Item

    @State private var isNamingSpace = false
    @State private var spaceName = ""

    func body(content: Content) -> some View {
        content
            .contextMenu {
                Menu("Spaces") {
                    ForEach(model.spaces) { space in
                        Toggle(space.name, isOn: membership(of: space.id))
                    }
                    if !model.spaces.isEmpty { Divider() }
                    Button("New Space…") {
                        spaceName = ""
                        isNamingSpace = true
                    }
                }
            }
            .alert("New Space", isPresented: $isNamingSpace) {
                TextField("Name", text: $spaceName)
                Button("Create") { model.createSpace(named: spaceName, adding: [item.id]) }
                Button("Cancel", role: .cancel) {}
            }
    }

    private func membership(of space: UUID) -> Binding<Bool> {
        Binding {
            item.spaceIDs.contains(space)
        } set: { isMember in
            if isMember { model.add([item.id], toSpace: space) } else { model.remove([item.id], fromSpace: space) }
        }
    }
}
