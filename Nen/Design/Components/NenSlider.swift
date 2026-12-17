import SwiftUI

/// A slider from zero to one.
struct NenSlider: View {
    let label: String
    @Binding var value: CGFloat
    /// Called when a drag starts and again when it ends.
    var onDrag: (Bool) -> Void = { _ in }

    @Environment(\.isEnabled) private var isEnabled
    @State private var isDragging = false

    var body: some View {
        let travel = NenSliderSize.width - NenSliderSize.thumb
        let offset = travel * min(max(value, .zero), NenOpacity.full)
        ZStack(alignment: .leading) {
            Capsule()
                .fill(isEnabled ? NenColor.track : NenColor.trackOff)
                .frame(height: NenSliderSize.track)
            Capsule()
                .fill(isEnabled ? NenColor.brand : NenColor.track)
                .frame(width: offset + NenSliderSize.thumb / 2, height: NenSliderSize.track)
            Circle()
                .fill(NenColor.bg)
                .overlay(Circle().strokeBorder(isEnabled ? NenColor.brand : NenColor.track, lineWidth: NenStroke.thumb))
                .frame(width: NenSliderSize.thumb, height: NenSliderSize.thumb)
                .offset(x: offset)
        }
        .frame(width: NenSliderSize.width, height: NenControlSize.regular.height)
        .contentShape(Rectangle())
        .background(WindowDragBlocker())
        .gesture(
            DragGesture(minimumDistance: .zero)
                .onChanged { drag in
                    if !isDragging {
                        isDragging = true
                        onDrag(true)
                    }
                    value = min(max((drag.location.x - NenSliderSize.thumb / 2) / travel, .zero), NenOpacity.full)
                }
                .onEnded { _ in
                    isDragging = false
                    onDrag(false)
                }
        )
        .help(label)
        .accessibilityRepresentation {
            Slider(value: $value, in: .zero...NenOpacity.full, onEditingChanged: onDrag) { Text(label) }
        }
    }
}

/// The toolbar lies partly under the title bar, where a drag would move the window.
private struct WindowDragBlocker: NSViewRepresentable {
    final class Blocker: NSView {
        override var mouseDownCanMoveWindow: Bool { false }
    }

    func makeNSView(context: Context) -> Blocker { Blocker() }
    func updateNSView(_ view: Blocker, context: Context) {}
}
