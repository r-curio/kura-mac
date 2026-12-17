import CoreGraphics

/// Sizes used by the library window. Every value is built from the design tokens.
enum LibraryMetrics {
    /// The window colour shows this far around the sheet, and between it and the sidebar.
    static let sheetInset = NenSpacing.s2
    static let sidebarWidth = NenSpacing.s9 * 3 - NenSpacing.s2
    /// Everything left and right of the sheet.
    static let chromeWidth = sidebarWidth + sheetInset * 3
    static let rowGap = NenSpacing.s1 / 2
    /// The strip holding the window buttons, level with the toolbar on the sheet.
    static let titleBarHeight = NenControlSize.regular.height
    static let titleBarInset = NenSpacing.s2 + rowGap
    /// The window buttons: the first one's left edge, and their shared centre, from the window's top left.
    static let windowButtonsLeading = sheetInset + NenSpacing.s4
    static let windowButtonsCentre = sheetInset + titleBarInset + titleBarHeight / 2
    static let windowButtonStep: CGFloat = 20
    /// With the sidebar hidden, its buttons sit on the sheet, right of the window buttons.
    static let sheetActionsLeading = windowButtonsLeading + windowButtonStep * 3 + NenSpacing.s3 - sheetInset
    static let sheetActionsWidth = NenGroupSize.onSheet.width * 3 + rowGap * 4
    /// How far the toolbar moves over to clear them.
    static let sheetActionsClearance = sheetActionsLeading + sheetActionsWidth + NenSpacing.s3
    static let stampHeight = NenSpacing.s9 * 2.75
    /// Columns are at least this wide; the grid fits as many as the window allows.
    static let minColumnWidth = NenSpacing.s9 * 2.5
    static let gridSpacing = NenSpacing.s3
    static let contentPadding = NenSpacing.s6
    static let cardPadding = NenSpacing.s4

    /// Width over height. Very tall screenshots and very wide banners are cropped to these,
    /// so one item can't take over a column.
    static let tallestAspectRatio: CGFloat = 0.4
    static let widestAspectRatio: CGFloat = 3
    /// Used for a picture whose size isn't known yet.
    static let fallbackAspectRatio: CGFloat = 4 / 3

    /// A quote this short or shorter is set larger.
    static let shortQuoteLength = 40
    static let textCardLineLimit = 12
    static let linkTitleLineLimit = 3

    // Search results.
    static let resultThumbnail = CGSize(width: NenSpacing.s9 * 1.5, height: NenSpacing.s9)
    static let resultPlaceWidth = NenSpacing.s9 * 1.5
    /// What's left for typing when the search field is full of filters.
    static let minSearchTextWidth = NenSpacing.s9 * 1.5
    static let colourColumns = 5
    /// The Space icon picker.
    static let iconColumns = 7
    static let iconCell = NenControlSize.regular.height
    static let iconPickerWidth = iconCell * CGFloat(iconColumns)
    static let iconRows = 5
    /// The tag editor above the selection bar.
    static let tagPanelWidth = NenSpacing.s9 * 5

    // The detail view.
    static let detailInset = CGSize(width: NenSpacing.s9, height: NenSpacing.s7)
    static let detailPanelWidth = NenContainer.sm
    /// In a small window the panel gives way, so the picture keeps at least half.
    static let detailPanelShare: CGFloat = 0.45
    static let scrimOpacity = 0.4
}

extension ItemType {
    /// Items shown as a picture filling the card.
    var isVisual: Bool {
        switch self {
        case .image, .screenshot, .gif, .video: true
        case .link, .quote, .note: false
        }
    }
}

/// What a card shows, worked out once from the item so the view and the size estimate agree.
enum CardContent: Equatable {
    case picture(aspectRatio: CGFloat?)
    case link(title: String, host: String?, aspectRatio: CGFloat?)
    case quote(String)
    case note(String)

    init(item: Item, aspectRatio: CGFloat?) {
        switch item.type {
        case .image, .screenshot, .gif, .video:
            self = .picture(aspectRatio: aspectRatio)
        case .link:
            let host = item.source.site
            let title = item.title.isEmpty ? (host ?? item.source.url?.absoluteString ?? "") : item.title
            self = .link(title: title, host: title == host ? nil : host, aspectRatio: aspectRatio)
        case .quote:
            self = .quote(Self.quoted(Self.words(of: item)))
        case .note:
            self = .note(Self.words(of: item))
        }
    }

    /// What VoiceOver reads. `nil` for pictures, which are read by title.
    var spokenText: String? {
        switch self {
        case .picture: nil
        case .link(let title, let host, _): [title, host].compactMap { $0 }.joined(separator: ", ")
        case .quote(let text), .note(let text): text
        }
    }

    private static func words(of item: Item) -> String {
        let text = item.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return text.isEmpty ? item.title : text
    }

    /// Wraps a quote in curly quotes unless it already starts with a quote mark.
    static func quoted(_ text: String) -> String {
        guard let first = text.first else { return text }
        return "“\"'‘«「".contains(first) ? text : "“\(text)”"
    }

    var quoteStyle: NenTextStyle {
        if case .quote(let text) = self, text.count <= LibraryMetrics.shortQuoteLength { return .lg }
        return .base
    }
}

enum CardSizing {
    /// A picture's height at `width`, with its aspect ratio kept between the tallest and widest allowed.
    static func pictureHeight(aspectRatio: CGFloat?, width: CGFloat) -> CGFloat {
        let ratio = min(max(aspectRatio ?? LibraryMetrics.fallbackAspectRatio, LibraryMetrics.tallestAspectRatio), LibraryMetrics.widestAspectRatio)
        return (width / ratio).rounded()
    }

    /// The card's height at `width`. Exact for pictures; an estimate for text, which is
    /// only used to balance the columns.
    static func estimatedHeight(of content: CardContent, width: CGFloat) -> CGFloat {
        let padding = LibraryMetrics.cardPadding
        let textWidth = width - padding * 2
        switch content {
        case .picture(let ratio):
            return pictureHeight(aspectRatio: ratio, width: width)
        case .link(let title, let host, let ratio):
            var height = padding * 2 + textHeight(title, style: .base, width: textWidth, lineLimit: LibraryMetrics.linkTitleLineLimit)
            if host != nil { height += NenSpacing.s1 + NenTextStyle.sm.leading }
            if let ratio { height += pictureHeight(aspectRatio: ratio, width: width) }
            return height
        case .quote(let text):
            return padding * 2 + textHeight(text, style: content.quoteStyle, width: textWidth, lineLimit: LibraryMetrics.textCardLineLimit)
        case .note(let text):
            return padding * 2 + textHeight(text, style: .base, width: textWidth, lineLimit: LibraryMetrics.textCardLineLimit)
        }
    }

    /// Rough height of wrapped text: an average glyph is about half the font size wide.
    static func textHeight(_ text: String, style: NenTextStyle, width: CGFloat, lineLimit: Int) -> CGFloat {
        let charactersPerLine = max(1, Int(width / (style.size * 0.5)))
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
            .reduce(0) { $0 + max(1, ($1.count + charactersPerLine - 1) / charactersPerLine) }
        return CGFloat(min(max(1, lines), lineLimit)) * style.leading
    }
}
