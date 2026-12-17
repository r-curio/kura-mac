import SwiftUI

/// The keys of a shortcut, one cap each.
struct NenKeyCaps: View {
    let keys: [String]

    var body: some View {
        HStack(spacing: NenSpacing.s1) {
            ForEach(Array(keys.enumerated()), id: \.offset) { _, key in
                Text(key)
                    .nenText(.sm)
                    .foregroundStyle(NenColor.brand)
                    // Wider for keys with a name, such as Space.
                    .padding(.horizontal, key.count > 1 ? NenSpacing.s2 : .zero)
                    .frame(minWidth: NenKeyCapSize.side, minHeight: NenKeyCapSize.side)
                    .background(RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous).fill(NenColor.surface))
            }
        }
        .fixedSize()
    }
}
