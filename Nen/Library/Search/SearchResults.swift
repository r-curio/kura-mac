import SwiftUI

/// Saves in a list: the results for typed words, each with the part that matched, or a whole place.
struct SearchResults: View {
    let model: LibraryModel
    let items: [Item]

    var body: some View {
        let words = SearchMatch.words(in: model.query.text)
        let current = model.currentResult(in: items)
        LazyVStack(spacing: NenSpacing.s1) {
            ForEach(items) { item in
                // Until something is selected, the row Return would open is marked.
                let isCurrent = model.selection.isEmpty ? model.showsResultList && item.id == current : model.selection.contains(item.id)
                ResultRow(model: model, item: item, words: words, isCurrent: isCurrent)
                    .modifier(ItemClicks(model: model, id: item.id))
                    .modifier(ItemMenu(model: model, item: item))
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(isCurrent ? [.isButton, .isSelected] : .isButton)
                    .accessibilityAction { model.open(item.id) }
            }
        }
        .frame(maxWidth: NenContainer.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Nothing found. The way out is the same one Escape takes.
struct NoResults: View {
    let model: LibraryModel

    var body: some View {
        VStack(alignment: .leading, spacing: NenSpacing.s5) {
            Text(model.query.hasText ? "Nothing matches “\(model.query.text.trimmingCharacters(in: .whitespaces))”" : "Nothing matches")
                .nenText(.title)
                .foregroundStyle(NenColor.brand)
            Button { model.clearSearch() } label: {
                HStack(spacing: NenSpacing.s3) {
                    Text("Clear search")
                    Text("esc")
                        .nenText(.sm)
                        .foregroundStyle(NenColor.textMuted)
                }
            }
            .buttonStyle(.nen())
        }
        .padding(LibraryMetrics.contentPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

private struct ResultRow: View {
    let model: LibraryModel
    let item: Item
    let words: [String]
    let isCurrent: Bool

    @State private var isHovered = false

    var body: some View {
        HStack(spacing: NenSpacing.s5) {
            ResultThumbnail(item: item, picture: model.picture(for: item))
            VStack(alignment: .leading, spacing: NenSpacing.s1) {
                Text(marked(title, style: .base))
                    .nenText(NenTextStyle.base.weight(.medium))
                    .foregroundStyle(NenColor.text)
                if let place = SearchMatch.place(for: words, in: item, title: title) { detail(place) }
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(whereItIs)
                .nenText(.sm)
                .foregroundStyle(NenColor.textMuted)
                .lineLimit(1)
                .frame(width: LibraryMetrics.resultPlaceWidth, alignment: .leading)
        }
        .padding(NenSpacing.s3)
        .background(cardShape.fill(isCurrent || isHovered ? NenColor.surface : .clear))
        .contentShape(cardShape)
        .onHover { isHovered = $0 }
    }

    @ViewBuilder private func detail(_ place: SearchMatch.Place) -> some View {
        switch place {
        case .words(let text):
            Text(marked(text))
                .nenText(.sm)
                .foregroundStyle(NenColor.textMuted)
        case .address(let text):
            HStack(spacing: NenSpacing.s2) {
                NenIcon(.linkLine)
                Text(marked(text)).nenText(.sm)
            }
            .foregroundStyle(NenColor.textMuted)
        case .tag(let text):
            HStack(spacing: NenSpacing.s1) {
                Text(verbatim: "#")
                Text(marked(text))
            }
            .nenText(.sm)
            .foregroundStyle(NenColor.textMuted)
        }
    }

    private var title: String { item.displayTitle }

    private var whereItIs: String {
        item.isUnsorted ? String(localized: "Unsorted") : model.spaces(of: item).first?.name ?? ""
    }

    private func marked(_ text: String, style: NenTextStyle = .sm) -> AttributedString {
        var result = AttributedString(text)
        for range in SearchMatch.ranges(of: words, in: text) {
            guard let range = Range(range, in: result) else { continue }
            result[range].font = style.weight(.semibold).font
            result[range].foregroundColor = NenColor.text
            result[range].underlineStyle = .single
        }
        return result
    }
}

private struct ResultThumbnail: View {
    let item: Item
    let picture: CardPicture?

    var body: some View {
        let size = LibraryMetrics.resultThumbnail
        Group {
            if item.type == .colour {
                Rectangle()
                    .fill(Color(hexString: item.text) ?? NenColor.surface)
                    .overlay(PictureEdge())
            } else if let picture {
                CardImage(url: picture.url, placeholder: Color(hexString: item.palette.first) ?? NenColor.surface, width: size.width)
                    .overlay(PictureEdge())
            } else {
                Text(item.text ?? item.title)
                    .nenText(.xs)
                    .foregroundStyle(NenColor.text)
                    .padding(NenSpacing.s3)
                    .frame(width: size.width, height: size.height, alignment: .topLeading)
                    .background(item.type == .quote ? NenColor.bg : NenColor.surface)
                    .overlay(cardShape.strokeBorder(NenColor.border, lineWidth: NenStroke.hairline))
            }
        }
        .frame(width: size.width, height: size.height)
        .clipShape(cardShape)
        .accessibilityHidden(true)
    }
}

extension Item {
    /// Quotes and notes usually have no title, so their words stand in for it.
    var displayTitle: String {
        // A quote's title is the page it came from, which says less than its own words.
        if type == .quote, let text, !text.isEmpty { return SearchMatch.singleLine(text) }
        if !title.isEmpty { return title }
        if let text, !text.isEmpty { return SearchMatch.singleLine(text) }
        return source.url.map(ItemDetailText.address) ?? type.name
    }
}
