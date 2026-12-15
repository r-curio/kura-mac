import SwiftUI

/// A small square of a saved or chosen colour. The hairline keeps white visible on white.
struct NenSwatch: View {
    let colour: Color
    var size: CGFloat = NenIconSize.regular

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: min(NenRadius.sm, size / 4), style: .continuous)
        shape
            .fill(colour)
            .overlay(shape.strokeBorder(NenColor.borderStrong, lineWidth: NenStroke.hairline).blendMode(.multiply))
            .frame(width: size, height: size)
    }
}
