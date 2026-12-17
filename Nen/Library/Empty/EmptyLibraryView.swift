import KeyboardShortcuts
import SwiftUI

/// What an empty place says. A library with nothing in it yet also shows how to start.
struct EmptyLibraryView: View {
    let model: LibraryModel

    var body: some View {
        // Saves can be left in the Trash when the library itself is empty.
        if model.items.isEmpty, model.section != .trash {
            FirstSaveView(model: model)
        } else {
            VStack(spacing: .zero) {
                ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                    Text(line)
                        .nenText(.display)
                        .foregroundStyle(index == 0 ? NenColor.text : NenColor.textSubtle)
                }
            }
            .multilineTextAlignment(.center)
            .padding(LibraryMetrics.contentPadding)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var lines: [String] {
        switch model.section {
        case .inbox:
            return [String(localized: "All sorted"), String(localized: "Nothing left in Unsorted")]
        case .favorites:
            return [String(localized: "No favorites yet")]
        case .tags:
            return [String(localized: "No tags yet")]
        case .trash:
            return [String(localized: "Trash is empty")]
        case .all, .space, .tag:
            return [String(localized: "Nothing here yet")]
        }
    }
}

/// The archive box, and the two ways to make a first save.
private struct FirstSaveView: View {
    let model: LibraryModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shortcut = NenShortcut.screenshot.keys

    var body: some View {
        GeometryReader { proxy in
            let layout = FirstSaveLayout(size: proxy.size)
            VStack(spacing: layout.gap) {
                Color.clear
                    .frame(width: layout.art.width, height: layout.art.height)
                    .overlay(alignment: .bottom) {
                        ArchiveBox(scale: layout.scale, headroom: layout.headroom, isStill: reduceMotion, hasLanded: model.hasSeenArchiveBox)
                            .frame(width: layout.art.width + ArchiveBox.sway * 2, height: layout.art.height + layout.headroom)
                    }
                    .accessibilityHidden(true)
                Text(FirstSaveLayout.title)
                    .nenText(layout.titleStyle)
                    .foregroundStyle(NenColor.text)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(height: layout.titleStyle.leading)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: NenSpacing.s2) {
                    Button("Add files") { FilePicker.addFiles(to: model) }
                        .buttonStyle(.nen(.primary))
                    Button { AppActions.shared.perform(.takeScreenshot) } label: {
                        HStack(spacing: NenSpacing.s3) {
                            Text("Take a screenshot")
                            if let shortcut {
                                Text(shortcut)
                                    .nenText(.sm)
                                    .foregroundStyle(NenColor.textMuted)
                            }
                        }
                    }
                    .buttonStyle(.nen())
                    .background(NenColor.bg, in: RoundedRectangle(cornerRadius: NenRadius.sm, style: .continuous))
                    .accessibilityLabel("Take a screenshot")
                    .accessibilityValue(shortcut ?? "")
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .onDisappear { model.hasSeenArchiveBox = true }
        // Shortcuts are kept in the defaults, and KeyboardShortcuts doesn't share its own notice of a change.
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification).receive(on: DispatchQueue.main)) { _ in
            shortcut = NenShortcut.screenshot.keys
        }
    }
}

extension NenShortcut {
    /// The keys set now, such as ⌥⌘4. `nil` when the shortcut has been cleared.
    @MainActor
    var keys: String? { KeyboardShortcuts.getShortcut(for: name)?.description }
}

/// Fits the box, the title and the buttons into the space there is. The gaps give way first,
/// then the box gets smaller. The title only shrinks when the window is too narrow for it.
struct FirstSaveLayout: Equatable {
    static let title = String(localized: "Save your first thing")

    let gap: CGFloat
    let scale: CGFloat
    let titleStyle: NenTextStyle
    /// The space above the box.
    let headroom: CGFloat

    var art: CGSize {
        CGSize(width: ArchiveBoxArt.frame.width * scale, height: ArchiveBoxArt.frame.height * scale)
    }

    init(size: CGSize) {
        let full = NenTextStyle.display
        let titleScale = min(1, max(0, size.width - LibraryMetrics.contentPadding * 2) / Self.titleWidth)
        titleStyle = NenTextStyle(
            family: full.family, size: full.size * titleScale, leading: full.leading * titleScale, tracking: full.tracking, weight: full.weight)

        let art = ArchiveBoxArt.frame.size
        let spare = size.height - titleStyle.leading - NenControlSize.regular.height
        // Above the box, between the three parts, and below the buttons.
        let gaps: CGFloat = 4
        gap = min(NenSpacing.s6, max(NenSpacing.s4, (spare - art.height) / gaps))
        scale = min(1, max(0, spare - gap * gaps) / art.height)
        headroom = max(0, (spare - gap * 2 - art.height * scale) / 2)
    }

    private static let titleWidth: CGFloat = {
        let style = NenTextStyle.display
        return NSAttributedString(string: title, attributes: [.font: style.nsFont, .kern: style.trackingPoints]).size().width
    }()
}
