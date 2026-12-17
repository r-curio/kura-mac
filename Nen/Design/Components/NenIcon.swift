import SwiftUI

/// A MingCute icon at an icon token size. It takes the colour of the text around it.
struct NenIcon: View {
    let name: NenIconName
    var size: CGFloat = NenIconSize.regular

    init(_ name: NenIconName, size: CGFloat = NenIconSize.regular) {
        self.name = name
        self.size = size
    }

    var body: some View {
        name.image
            .resizable()
            .frame(width: size, height: size)
    }
}
