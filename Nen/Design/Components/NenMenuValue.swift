import SwiftUI

/// The chosen value of a menu, with an arrow: the label to give a `Menu`.
struct NenMenuValue: View {
    let value: String

    init(_ value: String) {
        self.value = value
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        HStack(spacing: NenSpacing.s2) {
            Text(value)
                .nenText(.sm)
                .foregroundStyle(NenColor.text)
            NenIcon(.downLine, size: NenIconSize.menuArrow)
                .foregroundStyle(NenColor.textMuted)
        }
        .padding(.leading, NenSpacing.s3)
        .padding(.trailing, NenRowSpacing.leading)
        .frame(height: NenControlSize.regular.height)
        .background(shape.fill(NenColor.bg))
        .overlay { shape.strokeBorder(NenColor.borderStrong, lineWidth: NenStroke.hairline) }
        .contentShape(shape)
        .fixedSize()
    }
}
