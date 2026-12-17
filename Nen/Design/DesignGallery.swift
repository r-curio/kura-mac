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
            VStack(alignment: .leading, spacing: NenSpacing.s7) {
                VStack(alignment: .leading, spacing: .zero) {
                    Text("Nen")
                        .nenText(.display)
                        .foregroundStyle(NenColor.text)
                    Text("Calm by default")
                        .nenText(.display)
                        .foregroundStyle(NenColor.textSubtle)
                }

                swatches

                ForEach(NenControlSize.allCases, id: \.self) { size in
                    controls(size: size)
                }
            }
            .padding(NenSpacing.s7)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(NenColor.bg)
    }

    private var swatches: some View {
        HStack(spacing: NenSpacing.s3) {
            ForEach(NenPalette.all, id: \.name) { token in
                RoundedRectangle(cornerRadius: NenRadius.md, style: .continuous)
                    .fill(token.color)
                    .overlay(
                        RoundedRectangle(cornerRadius: NenRadius.md, style: .continuous)
                            .strokeBorder(NenColor.border, lineWidth: NenStroke.hairline)
                    )
                    .frame(width: NenSpacing.s7, height: NenSpacing.s7)
                    .help(token.name)
            }
        }
    }

    private func controls(size: NenControlSize) -> some View {
        VStack(alignment: .leading, spacing: NenSpacing.s5) {
            Text(size == .regular ? "Regular" : "Small")
                .nenText(.title)
                .foregroundStyle(NenColor.text)

            HStack(spacing: NenSpacing.s2) {
                Button("Open page") {}
                    .buttonStyle(.nen(.primary, size: size))
                Button("Undo") {}
                    .buttonStyle(.nen(size: size))
                Button {} label: { Label("Copy text", icon: .copy2Line) }
                    .buttonStyle(.nen(size: size))
                Button("Move") {}
                    .buttonStyle(.nen(size: size))
                    .disabled(true)
                NenIconButton("More", icon: .more1Line, size: size) {}
                NenIconButton("Close", icon: .closeLine, size: size) {}
            }

            HStack(spacing: NenSpacing.s3) {
                NenSearchField("Search your library", text: $query, size: size)
                NenTextField("Space name", text: $name, size: size)
            }
            .frame(maxWidth: NenContainer.md)

            HStack(spacing: NenSpacing.s2) {
                ForEach(tags, id: \.self) { tag in
                    NenTagChip(tag, size: size) { tags.removeAll { $0 == tag } }
                }
                NenTagChip("side-project", size: size)
            }

            HStack(spacing: NenSpacing.s4) {
                ForEach(NenTheme.allCases, id: \.self) { theme in
                    VStack(alignment: .leading, spacing: NenSpacing.s1 / 2) {
                        NenButtonGroup(isOnWindow: true) {
                            NenGroupButton("New", icon: .addLine) {}
                            NenGroupButton("Hide sidebar", icon: .sidebarLeftLine) {}
                        }
                        .padding(.bottom, NenSpacing.s2)
                        NenSidebarRow(title: "Unsorted", leading: .icon(.origamiUnsorted), count: 12, showsUnreadDot: true, size: size)
                        NenSidebarRow(title: "All saves", leading: .icon(.origamiAllSaves), count: 248, isSelected: true, size: size)
                        NenSidebarRow(title: "Moodboard", leading: .icon(.origamiFolder), count: 48, size: size)
                        NenSidebarRow(title: "New Space", leading: .icon(.addLine), size: size, isQuiet: true)
                        Button(theme.name) { ThemeStore.shared.theme = theme }
                            .buttonStyle(.nen(.primary, size: size))
                            .padding(NenSpacing.s2)
                            .background(RoundedRectangle(cornerRadius: NenRadius.md, style: .continuous).fill(NenColor.sheet))
                    }
                    .padding(NenSpacing.s2)
                    .background(RoundedRectangle(cornerRadius: NenRadius.lg, style: .continuous).fill(theme.window.color))
                    .environment(\.nenTheme, theme)
                }
            }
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
                contentRect: NSRect(origin: .zero, size: CGSize(width: NenContainer.lg, height: NenContainer.md)),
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

#Preview {
    DesignGallery()
        .frame(width: NenContainer.lg, height: NenContainer.md)
}
#endif
