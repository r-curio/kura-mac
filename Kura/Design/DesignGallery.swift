#if DEBUG
import AppKit
import SwiftUI

/// Every base control in both sizes, for checking the design system by eye.
/// Debug builds only. Open it with `DesignGalleryWindow.show()` or the previews below.
struct DesignGallery: View {
    @State private var name = ""
    @State private var query = ""
    @State private var tags = ["pricing", "typography", "onboarding"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: KuraSpacing.s7) {
                VStack(alignment: .leading, spacing: .zero) {
                    Text("Kura")
                        .kuraText(.display)
                        .foregroundStyle(KuraColor.text)
                    Text("Calm by default")
                        .kuraText(.display)
                        .foregroundStyle(KuraColor.textSubtle)
                }

                swatches

                ForEach(KuraControlSize.allCases, id: \.self) { size in
                    controls(size: size)
                }
            }
            .padding(KuraSpacing.s7)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(KuraColor.bg)
    }

    private var swatches: some View {
        HStack(spacing: KuraSpacing.s3) {
            ForEach(KuraPalette.all, id: \.name) { token in
                RoundedRectangle(cornerRadius: KuraRadius.md, style: .continuous)
                    .fill(token.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: KuraRadius.md, style: .continuous)
                            .strokeBorder(KuraColor.border, lineWidth: KuraStroke.hairline)
                    )
                    .frame(width: KuraSpacing.s7, height: KuraSpacing.s7)
                    .help(token.name)
            }
        }
    }

    private func controls(size: KuraControlSize) -> some View {
        VStack(alignment: .leading, spacing: KuraSpacing.s5) {
            Text(size == .regular ? "Regular" : "Small")
                .kuraText(.title)
                .foregroundStyle(KuraColor.text)

            HStack(spacing: KuraSpacing.s2) {
                Button("Open page") {}
                    .buttonStyle(.kura(.primary, size: size))
                Button("Undo") {}
                    .buttonStyle(.kura(size: size))
                Button {} label: { Label("Copy text", systemImage: "doc.on.doc") }
                    .buttonStyle(.kura(size: size))
                Button("Move") {}
                    .buttonStyle(.kura(size: size))
                    .disabled(true)
                KuraIconButton("More", systemImage: "ellipsis", size: size) {}
                KuraIconButton("Close", systemImage: "xmark", size: size) {}
            }

            HStack(spacing: KuraSpacing.s3) {
                KuraSearchField("Search your library", text: $query, size: size)
                KuraTextField("Space name", text: $name, size: size)
            }
            .frame(maxWidth: KuraContainer.md)

            HStack(spacing: KuraSpacing.s2) {
                ForEach(tags, id: \.self) { tag in
                    KuraTagChip(tag, size: size) { tags.removeAll { $0 == tag } }
                }
                KuraTagChip("side-project", size: size)
            }

            VStack(alignment: .leading, spacing: KuraSpacing.s1) {
                KuraSidebarRow(title: "Inbox", leading: .symbol("tray"), count: 12, showsUnreadDot: true, size: size)
                KuraSidebarRow(title: "All saves", leading: .symbol("square.grid.2x2"), isSelected: true, size: size)
                KuraSidebarRow(title: "Moodboard", leading: .symbol("folder"), count: 48, size: size)
                KuraSidebarRow(title: "typography", leading: .glyph("#"), emphasis: .regular, size: size)
            }
            .padding(KuraSpacing.s3)
            .frame(maxWidth: KuraContainer.sm)
            .background(
                RoundedRectangle(cornerRadius: KuraRadius.md, style: .continuous).fill(KuraColor.surface)
            )
        }
    }
}

/// A debug window that shows the gallery.
@MainActor
enum DesignGalleryWindow {
    private static var window: NSWindow?

    static func show() {
        if window == nil {
            let window = NSWindow(
                contentRect: NSRect(origin: .zero, size: CGSize(width: KuraContainer.lg, height: KuraContainer.md)),
                styleMask: [.titled, .closable, .resizable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "Design gallery"
            window.isReleasedWhenClosed = false
            window.contentView = NSHostingView(rootView: DesignGallery())
            window.center()
            self.window = window
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

#Preview("Light") {
    DesignGallery()
        .frame(width: KuraContainer.lg, height: KuraContainer.md)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    DesignGallery()
        .frame(width: KuraContainer.lg, height: KuraContainer.md)
        .preferredColorScheme(.dark)
}
#endif
