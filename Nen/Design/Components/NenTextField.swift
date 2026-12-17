import SwiftUI

/// A single-line text field. Hairline `borderStrong` outline at rest, `text` outline
/// while focused. The placeholder is the only hint; there is no helper text.
struct NenTextField: View {
    let placeholder: String
    @Binding var text: String
    var size: NenControlSize = .regular

    init(_ placeholder: String, text: Binding<String>, size: NenControlSize = .regular) {
        self.placeholder = placeholder
        self._text = text
        self.size = size
    }

    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(text: $text, prompt: prompt) { Text(placeholder) }
            .textFieldStyle(.plain)
            .focused($isFocused)
            .nenFieldChrome(size: size, isFocused: isFocused)
    }

    private var prompt: Text {
        Text(placeholder).foregroundStyle(NenColor.textMuted)
    }
}

/// A search field: a magnifying glass, then the query. Escape clears it.
struct NenSearchField: View {
    let placeholder: String
    @Binding var text: String
    var size: NenControlSize = .regular

    init(_ placeholder: String, text: Binding<String>, size: NenControlSize = .regular) {
        self.placeholder = placeholder
        self._text = text
        self.size = size
    }

    @FocusState private var isFocused: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(spacing: NenSpacing.s3) {
            NenIcon(.search2Line, size: size.iconSize)
                .foregroundStyle(NenColor.text)
                .accessibilityHidden(true)
            TextField(text: $text, prompt: Text(placeholder).foregroundStyle(NenColor.textMuted)) {
                Text(placeholder)
            }
            .textFieldStyle(.plain)
            .focused($isFocused)
            // Once it is empty, Escape is for what the field is in.
            .onExitCommand { if text.isEmpty { dismiss() } else { text = "" } }
        }
        .nenFieldChrome(size: size, isFocused: isFocused)
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
    }
}

private struct NenFieldChrome: ViewModifier {
    let size: NenControlSize
    let isFocused: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous)
        content
            .nenText(size.textStyle)
            .foregroundStyle(NenColor.text)
            .lineLimit(1)
            .padding(.horizontal, size.horizontalPadding)
            .frame(height: size.height)
            .background(shape.fill(NenColor.bg))
            .overlay(
                shape.strokeBorder(isFocused ? NenColor.brand : NenColor.borderStrong, lineWidth: NenStroke.hairline)
            )
    }
}

extension View {
    /// The outline, padding and height every field shares.
    func nenFieldChrome(size: NenControlSize, isFocused: Bool) -> some View {
        modifier(NenFieldChrome(size: size, isFocused: isFocused))
    }
}
