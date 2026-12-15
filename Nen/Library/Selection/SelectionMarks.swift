import SwiftUI

/// Marks a card as selected: an indigo ring, and a check once there is more than one.
struct SelectionMarks: ViewModifier {
    let isSelected: Bool
    let showsCheck: Bool
    /// On words the check sits over the corner, so it doesn't hide the first one.
    let isOnText: Bool

    func body(content: Content) -> some View {
        content
            .overlay {
                if isSelected {
                    // Just outside the card, so a hairline of white keeps it off dark pictures.
                    RoundedRectangle(cornerRadius: NenRadius.md + NenSpacing.s1, style: .continuous)
                        .strokeBorder(NenColor.brand, lineWidth: NenStroke.ring)
                        .padding(-NenSpacing.s1)
                        .allowsHitTesting(false)
                }
            }
            .overlay(alignment: .topLeading) {
                if isSelected, showsCheck {
                    NenIcon("checkmark", size: NenIconSize.small)
                        .foregroundStyle(NenColor.onDark)
                        .frame(width: NenSpacing.s5, height: NenSpacing.s5)
                        .background(Circle().fill(NenColor.brand))
                        .background(Circle().fill(NenColor.bg).padding(-NenStroke.ring))
                        .padding(isOnText ? -NenSpacing.s2 : NenSpacing.s3)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// The unsorted mark. The white ring keeps it clear of the picture under it.
struct UnsortedDot: View {
    var body: some View {
        Circle()
            .fill(NenColor.accent)
            .frame(width: NenSpacing.s2, height: NenSpacing.s2)
            .background(Circle().fill(NenColor.bg).padding(-NenStroke.ring))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
