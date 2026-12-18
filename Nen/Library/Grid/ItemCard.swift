import SwiftUI

/// One card in the grid. Saved content carries the colour; the card around it stays neutral.
/// No card names its type: a quote looks like a quote, a screenshot like a screenshot.
struct ItemCard: View {
    let item: Item
    let picture: CardPicture?
    var icon: URL?
    let width: CGFloat

    var body: some View {
        let content = CardContent(item: item, aspectRatio: picture?.aspectRatio)
        Group {
            switch content {
            case .picture(let ratio):
                PictureCard(item: item, url: picture?.url, aspectRatio: ratio, width: width)
            case .link(let title, let host, let details):
                LinkCard(title: title, host: host, details: details, icon: icon, width: width)
            case .highlight(let text, let source):
                HighlightCard(text: text, source: source, width: width)
            case .quote(let text, let speaker):
                QuoteCard(text: text, speaker: speaker, width: width)
            case .note(let text):
                TextCard(text: text, style: NenTextStyle.base.weight(.medium), fill: NenColor.surface, outlined: false, width: width)
            case .colour(let hex):
                SwatchCard(hex: hex, width: width)
            case .post(let text, let author, let site, let ratio, let photos):
                PostCard(item: item, text: text, author: author, site: site, url: picture?.url, aspectRatio: ratio, photos: photos, width: width)
            }
        }
        .frame(width: width)
        .overlay(alignment: .topTrailing) {
            if item.isUnsorted { UnsortedDot().padding(NenSpacing.s3) }
        }
        // Spelled out: a loaded picture has no words of its own for VoiceOver to read.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(content.spokenText ?? (item.title.isEmpty ? "\(item.type.name), \(ItemDetailText.saved(item))" : item.title))
        .accessibilityValue(item.isUnsorted ? Text("Unsorted") : Text(verbatim: ""))
    }
}

let cardShape = RoundedRectangle(cornerRadius: NenRadius.md, style: .continuous)

/// Images, screenshots, GIFs and videos: the picture fills the card.
private struct PictureCard: View {
    let item: Item
    let url: URL?
    let aspectRatio: CGFloat?
    let width: CGFloat

    var body: some View {
        CardImage(url: url, placeholder: Color(hexString: item.palette.first) ?? NenColor.surface, width: width)
            .frame(width: width, height: CardSizing.pictureHeight(aspectRatio: aspectRatio, width: width))
            .overlay(alignment: .topTrailing) {
                if let mark {
                    StatusMark(icon: mark)
                        .padding(NenSpacing.s3)
                        // Leaves the corner to the unsorted dot.
                        .padding(.trailing, item.isUnsorted ? NenSpacing.s4 : .zero)
                }
            }
            .clipShape(cardShape)
            .overlay(PictureEdge())
    }

    /// For what a still picture doesn't show: that it plays, or has more pages.
    private var mark: NenIconName? {
        switch item.type {
        case .video: .playFill
        case .pdf: .pdfLine
        default: nil
        }
    }
}

/// A link with no picture: its title and the site it's on. A link with a picture is shown as the picture alone.
private struct LinkCard: View {
    let title: String
    let host: String?
    let details: [String]
    let icon: URL?
    let width: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            VStack(alignment: .leading, spacing: NenSpacing.s1) {
                Text(title)
                    .nenText(NenTextStyle.base.weight(.medium))
                    .foregroundStyle(NenColor.text)
                    .lineLimit(LibraryMetrics.linkTitleLineLimit)
                    .frame(width: CardSizing.textWidth(inCard: width), alignment: .leading)
                if let first = details.first {
                    // Such as the price, then the shop.
                    HStack(spacing: NenSpacing.s2) {
                        Text(first)
                            .nenText(NenTextStyle.sm.weight(.medium))
                            .foregroundStyle(NenColor.text)
                            .layoutPriority(1)
                        if details.count > 1 {
                            Text(details[1])
                                .nenText(.sm)
                                .foregroundStyle(NenColor.textMuted)
                        }
                    }
                    .lineLimit(1)
                    .frame(height: NenTextStyle.sm.height(lines: 1))
                }
                if let host {
                    HStack(spacing: NenSpacing.s2) {
                        if let icon {
                            CardImage(url: icon, placeholder: .clear, width: NenIconSize.menuArrow)
                                .frame(width: NenIconSize.menuArrow, height: NenIconSize.menuArrow)
                        }
                        Text(host)
                            .nenText(.sm)
                            .foregroundStyle(NenColor.textMuted)
                            .lineLimit(1)
                    }
                    // The words alone set the height, which the grid has already worked out.
                    .frame(height: NenTextStyle.sm.height(lines: 1))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(LibraryMetrics.cardPadding)
        }
        .background(NenColor.surface)
        .clipShape(cardShape)
    }
}

