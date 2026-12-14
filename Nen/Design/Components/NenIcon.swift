import SwiftUI

/// An SF Symbol sized as text at the icon token size, centred in a square slot of that size,
/// so icons keep their optical weight and line up across rows.
struct NenIcon: View {
    let systemName: String
    var size: CGFloat = NenIconSize.regular

    init(_ systemName: String, size: CGFloat = NenIconSize.regular) {
        self.systemName = systemName
        self.size = size
    }

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size, weight: .regular))
            .imageScale(.medium)
            .frame(width: size, height: size)
    }
}
