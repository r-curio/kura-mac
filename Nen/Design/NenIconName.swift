import AppKit
import SwiftUI

/// The MingCute icons the app uses (Apache 2.0, licence in Resources/Licences). Solid icons mark
/// places and Spaces, outline icons mark buttons. The raw value is the name in MingCute and in
/// the asset catalog.
enum NenIconName: String, CaseIterable, Sendable {
    case addLine = "add-line"
    case airplaneFill = "airplane-fill"
    case arrowDownLine = "arrow-down-line"
    case arrowUpLine = "arrow-up-line"
    case back2Line = "back-2-line"
    case book6Fill = "book-6-fill"
    case bookmarkFill = "bookmark-fill"
    case briefcaseFill = "briefcase-fill"
    case brush2Fill = "brush-2-fill"
    case bulbFill = "bulb-fill"
    case camera2Fill = "camera-2-fill"
    case camera2Line = "camera-2-line"
    case carFill = "car-fill"
    case checkLine = "check-line"
    case closeCircleFill = "close-circle-fill"
    case closeLine = "close-line"
    case cloudFill = "cloud-fill"
    case columns3Line = "columns-3-line"
    case computerLine = "computer-line"
    case copy2Line = "copy-2-line"
    case delete2Fill = "delete-2-fill"
    case delete2Line = "delete-2-line"
    case documentLine = "document-line"
    case downLine = "down-line"
    case emptyBoxFill = "empty-box-fill"
    case externalLinkLine = "external-link-line"
    case filmFill = "film-fill"
    case filmLine = "film-line"
    case filter2Line = "filter-2-line"
    case folderFill = "folder-fill"
    case folderLine = "folder-line"
    case fontSizeFill = "font-size-fill"
    case forkKnifeFill = "fork-knife-fill"
    case fullscreenLine = "fullscreen-line"
    case game2Fill = "game-2-fill"
    case giftFill = "gift-fill"
    case gridFill = "grid-fill"
    case gridLine = "grid-line"
    case groupFill = "group-fill"
    case hammerFill = "hammer-fill"
    case hashtagLine = "hashtag-line"
    case heartFill = "heart-fill"
    case home3Fill = "home-3-fill"
    case inboxFill = "inbox-fill"
    case inboxLine = "inbox-line"
    case informationFill = "information-fill"
    case keyboardLine = "keyboard-line"
    case layout4Line = "layout-4-line"
    case layoutGridLine = "layout-grid-line"
    case leafFill = "leaf-fill"
    case leftLine = "left-line"
    case lightningFill = "lightning-fill"
    case linkLine = "link-line"
    case listCheckLine = "list-check-line"
    case mapFill = "map-fill"
    case more1Line = "more-1-line"
    case mortarboardFill = "mortarboard-fill"
    case music2Fill = "music-2-fill"
    case newsFill = "news-fill"
    case palette2Fill = "palette-2-fill"
    case palette2Line = "palette-2-line"
    case paletteFill = "palette-fill"
    case pawFill = "paw-fill"
    case pencilFill = "pencil-fill"
    case picFill = "pic-fill"
    case picLine = "pic-line"
    case playFill = "play-fill"
    case plugin2Line = "plugin-2-line"
    case quoteLeftFill = "quote-left-fill"
    case quoteLeftLine = "quote-left-line"
    case rectangleLine = "rectangle-line"
    case rectangleVerticalLine = "rectangle-vertical-line"
    case refresh1Line = "refresh-1-line"
    case rightLine = "right-line"
    case scanLine = "scan-line"
    case screenshotLine = "screenshot-line"
    case search2Line = "search-2-line"
    case settings3Fill = "settings-3-fill"
    case settings3Line = "settings-3-line"
    case shoppingCart1Fill = "shopping-cart-1-fill"
    case sidebarLeftLine = "sidebar-left-line"
    case sortDescendingLine = "sort-descending-line"
    case sparkles2Fill = "sparkles-2-fill"
    case sparklesFill = "sparkles-fill"
    case sparklesLine = "sparkles-line"
    case squareLine = "square-line"
    case starFill = "star-fill"
    case starLine = "star-line"
    case tagFill = "tag-fill"
    case teacupFill = "teacup-fill"
    case textLine = "text-line"
    case timeLine = "time-line"
    case videoLine = "video-line"
    case world2Line = "world-2-line"

    var image: Image { Image(rawValue) }

    /// Drawn at the size macOS uses for icons in menus.
    var menuImage: Image {
        guard let image = NSImage(named: rawValue)?.copy() as? NSImage else { return self.image }
        image.size = NSSize(width: NenIconSize.small + NenSpacing.s1, height: NenIconSize.small + NenSpacing.s1)
        image.isTemplate = true
        return Image(nsImage: image)
    }
}

extension Label where Title == Text, Icon == Image {
    /// A menu item or button title with a MingCute icon.
    init(_ title: String, icon: NenIconName) {
        self.init { Text(title) } icon: { icon.menuImage }
    }

    init(_ title: LocalizedStringKey, icon: NenIconName) {
        self.init { Text(title) } icon: { icon.menuImage }
    }
}