/// Notes, on the surface fill. The words keep their own punctuation.
private struct TextCard: View {
    let text: String
    let style: NenTextStyle
    let fill: Color
    let outlined: Bool
    let width: CGFloat

    var body: some View {
        Text(text)
            .nenText(style)
            .foregroundStyle(NenColor.text)
            .lineLimit(LibraryMetrics.textCardLineLimit)
            .fixedSize(horizontal: false, vertical: true)
            .frame(width: CardSizing.textWidth(inCard: width), alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(LibraryMetrics.cardPadding)
            .background(cardShape.fill(fill))
            .overlay {
                if outlined { CardRing() }
            }
    }
}

/// Just outside a white card, as around the white controls in the toolbar.
struct CardRing: View {
    var body: some View {
        RoundedRectangle(cornerRadius: NenRadius.md + NenStroke.hairline, style: .continuous)
            .strokeBorder(NenColor.ring, lineWidth: NenStroke.hairline)
            .padding(-NenStroke.hairline)
    }
}

/// Words marked on a page: each line on a highlighter band, and the page they came from.
private struct HighlightCard: View {
    let text: String
    let source: String?
    let width: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: NenSpacing.s3) {
            MarkedText(text: text, style: .lg, width: CardSizing.textWidth(inCard: width), lineLimit: LibraryMetrics.textCardLineLimit)
            if let source {
                Text(source)
                    .nenText(.sm)
                    .foregroundStyle(NenColor.textMuted)
                    .lineLimit(1)
                    .frame(height: NenTextStyle.sm.height(lines: 1))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(LibraryMetrics.cardPadding)
        .background(cardShape.fill(NenColor.bg))
        .overlay { CardRing() }
    }
}

/// Words someone said: a quotation mark hanging above them in indigo, then who said them.
private struct QuoteCard: View {
    let text: String
    let speaker: String?
    let width: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            QuoteMark(size: LibraryMetrics.quoteMarkSize, height: LibraryMetrics.quoteMarkHeight)
            Text(text)
                .nenText(.quote)
                .foregroundStyle(NenColor.text)
                .lineLimit(LibraryMetrics.textCardLineLimit)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: CardSizing.textWidth(inCard: width), alignment: .leading)
            if let speaker {
                Text(speaker)
                    .nenText(.sm)
                    .foregroundStyle(NenColor.textMuted)
                    .lineLimit(1)
                    .frame(height: NenTextStyle.sm.height(lines: 1))
                    .padding(.top, NenSpacing.s4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(LibraryMetrics.cardPadding)
        .background(cardShape.fill(NenColor.bg))
        .overlay { CardRing() }
    }
}

/// The opening quotation mark, in Zen Old Mincho, in a box `height` tall. Zen Old Mincho sets the mark
/// well below the top of its line, so it is moved by its own measurements until its ink touches the
/// box's top and left edges, level with the words below.
struct QuoteMark: View {
    let size: CGFloat
    let height: CGFloat

    var body: some View {
        let ink = Self.ink(size: size)
        Text(verbatim: Self.mark)
            .font(NenFonts.display(size: size))
            .foregroundStyle(NenColor.brand)
            .fixedSize()
            .offset(x: -ink.minX, y: -ink.top)
            .frame(width: ink.width, height: height, alignment: .topLeading)
            .accessibilityHidden(true)
    }

    private static let mark = "“"

    /// Where the mark's ink starts, measured from the top left of its line, and how wide it is.
    private static func ink(size: CGFloat) -> (minX: CGFloat, top: CGFloat, width: CGFloat) {
        let font = NenFonts.nsDisplay(size: size)
        var character = UniChar(mark.utf16.first!)
        var glyph = CGGlyph(0)
        guard CTFontGetGlyphsForCharacters(font, &character, &glyph, 1) else { return (0, 0, size) }
        let box = font.boundingRect(forCGGlyph: glyph)
        // SwiftUI rounds the ascender when it lays out the line (see `nenLineHeight`).
        return (box.minX, font.ascender.rounded() - box.maxY, box.width)
    }
}

/// A colour: the card is the colour, with its hex code on it.
private struct SwatchCard: View {
    let hex: String
    let width: CGFloat

