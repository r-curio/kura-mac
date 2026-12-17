import SwiftUI

/// The filters that aren't on yet. Choosing one moves it into the search field.
struct FilterBar: View {
    @Bindable var model: LibraryModel
    @Binding var isPickingColour: Bool

    var body: some View {
        FlowLayout {
            ForEach(LibraryQuery.Filter.allCases.filter { !model.query.has($0) && isUseful($0) }, id: \.self) { filter in
                switch filter {
                case .inbox:
                    Button { model.query.inboxOnly = true } label: { Label("Unsorted", icon: .inboxLine) }
                        .buttonStyle(.nen(size: .small))
                case .colour:
                    Button { isPickingColour = true } label: { FilterLabel(name: filter.name) }
                        .buttonStyle(.nen(size: .small))
                        .popover(isPresented: $isPickingColour, arrowEdge: .bottom) {
                            ColourPicker { hex in
                                isPickingColour = false
                                model.query.colour = hex
                            }
                        }
                default:
                    Menu { choices(for: filter) } label: { FilterLabel(name: filter.name) }
                        .menuStyle(.button)
                        .menuIndicator(.hidden)
                        .buttonStyle(.nen(size: .small))
                        .fixedSize()
                }
            }
        }
    }

    /// Leaves out filters with nothing to choose, and ones that repeat the open place.
    private func isUseful(_ filter: LibraryQuery.Filter) -> Bool {
        switch filter {
        case .space: !model.spaces.isEmpty
        case .tag: !model.tagCounts.isEmpty
        case .source: !model.usedApps.isEmpty || !model.usedSites.isEmpty
        case .inbox: model.section != .inbox && model.section != .trash
        case .type, .date, .colour, .orientation, .size: true
        }
    }

    @ViewBuilder private func choices(for filter: LibraryQuery.Filter) -> some View {
        switch filter {
        case .type:
            ForEach(model.usedTypes, id: \.self) { type in
                Button { model.query.type = type } label: { Label(type.name, icon: type.symbol) }
            }
        case .space:
            ForEach(model.spaces) { space in
                Button(space.name) { model.query.spaceIDs = [space.id] }
            }
        case .tag:
            ForEach(model.tagCounts, id: \.name) { tag in
                Button(tag.name) { model.query.tag = tag.name }
            }
        case .source:
            Section {
                ForEach(model.usedApps, id: \.self) { app in
                    Button(app) { model.query.source = .app(app) }
                }
            }
            Section {
                ForEach(model.usedSites, id: \.self) { site in
                    Button(site) { model.query.source = .site(site) }
                }
            }
        case .date:
            ForEach(LibraryQuery.DateRange.allCases, id: \.self) { range in
                Button(range.name) { model.query.date = range }
            }
        case .orientation:
            ForEach(LibraryQuery.Orientation.allCases, id: \.self) { orientation in
                Button { model.query.orientation = orientation } label: { Label(orientation.name, icon: orientation.symbol) }
            }
        case .size:
            ForEach(LibraryQuery.SizeRange.allCases, id: \.self) { size in
                Button(size.name) { model.query.size = size }
            }
        case .colour, .inbox:
            EmptyView()
        }
    }
}

private struct FilterLabel: View {
    let name: String

    var body: some View {
        HStack(spacing: NenSpacing.s2) {
            Text(name)
            NenIcon(.downLine, size: NenIconSize.small)
                .foregroundStyle(NenColor.textMuted)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Names and icons

extension LibraryQuery.Filter {
    var name: String {
        switch self {
        case .type: String(localized: "Type")
        case .space: String(localized: "Space")
        case .tag: String(localized: "Tag")
        case .source: String(localized: "Source")
        case .date: String(localized: "Date")
        case .colour: String(localized: "Colour")
        case .orientation: String(localized: "Shape")
        case .size: String(localized: "Size")
        case .inbox: String(localized: "Unsorted")
        }
    }
}

extension LibraryModel {
    /// What a filter is set to, for its chip.
    func name(of filter: LibraryQuery.Filter) -> String {
        switch filter {
        case .type: query.type?.name ?? ""
        case .space: spaces.filter { query.spaceIDs.contains($0.id) }.map(\.name).formatted(.list(type: .or))
        case .tag: query.tag ?? ""
        case .source: query.source?.name ?? ""
        case .date: query.date?.name ?? ""
        case .colour: query.colour ?? ""
        case .orientation: query.orientation?.name ?? ""
        case .size: query.size?.name ?? ""
        case .inbox: filter.name
        }
    }

    func symbol(of filter: LibraryQuery.Filter) -> NenIconName {
        switch filter {
        case .type: query.type?.symbol ?? .closeLine
        case .space: .folderLine
        case .tag: .hashtagLine
        case .source: if case .site = query.source { .world2Line } else { .computerLine }
        case .date: .timeLine
        case .colour: .palette2Line
        case .orientation: query.orientation?.symbol ?? .closeLine
        case .size: .fullscreenLine
        case .inbox: .inboxLine
        }
    }
}

extension ItemType {
    var name: String {
        switch self {
        case .image: String(localized: "Image")
        case .screenshot: String(localized: "Screenshot")
        case .gif: String(localized: "GIF")
        case .video: String(localized: "Video")
        case .link: String(localized: "Link")
        case .quote: String(localized: "Quote")
        case .note: String(localized: "Note")
        }
    }

    var symbol: NenIconName {
        switch self {
        case .image: .picLine
        case .screenshot: .screenshotLine
        case .gif: .filmLine
        case .video: .videoLine
        case .link: .linkLine
        case .quote: .quoteLeftLine
        case .note: .documentLine
        }
    }
}

extension LibraryQuery.DateRange {
    var name: String {
        switch self {
        case .today: String(localized: "Today")
        case .week: String(localized: "Past week")
        case .month: String(localized: "Past month")
        case .year: String(localized: "Past year")
        }
    }
}

extension LibraryQuery.Orientation {
    var name: String {
        switch self {
        case .landscape: String(localized: "Landscape")
        case .portrait: String(localized: "Portrait")
        case .square: String(localized: "Square")
        }
    }

    var symbol: NenIconName {
        switch self {
        case .landscape: .rectangleLine
        case .portrait: .rectangleVerticalLine
        case .square: .squareLine
        }
    }
}

extension LibraryQuery.SizeRange {
    var name: String {
        switch self {
        case .small: String(localized: "Small")
        case .medium: String(localized: "Medium")
        case .large: String(localized: "Large")
        }
    }
}
