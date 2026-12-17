import SwiftUI

/// Common colours to search for, and a field for an exact one.
struct ColourPicker: View {
    let choose: (String) -> Void

    @State private var hex = ""

    private static let swatches: [(name: LocalizedStringKey, hex: String)] = [
        ("Red", "#D13B3B"), ("Orange", "#F28C38"), ("Yellow", "#F5CF45"), ("Green", "#4E9A47"), ("Teal", "#2A8C82"),
        ("Light blue", "#6DB5E8"), ("Blue", "#2F6FB5"), ("Indigo", "#3B3A8C"), ("Purple", "#8A4FB0"), ("Pink", "#E86FA5"),
        ("Brown", "#85543A"), ("Beige", "#E6D5B8"), ("Black", "#141414"), ("Grey", "#808080"), ("White", "#FFFFFF"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: NenSpacing.s3) {
            LazyVGrid(
                columns: Array(repeating: GridItem(.fixed(NenControlSize.small.height), spacing: NenSpacing.s2), count: LibraryMetrics.colourColumns),
                spacing: NenSpacing.s2
            ) {
                ForEach(Self.swatches, id: \.hex) { swatch in
                    Button { choose(swatch.hex) } label: {
                        NenSwatch(colour: Color(hexString: swatch.hex) ?? NenColor.surface, size: NenControlSize.small.height)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(swatch.name)
                    .help(swatch.name)
                }
            }
            NenTextField(String(localized: "Hex code"), text: $hex, size: .small)
                .onSubmit { if let hex = HexColour.parse(hex) { choose(hex) } }
                .onChange(of: hex) { if hex.hasPrefix("#"), hex.count == 7, let hex = HexColour.parse(hex) { choose(hex) } }
        }
        .fixedSize()
        .padding(NenSpacing.s4)
        .background(NenColor.bg)
        // The popover's frame and arrow follow the window, which is dark in most themes.
        .preferredColorScheme(.light)
    }
}
