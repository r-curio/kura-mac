/// A Space's colour. Saved by name, so each theme can draw its own shade. There is no red,
/// which means unsorted.
enum SpaceColour: String, CaseIterable, Sendable {
    case orange, yellow, green, teal, blue, purple, pink, grey

    var name: String {
        switch self {
        case .orange: String(localized: "Orange")
        case .yellow: String(localized: "Yellow")
        case .green: String(localized: "Green")
        case .teal: String(localized: "Teal")
        case .blue: String(localized: "Blue")
        case .purple: String(localized: "Purple")
        case .pink: String(localized: "Pink")
        case .grey: String(localized: "Grey")
        }
    }
}

/// An icon a Space can wear, and the words that find it.
struct SpaceIcon: Identifiable, Sendable {
    let icon: NenIconName
    let name: String
    let keywords: String

    var id: NenIconName { icon }

    static let standard = NenIconName.folderFill

    private init(_ icon: NenIconName, _ name: String, _ keywords: String) {
        self.icon = icon
        self.name = name
        self.keywords = keywords
    }

    static let all = [
        SpaceIcon(.folderFill, String(localized: "Folder"), String(localized: "files project")),
        SpaceIcon(.starFill, String(localized: "Star"), String(localized: "favorite best")),
        SpaceIcon(.heartFill, String(localized: "Heart"), String(localized: "love like health")),
        SpaceIcon(.bookmarkFill, String(localized: "Bookmark"), String(localized: "read later save")),
        SpaceIcon(.tagFill, String(localized: "Tag"), String(localized: "label price")),
        SpaceIcon(.sparkles2Fill, String(localized: "Sparkles"), String(localized: "magic new AI")),
        SpaceIcon(.lightningFill, String(localized: "Lightning"), String(localized: "fast energy power")),
        SpaceIcon(.paletteFill, String(localized: "Palette"), String(localized: "design art colour color")),
        SpaceIcon(.brush2Fill, String(localized: "Brush"), String(localized: "paint design art")),
        SpaceIcon(.pencilFill, String(localized: "Pencil"), String(localized: "write draw edit")),
        SpaceIcon(.fontSizeFill, String(localized: "Letters"), String(localized: "type typography font text")),
        SpaceIcon(.emptyBoxFill, String(localized: "Box"), String(localized: "empty package archive")),
        SpaceIcon(.picFill, String(localized: "Picture"), String(localized: "image photo")),
        SpaceIcon(.camera2Fill, String(localized: "Camera"), String(localized: "photo photography")),
        SpaceIcon(.quoteLeftFill, String(localized: "Quote"), String(localized: "words saying")),
        SpaceIcon(.book6Fill, String(localized: "Book"), String(localized: "read reading")),
        SpaceIcon(.newsFill, String(localized: "News"), String(localized: "article newspaper")),
        SpaceIcon(.bulbFill, String(localized: "Bulb"), String(localized: "idea light")),
        SpaceIcon(.mortarboardFill, String(localized: "Graduation cap"), String(localized: "school study learn course")),
        SpaceIcon(.briefcaseFill, String(localized: "Briefcase"), String(localized: "work job business")),
        SpaceIcon(.hammerFill, String(localized: "Hammer"), String(localized: "build tool make")),
        SpaceIcon(.home3Fill, String(localized: "Home"), String(localized: "house interior")),
        SpaceIcon(.forkKnifeFill, String(localized: "Fork and knife"), String(localized: "food recipe kitchen restaurant cook")),
        SpaceIcon(.teacupFill, String(localized: "Teacup"), String(localized: "coffee drink cafe")),
        SpaceIcon(.leafFill, String(localized: "Leaf"), String(localized: "plant garden nature")),
        SpaceIcon(.pawFill, String(localized: "Paw"), String(localized: "pet animal dog cat")),
        SpaceIcon(.shoppingCart1Fill, String(localized: "Shopping cart"), String(localized: "buy shop wishlist")),
        SpaceIcon(.giftFill, String(localized: "Gift"), String(localized: "present birthday")),
        SpaceIcon(.airplaneFill, String(localized: "Airplane"), String(localized: "travel trip flight")),
        SpaceIcon(.mapFill, String(localized: "Map"), String(localized: "travel place")),
        SpaceIcon(.carFill, String(localized: "Car"), String(localized: "drive vehicle")),
        SpaceIcon(.filmFill, String(localized: "Film"), String(localized: "movie video cinema")),
        SpaceIcon(.music2Fill, String(localized: "Music"), String(localized: "song sound")),
        SpaceIcon(.game2Fill, String(localized: "Game"), String(localized: "play controller")),
        SpaceIcon(.groupFill, String(localized: "People"), String(localized: "group team family")),
    ]

    static func matching(_ text: String) -> [SpaceIcon] {
        let words = text.split(separator: " ")
        return all.filter { icon in
            let known = "\(icon.name) \(icon.keywords)".split(separator: " ")
            return words.allSatisfy { word in known.contains { $0.range(of: word, options: [.anchored, .caseInsensitive, .diacriticInsensitive]) != nil } }
        }
    }
}

extension Space {
    /// The icon to draw: the one chosen, or a folder for none or one this version doesn't know.
    var shownIcon: NenIconName {
        SpaceIcon.all.first { $0.icon.rawValue == icon }?.icon ?? SpaceIcon.standard
    }

    var shownColour: SpaceColour? { colour.flatMap(SpaceColour.init) }
}
