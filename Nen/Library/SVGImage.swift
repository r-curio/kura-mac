import AppKit
import UniformTypeIdentifiers

/// SVG drawings. ImageIO, which reads every other picture, can't read them, but AppKit can.
/// It only draws: scripts in the file don't run and nothing is fetched from the web.
enum SVGImage {
    static func isSVG(_ url: URL) -> Bool {
        url.pathExtension.lowercased() == "svg"
    }

    /// Whether a file whose name doesn't say holds an SVG: its outermost element is `<svg>`. A web page
    /// or a code file with a drawing somewhere inside doesn't count.
    static func looksLikeSVG(_ url: URL) -> Bool {
        guard let file = try? FileHandle(forReadingFrom: url) else { return false }
        defer { try? file.close() }
        guard let start = try? file.read(upToCount: 16_384) else { return false }
        // Not `String(data:encoding:)`, which fails when the cut lands inside a character.
        let text = String(decoding: start, as: UTF8.self)
        let beforeRoot = #"^\x{FEFF}?(?:\s|<\?.*?\?>|<!--.*?-->|<!DOCTYPE\s+svg[^>\[]*(?:\[.*?\]\s*)?>)*<svg[\s>]"#
        guard let pattern = try? NSRegularExpression(pattern: beforeRoot, options: [.caseInsensitive, .dotMatchesLineSeparators]) else { return false }
        return pattern.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }

    /// The size the drawing asks for.
    static func pixelSize(of url: URL) -> PixelSize? {
        guard let size = NSImage(contentsOf: url)?.size, size.width > 0, size.height > 0 else { return nil }
        return PixelSize(width: max(1, Int(size.width.rounded())), height: max(1, Int(size.height.rounded())))
    }

    /// Drawn so its longest side is `maxPixelSize`. A drawing is sharp at any size, so small ones are enlarged.
    static func image(at url: URL, maxPixelSize: Int) -> CGImage? {
        guard let drawing = NSImage(contentsOf: url), drawing.size.width > 0, drawing.size.height > 0 else { return nil }
        let scale = CGFloat(maxPixelSize) / max(drawing.size.width, drawing.size.height)
        let width = max(1, Int((drawing.size.width * scale).rounded()))
        let height = max(1, Int((drawing.size.height * scale).rounded()))
        guard let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        drawing.draw(in: CGRect(x: 0, y: 0, width: width, height: height))
        return context.makeImage()
    }
}
