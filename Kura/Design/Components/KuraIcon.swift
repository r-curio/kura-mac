import SwiftUI

/// An SF Symbol sized as text at the icon token size, centred in a square slot of that size,
/// so icons keep their optical weight and line up across rows.
struct KuraIcon: View {
    let systemName: String
    var size: CGFloat = KuraIconSize.regular

    init(_ systemName: String, size: CGFloat = KuraIconSize.regular) {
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
