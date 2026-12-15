import SwiftUI

/// Where the cards on screen are. Not observed: cards report it as they lay out.
@MainActor
final class CardFrames {
    nonisolated static let space = "library grid"

    private var frames: [UUID: CGRect] = [:]
    /// Cards that scroll away during a drag are still inside its box.
    var isDragging = false

    func set(_ frame: CGRect, for id: UUID) { frames[id] = frame }
    func remove(_ id: UUID) { if !isDragging { frames[id] = nil } }
    func contains(_ point: CGPoint) -> Bool { frames.values.contains { $0.contains(point) } }
    func cards(in box: CGRect) -> Set<UUID> { Set(frames.filter { $0.value.intersects(box) }.keys) }
}

/// Dragging from an empty spot selects every card the box touches. Clicking one clears the selection.
struct BoxSelection: ViewModifier {
    let model: LibraryModel
    let frames: CardFrames

    private struct Drag {
        var box: CGRect
        /// What was selected before, kept while Shift or Command is held.
        var kept: Set<UUID>
    }

    @State private var drag: Drag?
    @State private var startedOnCard = false

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .onTapGesture {
                endTextEditing()
                model.clearSelection()
            }
            .gesture(
                DragGesture(minimumDistance: NenSpacing.s1, coordinateSpace: .named(CardFrames.space))
                    .onChanged(update)
                    .onEnded { _ in
                        drag = nil
                        startedOnCard = false
                        frames.isDragging = false
                    }
            )
            .overlay(alignment: .topLeading) {
                if let box = drag?.box {
                    Rectangle()
                        .fill(NenColor.brand.opacity(NenOpacity.wash))
                        .overlay(Rectangle().strokeBorder(NenColor.brand, lineWidth: NenStroke.hairline))
                        .frame(width: box.width, height: box.height)
                        .offset(x: box.minX, y: box.minY)
                        .allowsHitTesting(false)
                }
            }
            .coordinateSpace(.named(CardFrames.space))
    }

    private func update(_ value: DragGesture.Value) {
        guard !startedOnCard else { return }
        if drag == nil {
            startedOnCard = frames.contains(value.startLocation)
            guard !startedOnCard else { return }
            endTextEditing()
            frames.isDragging = true
            let adds = !NSEvent.modifierFlags.isDisjoint(with: [.shift, .command])
            drag = Drag(box: .zero, kept: adds ? model.selection : [])
        }
        let start = value.startLocation, end = value.location
        let box = CGRect(x: min(start.x, end.x), y: min(start.y, end.y), width: abs(end.x - start.x), height: abs(end.y - start.y))
        drag?.box = box
        let selected = (drag?.kept ?? []).union(frames.cards(in: box))
        if selected != model.selection { model.selection = selected }
    }
}
