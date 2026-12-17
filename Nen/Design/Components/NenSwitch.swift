import SwiftUI

/// A switch on the sheet, filled with the theme's colour while it is on.
struct NenSwitch: View {
    let label: String
    @Binding var isOn: Bool

    init(_ label: String, isOn: Binding<Bool>) {
        self.label = label
        _isOn = isOn
    }

    @Environment(\.nenTheme) private var theme

    var body: some View {
        Button { isOn.toggle() } label: {
            Circle()
                .fill(NenColor.onDark)
                .frame(width: NenSwitchSize.knob, height: NenSwitchSize.knob)
                .padding(NenSpacing.s1 / 2)
                .frame(width: NenSwitchSize.track.width, height: NenSwitchSize.track.height, alignment: isOn ? .trailing : .leading)
                .background(Capsule().fill(isOn ? theme.fill.color : NenColor.borderStrong))
                .contentShape(Capsule())
                .animation(.easeOut(duration: NenMotion.quick), value: isOn)
        }
        .buttonStyle(SwitchButtonStyle())
        // Read out as the switch it looks like, with its state.
        .accessibilityRepresentation { Toggle(label, isOn: $isOn).toggleStyle(.switch).labelsHidden().accessibilityLabel(label) }
    }
}

/// Plain buttons fade when they are off. Whatever holds the switch does that already.
private struct SwitchButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label }
}
