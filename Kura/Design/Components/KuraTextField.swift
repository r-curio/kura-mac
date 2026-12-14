import SwiftUI

/// A single-line text field. Hairline `borderStrong` outline at rest, `text` outline
/// while focused. The placeholder is the only hint; there is no helper text.
struct KuraTextField: View {
    let placeholder: String
    @Binding var text: String
    var size: KuraControlSize = .regular

    init(_ placeholder: String, text: Binding<String>, size: KuraControlSize = .regular) {
        self.placeholder = placeholder
        self._text = text
        self.size = size
    }

    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(text: $text, prompt: prompt) { Text(placeholder) }
            .textFieldStyle(.plain)
            .focused($isFocused)
            .kuraFieldChrome(size: size, isFocused: isFocused)
    }

    private var prompt: Text {
        Text(placeholder).foregroundStyle(KuraColor.textMuted)
    }
}

/// A search field: a magnifying glass, then the query. Escape clears it.
struct KuraSearchField: View {
    let placeholder: String
    @Binding var text: String
    var size: KuraControlSize = .regular

    init(_ placeholder: String, text: Binding<String>, size: KuraControlSize = .regular) {
        self.placeholder = placeholder
        self._text = text
        self.size = size
    }

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: KuraSpacing.s3) {
            KuraIcon("magnifyingglass", size: size.iconSize)
                .foregroundStyle(KuraColor.text)
                .accessibilityHidden(true)
            TextField(text: $text, prompt: Text(placeholder).foregroundStyle(KuraColor.textMuted)) {
                Text(placeholder)
            }
            .textFieldStyle(.plain)
            .focused($isFocused)
            .onExitCommand { text = "" }
        }
        .kuraFieldChrome(size: size, isFocused: isFocused)
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
    }
}

private struct KuraFieldChrome: ViewModifier {
    let size: KuraControlSize
    let isFocused: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: KuraRadius.sm, style: .continuous)
        content
            .kuraText(size.textStyle)
            .foregroundStyle(KuraColor.text)
            .lineLimit(1)
            .padding(.horizontal, size.horizontalPadding)
            .frame(height: size.height)
            .background(shape.fill(KuraColor.bg))
            .overlay(
                shape.strokeBorder(isFocused ? KuraColor.text : KuraColor.borderStrong, lineWidth: KuraStroke.hairline)
            )
    }
}

extension View {
    fileprivate func kuraFieldChrome(size: KuraControlSize, isFocused: Bool) -> some View {
        modifier(KuraFieldChrome(size: size, isFocused: isFocused))
    }
}