    var body: some View {
        let colour = NSColor(hexString: hex)
        Rectangle()
            .fill(colour.map { Color(nsColor: $0) } ?? NenColor.surface)
            .frame(width: width, height: CardSizing.pictureHeight(aspectRatio: LibraryMetrics.swatchAspectRatio, width: width))
            .overlay(alignment: .bottomLeading) {
                Text(verbatim: hex)
                    .nenText(.sm.weight(.medium))
                    .foregroundStyle(colour?.isLight == false ? NenColor.bg : NenColor.text)
                    .padding(LibraryMetrics.cardPadding)
            }
            .clipShape(cardShape)
            .overlay(PictureEdge())
    }
}

/// A post: its first photo, its words, then who posted it and where.
private struct PostCard: View {
    let item: Item
    let text: String
    let author: String
    let site: String?
    let url: URL?
    let aspectRatio: CGFloat?
    let photos: Int
    let width: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            if let aspectRatio {
                CardImage(url: url, placeholder: Color(hexString: item.palette.first) ?? NenColor.border, width: width)
                    .frame(width: width, height: CardSizing.pictureHeight(aspectRatio: aspectRatio, width: width))
                    .clipped()
                    .overlay(alignment: .topLeading) {
                        // There are more to see in the detail view.
                        if photos > 1 {
                            Text(verbatim: "\(photos)")
                                .nenText(NenTextStyle.xs.weight(.medium))
                                .foregroundStyle(NenColor.text)
                                .frame(minWidth: NenSpacing.s5, minHeight: NenSpacing.s5)
                                .background(Capsule().fill(NenColor.bg))
                                .padding(NenSpacing.s3)
                        }
                    }
            }
            VStack(alignment: .leading, spacing: NenSpacing.s2) {
                if !text.isEmpty {
                    Text(text)
                        .nenText(.base)
                        .foregroundStyle(NenColor.text)
                        .lineLimit(LibraryMetrics.postLineLimit)
                        .frame(width: CardSizing.textWidth(inCard: width), alignment: .leading)
                }
                HStack(spacing: NenSpacing.s2) {
                    Text(author)
                        .nenText(NenTextStyle.sm.weight(.medium))
                        .foregroundStyle(NenColor.text)
                        .layoutPriority(1)
                    if let site {
                        Text(site)
                            .nenText(.sm)
                            .foregroundStyle(NenColor.textMuted)
                    }
                }
                .lineLimit(1)
                .frame(height: NenTextStyle.sm.height(lines: 1))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(LibraryMetrics.cardPadding)
        }
        .background(NenColor.bg)
        .clipShape(cardShape)
        .overlay { CardRing() }
    }
}

/// A small round mark on a picture, such as the play mark on a video.
private struct StatusMark: View {
    let icon: NenIconName

    var body: some View {
        NenIcon(icon, size: NenIconSize.small)
            .foregroundStyle(NenColor.text)
            .frame(width: NenSpacing.s5, height: NenSpacing.s5)
            .background(Circle().fill(NenColor.bg))
    }
}

/// A hairline that shows on light pictures, so they don't melt into the white page,
/// and all but disappears on dark ones.
struct PictureEdge: View {
    var body: some View {
        cardShape
            .strokeBorder(NenColor.border, lineWidth: NenStroke.hairline)
            .blendMode(.multiply)
            .allowsHitTesting(false)
    }
}

/// Draws a picture filling its frame, decoded at the size it's shown.
/// Shows the item's main colour until the picture is ready.
struct CardImage: View {
    let url: URL?
    let placeholder: Color
    let width: CGFloat

    @Environment(\.displayScale) private var displayScale
    @State private var image: CGImage?

    private var maxPixelSize: Int { Int((width * displayScale).rounded(.up)) }

    var body: some View {
        placeholder
            .overlay {
                if let image = image ?? url.flatMap({ ThumbnailCache.shared.cachedImage(at: $0, maxPixelSize: maxPixelSize) }) {
                    Image(decorative: image, scale: displayScale)
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipped()
            .task(id: TaskID(url: url, size: ThumbnailCache.bucket(maxPixelSize))) {
                guard let url else {
                    image = nil
                    return
                }
                image = await ThumbnailCache.shared.image(at: url, maxPixelSize: maxPixelSize)
            }
    }

    private struct TaskID: Equatable {
        let url: URL?
        let size: Int
    }
}

extension Color {
    /// A colour from a saved item's palette (`#RRGGBB`). Content colour only; the
    /// interface itself uses the palette tokens.
    init?(hexString: String?) {
        guard let colour = NSColor(hexString: hexString) else { return nil }
        self.init(nsColor: colour)
    }
}

extension NSColor {
    convenience init?(hexString: String?) {
        guard var hex = hexString?.trimmingCharacters(in: .whitespaces) else { return nil }
        if hex.hasPrefix("#") { hex.removeFirst() }
        guard hex.count == 6, let value = UInt32(hex, radix: 16) else { return nil }
        self.init(rgb: value)
    }

    /// Whether dark words read better on it than light ones.
    var isLight: Bool {
        guard let rgb = usingColorSpace(.sRGB) else { return true }
        func linear(_ c: CGFloat) -> CGFloat { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        let luminance = 0.2126 * linear(rgb.redComponent) + 0.7152 * linear(rgb.greenComponent) + 0.0722 * linear(rgb.blueComponent)
        // Where black and white words have the same contrast.
        return luminance > 0.179
    }
}
